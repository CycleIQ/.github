# ADR 0012: Protocol v1 design

**Decision:** protocol v1 merges plan §4's HELLO into ADR 0011's heartbeat and
info frame, answers ride commands with a sequence number echoed in the state
frame, puts every CycleIQ frame in its own ID block above VESC's with a
priority field, wraps the generated codec in a hand-written C library, and is
implemented first by the display rewrite. ESC firmware update over CAN waits
for a later version.

Status: Accepted, amended by [ADR 0013](0013-can-bus-at-250-kbit.md) (the bus runs at 250 kbit/s) · Amends [ADR 0003](0003-dbc-defined-protocol-with-generated-codecs.md) and [ADR 0011](0011-esc-display-liveness-handshake-and-power.md) · Design: [`cycleiq-protocol` spec](https://github.com/CycleIQ/cycleiq-protocol/blob/main/docs/spec.md), [library architecture](https://github.com/CycleIQ/cycleiq-protocol/blob/main/docs/architecture.md) · Plan: [section 4](../plan.md#4-protocol-v1-rewrite)

## Context

Plan §4 and ADR 0003 fixed protocol v1 in outline (a DBC, generated codecs,
handshake, freshness, acks, extended telemetry, a config channel). ADR 0011
then fixed what the ESC needs from the display (heartbeat, OFF, info frame,
the Mountain window), and the ESC app's issues (CycleIQ/bldc#59–#66) say what
the ESC does with each frame. Some of these overlapped (plan §4's HELLO
versus ADR 0011's heartbeat and info frame), and several choices were left
open: acks, the CAN ID scheme, freshness, the shape of the library, the
vectors, the config transaction and the rollout. Dawid settled them on
2026-12-15, before the design was written.

## Decision

- **Handshake.** No separate HELLO. The ESC's info frame (ADR 0011) also
  carries the protocol major and minor, the hardware variant and a
  capability bitmap; the display's heartbeat carries the display's protocol
  major and minor. The ESC ignores heartbeats of another major, so it never
  gives assist to an incompatible display. A display that reads another major
  sends no ride commands, walk or config requests and shows "update
  required".
- **Acks.** Every ride command carries a sequence number. The ESC applies a
  number once (a resent gear-up can't shift twice), and the state frame
  echoes the last number with its result (applied, at limit, unavailable,
  outside the Mountain window, not ready, invalid). The display resends until
  echoed. Only the config channel has its own response frame. This replaces
  plan §4's ACK/NACK frame.
- **CAN IDs.** `id = (priority << 24) | (0xC1 << 16) | (source << 8) | message`.
  VESC reads `id >> 8` as its packet number; with `0xC1` above it, no
  CycleIQ frame can ever be taken for a VESC packet. Source addressing leaves
  room for a BMS. Priorities put heartbeat, OFF and commands first and the
  tuning log last. Classic CAN, 500 kbit/s, every frame 8 bytes.
- **Freshness.** Each telemetry frame is stale after three periods; the
  display blanks its fields. The display treats the ESC as lost after 1 s
  with no frame. The ESC's side stays as ADR 0011 says.
- **Library.** The `cantools` C codec (integer-only) is internal. Consumers
  call a hand-written C API: typed structs in integer protocol units,
  readers that check ID, length and every range (cantools' unpack checks
  neither), and pure helpers for the timing both sides must agree on
  (freshness, command sequencing, config transactions).
- **Conformance vectors.** Hand-written JSON, checked against the DBC in
  Python, generated into a C table and runner that `bldc` and `peak` compile
  into their own host tests.
- **Config channel.** Request and response frames multiplexed by READ, WRITE
  and DESCRIBE. Values are 32-bit integers with a decimal count, so no floats
  cross the wire. DESCRIBE gives kind, unit, range and when a change applies;
  names stay in the display's string table. One transaction in flight,
  retried after 200 ms.
- **Endianness.** Little-endian, confirmed; ADR 0003's "tentative" is
  dropped.
- **Extended telemetry in v1.0.0:** battery and motor current, cadence, rider
  torque and power, brake state (throttle reserved), the VESC fault code, the
  ADR 0008 counters and the assist-limited reason.
- **Rollout.** v1.0.0 is `protocol-breaking`. Tag, then the ESC
  (CycleIQ/bldc#59 onwards). The first display to speak v1 is the Track 4
  rewrite; today's C display firmware stays on v0.1.0.
- **ESC firmware update over CAN** is not in v1.0.0. Message numbers and a
  priority are reserved for it; it gets its own protocol change.

## Consequences

- The ESC app can't be ridden until the rewrite has a working CycleIQ
  backend on v1: without heartbeats the ESC never reaches READY. Bench tests
  of the ESC's link need something else that speaks v1 (a capture tool or
  bench emulator) until then.
- ADR 0003 said `cantools` generates Python codecs. It has no Python code
  generator: the Python side loads the DBC with `cantools` at run time.
- `cycleiq-protocol`'s `docs/spec.md` and `docs/architecture.md` hold the
  design. Once the DBC lands it is the truth for layout, and the generated
  `docs/protocol.md` replaces the spec's frame tables.
- Plan §4's HELLO and ACK/NACK bullets are superseded by this record.

## Alternatives considered

- **HELLO in both directions next to the heartbeat and info frame** (plan
  §4 as written). Rejected: two frames describing the ESC.
- **A dedicated ACK/NACK frame for every command.** Rejected: more traffic and
  a second path that can disagree with the state frame.
- **No sequence numbers, or an absolute set-gear command.** Rejected: a lost
  or doubled gear event can't be detected; set-gear would change the button
  model.
- **Keep `(destination << 8) | type`.** Rejected: it works only while VESC
  never assigns packet numbers `0x6A` and `0x6B`, and gives no control over
  priority.
- **Consumers call the generated code directly.** Rejected: range checks and
  timing logic would be written twice, in two firmwares.
- **Today's C display firmware implements v1 first.** Rejected by Dawid; the
  rewrite implements it.
- **ESC firmware update over CAN in v1.0.0.** Deferred.
