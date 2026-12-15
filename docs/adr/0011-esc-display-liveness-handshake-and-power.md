# ADR 0011: ESC and display: heartbeat, info frame, OFF and the Mountain window

**Decision:** the display sends a periodic heartbeat and an explicit OFF; the
ESC answers with an info frame describing what it offers, holds or drops
assist when the heartbeat stops, and accepts Mountain only in a short window
after boot. The ESC also owns battery state of charge.

Status: Accepted, amended 2026-12-15 by [ADR 0012](0012-protocol-v1-design.md) (see [Amendment](#amendment-2026-12-15-adr-0012)) · ESC design: [`bldc` architecture](https://github.com/CycleIQ/bldc/blob/master/applications/cycleIQ/docs/architecture.md), [ESC spec](https://github.com/CycleIQ/bldc/blob/master/applications/cycleIQ/docs/spec.md)

## Context

The ESC app is being rebuilt from scratch (`bldc`, ESC spec of 2026-12-14),
and its architecture was agreed on 2026-12-14. Some of its decisions change
what the display must send and what it can rely on:

- The display and the ESC share only CAN; there is no key line, so the ESC
  never loses power on its own. It must notice a display that has gone silent
  and must be told when the rider switches off.
- Today the display sends frames only on events (gear, mode, walk, sync).
  There is nothing periodic the ESC could time out on.
- Which assist modes exist depends on the sensors fitted, and gear count and
  parameter layout will change across releases. The display can't hard-code
  them.
- ADR 0009 makes the ESC enforce Mountain mode, but the ESC had no way to tell
  a boot-combo request from any other.
- Only the ESC measures battery current, and its low-voltage foldback needs
  the state of charge.

## Decision

- **Heartbeat.** The display sends a heartbeat frame at about 10 Hz with a
  sequence counter and its view of the ESC's boot ID. On silence the ESC holds
  the current state for about 3 s (covers a display reboot), then drops
  assist to zero (or a configured limp-home gear), and enters OFF after about
  60 s. Both times are ESC parameters.
- **Walk stays its own frame.** The display repeats it while the walk button is
  held; the ESC drops walk 300 ms after the last one.
- **OFF command.** The display sends OFF when the rider switches off. The ESC
  cuts assist at once from any state, saves its state, disables the gate
  driver and stops telemetry. The next display frame is a fresh boot: Normal,
  last mode, gear 1, a new boot ID. OFF/ON is the only thing that clears
  latched ESC faults.
- **Info frame.** The ESC sends, after each boot and on a sync request: app
  version, protocol version, parameter-layout version, the available assist
  modes and the gear count. The display offers only what it advertises.
- **Mountain window.** The ESC accepts a Mountain request only within 5 s of
  its boot and before any other ride or gear command. Later requests are
  rejected and the ESC keeps reporting Normal. This is how the boot combo
  reaches the ESC (ADR 0009).
- **SoC belongs to the ESC.** It sends battery percentage; the display keeps
  trips and range from the ADR 0008 counters. This amends ADR 0008, which
  otherwise stands.
- **Telemetry rates** the display can rely on: live (speed, power, current)
  20 Hz; state (gear, mode, ride mode, assist-limited reason, faults) on change
  plus 2 Hz; battery and thermals 1 Hz. Stale data shows blank on the display.

## Consequences

- `cycleiq-protocol` needs `protocol-change` issues for the heartbeat, OFF,
  the info frame and the new assist-limited reasons (motor temperature
  unknown, wheel sensor lost). They belong in protocol v1's handshake and
  freshness work (plan section 4).
- `peak` must send the heartbeat, send OFF at shutdown, repeat walk while
  held, send the Mountain request inside the window, and read the info frame
  instead of assuming modes and gears.
- A display that never sends heartbeats gets zero assist after the hold time.
  The display and ESC must be updated together.
- The Mountain window can be spoofed by anything on the CAN bus, as can every
  other frame, until a PIN or immobilizer exists (post-v1).

## Alternatives considered

- **Any valid display frame counts as alive, and the display re-sends its
  state periodically.** Rejected: liveness then depends on unrelated frames,
  and walk's keep-alive would need its own rules anyway.
- **Walk's keep-alive inside the heartbeat.** Rejected: a separate walk frame
  keeps the walk timeout independent and the heartbeat simple.
- **The display enforces Mountain.** Rejected by ADR 0009.
- **The display computes SoC from voltage.** Rejected: only the ESC measures
  current, and its foldback needs the SoC.

## Amendment (2026-12-15, ADR 0012)

[ADR 0012](0012-protocol-v1-design.md) makes this record's heartbeat and info
frame protocol v1's handshake, in place of plan §4's HELLO:

- The heartbeat also carries the display's protocol major and minor. The ESC
  counts a heartbeat as alive only if its major matches and its sequence
  number changed.
- The info frame also carries the protocol major and minor, the hardware
  variant and a capability bitmap, and is resent when its contents change or
  the heartbeat shows a stale boot id.
- The walk frame carries a counter that must change for walk to stay on.

Everything else here stands. The exact frames are in the
[`cycleiq-protocol` spec](https://github.com/CycleIQ/cycleiq-protocol/blob/main/docs/spec.md).
