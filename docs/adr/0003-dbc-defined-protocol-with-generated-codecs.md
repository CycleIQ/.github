# ADR 0003: Protocol frames are defined in a DBC file with generated codecs

**Decision:** protocol v1 frame layouts are defined in a DBC file; C and Python
codecs are generated from it with `cantools` and committed, and CI fails if
they're out of date. Behaviour goes in a markdown spec plus a small
hand-written C layer. v1 uses little-endian signals.

Status: Accepted, amended 2026-12-15 by [ADR 0012](0012-protocol-v1-design.md) (see [Amendment](#amendment-2026-12-15-adr-0012)) · Plan: [section 4](../plan.md#4-protocol-v1-rewrite), [decision log](../plan.md#decision-log)

## Context

`cycleiq-protocol` was about 530 lines of hand-written C, clean and tested, but
its only spec was the README plus the code. The display, the ESC and any tools
must agree on every bit of every frame, and agents need one source of truth
they can read and change safely.

## Decision

- The **DBC file** is the source of truth for frame layout.
- `cantools` generates C (integer-only, no allocation) and Python codecs. The
  generated code is committed; CI regenerates and diffs it.
- The frame table in `docs/protocol.md` is generated from the DBC.
- Behaviour (handshake, timing and freshness, acks, the config transaction)
  goes in a written spec plus a small hand-written C layer with its own tests.
- Shared conformance vectors (bytes plus expected decoded values) run in every
  repo's CI.
- v1 uses little-endian (Intel) signals.

## Consequences

- SavvyCAN and other CAN analyzers read the DBC directly.
- Layout mistakes are caught by round-trip tests and conformance vectors.
- Any wire change starts with a `protocol-change` issue; incompatible ones get
  `protocol-breaking`.

## Alternatives considered

- **Hand-written codecs with the code as the spec.** The state before this
  decision; no machine-readable contract for tools or other languages.
- **Big-endian (Motorola) signals.** Rejected for v1 because DBC's Motorola bit
  numbering is error-prone. The plan marks this choice as tentative.

## Amendment (2026-12-15, ADR 0012)

[ADR 0012](0012-protocol-v1-design.md) designs v1 on this record and changes
it in three places:

- **Little-endian is confirmed**, no longer tentative.
- **Python uses the DBC, not generated code.** `cantools` has no Python code
  generator; the Python codec loads the DBC with `cantools` at run time.
- **The generated C is internal.** A hand-written C library wraps it with
  typed structs, readers that check ID, length and every range, and the
  behaviour helpers. Conformance vectors are hand-written JSON, checked
  against the DBC and generated into a C runner that every consumer compiles.
