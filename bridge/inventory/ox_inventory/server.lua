if not SGX or not SGX.Config then return end
if SGX.Config.Inventory ~= 'ox' then return end

local Shared = SGX.Shared
local Inventory = {}
local UsableItems = {}

local function ox()
    local ok, inv = pcall(function()
        return exports.ox_inventory
    end)
    if not ok or not inv then
        Shared.Warn('ox_inventory export not found – inventory bridge may fail.')
        return nil
    end
    return inv
end

function Inventory.AddItem(src, item, amount, metadata)
    local inv = ox()
    if not inv then return false end
    local ok, result = pcall(function()
        return inv:AddItem(src, item, amount or 1, metadata or {})
    end)
    if not ok then
        Shared.Warn(('ox_inventory:AddItem failed for %s: %s'):format(tostring(item), tostring(result)))
        return false
    end
    return result == true
end

function Inventory.RemoveItem(src, item, amount, metadata)
    local inv = ox()
    if not inv then return false end
    local ok, result = pcall(function()
        return inv:RemoveItem(src, item, amount or 1, metadata or {})
    end)
    if not ok then
        Shared.Warn(('ox_inventory:RemoveItem failed for %s: %s'):format(tostring(item), tostring(result)))
        return false
    end
    return result == true
end

function Inventory.GetInventorySlot(src, slot)
    local inv = ox()
    if not inv or type(inv.GetSlot) ~= 'function' then return nil end

    local ok, result = pcall(function()
        return inv:GetSlot(src, slot)
    end)

    if not ok then
        Shared.Warn(('ox_inventory:GetSlot failed for slot %s: %s'):format(tostring(slot), tostring(result)))
        return nil
    end

    return result
end

function Inventory.RemoveItemFromSlot(src, item, amount, slot)
    local inv = ox()
    if not inv then return false end

    local ok, result = pcall(function()
        return inv:RemoveItem(src, item, amount or 1, nil, slot)
    end)

    if not ok then
        Shared.Warn(('ox_inventory:RemoveItemFromSlot failed for %s slot %s: %s'):format(tostring(item), tostring(slot), tostring(result)))
        return false
    end

    return result == true
end

function Inventory.CanCarryItem(src, item, amount, metadata)
    local inv = ox()
    if not inv or type(inv.CanCarryItem) ~= 'function' then return false end

    local ok, result = pcall(function()
        return inv:CanCarryItem(src, item, amount or 1, metadata or {})
    end)

    if not ok then
        Shared.Warn(('ox_inventory:CanCarryItem failed for %s: %s'):format(tostring(item), tostring(result)))
        return false
    end

    return result == true
end

function Inventory.HasItem(src, item, amount)
    local inv = ox()
    if not inv then return false end
    amount = amount or 1
    local ok, count = pcall(function()
        return inv:Search(src, 'count', item)
    end)
    if not ok then
        Shared.Warn(('ox_inventory:Search count failed for %s: %s'):format(tostring(item), tostring(count)))
        return false
    end
    return (count or 0) >= amount
end

function Inventory.GetItemCount(src, item, metadata)
    local inv = ox()
    if not inv then return 0 end

    local ok, count = pcall(function()
        return inv:Search(src, 'count', item, metadata)
    end)

    if not ok then
        Shared.Warn(('ox_inventory:Search count failed for %s: %s'):format(tostring(item), tostring(count)))
        return 0
    end

    return tonumber(count) or 0
end

function Inventory.RegisterUsableItem(item, cb)
    if type(item) ~= 'string' or item == '' then
        Shared.Warn('RegisterUsableItem failed: invalid item name.')
        return false
    end

    if type(cb) ~= 'function' then
        Shared.Warn(('RegisterUsableItem failed for %s: callback is not a function.'):format(item))
        return false
    end

    -- ox_inventory usable item behavior is primarily defined by item data.
    -- This hook is a safe post-use server callback for SGX resources.
    UsableItems[item] = cb
    Shared.DebugPrint(('Registered usable item: %s'):format(item))
    return true
end

AddEventHandler('ox_inventory:usedItem', function(playerId, name, slotId, metadata)
    local cb = UsableItems[name]
    if not cb then return end

    local itemData = {
        name = name,
        slot = slotId,
        metadata = metadata or {}
    }

    local inv = ox()
    if inv and type(inv.GetSlot) == 'function' then
        local ok, slotData = pcall(function()
            return inv:GetSlot(playerId, slotId)
        end)

        if ok and slotData then
            itemData = slotData
        elseif not ok then
            Shared.Warn(('ox_inventory:GetSlot failed for %s slot %s: %s'):format(
                tostring(name),
                tostring(slotId),
                tostring(slotData)
            ))
        end
    end

    itemData.source = playerId
    itemData.name = itemData.name or name
    itemData.itemName = itemData.itemName or itemData.name or name
    itemData.slot = itemData.slot or slotId
    itemData.metadata = itemData.metadata or metadata or {}

    local ok, err = pcall(cb, playerId, itemData, slotId, metadata)
    if not ok then
        Shared.Warn(('Usable item callback failed for %s: %s'):format(tostring(name), tostring(err)))
    end
end)

SGX.Inventory = Inventory
Shared.DebugPrint('Inventory bridge loaded: ox_inventory')
