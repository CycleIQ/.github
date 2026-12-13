# ADR 0010: v1.0 scope agreed; UI design is a separate track

**Decision:** v1.0 is defined by the must-haves in [the vision](../vision.md)
(plan section 6), and the UI's visual and interaction design is worked out
with Dawid in a separate track; until then firmware stays design-agnostic and
keeps today's ride screen as a placeholder.

Status: Accepted · Plan: [section 6](../plan.md#6-the-product-v10-scope-decision-10), [decision log](../plan.md#decision-log)

## Context

The goal is the best e-bike display on the market, and no existing display
gets the UI right. Dawid wants his own take on the design. Engineering work
(protocol, ESC, display rewrite) can't wait for that, and agents shouldn't
fill the gap with invented designs.

## Decision

- Must-haves: readability, honest numbers, performance budgets, trip computer,
  alerts, on-display config, rider power, built for 3 buttons and gloves.
- After v1.0: companion app, PIN/theft mode, navigation and notifications.
- Visual language, layouts and navigation are designed in their own track
  (roadmap track 5). The must-haves are requirements on that design, not the
  design itself.

## Consequences

- Firmware builds design-agnostic infrastructure: presenters, theme tokens,
  the simulator and screenshot tests.
- The parity rewrite ports today's ride screen as a placeholder.
- Agents don't invent UI designs.

## Alternatives considered

- **Design the UI inside the engineering plan.** Rejected: the design deserves
  its own track with Dawid.
- **A larger v1.0** (companion app, theft mode, navigation). Deferred to after
  v1.0.
