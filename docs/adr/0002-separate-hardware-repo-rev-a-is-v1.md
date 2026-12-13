# ADR 0002: Hardware lives in `peak-hardware`; rev A is the v1 hardware

**Decision:** the Peak PCB's KiCad sources move out of `peak` into their own
`CycleIQ/peak-hardware` repo, with fab outputs attached to releases rather
than committed, and the current PCB is tagged rev A, the v1 hardware.

Status: Accepted · Plan: [section 3](../plan.md#3-repo-layout-and-hygiene), [decision log](../plan.md#decision-log)

## Context

Hardware sources and fab outputs (gerbers, `production/peak.zip`, `.step`,
`.3mf`) were committed in the firmware repo. That puts CAD churn into firmware
history and into the context every agent reads. The firmware also needs one
clear hardware target to design against.

## Decision

- `peak-hardware` holds the KiCad sources. Fab outputs are release artifacts.
- The current board is **rev A = v1 hardware**.
- Firmware supports a single hardware revision, with pins defined in one header.

## Consequences

- Firmware history and agent context stay free of CAD churn.
- The v1.0 feature set is limited to what rev A has: no buzzer, IMU or light
  output.
- Removing `hardware/` from `peak` after the split is a large deletion of
  history-bearing content and needs Dawid's approval.

## Alternatives considered

- **Keep hardware in `peak`.** The state before this decision; rejected for the
  history and agent-context noise above.
- **Support several hardware revisions in firmware from the start.** Not
  needed while only one board exists; the one-header pin map keeps a later
  revision cheap to add.
