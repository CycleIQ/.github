# CycleIQ: Product vision and v1.0 scope

CycleIQ is an e-bike system built to be the best on the market: **Peak**, the
handlebar display; the **CycleIQ ESC**, a VESC fork running the e-bike app; and
the **CycleIQ protocol**, the CAN contract between them. Legacy KT controllers
stay supported over UART, but they never limit the design: a field a KT
controller doesn't provide is simply shown blank.

This page is the v1.0 scope from section 6 of the [plan](plan.md), agreed in
[ADR 0010](adr/0010-v1-scope-and-separate-ui-design-track.md).

## v1.0 must-haves

1. **Readable at a glance.** Large speed, auto-brightness from the LTR-329
   light sensor, day and night themes, little clutter.
2. **Honest numbers.** State of charge that stays accurate under load (energy
   counting plus a configurable pack), a range estimate from recent Wh/km, and
   an **assist-limited reason** (thermal derating, speed limit, low voltage,
   current limit).
3. **Feels instant.** Measured budgets: under 1 s from power to ride screen,
   under 50 ms from button press to on-screen response, a steady 60 fps.
4. **Trip computer.** Odometer, trip A/B, time, average and max speed, Wh/km.
5. **Clear alerts.** Overheating, derating, faults and lost controller, in
   plain language with what to do.
6. **Configurable on the display.** Wheel size, speed limit, battery pack,
   units, brightness, paired devices.
7. **Rider power.** Rider watts vs motor watts, plus cadence, from the ESC's
   torque and PAS data.
8. **Built for 3 buttons and gloves.** A requirement on every screen and menu.

The v1.0 feature set is limited to what the rev A board has: no buzzer, IMU or
light output ([ADR 0002](adr/0002-separate-hardware-repo-rev-a-is-v1.md)).

## After v1.0

- Companion app: settings, ride history, whole-bike updates, odometer backup,
  maybe Mountain mode unlock.
- PIN lock / theft mode.
- Navigation and notifications.

## UI design is a separate track

Visual language, layouts and navigation are worked out with Dawid in a
dedicated design track; no existing display gets this right, and he wants his
own take. The must-haves above are **requirements on that design, not the
design itself**. Input to the track: `software/prototypes/main.html` in
[`CycleIQ/peak`](https://github.com/CycleIQ/peak), the current gauge prototype.

Until the design track delivers, firmware stays design-agnostic: it builds the
infrastructure (simulator, theme tokens, presenters, screenshot tests) and
keeps today's ride screen as a placeholder. Agents don't invent UI designs.
