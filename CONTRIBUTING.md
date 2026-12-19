# Contributing to CycleIQ

This is how work moves through every CycleIQ repo. Most changes are made by
agents, so the rules are written to be followed literally. A repo's own
`AGENTS.md` adds repo-specific rules (build commands, code style) on top of
these.

## Repos

| Repo | What it owns | Default branch |
| --- | --- | --- |
| [`peak`](https://github.com/CycleIQ/peak) | Display firmware (ESP32-P4 + ESP32-C6) and its tools | `main` |
| [`peak-hardware`](https://github.com/CycleIQ/peak-hardware) | Display PCB sources; fab outputs on releases | `main` |
| [`cycleiq-protocol`](https://github.com/CycleIQ/cycleiq-protocol) | The CAN contract between display and ESC | `main` |
| [`bldc`](https://github.com/CycleIQ/bldc) | ESC firmware, a VESC fork; the e-bike app is in `applications/cycleIQ/` | `master` |
| [`.github`](https://github.com/CycleIQ/.github) | These shared templates, org docs and decision records | `main` |

## Issues

Every piece of work is an issue in the repo that owns the code. A feature that
spans repos gets a parent issue (in `cycleiq-protocol` when it changes the
contract) with a sub-issue in each repo.

Each repo groups its own work into **epics**:

- An epic is a parent issue in the repo that owns the work, titled
  `Epic: <area>`, with that repo's issues as sub-issues. Use the Feature type
  (there is no Epic issue type) and the area labels of its issues.
- An epic is never `ready`; its issues are. It says what the area covers and
  the order its issues go in.
- A roadmap track (plan section 7) is one or more epics in the repos that own
  it, not a parent issue here. Tracks 0 and 1 were filed before this rule and
  stay as parent issues in this repo.

Example: ESC app v1 is the epics
[bldc#23–#27](https://github.com/CycleIQ/bldc/issues?q=is%3Aissue+%22Epic%3A%22).

**Dependencies.** When an issue can't start until another lands, list it under
Depends on *and* set it as a GitHub "blocked by" relation, so the board shows
what is blocked. Agents set relations over REST with the blocking issue's `id`
(not its number):

```sh
gh api repos/CycleIQ/<repo>/issues/<n>/dependencies/blocked_by \
  --method POST -F issue_id=<id of the blocking issue>
gh api repos/CycleIQ/<repo>/issues/<epic>/sub_issues \
  --method POST -F sub_issue_id=<id of the child issue>
```

Pick the form that fits:

- **Task**: work with a clear outcome.
- **Bug**: something behaves wrongly.
- **Spike**: a time-boxed question whose answer is a doc or a decision.
- **Protocol change**: any change to the wire protocol. Needs Dawid's approval
  before work starts.

When an issue is created through the API instead of the form, use the same
headings as the form, in the same order, so both look alike:

```markdown
### Context
### Goal
### Acceptance
### Verify
### Out of scope
### HW test
```

### Labels

Every repo has the same labels, so filters on the org board work across
repos. [`labels.yml`](labels.yml) is the single source of truth. To change a
label, edit that file in a PR, then apply it to every repo:

```sh
scripts/sync-labels.sh --dry-run .github peak peak-hardware cycleiq-protocol bldc
scripts/sync-labels.sh .github peak peak-hardware cycleiq-protocol bldc
```

The script uses only `gh api` REST calls, so it also works in cloud agent
sessions. It creates and updates labels, deletes GitHub's defaults (`bug`,
`enhancement` and so on), and only warns about labels it doesn't know. A
second run reports `0 change(s)`. Don't add labels by hand in one repo. Issue
type (Task, Bug, Spike) comes from org issue types, not labels.

**Area** labels say which part of the system an issue touches. Use one or
more; they can sit in any repo, e.g. a `peak` issue labelled `protocol`.

| Label | Use it for |
| --- | --- |
| `display-ui` | Display screens, widgets, the string table and UI behaviour. UI design itself is Dawid's track. |
| `display-core` | Display drivers, board support, tasks, storage and settings |
| `ctrl-cycleiq` | The display's CycleIQ ESC backend over CAN |
| `ctrl-kt` | The display's legacy KT controller backend over UART |
| `protocol` | The CAN contract: DBC, generated codecs, behaviour spec |
| `esc-app` | The e-bike app in `bldc` (`applications/cycleIQ/`, `app_cycleiq.c`) |
| `ble` | Bluetooth LE: ESP-Hosted, bonding, NUS, the VESC Tool bridge |
| `ota` | Over-the-air firmware updates |
| `power` | VIN sensing, sleep, wake and power-button handling |
| `hardware` | PCB, schematics, BOM and fab outputs |
| `tooling` | Build, CI, scripts and repo tooling |
| `docs` | Documentation, specs and decision records |

**Flags** carry workflow state and risk. Agents can't edit the board, so
these labels are how they track state.

| Label | Meaning | Who sets it |
| --- | --- | --- |
| `ready` | Every field is filled; the issue can be picked up | Whoever completes the fields |
| `needs-hw-test` | Bench or ride test sub-issue awaiting verification | Agent creating the sub-issue |
| `protocol-breaking` | Older display or ESC builds stop working with it | The protocol change issue; needs Dawid's approval |
| `safety` | Touches assist, current or speed limits, walk mode, watchdogs or fault handling | Anyone who spots it; Dawid approves the work |

### Lifecycle

```
open ──► ready ──► PR open ──► merged ──► closed
```

1. **Open.** The issue exists but may be missing fields.
2. **Ready.** Context, Goal, Acceptance, Verify, Out of scope and HW test are
   all filled. Only then does it get the `ready` label.
3. **PR open.** "In review" is shown by the linked PR; there is no label for it.
4. **Merged.** The PR closes the implementation issue on merge. Deferred
   bench and ride checks stay open in the trackers below.

### Hardware and ride checks

In the issue's HW test field, write `none` or describe what needs checking
on the bench, on a ride, or both. Keep required pre-merge evidence and
safety approvals in place. Only deferred checks go into these two permanent
org-wide issues.

- [Hardware bench checks](https://github.com/CycleIQ/.github/issues/26) for checks that can run without riding.
- [Ride checks](https://github.com/CycleIQ/.github/issues/27) for checks that require riding the bike.

Before requesting review, create **one test sub-issue per PR per applicable
tracker** in the PR's repo. A PR needing both kinds of checks gets two
sub-issues. Reuse them when the PR changes.

1. Create a Task labelled `needs-hw-test`. Leave `ready` off. Link the PR
   and implementation issue, list hardware and setup, and put one checkbox
   per action with its expected result in the HW test field.
2. Set the tracker as the GitHub parent using the test issue's numeric
   `id`. Use the tracker repo for the request even when the child lives
   in another repo.

   ```sh
   gh api repos/CycleIQ/.github/issues/"${tracker_number}"/sub_issues \
     --method POST -F sub_issue_id="$test_issue_id"
   ```

3. Link the test sub-issues in the PR's reviewer notes. Use `Resolves` only
   for the implementation issue. If the PR is abandoned, close its test
   sub-issues as not planned.

Dawid runs checks after merge on a build containing the change, records the
build, hardware and results in each sub-issue, and ticks passed checks.
Link failures to bugs. Dawid closes each sub-issue once all its checks pass.
Test sub-issues need no PR of their own. Keep both parents open and
unlabelled. Only test sub-issues get `needs-hw-test`.

## Pull requests

- One issue, one PR. Branch from the repo's default branch (`master` in
  `bldc`, `main` everywhere else).
- **Conventional commits** for commit messages and PR titles: `feat:`, `fix:`,
  `chore:`, `docs:`, `ci:`, `refactor:`, `test:`. Add `!` for breaking changes,
  e.g. `feat!: protocol v1 handshake`.
- **Squash merge only.** The PR title becomes the commit on the default
  branch, so it must make sense on its own.
- Only Dawid merges.
- `main` (`master` in `bldc`) is protected: no direct pushes, no force
  pushes, no deletion, linear history, and every required check must pass:
  the repo's CI jobs and the PR title check.
- Repo admins can merge a PR past failing or missing checks. That bypass is
  for Dawid's emergencies only. **Agents never use it**, even when their
  token allows it; a red check is fixed in the PR, or reported.
- The PR template asks for:
  - `Resolves CycleIQ/<repo>#<n>` for the implementation issue only
  - a short summary
  - **Verify**: the evidence (see below)
  - notes for reviewers, including links to any test sub-issues

## What counts as Verify evidence

Verify proves each acceptance item with output someone can check, not a claim
that it works.

Counts:

- Pasted command output: the build or test command and its result, including
  the summary line (`N tests passed`, `Project build complete`).
- CI results on the PR, when CI runs the checks the issue names.
- Screenshots or simulator images for anything visible.
- Diffs that prove "nothing changed" claims (for example an `sdkconfig` diff).
- For docs: the links resolve and the rendered file reads correctly.

Doesn't count:

- "Builds fine" or "tested locally" without output.
- Output from a different command than the one the issue names.
- Results obtained by skipping, weakening or deleting tests.
- Mocked or invented output.

If a check can't run (a missing tool, a blocked network host), say exactly
what is missing and leave that item unverified. That is fine; pretending is
not.

## For agents

1. Pick up only issues labelled `ready`. If an issue you are given is missing
   a field, propose the missing fields instead of guessing.
2. Read the issue, the [plan and decision records](https://github.com/CycleIQ/.github/tree/main/docs),
   and the repo's `AGENTS.md`. When a doc disagrees with the code, trust the
   code and flag the doc.
3. Stay inside the issue. Anything else you notice becomes a note or a draft
   issue, not a drive-by fix.
4. Run the build and tests the issue names, and paste their output in Verify.
5. **Hardware handoff.** Agents can't flash or ride. Follow the
   [bench and ride instructions](#hardware-and-ride-checks). Link test sub-issues
   in the PR and keep their checklists in the sub-issues.
6. Done means: PR open, CI green where CI exists, Verify evidence posted, and
   the issue updated.

### Needs Dawid's approval first

- Merging, force-pushing, or rewriting history on a default branch
- Deleting branches, tags or releases; creating repos, tags or releases
- Repo or org settings, secrets, branch protection, GitHub Apps
- Any wire-protocol change (open a Protocol change issue first)
- Anything safety-related in `bldc` (label `safety`)
- Changes to upstream VESC code outside `applications/cycleIQ/` and
  `applications/app_cycleiq.c`

## Submodules

- Submodule URLs use HTTPS, so CI and anonymous clones work.
- `cycleiq-protocol` submodules point only at **tagged** protocol versions,
  never at a bare commit or a branch. To pick up a protocol change, tag it in
  `cycleiq-protocol` first, then bump the submodule to that tag.

## Agent environment

Cloud agent sessions run in the **CycleIQ** Claude Code environment (a
personal environment of Dawid's, with all five repos). A fresh session there
can build and test every repo with nothing installed by hand.

### What it has

| Setting | Value |
| --- | --- |
| Network | Limited: default package managers, plus `dl.espressif.com`, `components.espressif.com`, `components-file.espressif.com`, `developer.arm.com`, `armkeil.blob.core.windows.net` |
| Environment variable | `IDF_COMPONENT_CHECK_NEW_VERSION=0` |
| Setup script | [`scripts/agent-environment-setup.sh`](scripts/agent-environment-setup.sh), pasted into the environment's settings |

Why each host is there:

- `dl.espressif.com`: ESP-IDF's Python constraints file, fetched by
  `install.sh`. The toolchains themselves come from GitHub releases.
- `components.espressif.com`, `components-file.espressif.com`: the IDF
  component registry (LVGL, ST7701, ESP-Hosted) pinned in
  `peak/software/dependencies.lock`.
- `developer.arm.com`, `armkeil.blob.core.windows.net`: ARM GCC
  7-2018-q2-update for `bldc`; the first redirects to the second.

The setup script installs:

- ESP-IDF **v6.0.1** in `/opt/esp-idf`, with tools for `esp32p4` and
  `esp32c6` in `~/.espressif`
- ARM GCC **7-2018-q2-update** in `bldc/tools/`, through `make arm_sdk_install`
  (the same version as `bldc`'s CI)
- `clang-format` **21.1.8**, `cantools` **45.3.1** and `bleak` **3.1.0** from
  PyPI. Use the same `clang-format` locally:
  `pip install clang-format==21.1.8`.
- `libclang-rt-18-dev` from apt, the ASan/UBSan runtime that clang 18 needs
  to link the sanitizer host tests in `peak` and `bldc`
- the `peak` and `bldc` submodules, rewriting their SSH URLs to HTTPS for the
  clone

`IDF_COMPONENT_CHECK_NEW_VERSION=0` works around a component manager problem:
with the update check on, `idf.py build` in `peak` fails with "Missing
required kconfig option after retry", because the check pulls in Kconfig
conditions from newer `esp_hosted` releases than the one pinned.

### Build and test commands

From the directory that holds the checkouts:

```sh
# cycleiq-protocol
make -C cycleiq-protocol/tests run

# bldc
make -C bldc cycleiq_mini

# peak
. /opt/esp-idf/export.sh
cd peak/software
idf.py set-target esp32p4   # once per fresh checkout
idf.py build
```

`peak` keeps its configuration in the committed `sdkconfig.defaults`;
`sdkconfig` is generated and gitignored, so `idf.py set-target esp32p4` is
safe and needed once in a fresh checkout.

### Changing the environment

Edit `scripts/agent-environment-setup.sh` in a PR first, then paste the merged
script into the environment's Setup script field (the gear beside CycleIQ
in the cloud environment menu). Only Dawid changes environment settings. The script
runs as root from the directory that holds the checkouts, skips repos that
aren't attached, and is safe to re-run.
