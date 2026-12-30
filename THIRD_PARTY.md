# Source attribution

## Decaid

The plugin's session lifecycle and test approach originated in the GPL-licensed
Decaid device-driver work. Decaid is Copyright (C) 2025-2026 Decent Espresso,
GPL-3.0-or-later.

`test/fixtures/decaid-v0.9.0-ble-bridge.js` is the JavaScript string extracted
without modification from `lib/src/plugins/plugin_ble_bridge.dart` at Decaid
tag **v0.9.0**, commit **b9f9d0559106809a70dea2023f6bce34b5bdd3ca**:
[pinned source](https://github.com/decentespresso/decaid/blob/b9f9d0559106809a70dea2023f6bce34b5bdd3ca/lib/src/plugins/plugin_ble_bridge.dart).
The fixture is used only in tests and is excluded from the installable ZIP.

`test/fixtures/decaid-v0.9.5-ble-bridge.js` is extracted from the same
file at Decaid tag **v0.9.5**, commit
**6b7d11b99594198d3a6f699f687684930e38dc3d**.
[Pinned source](https://github.com/decentespresso/decaid/blob/6b7d11b99594198d3a6f699f687684930e38dc3d/lib/src/plugins/plugin_ble_bridge.dart).
This bridge is identical in v0.9.6-beta.2 and the reviewed December 30 main
revision. It retains the same GPL attribution and is test-only.

## BooKoo protocol

Protocol facts (UUIDs, handshake, fragmentation, settings ranges and broadcasts)
were checked against
[BooKooCode/OpenSource, bookoo_motto80/README.md](https://github.com/BooKooCode/OpenSource/blob/main/bookoo_motto80/README.md),
originally inspected October 22, 2026 (blob
`405ee24abaef7b6b5bb9ecaa2d797b4a3462b2b7`), and rechecked December 30, 2026
(blob `59cc2e65d3df7e5af6350e3ae8f126e2cd67018b`).
That repository uses the MIT license. No BooKoo Python SDK implementation or
copied protocol document is included in this repository or the installable ZIP.
