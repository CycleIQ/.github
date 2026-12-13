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
contract) with a sub-issue in each repo. Roadmap tracks are parent issues in
this repo.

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

- Area: `display-ui`, `display-core`, `ctrl-cycleiq`, `ctrl-kt`, `protocol`,
  `esc-app`, `ble`, `ota`, `power`, `hardware`, `tooling`, `docs`
- Flags:
  - `ready`: every field is filled; the issue can be picked up
  - `needs-hw-test`: the code is merged and waits for Dawid to test on hardware
  - `protocol-breaking`: older display or ESC builds stop working with it
  - `safety`: touches assist, current or speed limits, walk mode, watchdogs or
    fault handling

### Lifecycle

```
open ──► ready ──► PR open ──► merged ──► closed
                                  │
                                  └─► needs-hw-test ──► Dawid tests ──► closed
```

1. **Open.** The issue exists but may be missing fields.
2. **Ready.** Context, Goal, Acceptance, Verify, Out of scope and HW test are
   all filled. Only then does it get the `ready` label.
3. **PR open.** "In review" is shown by the linked PR; there is no label for it.
4. **Merged.** If the issue has no HW test, `Fixes` in the PR closes it. If it
   has one, the PR uses `Refs`, the issue gets `needs-hw-test`, and stays open.
5. **Closed.** Dawid closes hardware-tested issues after running the checklist.

## Pull requests

- One issue, one PR. Branch from the repo's default branch (`master` in
  `bldc`, `main` everywhere else).
- **Conventional commits** for commit messages and PR titles: `feat:`, `fix:`,
  `chore:`, `docs:`, `ci:`, `refactor:`, `test:`. Add `!` for breaking changes,
  e.g. `feat!: protocol v1 handshake`.
- **Squash merge only.** The PR title becomes the commit on the default
  branch, so it must make sense on its own.
- Only Dawid merges.
- The PR template asks for:
  - `Fixes CycleIQ/<repo>#<n>`, or `Refs …` when the issue has a HW test
  - a short summary
  - **Verify**: the evidence (see below)
  - **HW test**: "Not needed", what was done, or the checklist for Dawid
  - notes for reviewers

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
5. **Hardware handoff.** Agents can't flash or ride. If the issue has a HW
   test, write its checklist in the PR's HW test section, use `Refs` instead of
   `Fixes`, and add `needs-hw-test` to the issue. Dawid runs these in batches.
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
