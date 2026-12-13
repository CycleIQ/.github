#!/bin/bash
# Sync labels.yml to CycleIQ repos (CycleIQ/.github#4).
#
#   scripts/sync-labels.sh [--dry-run] <repo>...
#
# <repo> is a name in the CycleIQ org (peak) or owner/name (CycleIQ/peak).
# Creates missing labels, updates colour and description where they differ,
# and deletes GitHub's default labels. Labels that are in neither list are
# reported, not deleted. Uses only `gh api` REST calls, so it works in cloud
# agent sessions. Safe to re-run: a second run reports no changes.
# Needs only gh (signed in) and bash 3.2 or later, so it runs on macOS too.
set -euo pipefail

ORG=CycleIQ
LABELS_FILE="$(cd "$(dirname "$0")/.." && pwd)/labels.yml"
DEFAULTS=("bug" "documentation" "duplicate" "enhancement" "good first issue"
  "help wanted" "invalid" "question" "wontfix")

DRY_RUN=0
if [ "${1:-}" = "--dry-run" ]; then
  DRY_RUN=1
  shift
fi
if [ $# -eq 0 ]; then
  echo "usage: $0 [--dry-run] <repo>..." >&2
  exit 2
fi

# Parse labels.yml into parallel arrays (flat format; see the file header).
names=() colors=() descs=()
unquote() { local v="$1"; v="${v#\"}"; v="${v%\"}"; printf '%s' "$v"; }
while IFS= read -r line; do
  case "$line" in
    "- name: "*) names+=("$(unquote "${line#- name: }")") ;;
    "  color: "*) colors+=("$(unquote "${line#  color: }")") ;;
    "  description: "*) descs+=("$(unquote "${line#  description: }")") ;;
  esac
done < "$LABELS_FILE"
if [ ${#names[@]} -eq 0 ] || [ ${#names[@]} -ne ${#colors[@]} ] \
  || [ ${#names[@]} -ne ${#descs[@]} ]; then
  echo "error: $LABELS_FILE: every label needs name, color and description" >&2
  exit 1
fi
for i in "${!names[@]}"; do
  if ! [[ "${colors[$i]}" =~ ^[0-9a-f]{6}$ ]]; then
    echo "error: ${names[$i]}: color must be 6 lowercase hex digits" >&2
    exit 1
  fi
  if [ ${#descs[$i]} -gt 100 ]; then
    echo "error: ${names[$i]}: description is over 100 characters" >&2
    exit 1
  fi
done

urlencode() { local s="${1// /%20}"; printf '%s' "${s//:/%3A}"; }
run() {
  if [ "$DRY_RUN" -eq 1 ]; then return 0; fi
  gh api "$@" > /dev/null
}

total=0
for repo in "$@"; do
  [[ "$repo" == */* ]] || repo="$ORG/$repo"
  changes=0
  # name<TAB>color<TAB>description for every existing label.
  existing="$(gh api "repos/$repo/labels?per_page=100" \
    --jq '.[] | [.name, .color, (.description // "")] | @tsv')"

  # Look up a label in $existing; prints "color<TAB>description" or nothing.
  lookup() {
    printf '%s\n' "$existing" | while IFS=$'\t' read -r n c d; do
      if [ "$n" = "$1" ]; then printf '%s\t%s' "$c" "$d"; fi
    done
  }

  for i in "${!names[@]}"; do
    n="${names[$i]}" c="${colors[$i]}" d="${descs[$i]}"
    found="$(lookup "$n")"
    if [ -z "$found" ]; then
      echo "$repo: create $n"
      run -X POST "repos/$repo/labels" -f name="$n" -f color="$c" \
        -f description="$d"
      changes=$((changes + 1))
    else
      have_c="$(printf '%s' "${found%%$'\t'*}" | tr 'A-F' 'a-f')"
      have_d="${found#*$'\t'}"
      if [ "$have_c" != "$c" ] || [ "$have_d" != "$d" ]; then
        echo "$repo: update $n"
        run -X PATCH "repos/$repo/labels/$(urlencode "$n")" -f color="$c" \
          -f description="$d"
        changes=$((changes + 1))
      fi
    fi
  done

  for n in "${DEFAULTS[@]}"; do
    if [ -n "$(lookup "$n")" ]; then
      echo "$repo: delete $n"
      run -X DELETE "repos/$repo/labels/$(urlencode "$n")"
      changes=$((changes + 1))
    fi
  done

  while IFS=$'\t' read -r n _; do
    [ -n "$n" ] || continue
    known=0
    for m in "${names[@]}" "${DEFAULTS[@]}"; do
      if [ "$n" = "$m" ]; then known=1; break; fi
    done
    if [ "$known" -eq 0 ]; then
      echo "$repo: warning: '$n' is not in labels.yml (left as is)"
    fi
  done <<< "$existing"

  echo "$repo: $changes change(s)"
  total=$((total + changes))
done
[ "$DRY_RUN" -eq 1 ] && echo "dry run: nothing was changed"
echo "total: $total change(s)"
