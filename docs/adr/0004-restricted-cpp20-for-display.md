# ADR 0004: The display rewrite uses restricted C++20; protocol and ESC stay C

**Decision:** the Peak display firmware rewrite is written in restricted C++20:
no exceptions, no RTTI, no heap after boot, fixed-capacity containers only,
unit types, `enum class` everywhere and `Field<T>` for vehicle data. The
protocol library and the ESC stay C.

Status: Accepted · Plan: [section 5](../plan.md#5-display-firmware-rewrite-restricted-c20-decision-4), [decision log](../plan.md#decision-log)

## Context

The display is about 6.7k lines of C with no tests, and its data never goes
stale: a field that was valid once stays valid forever. The rewrite aims for a
structure where everything except the hardware layer builds and runs on a
laptop. Types that carry units, sources and timestamps make that model safer
to change, especially for agents.

## Decision

- No exceptions, no RTTI, no heap after boot; fixed-capacity containers only.
- Unit types keep values metric internally; imperial is applied only when
  formatting.
- `enum class` everywhere. `Field<T>` holds value + source + timestamp.
- ESP-IDF, LVGL and the generated protocol code are used from C++ directly.
- The rules live in the display's `AGENTS.md` and are enforced by lint and
  compiler flags.
- `cycleiq-protocol` and the ESC app stay C.

## Consequences

- The rewrite starts from a new skeleton; salvaged parts are ported with tests.
- Until the rewrite starts, `peak` stays C11.
- The protocol stays C so the ESC (C, VESC) and the display share one codec.

## Alternatives considered

- **Keep the display in C.** The current state; the plan chose C++ for unit
  types, `enum class` and `Field<T>` safety.
- **Unrestricted C++.** Exceptions, RTTI and heap use after boot are ruled out
  for predictable embedded behaviour.
