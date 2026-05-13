if not SGX or not SGX.Config then return end
if SGX.Config.Inventory ~= 'origen' and SGX.Config.Inventory ~= 'origen_inventory' then return end

local Shared = SGX.Shared
local Inventory = {}

local function getItem(src, item)
    local ok, data = pcall(function()
        return exports['origen_inventory']:GetItem(src, item)
    end)
    if not ok then
        Shared.Warn(('origen_inventory:GetItem failed: %s'):format(data or 'unknown'))
        return nil
    end
    return data
end

function Inventory.AddItem(src, item, amount, metadata)
    local ok, success = pcall(function()
        return exports['origen_inventory']:AddItem(src, item, amount or 1, metadata or {})
    end)
    if not ok then
        Shared.Warn(('origen_inventory:AddItem failed: %s'):format(success or 'unknown'))
        return false
    end
    return success == true
end

function Inventory.RemoveItem(src, item, amount, metadata)
    local ok, success = pcall(function()
        return exports['origen_inventory']:RemoveItem(src, item, amount or 1)
    end)
    if not ok then
        Shared.Warn(('origen_inventory:RemoveItem failed: %s'):format(success or 'unknown'))
        return false
    end
    return success == true
end

function Inventory.GetInventorySlot(src, slot)
    Shared.Warn(('GetInventorySlot is not implemented for origen_inventory in sgx_bridge: slot %s'):format(tostring(slot)))
    return nil
end

function Inventory.RemoveItemFromSlot(src, item, amount, slot)
    Shared.Warn(('RemoveItemFromSlot is not implemented for origen_inventory in sgx_bridge: %s slot %s'):format(tostring(item), tostring(slot)))
    return false
end

function Inventory.CanCarryItem(src, item, amount, metadata)
    Shared.Warn(('CanCarryItem is not implemented for origen_inventory in sgx_bridge: %s'):format(tostring(item)))
    return false
end

function Inventory.HasItem(src, item, amount)
    amount = amount or 1
    local data = getItem(src, item)
    local count = (data and (data.count or data.amount)) or 0
    return count >= amount
end

function Inventory.GetItemCount(src, item, metadata)
    local data = getItem(src, item)
    return tonumber(data and (data.count or data.amount)) or 0
end

function Inventory.RegisterUsableItem(item, cb)
    Shared.Warn(('RegisterUsableItem is not implemented for origen_inventory in sgx_bridge: %s'):format(tostring(item)))
    return false
end

SGX.Inventory = Inventory
Shared.DebugPrint('Inventory bridge loaded: origen_inventory')
