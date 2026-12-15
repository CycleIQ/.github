# ADR 0008: The ESC sends raw running counters; the display owns trip data

**Decision:** the ESC sends raw running counters (wheel distance, Wh and Ah
drawn and regenerated) plus a boot ID, and deletes its own trip code; the
display computes and saves the odometer, trips, averages, Wh/km and range.

Status: Accepted, amended by [ADR 0011](0011-esc-display-liveness-handshake-and-power.md) (the ESC owns state of charge) · Plan: [section 4](../plan.md#4-protocol-v1-rewrite), [decision log](../plan.md#decision-log)

## Context

The ESC already computed trip distance, trip time, average speed and Wh/Ah
used, but the protocol never sent them. KT controllers don't compute them at
all. Trip data has to survive ESC reboots and look the same whatever
controller is fitted.

## Decision

- ESC: running counters for distance, Wh/Ah drawn and regenerated, and a boot
  ID. Its trip/average code is deleted.
- Display: odometer, trip A/B, time, average/max speed, Wh/km and range. Saved
  every ~100 m or 30 s and at shutdown. It rebaselines when the boot ID
  changes.
- The KT backend builds the same counters by integrating speed and power.

## Consequences

- One trip implementation serves both CycleIQ and KT.
- The odometer belongs to the display; a phone-app backup can come later.

## Alternatives considered

- **The ESC computes and sends trip values.** The state before this decision;
  it would duplicate logic for KT and lose trips across ESC reboots.
