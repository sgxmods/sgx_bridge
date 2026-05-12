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
- `none`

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

`AddItem`, `RemoveItem`, `CanCarryItem`, `AddMoney`, and `RemoveMoney` are server-only operations. Do not expose them through client events or callbacks. Validate the gameplay action in your server script first, then call the bridge.

## Client Exports

Client-safe exports:
- `Get()`
- `Notify(message, type)`
- `HasItem(item, amount)`
- `UseItem(data, cb)`
- `AddLocalEntity(entity, options)`
- `RemoveLocalEntity(entity, names)`
- `AddSphereZone(name, coords, radius, options)`
- `RemoveZone(name)`
- `SkillCheck(data)`
- `SkillBar(data)`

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

`AddSphereZone` currently supports `ox_target` and returns `false` for `none` or unsupported target backends. `qb-target` zone support is intentionally not faked.

Server usable item:

```lua
exports.sgx_bridge:RegisterUsableItem('repairkit', function(src, itemData)
    TriggerClientEvent('my_resource:client:useRepairKit', src, itemData)
end)
```

With `ox_inventory`, `RegisterUsableItem` is implemented as a safe post-use server hook for SGX callbacks. The item itself should still be defined through the normal ox inventory item configuration.

## Integration Pattern

1. SGX scripts read `Config.Framework`, `Config.Inventory`, `Config.Target`, `Config.Notify`, and `Config.Dispatch` only through this bridge.
2. Client scripts may call read-only helpers such as `HasItem`, UI helpers such as `Notify`, target helpers, and minigames.
3. Server scripts own all reward, cost, cooldown, permission, and anti-abuse validation.
4. Server scripts call `AddItem`, `RemoveItem`, money helpers on `exports.sgx_bridge:Get()`, and dispatch only after validation.
5. Resource-specific code should not directly call framework or inventory exports unless the bridge is intentionally being extended.

## Placeholders and Limits

- `standalone` framework and inventory are production-safe placeholders and do not grant money/items or claim item ownership.
- `ak47_inventory`, `codem-inventory`, and `origen_inventory` expose item count helpers, but usable item registration is left as an explicit placeholder unless those resources provide a stable server API in your install.
- `framework` notify is a hook point. Add a local `Notify.Framework(message, type)` implementation if your framework provides a preferred notification wrapper.
