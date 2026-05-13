# SGX Bridge

`sgx_bridge` is the thin compatibility layer for SGX Mods resources. It centralizes framework, inventory, target, notify, dispatch, and minigame access so SGX scripts do not call third-party resources directly.

Keep this resource small. Business rules, reward validation, item grants, money changes, and anti-abuse checks belong in the owning server resource, then call the server exports here.

## Supported Backends

Frameworks:
- `qbx` / `qbox`
- `qbcore`
- `esx` / `es_extended`
- `tmc`
- `standalone` placeholder

Inventories:
- `ox`
- `qb`
- `ak47` / `ak47_inventory`
- `codem` / `codem-inventory`
- `origen` / `origen_inventory`
- `standalone` placeholder

Targets:
- `ox_target`
- `qb-target`
- `none`

Progress:
- `ox_lib`
- `qb` / `progressbar`
- `tmc` best-effort adapter
- `custom` hook placeholder
- `none` intentional no-UI progress

Notify:
- `ox`
- `okokNotify`
- `codem-notification`
- `mythic`
- `17mov`
- `chat`
- `framework` hook placeholder

Dispatch:
- `ps`
- `cd`
- `qs` / `quasar`
- `rcore`
- `tk` / `tk_dispatch`
- `none`

## Server Exports

Server-safe exports:
- `Get()`
- `HasItem(src, item, amount)`
- `AddItem(src, item, amount, metadata)`
- `RemoveItem(src, item, amount, metadata)`
- `GetInventorySlot(src, slot)`
- `GetItemSlot(src, slot)`
- `RemoveItemFromSlot(src, item, amount, slot)`
- `CanCarryItem(src, item, amount, metadata)`
- `Notify(src, message, type)`
- `GetIdentifier(src)`
- `GetPlayerIdentifier(src)`
- `GetCharacterName(src)`
- `GetJob(src)`
- `HasJob(src, jobName)`
- `Dispatch(jobType, payload)`
- `GetItemCount(src, item, metadata)`
- `RegisterUsableItem(item, cb)`
- `SaveAppearance(src)`

`AddItem`, `RemoveItem`, `CanCarryItem`, `AddMoney`, and `RemoveMoney` are server-only operations. Do not expose them through client events or callbacks. Validate the gameplay action in your server script first, then call the bridge.

## Client Exports

Client-safe exports:
- `Get()`
- `Notify(message, type)`
- `Notify({ description = 'Text', type = 'info' })`
- `HasItem(item, amount)`
- `UseItem(data, cb)`
- `AddLocalEntity(entity, options)`
- `RemoveLocalEntity(entity, names)`
- `AddModel(models, options)`
- `RemoveModel(models, names)`
- `AddBoxZone(name, coords, size, options)`
- `AddSphereZone(name, coords, radius, options)`
- `RemoveZone(name)`
- `ProgressBar(data)`
- `ProgressCircle(data)`
- `CancelProgress()`
- `IsProgressActive()`
- `SkillCheck(data)`
- `SkillBar(data)`
- `SaveAppearance()`

Compatibility stubs:
- `AddItem(...)`
- `RemoveItem(...)`

The client `AddItem` and `RemoveItem` export names remain present for compatibility, but they always return `false` and log a warning. This prevents client-side item grants or removals.

## Usage Examples

Server item check:

```lua
local hasLockpick = exports.sgx_bridge:HasItem(source, 'lockpick', 1)
if not hasLockpick then
    exports.sgx_bridge:Notify(source, 'You need a lockpick.', 'error')
    return
end
```

Server item grant after validation:

```lua
RegisterNetEvent('my_resource:server:reward', function(runId)
    local src = source

    if not IsValidCompletedRun(src, runId) then
        return
    end

    exports.sgx_bridge:AddItem(src, 'markedbills', 1, { worth = 500 })
end)
```

Client notification:

```lua
exports.sgx_bridge:Notify('Door unlocked.', 'success')
```

Client target entity:

```lua
local optionName = 'sgx_open_stash'

exports.sgx_bridge:AddLocalEntity(entity, {
    {
        name = optionName,
        label = 'Open',
        icon = 'fa-solid fa-box',
        onSelect = function()
            TriggerServerEvent('my_resource:server:openStash')
        end
    }
})

exports.sgx_bridge:RemoveLocalEntity(entity, optionName)
```

Client target model:

```lua
exports.sgx_bridge:AddModel({ 'prop_tool_box_04' }, {
    {
        name = 'example_action',
        label = 'Use',
        icon = 'fa-solid fa-hand',
        distance = 2.0,
        onSelect = function(data)
            print('selected')
        end
    }
})
```

Client target box zone:

```lua
exports.sgx_bridge:AddBoxZone('example_box', vector3(100.0, 100.0, 30.0), vector3(2.0, 2.0, 2.0), {
    {
        name = 'example_zone_action',
        label = 'Use',
        icon = 'fa-solid fa-hand',
        distance = 2.0,
        onSelect = function(data)
            print('zone selected')
        end
    }
})
```

Client target sphere zone:

```lua
exports.sgx_bridge:AddSphereZone('scrap_spot_1', vector3(2400.0, 3120.0, 48.0), 1.5, {
    label = 'Search Scrap',
    icon = 'fa-solid fa-magnifying-glass',
    distance = 2.0,
    onSelect = function(data)
        TriggerEvent('my_resource:client:searchSpot')
    end
})

exports.sgx_bridge:RemoveZone('scrap_spot_1')
```

Target exports are routed through the configured bridge target backend. `ox_target` supports local entities, models, box zones, sphere zones, and zone removal. `qb-target` supports local entities, models, box zones, and zone removal. Unsupported combinations return `false` without crashing.

Client progress:

```lua
local completed = exports.sgx_bridge:ProgressBar({
    label = 'Doing action...',
    duration = 5000,
    canCancel = true,
    disable = {
        move = true,
        car = true,
        combat = true
    }
})

if not completed then
    return
end
```

Progress circle:

```lua
local completed = exports.sgx_bridge:ProgressCircle({
    label = 'Calibrating...',
    duration = 3000,
    canCancel = true,
})
```

Migration from direct `ox_lib` progress:

```lua
-- Before
local completed = lib.progressBar({
    label = 'Doing action...',
    duration = 5000,
    canCancel = true,
})

-- After
local completed = exports.sgx_bridge:ProgressBar({
    label = 'Doing action...',
    duration = 5000,
    canCancel = true,
})
```

Migration from direct `ox_target` entity targets:

```lua
-- Before
exports.ox_target:addLocalEntity(entity, {
    {
        name = 'example_action',
        label = 'Use',
        icon = 'fa-solid fa-hand',
        onSelect = function(data)
            print('selected')
        end
    }
})

-- After
exports.sgx_bridge:AddLocalEntity(entity, {
    {
        name = 'example_action',
        label = 'Use',
        icon = 'fa-solid fa-hand',
        onSelect = function(data)
            print('selected')
        end
    }
})
```

Server usable item:

```lua
exports.sgx_bridge:RegisterUsableItem('repairkit', function(src, payload)
    print(payload.source, payload.itemName, payload.slot, json.encode(payload.metadata))
    TriggerClientEvent('my_resource:client:useRepairKit', src, payload)
end)
```

`RegisterUsableItem` callbacks receive a normalized payload:

```lua
{
    source = src,
    name = 'repairkit',
    itemName = 'repairkit',
    slot = 1,
    metadata = {},
    raw = {}, -- original backend payload when available
}
```

With `ox_inventory`, `RegisterUsableItem` is implemented as a safe post-use server hook for SGX callbacks. The item itself should still be defined through the normal ox inventory item configuration. Backends that cannot reliably register usable items return `false` and warn instead of faking support.

Slot-specific inventory helpers:

```lua
local slotData = exports.sgx_bridge:GetInventorySlot(source, slot)
if not slotData or slotData.name ~= 'clothing_hat' then return end

exports.sgx_bridge:RemoveItemFromSlot(source, 'clothing_hat', 1, slot)
```

`GetInventorySlot` / `GetItemSlot` return backend slot data or `nil`. `RemoveItemFromSlot` returns `true` only when the backend confirms removal. Unsupported inventory backends return `nil` / `false` and log a warning.

Appearance save:

```lua
-- Server asks a specific client to save through the configured appearance adapter.
exports.sgx_bridge:SaveAppearance(source)

-- Client-side save.
exports.sgx_bridge:SaveAppearance()
```

`SaveAppearance` currently supports standard/current `illenium-appearance` builds by reading `getPedAppearance(PlayerPedId())` client-side and sending `illenium-appearance:server:saveAppearance`. If no supported appearance backend is started, or the appearance export is unavailable, it returns `false` and warns without crashing.

## Integration Pattern

1. SGX scripts read `Config.Framework`, `Config.Inventory`, `Config.Target`, `Config.Progress`, `Config.Notify`, and `Config.Dispatch` only through this bridge.
2. Client scripts may call read-only helpers such as `HasItem`, UI helpers such as `Notify`, target helpers, progress helpers, and minigames.
3. Server scripts own all reward, cost, cooldown, permission, and anti-abuse validation.
4. Server scripts call `AddItem`, `RemoveItem`, money helpers on `exports.sgx_bridge:Get()`, and dispatch only after validation.
5. Resource-specific code should not directly call framework or inventory exports unless the bridge is intentionally being extended.

## Placeholders and Limits

- `standalone` framework and inventory are production-safe placeholders and do not grant money/items or claim item ownership.
- `ak47_inventory`, `codem-inventory`, and `origen_inventory` expose item count helpers, but slot-specific inventory helpers and usable item registration are left as explicit placeholders unless those resources provide a stable server API in your install.
- `framework` notify is a hook point. Add a local `Notify.Framework(message, type)` implementation if your framework provides a preferred notification wrapper.
- `tmc` progress support is best-effort because TMC installs vary. Unsupported TMC progress functions return `false`.
- `custom` progress is a stub hook. Define `SGX.CustomProgress` locally if your server needs a bespoke adapter.
- `qb-target` sphere zones are not faked by the bridge. Use `AddBoxZone`, entity targets, or model targets for `qb-target` resources.
- Missing or unavailable progress backends use the fallback adapter and return `false`. `Config.Progress = 'none'` is the intentional no-UI path and may wait for the duration before returning success.
