# ADR 0009: Mountain mode: boot combo only, never persists, ESC-enforced

**Decision:** Mountain mode is unlocked only by the boot button combo, never
persists across power cycles, and is enforced by the ESC, which always powers
on in Normal.

Status: Accepted · Plan: [section 5](../plan.md#5-display-firmware-rewrite-restricted-c20-decision-4), [decision log](../plan.md#decision-log)

## Context

Mountain mode is a riding mode beyond Normal. Turning it on has to be a
deliberate act each ride, and a display fault, a reboot or a stored setting
must never turn it on. Changes here are safety-related.

## Decision

- The ESC always powers on in Normal.
- Unlocking is only via the boot combo.
- The ESC enforces the mode; the display shows the mode the ESC reports.
- While active, the accent colour changes and a permanent badge shows.

## Consequences

- No settings path or stored flag can enable Mountain mode.
- Any change to this behaviour in `bldc` is a `safety` change and needs Dawid.

## Alternatives considered

- **Unlock from the companion app.** May come later; out of scope for now.
- **Persist the mode, or let the display enforce it.** Rejected: the mode must
  reset on every power cycle and be enforced where the motor is controlled.
