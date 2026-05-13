# Changelog

## 1.1.0

- Added server slot inventory helpers: `GetInventorySlot`, `GetItemSlot`, and `RemoveItemFromSlot`.
- Added server and client `SaveAppearance` bridge support for standard/current `illenium-appearance` save flow.
- Added normalized usable item callback payloads with source, item name, slot, metadata, and raw backend data where available.
- Added table payload support for bridge notifications.
- Added table job matching support to `HasJob`.
- Added ox_inventory and qb-inventory slot helper implementations.
- Added explicit safe fallback behavior for unsupported slot helpers in ak47, codem, origen, and standalone inventory adapters.
- Improved documentation for server-only inventory/money actions, client-safe exports, target zones, slot helpers, and appearance saves.

## 1.0.0

- Initial public release.
