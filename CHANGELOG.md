# Changelog

## 0.1.1 — 2026-12-30

- Reviewed the current Decaid 0.9.5 and 0.9.6-beta.2 host contracts.
- Added the minimum Decaid version declaration (0.9.0), understood by the
  new host compatibility checker.
- Fixed GitHub Branch installation by putting synchronized manifest and plugin
  files at the repository root, where Decaid's archive resolver expects them.
- Recognize the Motto 80 firmware v1.3.11.1020 adjustment-purge state as
  grinding, alongside the original and renamed cleaning states.
- Run protocol regression tests against both Decaid BLE bridge revisions and
  add a real-host integration test with simulated GATT.

Physical hardware validation remains pending.

## 0.1.0 — 2026-10-23

Initial public testing release. Physical hardware validation is pending.

- Dynamic BLE Grinder driver for Decaid 0.9.0.
- Read-only burr-gap observations, RPM observations and operating state.
- Grinding RPM control plus documented general settings through a device page.
- Manufacturer handshake, bounded fragmentation/UTF-8 decoding, response
  acknowledgement, firmware checks and session cleanup.
- Automated tests through Decaid's actual JavaScript BLE bridge with simulated
  GATT, including firmware version v1.3.1.1020.
- Installable ZIP, checksum, installation guide and hardware test checklist.

Physical burr adjustment, remote start/stop and grind-by-weight are not provided.
