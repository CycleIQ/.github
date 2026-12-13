# ADR 0005: No Wi-Fi in v1; BLE only

**Decision:** v1 has no Wi-Fi. All wireless goes over BLE (through the ESP32-C6
running ESP-Hosted), and the existing, unused Wi-Fi/UDP code is deleted.

Status: Accepted · Plan: [section 5](../plan.md#5-display-firmware-rewrite-restricted-c20-decision-4), [decision log](../plan.md#decision-log)

## Context

The ESP32-C6 can do BLE and Wi-Fi. The display had Wi-Fi/UDP code that was
already unused. Everything v1 needs (pairing, OTA, the VESC Tool bridge, a
future app service) fits on BLE.

## Decision

- BLE only in v1; the connectivity layer covers bonding/pairing, OTA, the VESC
  Tool bridge and a future app service.
- The unused Wi-Fi/UDP code gets deleted.

## Consequences

- Less code and attack surface to maintain and secure.
- Wi-Fi can return later as a self-contained module, for example for
  self-update or large transfers.

## Alternatives considered

- **Keep the Wi-Fi code for later.** Rejected: it's unused today and can be
  re-added as its own module when there's a need.
