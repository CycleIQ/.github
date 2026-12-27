# CycleIQ docs

System-level docs that span every CycleIQ repo. Per-repo docs (architecture,
build, protocol spec) live in each repo's own `docs/`.

| Doc | What it covers |
| --- | --- |
| [`vision.md`](vision.md) | What CycleIQ is, the v1.0 must-haves, what comes after, and the separate UI design track |
| [`plan.md`](plan.md) | The agreed plan: state of the repos before Foundations, issue tracking, repo rules, protocol v1, the display rewrite, v1.0 scope, roadmap and the decision log |
| [`brand/`](brand/README.md) | The draft Tola brand that will replace CycleIQ: name, symbol, colours and logo files |
| [`../CONTRIBUTING.md`](../CONTRIBUTING.md) | The workflow for issues, branches, commits and PRs |

## Decision records

One page per decision: context, decision, consequences and alternatives
considered. Don't reopen a decision without Dawid; a change gets a new ADR that
supersedes the old one.

| # | Decision |
| --- | --- |
| [0001](adr/0001-github-native-tracking.md) | Tracking is GitHub-native |
| [0002](adr/0002-separate-hardware-repo-rev-a-is-v1.md) | Hardware lives in `peak-hardware`; rev A is the v1 hardware |
| [0003](adr/0003-dbc-defined-protocol-with-generated-codecs.md) | Protocol frames are defined in a DBC file with generated, committed codecs |
| [0004](adr/0004-restricted-cpp20-for-display.md) | The display rewrite uses restricted C++20; protocol and ESC stay C |
| [0005](adr/0005-ble-only-no-wifi-in-v1.md) | No Wi-Fi in v1; BLE only |
| [0006](adr/0006-vesc-tool-bridge-bonded-devices-only.md) | The VESC Tool BLE bridge stays, for bonded devices only |
| [0007](adr/0007-metric-and-imperial-translation-ready.md) | Metric and imperial from day one; English only, translation-ready |
| [0008](adr/0008-esc-sends-counters-display-owns-trips.md) | The ESC sends raw running counters; the display owns trip data |
| [0009](adr/0009-mountain-mode-boot-combo-only.md) | Mountain mode: boot combo only, never persists, ESC-enforced |
| [0010](adr/0010-v1-scope-and-separate-ui-design-track.md) | v1.0 scope agreed; UI design is a separate track |
| [0011](adr/0011-esc-display-liveness-handshake-and-power.md) | ESC and display: heartbeat, info frame, OFF, the Mountain window; the ESC owns SoC |
| [0012](adr/0012-protocol-v1-design.md) | Protocol v1 design: handshake in the heartbeat and info frame, sequenced commands, an ID block above VESC's, a hand-written library over the generated codec; the display rewrite implements it first |
| [0013](adr/0013-can-bus-at-250-kbit.md) | The CAN bus runs at a fixed 250 kbit/s, so CAN torque sensors can share it |
