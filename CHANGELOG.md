# Changelog

## 1.2.0

- Added modular client target adapters under `bridge/target/client`.
- Added `ox_target` support through bridge target exports.
- Added `qb-target` support through bridge target exports without adding a hard dependency.
- Added target exports: `AddModel`, `RemoveModel`, and `AddBoxZone`.
- Preserved existing target exports: `AddLocalEntity`, `RemoveLocalEntity`, `AddSphereZone`, and `RemoveZone`.
- Added modular client progress adapters under `bridge/progress/client`.
- Added `ox_lib`, `qb`, `tmc`, `custom`, `none`, and fail-closed fallback progress adapters.
- Added progress exports: `ProgressBar`, `ProgressCircle`, `CancelProgress`, and `IsProgressActive`.
- Added `Config.Progress` with safe fallback behavior for older configs.
- Added best-effort `tmc` and `custom` progress adapters that fail safely when unsupported.
- Improved `Get()` client bridge object setup so wrapper methods are present for target and progress integrations.
- Fixed direct target/progress exports so they delegate through the active bridge adapters safely.
- Fixed missing or unavailable progress backends to fail closed instead of silently succeeding.
- Fixed `Config.Progress = 'none'` to use intentional no-UI progress behavior separately from unavailable-backend fallback.
- Fixed `qb-target` box zones to accept table, `vector3`, and `vector4` size data.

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
