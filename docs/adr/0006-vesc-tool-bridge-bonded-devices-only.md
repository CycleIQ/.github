# ADR 0006: The VESC Tool BLE bridge stays, for bonded devices only

**Decision:** the display keeps its VESC Tool BLE bridge and it stays usable
while riding, but only bonded devices (paired with a passkey shown on the
display) can reach NUS or OTA, and an OTA image installs only when the bike is
stopped.

Status: Accepted · Plan: [section 5](../plan.md#5-display-firmware-rewrite-restricted-c20-decision-4), [decision log](../plan.md#decision-log)

## Context

The VESC Tool bridge (NUS over BLE) is how the ESC gets tuned, and the BLE OTA
service is how the display gets updated. Both give a phone control over the
bike, so an unauthenticated link is not acceptable.

## Decision

- NUS and OTA characteristics require an encrypted, authenticated link.
- New devices pair only in pairing mode, entered from the display, using a
  passkey shown on screen.
- Settings can list and forget paired devices.
- OTA transfers are allowed from a bonded device; the new image only installs
  when the bike is stopped.
- The bridge stays usable while riding.

## Consequences

- An early spike (`CycleIQ/peak#19`) checks that VESC Tool's pairing works on
  Android, iOS and desktop, and that bonds persist across reboots on
  ESP-Hosted.
- Bonding and pairing UI become part of the display's settings.

## Alternatives considered

- **Drop the bridge, or allow it only when stopped.** Rejected: live tuning
  while riding stays useful, and pairing makes it safe.
- **Leave the link open.** Rejected for security.
