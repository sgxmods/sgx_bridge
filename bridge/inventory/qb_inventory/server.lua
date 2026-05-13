if not SGX or not SGX.Config then return end
if SGX.Config.Inventory ~= 'qb' then return end

local Shared = SGX.Shared
local Inventory = {}

local QBCore = nil

local function core()
    if QBCore then return QBCore end

    local ok, obj = pcall(function()
        return exports['qb-core']:GetCoreObject()
    end)

    if not ok or not obj then
        Shared.Warn('qb-core not found – qb inventory bridge may fail.')
        return nil
    end

    QBCore = obj
    return QBCore
end

local function getPlayer(src)
    local c = core()
    if not c or not c.Functions or not c.Functions.GetPlayer then
        return nil
    end
    return c.Functions.GetPlayer(src)
end

function Inventory.AddItem(src, item, amount, metadata)
    local player = getPlayer(src)
    if not player or not player.Functions or not player.Functions.AddItem then
        return false
    end

    amount = amount or 1
    metadata = metadata or {}

    local ok, success = pcall(function()
        return player.Functions.AddItem(item, amount, false, metadata)
    end)
    if not ok then
        Shared.Warn(('qb-inventory AddItem failed for %s: %s'):format(tostring(item), tostring(success)))
        return false
    end
    return success == true
end

function Inventory.RemoveItem(src, item, amount, metadata)
    local player = getPlayer(src)
    if not player or not player.Functions or not player.Functions.RemoveItem then
        return false
    end

    amount = amount or 1
    metadata = metadata or {}

    local ok, success = pcall(function()
        return player.Functions.RemoveItem(item, amount, false, metadata)
    end)
    if not ok then
        Shared.Warn(('qb-inventory RemoveItem failed for %s: %s'):format(tostring(item), tostring(success)))
        return false
    end
    return success == true
end

function Inventory.GetInventorySlot(src, slot)
    local player = getPlayer(src)
    if not player or not player.Functions then return nil end

    local ok, result = pcall(function()
        if player.Functions.GetItemBySlot then
            return player.Functions.GetItemBySlot(slot)
        end

        local items = player.PlayerData and player.PlayerData.items
        return items and items[slot] or nil
    end)

    if not ok then
        Shared.Warn(('qb-inventory GetInventorySlot failed for slot %s: %s'):format(tostring(slot), tostring(result)))
        return nil
    end

    return result
end

function Inventory.RemoveItemFromSlot(src, item, amount, slot)
    local player = getPlayer(src)
    if not player or not player.Functions or not player.Functions.RemoveItem then
        return false
    end

    local ok, success = pcall(function()
        return player.Functions.RemoveItem(item, amount or 1, slot)
    end)

    if not ok then
        Shared.Warn(('qb-inventory RemoveItemFromSlot failed for %s slot %s: %s'):format(tostring(item), tostring(slot), tostring(success)))
        return false
    end

    return success == true
end

function Inventory.CanCarryItem(src, item, amount, metadata)
    Shared.Warn(('CanCarryItem is not implemented for qb-inventory in sgx_bridge: %s'):format(tostring(item)))
    return false
end

function Inventory.HasItem(src, item, amount)
    local player = getPlayer(src)
    if not player or not player.Functions or not player.Functions.GetItemByName then
        return false
    end

    amount = amount or 1

    local itm = player.Functions.GetItemByName(item)
    if not itm or not itm.amount then
        return false
    end

    return itm.amount >= amount
end

function Inventory.GetItemCount(src, item, metadata)
    local player = getPlayer(src)
    if not player or not player.Functions or not player.Functions.GetItemByName then
        return 0
    end

    local ok, itm = pcall(function()
        return player.Functions.GetItemByName(item)
    end)
    if not ok or not itm then return 0 end

    return tonumber(itm.amount or itm.count) or 0
end

function Inventory.RegisterUsableItem(item, cb)
    local c = core()
    if not c or not c.Functions or not c.Functions.CreateUseableItem then
        return false
    end

    if type(item) ~= 'string' or item == '' or type(cb) ~= 'function' then
        return false
    end

    local ok, err = pcall(function()
        c.Functions.CreateUseableItem(item, function(source, itemData)
            itemData = type(itemData) == 'table' and itemData or {}
            itemData.source = source
            itemData.name = itemData.name or item
            itemData.itemName = itemData.itemName or itemData.name
            itemData.slot = itemData.slot
            itemData.metadata = itemData.metadata or itemData.info or {}
            cb(source, itemData, itemData.slot, itemData.metadata)
        end)
    end)

    if not ok then
        Shared.Warn(('qb-inventory RegisterUsableItem failed for %s: %s'):format(tostring(item), tostring(err)))
        return false
    end

    return true
end

SGX.Inventory = Inventory
Shared.DebugPrint('Inventory bridge loaded: qb-inventory')
