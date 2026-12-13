# ADR 0007: Metric and imperial from day one; English only, translation-ready

**Decision:** the display supports metric and imperial units from day one, with
values kept metric internally and converted only when formatted; the UI is
English only in v1, but every UI string goes through a string table.

Status: Accepted · Plan: [section 5](../plan.md#5-display-firmware-rewrite-restricted-c20-decision-4), [decision log](../plan.md#decision-log)

## Context

Retrofitting units or translations later means touching every screen.
Designing for both from the start is cheap during a rewrite.

## Decision

- Values are metric internally (unit types, [ADR 0004](0004-restricted-cpp20-for-display.md)),
  converted to imperial only when formatted.
- All UI text goes through a string table, checked by a lint rule: no raw
  strings in screens.
- Fonts include Latin Extended.

## Consequences

- Units are a display setting in v1.0.
- Adding a language later is a new table plus a font check, not a UI rewrite.

## Alternatives considered

- **Metric only.** Rejected: adding imperial later would mean touching every
  screen.
- **Ship translations in v1.** Not needed yet; the string table keeps the
  door open.
