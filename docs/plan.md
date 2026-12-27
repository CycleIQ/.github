# Peak / CycleIQ: Plan

Status: all decisions made (see the Decision log, and one record per decision in [`adr/`](adr/)). This is the plan as agreed, committed on 2026-12-13 after `peak` moved into the `CycleIQ` org. Section 1 describes the repos as they were before the Foundations track; progress is tracked in [Track 0](https://github.com/CycleIQ/.github/issues/1) and [Track 1](https://github.com/CycleIQ/.github/issues/2).
Scope: `CycleIQ/peak` (display), `CycleIQ/cycleiq-protocol` (wire contract), `CycleIQ/bldc` (ESC firmware, VESC fork).

---

## 1. Where things are today

### Display (`peak`)
- ESP32-P4 runs the app; an ESP32-C6 runs ESP-Hosted for BLE and Wi-Fi. The panel is a 480×640 ST7701 RGB panel driven by LVGL 9. The board has a CAN-FD-capable transceiver (MCP2542FD), an LTR-329 ambient light sensor, a TMP117 temperature sensor, VIN sensing up to 100 V, and 3 buttons.
- About 6.7k lines of C. There's one ride screen. The `esc_state_t` + `valid_fields` design already handles "KT doesn't provide this field."
- There are no tests and no CI, and no issue has ever been filed. All 13 PRs were self-merged.
- **Data never goes stale.** A field that was valid once stays valid forever, even after the controller goes silent.
- The display adapter drops data the ESC already sends: power, battery %, ride mode and walk state never reach the UI.
- Docs are out of date:
  - `software/README.md` is mostly ESP-IDF hello_world boilerplate.
  - `AGENTS.md` describes `loom` and `docs/superpowers`, and neither exists anymore.
  - `.gitmodules` still lists `loom`.
- Repo hygiene:
  - `scripts/__pycache__` and the full `sdkconfig` are committed.
  - Fab outputs (gerbers, `production/peak.zip`, `.step`, `.3mf`) are in git history.
  - The protocol submodule URL is SSH, which breaks CI and anonymous clones.
- **Worth salvaging**, because these encode lessons from real hardware:
  - the BLE OTA protocol and its Python tool (with tests)
  - the ST7701 init sequence
  - the KT frame codec
  - the ESP-Hosted reset recovery
  - the NimBLE configuration
  - the CAN RX buffer fix
  - the OTA streaming

### Protocol (`cycleiq-protocol`)
- About 530 lines of C, with host tests that pass. It's clean, but:
  - **There's no version on the wire and no tags.** A handshake was added, then removed in the "simplify" commit.
  - There's no config path, no command acks and no error reporting.
  - The only spec is the README plus the code.
- Display and ESC both pin the same bare SHA (`a31c8f3`). That works today by luck rather than by process.

### ESC (`CycleIQ/bldc`, `applications/cycleIQ/`)
- About 2.6k lines. PAS, torque, walk mode and assist control are reasonably mature, and `WORKING.md` documents them well. There's a firmware CI build and one release tag (`v1.0.0`).
- **The ESC already computes data the protocol never sends:** battery current, Wh and Ah used, trip distance, trip time and average speed.
- Battery % is a linear map from 44.0 V to 54.6 V, so it assumes a 13S pack.
- Range isn't estimated, and VESC app config is ignored.
- Wheel size and speed limit live in EEPROM, and nothing can set them.

---

## 2. Issue tracking: GitHub-native

Linear is out: the free tier's 2 teams and 250 issues are too tight, and the paid plan is a no-go. A custom agent-native tracker is deferred as too much work for now. The conventions below (issue forms, a labels file, docs as code) are tool-neutral, so a later migration would be a script.

### Layout
- **`peak` moves into the `CycleIQ` org.** All repos then sit together: `peak`, `peak-hardware`, `cycleiq-protocol`, `bldc`. Organization-level issue types (Bug, Feature, Task, Spike) and one organization Project span all of them. GitHub redirects the old URLs.
- **Issues live in the repo that owns the code.** A feature spanning repos becomes a parent issue with sub-issues in each repo. The parent goes in the repo that owns the contract, usually `cycleiq-protocol`.
- **Each repo groups its own work into epics**: parent issues in that repo, with its issues as sub-issues and GitHub "blocked by" relations between them. A roadmap track (section 7) is one or more epics in the repos that own it. Tracks 0 and 1 were filed as parent issues in `CycleIQ/.github` before this rule (amended 2026-12-15, ADR 0001). The organization Project groups by parent issue to show progress.
- **One organization Project (the board) is for Dawid.** Its built-in workflows add new issues automatically and move items when issues close or PRs merge. **Agents never touch the board**; GraphQL is blocked in cloud sessions, so they work only through issues, labels and sub-issues over REST.
- **Statuses that matter to agents are labels**, which agents can set:
  - `ready`: has acceptance criteria and a way to verify; an agent can pick it up
  - `needs-hw-test`: bench and ride test sub-issues only
  - "in review" is shown by the linked PR; "done" means the issue is closed
- **Labels** live in a single `labels.yml`, synced to every repo by a script or workflow:
  - *Area:* `display-ui`, `display-core`, `ctrl-cycleiq`, `ctrl-kt`, `protocol`, `esc-app`, `ble`, `ota`, `power`, `hardware`, `tooling`, `docs`
  - *Flags:* `ready`, `needs-hw-test`, `protocol-breaking`, `safety`
  - Type comes from organization issue types, not labels.
- **`CycleIQ/.github` repo** holds the shared issue forms, PR template, `CONTRIBUTING.md` and `labels.yml`, which apply to every repo in the org. It also holds system-level docs: product vision, roadmap, cross-repo decision records, and this plan.
- **PRs close implementation issues** with `Resolves CycleIQ/<repo>#<n>`.
- **Specs and decisions are docs as code** in each repo's `docs/`, so agents read and update them in the same PR as the code.

### Writing issues so an agent can pick them up
An issue can only move to **Ready** when it has these sections. An issue template enforces them.
```
## Context        why it matters, links to spec/decisions
## Goal           one-sentence outcome
## Acceptance     checklist of observable results
## Verify         exact commands/tests/screenshots that prove it (host-runnable where possible)
## Out of scope   what not to touch
## HW test        none | bench or ride checks needed
```
Issues use GitHub issue forms with these fields; only issues with every field filled get the `ready` label. Every agent PR has to show the Verify output. Implementation issues close on merge. Agents create one test sub-issue per PR under each applicable [standing tracker](../CONTRIBUTING.md#hardware-and-ride-checks) before review so Dawid can test in batches.

---

## 3. Repo layout and hygiene

### Repos
| Repo | Contents | Notes |
| --- | --- | --- |
| `peak` | display firmware, host simulator, tools | full rewrite (section 5) |
| `peak-hardware` *(new)* | KiCad sources; fab outputs attached to releases | keeps firmware history and agent context free of CAD churn; current PCB is tagged rev A, the v1 hardware |
| `cycleiq-protocol` | spec + generated codecs + conformance vectors | the contract; semver tags |
| `CycleIQ/bldc` | VESC fork + `applications/cycleIQ` | stays a fork so upstream merges remain possible |

### Rules for every repo
- `main` is protected: changes land only through PRs, required CI checks must pass, merges are squashed and history stays linear.
- **Conventional commits**, with PR titles linted in CI, since the squash-merge title becomes the commit message. PR bodies reference the issue they close.
- **Releases are tags with notes plus artifacts.** For the display that's `peak.bin`, consumed directly by the BLE OTA tool. For the ESC, firmware per hardware variant. For the protocol, a tag and a changelog entry.
- **Format and lint:** clang-format checked in CI, plus `-Wall -Wextra -Werror` on host builds. Add cppcheck or clang-tidy once the rewrite settles.
- **Pinned toolchains:** ESP-IDF version, `dependencies.lock`, ARM GCC version, and the CI images.
- `sdkconfig.defaults` is committed and `sdkconfig` is gitignored.
- Submodules use HTTPS URLs and may only point at **tagged** protocol versions.

### Docs agents rely on
Agent-heavy development depends on these being accurate, so they get maintained like code.
- **`AGENTS.md`** (with `CLAUDE.md` symlinked to it): short and factual. It covers the layout, the commands that build and test, the rules and what "done" means. It's reviewed in any PR that changes structure.
- `docs/architecture.md`: modules, ownership, tasks, data flow.
- `docs/adr/NNNN-*.md`: decision records, one page each, so agents know why things are the way they are.
- `CONTRIBUTING.md`: the workflow from section 2, written down.
- READMEs: what it is, how to build, how to flash, how to update.

### Cloud agent environment
Agents need to build and test without you. That means a saved environment setup that installs ESP-IDF 6.0 and host tooling (SDL or headless LVGL, Python), with the Espressif download hosts allowlisted. **If an agent can't run the checks, it can't verify its own work.**

---

## 4. Protocol v1 (rewrite)

### Single source of truth (decision 3)
The **DBC file** is the source of truth for frame layout. `cantools` generates integer-only C (no allocation) from it, wrapped by a small hand-written C library; Python tools load the DBC with `cantools` (ADR 0012). The generated code is committed, and CI fails if it's out of date. SavvyCAN or other CAN analyzers read the DBC directly. The frame table in `docs/protocol.md` is generated. v1 uses little-endian signals.

Behaviour (handshake, timing and freshness, acks, the config transaction) goes in the written spec plus a small hand-written C layer with its own tests. Shared **conformance vectors** (byte arrays with their expected decoded values) run in every repo's CI.

### New in v1
- **Handshake and capabilities.** *(Settled by ADR 0012: no separate `HELLO`; the display's heartbeat and the ESC's info frame from ADR 0011 carry it.)* The display's heartbeat carries its protocol major/minor; the ESC's info frame carries the protocol major/minor, firmware version, hardware variant and a capability bitmap. The display shows only what the controller says it provides. KT gets a fixed capability set inside the display. If the major versions differ, the display refuses to send assist commands and shows a clear "update required" screen, and the ESC ignores the display's heartbeats, so it never gives assist.
- **Freshness rules in the spec.** Each telemetry frame has a nominal period and a stale timeout (for example 3× the period). Past the timeout, the display blanks that field and the ESC is treated as lost.
- **Command acks:** a sequence number on every ride command, applied once and echoed with its result in the state frame (ADR 0012); only the config channel has its own response frame.
- **More telemetry, mostly already computed in the ESC:**
  - battery current
  - **running counters** with an ESC boot ID: wheel distance, Wh and Ah drawn and regenerated (decision 8). The ESC stops computing trip data.
  - cadence
  - rider torque / human watts
  - motor current
  - an **assist-limited reason** (thermal derating, speed limit, low voltage, current limit)
  - VESC fault codes
  - brake and throttle state
- **Config channel:** read and write parameters by ID, with acks, persisted in ESC EEPROM. This covers wheel circumference, speed limit, battery cell count and chemistry (replacing the hardcoded 13S %), per-gear current tables and PAS sensitivity.
- **ESC firmware update over CAN** *(after v1.0.0; IDs reserved, ADR 0012)*, using VESC's existing CAN bootloader path. That would let the phone update the whole bike: phone → display → ESC.
- **Stays on classic CAN**, at 250 kbit/s (ADR 0013). The VESC hardware (STM32F4) has no CAN-FD.

### Compatibility
A `COMPATIBILITY.md` lists which display versions work with which ESC versions and protocol versions. Bumping the protocol major version is a project-level decision, and its issue gets the `protocol-breaking` label.

---

## 5. Display firmware (rewrite, restricted C++20; decision 4)

The goal is a structure where **everything except the hardware layer builds and runs on a laptop.** Agents can then test logic and *see* the UI without hardware.

```
peak/
  firmware/
    platform/      # hardware layer, hardware-revision specific: ST7701 panel, backlight, buttons, TWAI, UART,
                   # I2C sensors, VIN ADC, sleep/power, NVS. The only code with ESP-IDF calls.
    vehicle/       # unified vehicle model: each field has a value + source + timestamp + validity; capability set
      backends/    # cycleiq (CAN), kt (UART), sim (scripted/replay). Same interface: telemetry in, commands out.
    services/      # trip computer + odometer from ESC counters (persisted), battery/SoC + range, settings (versioned NVS
                   # schema), alerts engine, power manager, input mapper (buttons → actions per screen)
    ui/
      presenters/  # pure functions: vehicle model → view model (formatted text, colours, visibility)
      screens/     # LVGL screens rendering view models only
      theme/       # tokens: colours, type scale, day/night variants
      strings/     # string tables (English only for v1, translation-ready; decision 7)
    connectivity/  # BLE only (decision 5): bonding/pairing, OTA service, VESC Tool bridge, future app service
    app/           # wiring, task layout, boot sequence
  sim/             # host build: LVGL on SDL (interactive) or headless (CI); keyboard = buttons
  tools/           # BLE OTA client, CAN log capture/replay, screenshot diff
  test/            # host unit tests
```

### Key design points
- **C++ rules:** no exceptions, no RTTI, no heap after boot, fixed-capacity containers only. Unit types keep values metric internally; imperial is applied only when formatting. `enum class` everywhere. `Field<T>` holds value + source + timestamp. ESP-IDF, LVGL and the generated protocol code are used from C++ directly.
- **Security:** NUS (VESC Tool) and OTA require a bonded, authenticated BLE link. Pairing mode is entered from the display, with a passkey shown on screen. OTA installs only when the bike is stopped (decision 6).
- **Mountain mode** is unlocked only by the boot combo. The ESC enforces it and always powers on in Normal (decision 9).
- **One owner task for app state.** Backends and inputs post events to a queue, and a single task updates the model and notifies the UI. The current mix of callbacks and shared state goes away.
- **The UI never reads raw controller data.** It goes controller → vehicle model → presenter → screen, so adding the KT backend never touches the UI.
- **Fail-safe behaviour lives in the spec:**
  - controller lost: blank stale fields, show an alert, stop sending walk heartbeats
  - unknown protocol major version: no assist commands
  - display reboot: no change in assist state
- **Testing in three layers:**
  1. Host unit tests for the codecs, vehicle model, services and presenters.
  2. **Simulator screenshot tests:** each screen rendered in fixed states (no data, KT only, full CycleIQ, overheating, low battery, controller lost, night mode) and compared against approved golden PNGs. Agents look at these PNGs, which is how agent-driven UI polish becomes reviewable.
  3. On-target checks: `idf.py build` in CI, and the batched HW test checklists from section 2. A bench setup later (a USB-CAN adapter plus the replay tool) could automate part of that.
- **Recording and replay.** A tool captures real CAN or KT traffic from rides into files. The `sim` backend replays them in the simulator and in tests, so real ride data becomes regression tests.
- **The UI's design is out of scope for this plan** (decision 10). The architecture is design-agnostic: presenters, theme tokens, the simulator and screenshot tests work for any visual design. The parity project ports today's ride screen as a placeholder.
- **The rewrite starts from a new skeleton.** The parts salvaged in section 1 get ported over with tests added, rather than rewritten from memory.

---

## 6. The product: v1.0 scope (decision 10)

**v1.0 must-haves**
1. **Readable at a glance.** Large speed, auto-brightness from the LTR-329, day and night themes, little clutter.
2. **Honest numbers.** SoC that stays accurate under load (energy counting plus a configurable pack), a range estimate from recent Wh/km, and an **assist-limited reason**.
3. **Feels instant.** Measured budgets: under 1 s from power to ride screen, under 50 ms from button press to on-screen response, steady 60 fps.
4. **Trip computer.** Odometer, trip A/B, time, average and max speed, Wh/km.
5. **Clear alerts.** Overheating, derating, faults and lost controller, in plain language with what to do.
6. **Configurable on the display.** Wheel size, speed limit, battery pack, units, brightness, paired devices.
7. **Rider power.** Rider watts vs motor watts, plus cadence, from the ESC's torque and PAS data.
8. **Built for 3 buttons and gloves.** A requirement on every screen and menu.

**After v1.0:** companion app (settings, ride history, whole-bike updates, odometer backup, maybe Mountain unlock), PIN lock / theft mode, navigation and notifications.

**UI design is a separate track.** Visual language, layouts and navigation will be worked out in a dedicated design conversation. Dawid wants his own take, since no existing display gets this right. The items above are requirements on that design, not the design itself. Input: `software/prototypes/main.html` (the current gauge prototype). Until the design track delivers, the firmware builds the infrastructure (simulator, theme tokens, presenters, screenshot tests) and keeps a placeholder ride screen.

## 7. Roadmap (each track becomes epics in the repos that own it)

| # | Project | Contents | Exit criteria |
| --- | --- | --- | --- |
| 0 | **Process & tracking** | Move `peak` into `CycleIQ`; create `CycleIQ/.github` (issue forms, PR template, CONTRIBUTING, `labels.yml` + sync); organization issue types and Project with workflows; this plan and the decision log committed as docs, and each decision becomes an ADR | Backlog seeded and the first issues Ready |
| 1 | **Foundations** | Hygiene in all repos, branch protection, CI (protocol tests, ESC build, display build), accurate AGENTS.md/README/CONTRIBUTING, cloud environment with ESP-IDF, `peak-hardware` split, VESC Tool BLE pairing spike | Every repo is green in CI on `main`; an agent can build every repo in the cloud |
| 2 | **Protocol v1** | DBC + cantools codegen, conformance vectors, handshake/capabilities, freshness rules, acks, extended telemetry, config channel | `v1.0.0` tagged; vectors pass in all three repos |
| 3 | **ESC app v1** | Implement protocol v1, running counters (delete trip code), configurable battery model, config persistence, assist-limited reasons, fault mapping, rider torque/cadence telemetry, ESC-enforced Normal at power-on; tidy `cycleIQ/` modules + host tests for pure logic | Matches protocol v1; HW-verified on the bike |
| 4 | **Display rewrite: parity** | C++ skeleton, simulator, vehicle model, both backends, placeholder ride screen, buttons, BLE pairing + OTA + VESC bridge, power/sleep, trip persistence | Does everything today's firmware does, with tests and goldens; HW-verified |
| 5 | **UI design** *(separate track)* | Visual language, layouts, navigation model, prototypes in the simulator | Approved design + golden screenshots |
| 6 | **Display v1.0** | Section 6 must-haves implemented on the approved design; performance budgets | v1.0 release |
| 7 | Companion app *(later)* | BLE app service, phone app, whole-bike OTA | n/a |

Projects 2 and 3 can run alongside 4: the parity work can start on the current protocol behind the backend interface. The rewrite (4) is the first display to speak protocol v1; today's display firmware stays on v0.1.0, so the ESC app on v1 is ridden only once the rewrite's CycleIQ backend works (ADR 0012). Each track's epics and issues come from these rows.

---

## Decision log
Each decision has a full record in [`adr/`](adr/): context, decision, consequences and alternatives considered.

| # | Decision | Notes |
| --- | --- | --- |
| 1 | ~~One Linear team~~ → **GitHub-native tracking** | Linear free tier too limited, paid is a no-go; a custom tracker is deferred. Issues + org issue types + sub-issues + labels; an organization Project as Dawid's board; `peak` moves into `CycleIQ`; Dawid transfers it himself. See section 2. Amended 2026-12-15: each repo groups its work into its own epics; tracks are no longer parent issues in `CycleIQ/.github`. |
| 2 | Hardware moves to its own `peak-hardware` repo; the current PCB is **rev A = v1 hardware** | Firmware has a single hardware revision, with pins defined in one header. The v1.0 feature set is limited to what this board has: no buzzer, IMU or light output. |
| 3 | Protocol frames are defined in a **DBC file**; C and Python codecs are generated with `cantools` and committed; CI checks they're up to date | Behaviour (handshake, timing, freshness, acks) goes in a markdown spec plus a small hand-written C layer. v1 uses little-endian (Intel) signals (confirmed by ADR 0012) to avoid DBC's error-prone Motorola bit numbering. Round-trip tests and conformance vectors catch layout mistakes. |
| 4 | Display firmware in **restricted C++20**; protocol and ESC stay C | No exceptions, no RTTI, no heap after boot; fixed-capacity containers; unit types, `enum class`, `Field<T>` (value + source + timestamp). Rules in `AGENTS.md`, enforced by lint and compiler flags. |
| 5 | **No Wi-Fi in v1**; BLE only | The existing Wi-Fi/UDP code is already unused and gets deleted. Can return later as a self-contained module (self-update, large transfers). |
| 6 | **Keep the VESC Tool BLE bridge, usable while riding**, secured by pairing | Only bonded devices can reach NUS or OTA (characteristics require an encrypted, authenticated link). New devices pair only in pairing mode, entered from the display, using a passkey shown on screen. Settings can list and forget paired devices. OTA transfers are allowed from a bonded device, but the new image only installs when the bike is stopped. Early spike: check that VESC Tool's pairing works on Android, iOS and desktop, and that bonds persist across reboots on ESP-Hosted. |
| 7 | **Metric and imperial from day one; English only, but translation-ready** | Values are metric internally and converted only when formatted. All UI text goes through a string table (lint check: no raw strings in screens). Fonts include Latin Extended. |
| 8 | **The ESC sends raw running counters; the display owns trip data** | ESC: distance, Wh/Ah drawn and regenerated, plus a boot ID; its trip/average code is deleted. Display: odometer, trip A/B, time, average/max, Wh/km, range, saved every ~100 m or 30 s and at shutdown; rebaselines when the boot ID changes. The KT backend builds the same counters by integrating speed and power. Odometer goes with the display (app backup later). |
| 9 | **Mountain mode: boot combo only; never persists; ESC-enforced** | The ESC always powers on in Normal. Unlock only via the boot combo. While active: accent colour changes and a permanent badge shows. The display shows the mode the ESC reports. Unlocking from the app may come later and is out of scope for now. |
| 10 | **v1.0 scope agreed (section 6); UI design is a separate track** | Must-haves: readability, honest numbers, performance budgets, trip computer, alerts, on-display config, rider power, built for 3 buttons and gloves. Later: companion app, PIN/theft, navigation. Visual and interaction design happens in its own conversation; firmware stays design-agnostic until then. |
| 11 | **ESC and display: heartbeat, info frame, OFF, the Mountain window; the ESC owns SoC** | Agreed with the ESC app architecture on 2026-12-14. The display sends a ~10 Hz heartbeat (ESC holds ~3 s, then zero assist, OFF after ~60 s) and an explicit OFF; the ESC sends an info frame (versions, modes, gear count); Mountain accepted only within 5 s of ESC boot. Amends 8: the ESC owns SoC. |
| 12 | **Protocol v1 design** | Agreed 2026-12-15. HELLO merged into the heartbeat and info frame; ride commands sequenced and echoed in the state frame; CAN IDs in a `0xC1` block above VESC's with a priority field; stale after three periods, ESC lost after 1 s; a hand-written C library wraps the generated codec; JSON conformance vectors generated into a C runner; little-endian confirmed; ESC update over CAN later; the display rewrite implements v1 first. Amends 3 and 11. |
| 13 | **The CAN bus runs at 250 kbit/s** | Agreed 2026-12-22. Fixed on every bike, so that Bafang's CAN torque sensors can share the bus. ESC firmware updates through the display take longer. Amends 12. |

## 8. Decisions
All resolved; see the Decision log above.

---

## 9. Next steps

1. Dawid transfers `peak` into `CycleIQ`. Then set up `CycleIQ/.github`, labels, issue types and the organization Project (section 2). Commit this plan as a doc.
2. Turn sections 1–5 into Ready issues under projects 0–2, starting with Foundations.
3. Set up the cloud environment so agents can build and test all three repos.
4. Start Foundations PRs, one repo at a time, each closing its issue.
