# ADR 0013: The CAN bus runs at 250 kbit/s

**Decision:** the CAN bus between the display and the ESC runs at a fixed
250 kbit/s on every bike, with or without a CAN torque sensor.

Status: Accepted · Amends [ADR 0012](0012-protocol-v1-design.md) · Protocol change: [CycleIQ/cycleiq-protocol#29](https://github.com/CycleIQ/cycleiq-protocol/issues/29) · Plan: [section 4](../plan.md#4-protocol-v1-rewrite)

## Context

ADR 0012 set the bus to 500 kbit/s, the ESC boards' default. Bafang's CAN
torque sensors send at 250 kbit/s, and the ESC has one CAN bus, so the sensor
and the display have to share it. Every device on a CAN bus must use the same
bit rate. Protocol v1.0.0 isn't released yet and is breaking anyway, so the
change can go into it. Dawid decided this on 2026-12-22.

## Decision

- The bus runs at 250 kbit/s. The rate is fixed: it doesn't depend on the
  sensor fitted, and nothing detects or switches it.
- Everything else in ADR 0012 stands: classic CAN, and the same frame IDs,
  layouts and periods.

## Consequences

- **Bus load doubles but stays low.** Worst case, with and without a sensor
  sending 100 frames/s:

  | Traffic | Display + ESC | With the sensor |
  | --- | --- | --- |
  | Riding, walk held | 3.8 % | 8.6 % |
  | + tuning log | 13.4 % | 18.2 % |

- **ESC firmware updates from VESC Tool through the display are slower.** The
  CAN leg takes at least about 40 s for a full 512 KB image, against 20 s at
  500 kbit/s, before protocol overhead and the Bluetooth leg. Dawid accepted
  this.
- **The display and the ESC must change together.** Devices at different bit
  rates can't communicate at all. Today's C display firmware (v0.1.0) stays at
  500 kbit/s, so it can't reach an ESC at 250 kbit/s, not even through its VESC
  Tool bridge.
- **An ESC that was already configured keeps its stored bit rate** after
  flashing. It has to be set to 250 kbit/s once in VESC Tool.
- Anything else on the bus, such as a CAN adapter or another VESC device, needs
  250 kbit/s too.
- KT controllers use UART and aren't affected.

## Alternatives considered

- **Stay at 500 kbit/s.** Rejected: Bafang's CAN torque sensors couldn't share
  the bus.
- **Switch the bit rate automatically to suit the sensor.** Rejected: the ESC
  can't look for a 250 kbit/s sensor on a bus that may be running at 500, it
  can't tell the display its bit rate over a bus the display can't read yet,
  and a display at the wrong bit rate can corrupt the sensor's frames.
- **A bridge between the sensor and a 500 kbit/s bus, or a second bus for the
  sensor.** Rejected: both need extra hardware, and the load at 250 kbit/s is
  low enough for one shared bus.
