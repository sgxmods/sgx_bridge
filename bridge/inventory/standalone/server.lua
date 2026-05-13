if not SGX or not SGX.Config then return end
if SGX.Config.Inventory ~= 'standalone' then return end

local Shared = SGX.Shared
local Inventory = {}

function Inventory.AddItem(src, item, amount, metadata)
    Shared.DebugPrint(('Standalone.AddItem %s x%s to %s - placeholder only'):format(item, amount or 1, src))
    return false
end

function Inventory.RemoveItem(src, item, amount, metadata)
    Shared.DebugPrint(('Standalone.RemoveItem %s x%s from %s - placeholder only'):format(item, amount or 1, src))
    return false
end

function Inventory.GetInventorySlot(src, slot)
    Shared.DebugPrint(('Standalone.GetInventorySlot slot %s for %s - placeholder only'):format(tostring(slot), tostring(src)))
    return nil
end

function Inventory.RemoveItemFromSlot(src, item, amount, slot)
    Shared.DebugPrint(('Standalone.RemoveItemFromSlot %s x%s slot %s from %s - placeholder only'):format(item, amount or 1, tostring(slot), src))
    return false
end

function Inventory.CanCarryItem(src, item, amount, metadata)
    Shared.DebugPrint(('Standalone.CanCarryItem %s x%s for %s - placeholder only'):format(item, amount or 1, src))
    return false
end

function Inventory.HasItem(src, item, amount)
    Shared.DebugPrint(('Standalone.HasItem %s x%s for %s - always false in production-safe stub'):format(item, amount or 1, src))
    return false
end

function Inventory.GetItemCount(src, item, metadata)
    return 0
end

function Inventory.RegisterUsableItem(item, cb)
    Shared.DebugPrint(('Standalone.RegisterUsableItem %s - placeholder only'):format(tostring(item)))
    return false
end

SGX.Inventory = Inventory
Shared.DebugPrint('Inventory bridge loaded: Standalone')
