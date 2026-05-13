if not SGX or not SGX.Config then return end
if SGX.Config.Inventory ~= 'codem' and SGX.Config.Inventory ~= 'codem-inventory' then return end

local Shared = SGX.Shared
local Inventory = {}

local function inv()
    local ok, exp = pcall(function()
        return exports['codem-inventory']
    end)
    if not ok or not exp then
        Shared.Warn('codem-inventory export not found – inventory bridge may fail.')
        return nil
    end
    return exp
end

function Inventory.AddItem(src, item, amount, metadata)
    local e = inv()
    if not e then return false end
    local ok, result = pcall(function()
        return e:AddItem(src, item, amount or 1, nil, metadata or {})
    end)
    if not ok then
        Shared.Warn(('codem-inventory:AddItem failed: %s'):format(tostring(result)))
        return false
    end
    return result == true
end

function Inventory.RemoveItem(src, item, amount, metadata)
    local e = inv()
    if not e then return false end
    local ok, result = pcall(function()
        return e:RemoveItem(src, item, amount or 1, nil)
    end)
    if not ok then
        Shared.Warn(('codem-inventory:RemoveItem failed: %s'):format(tostring(result)))
        return false
    end
    return result == true
end

function Inventory.GetInventorySlot(src, slot)
    Shared.Warn(('GetInventorySlot is not implemented for codem-inventory in sgx_bridge: slot %s'):format(tostring(slot)))
    return nil
end

function Inventory.RemoveItemFromSlot(src, item, amount, slot)
    Shared.Warn(('RemoveItemFromSlot is not implemented for codem-inventory in sgx_bridge: %s slot %s'):format(tostring(item), tostring(slot)))
    return false
end

function Inventory.CanCarryItem(src, item, amount, metadata)
    Shared.Warn(('CanCarryItem is not implemented for codem-inventory in sgx_bridge: %s'):format(tostring(item)))
    return false
end

function Inventory.HasItem(src, item, amount)
    local e = inv()
    if not e then return false end
    amount = amount or 1

    local ok, total = pcall(function()
        return e:GetItemsTotalAmount(src, item)
    end)
    if not ok then
        Shared.Warn(('codem-inventory:GetItemsTotalAmount failed: %s'):format(total or 'unknown'))
        return false
    end

    return (total or 0) >= amount
end

function Inventory.GetItemCount(src, item, metadata)
    local e = inv()
    if not e then return 0 end

    local ok, total = pcall(function()
        return e:GetItemsTotalAmount(src, item)
    end)
    if not ok then
        Shared.Warn(('codem-inventory:GetItemsTotalAmount failed: %s'):format(tostring(total)))
        return 0
    end

    return tonumber(total) or 0
end

function Inventory.RegisterUsableItem(item, cb)
    Shared.Warn(('RegisterUsableItem is not implemented for codem-inventory in sgx_bridge: %s'):format(tostring(item)))
    return false
end

SGX.Inventory = Inventory
Shared.DebugPrint('Inventory bridge loaded: codem-inventory')
