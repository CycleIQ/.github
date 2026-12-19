# ADR 0001: Tracking is GitHub-native

**Decision:** all work is tracked on GitHub: issues in the repo that owns the
code, organization issue types (Bug, Feature, Task, Spike), sub-issues for
cross-repo features and for each repo's epics, a shared label set, and one
organization Project board that only Dawid uses.

Status: Accepted, amended 2026-12-19 (see [Amendment](#amendment-2026-12-19-hardware-verification)) · Plan: [section 2](../plan.md#2-issue-tracking-github-native)

## Context

Dawid works solo and most development is done by agents, so tracking has to be
something agents can read and update without help. Before this, `peak` had no
issues at all and every PR was self-merged. Cloud agent sessions can use the
GitHub REST API but not GraphQL, which rules out editing Projects from an agent.

## Decision

- `peak` moves into the `CycleIQ` org (Dawid transfers it), so every repo sits
  together and org-level issue types and one Project span all of them.
- Issues live in the repo that owns the code. A cross-repo feature is a parent
  issue, usually in `cycleiq-protocol`, with sub-issues in each repo. Each repo
  groups its own work into epics (amended 2026-12-15; originally: roadmap
  tracks are parent issues in `CycleIQ/.github`).
- Statuses agents care about are labels: `ready` (every issue-form field
  filled; an agent can pick it up) and `needs-hw-test` (bench and ride
  test sub-issues, amended 2026-12-19). "In review" is the linked PR; "done" is a closed issue.
- Labels (area plus flags) live in one `labels.yml`, synced to every repo.
- `CycleIQ/.github` holds the shared issue forms, PR template, `CONTRIBUTING.md`,
  `labels.yml` and the system-level docs.
- The Project board is Dawid's view. Agents never touch it; its built-in
  workflows move items when issues close or PRs merge.

## Consequences

- Every issue needs Context, Goal, Acceptance, Verify, Out of scope and HW test
  before it is `ready`; issue forms enforce the fields.
- Agents work only through issues, labels and sub-issues over REST.
- The conventions (issue forms, a labels file, docs as code) are tool-neutral,
  so moving to another tracker later would be a script.

## Alternatives considered

- **Linear, one team.** The free tier's 2 teams and 250 issues are too tight,
  and the paid plan is a no-go.
- **A custom agent-native tracker.** Deferred as too much work for now.

## Amendment (2026-12-15): per-repo epics

Roadmap tracks were parent issues in `CycleIQ/.github`. Dawid decided, when
the ESC app v1 work was filed, that each repo owns its issues and groups them
under its own epics instead:

- An epic is a parent issue in the repo that owns the work, titled
  `Epic: <area>`, type Feature (the org has no Epic type), with that repo's
  issues as sub-issues. A track becomes one or more epics.
- Dependencies are GitHub "blocked by" relations as well as the issue form's
  Depends on field.
- Why: one org-level parent per track forces a repo's issues into a single
  flat list. Epics in the repo let it organise work by area (skeleton, inputs,
  assist and safety, ...) and keep the parent next to the code.
- Tracks 0 and 1, already done, stay as parent issues here. Cross-repo
  features still get a parent in the repo that owns the contract.

## Amendment (2026-12-19): hardware verification

Implementation issues close on merge so the board reflects delivered work.
Bench and ride sessions happen on separate schedules. Each has a permanent
[tracker](../../CONTRIBUTING.md#hardware-and-ride-checks) with one test
sub-issue per applicable PR in the source repo. Dawid records results and
closes each sub-issue independently. Closing an implementation issue makes no
claim about deferred test results.
