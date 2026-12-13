# CycleIQ

An e-bike system built to be the best on the market: a handlebar display, an
ESC, and the protocol between them. Read the
[product vision and v1.0 scope](https://github.com/CycleIQ/.github/blob/main/docs/vision.md),
or the [plan and decision records](https://github.com/CycleIQ/.github/tree/main/docs).

| Repo | What it is |
| --- | --- |
| [`peak`](https://github.com/CycleIQ/peak) | **Peak**, the handlebar display. ESP32-P4 runs the app on a 480×640 screen; an ESP32-C6 handles BLE. Talks to the ESC over CAN, or to legacy KT controllers over UART. |
| [`peak-hardware`](https://github.com/CycleIQ/peak-hardware) | The Peak PCB (KiCad). Rev A is the v1 hardware; fab outputs are attached to releases. |
| [`cycleiq-protocol`](https://github.com/CycleIQ/cycleiq-protocol) | The CAN contract between Peak and the ESC, shared by both as a submodule pinned to a tag. |
| [`bldc`](https://github.com/CycleIQ/bldc) | The **CycleIQ ESC** firmware: a VESC fork with the e-bike app (assist, PAS, torque, walk mode) in `applications/cycleIQ/`. |
| [`.github`](https://github.com/CycleIQ/.github) | Shared issue forms, PR template, [contributing guide](https://github.com/CycleIQ/.github/blob/main/CONTRIBUTING.md), roadmap and decision records. |

```
 phone (BLE) ──► Peak display ──CAN──► CycleIQ ESC ──► motor
                    │       cycleiq-protocol
                    └──UART──► KT controller (legacy)
```
