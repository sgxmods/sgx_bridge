local RES_NAME = GetCurrentResourceName()

-- sgx_bridge is designed to be a thin, stable API surface for SGX resources.
-- It exposes *server-side* inventory/framework helpers, plus client notify plumbing.

if not SGX or not SGX.Config then
    SGX = SGX or {}
    SGX.Config = SGX.Config or {}
end

local Shared = SGX.Shared or {
    DebugPrint = function(...) end,
    Warn = function(msg) print(('[%s][WARN] %s'):format(RES_NAME, tostring(msg))) end,
    Error = function(msg) print(('[%s][ERROR] %s'):format(RES_NAME, tostring(msg))) end,
}

local function safeCall(fn, ...)
    if type(fn) ~= 'function' then return false, nil end
    local ok, res = pcall(fn, ...)
    return ok, res
end

local function trim(value)
    return tostring(value or ''):gsub('^%s*(.-)%s*$', '%1')
end

local function nonEmpty(value)
    local text = trim(value)
    if text ~= '' then return text end
    return nil
end

local function validSource(src)
    src = tonumber(src)
    if not src or src < 1 then return nil end
    return src
end

local function validAmount(amount, default)
    amount = tonumber(amount or default or 1)
    if not amount or amount < 1 then return nil end
    return math.floor(amount)
end

local function validItem(item)
    if type(item) ~= 'string' then return nil end
    item = trim(item)
    if item == '' then return nil end
    return item
end

local function validSlot(slot)
    slot = tonumber(slot)
    if not slot or slot < 1 then return nil end
    return math.floor(slot)
end

local function normalizeUsablePayload(src, item, payload, slot, metadata)
    payload = type(payload) == 'table' and payload or {}
    local name = payload.name or payload.itemName or payload.item or item
    if type(name) == 'table' then
        name = name.name or name.itemName
    end

    local md = payload.metadata or payload.info or payload.meta or metadata or {}

    return {
        source = tonumber(payload.source or payload.src or src),
        name = name,
        itemName = name,
        slot = tonumber(payload.slot or payload.slotId or payload.slot_id or slot),
        metadata = type(md) == 'table' and md or {},
        raw = payload,
    }
end

local function joinName(first, last)
    local fullName = trim(('%s %s'):format(first or '', last or ''))
    if fullName ~= '' then return fullName end
    return nil
end

--========================================================
-- Build Bridge object (server)
--========================================================
local function buildBridge()
    local Bridge = {}

    -- Framework
    function Bridge.GetPlayer(src)
        src = validSource(src)
        if not src then return nil end

        local fw = SGX.Framework
        if fw and fw.GetPlayer then
            local ok, player = safeCall(fw.GetPlayer, src)
            if ok then return player end
            Shared.Warn(('GetPlayer failed: %s'):format(tostring(player)))
        end
        return nil
    end

    function Bridge.GetIdentifier(src)
        src = validSource(src)
        if not src then return nil end

        local fw = SGX.Framework
        if fw and fw.GetIdentifier then
            local ok, identifier = safeCall(fw.GetIdentifier, src)
            if ok then return identifier end
            Shared.Warn(('GetIdentifier failed: %s'):format(tostring(identifier)))
        end
        return nil
    end

    function Bridge.GetPlayerIdentifier(src)
        return Bridge.GetIdentifier(src)
    end

    function Bridge.GetCharacterName(src)
        src = validSource(src)
        if not src then return 'Unknown' end

        local fw = SGX.Framework
        if fw and fw.GetCharacterName then
            local ok, name = safeCall(fw.GetCharacterName, src)
            if ok and name and trim(name) ~= '' then
                return trim(name)
            end
        end

        local player = Bridge.GetPlayer(src)

        if player then
            if type(player.getName) == 'function' then
                local ok, name = safeCall(player.getName, player)
                if ok and name and trim(name) ~= '' then
                    return trim(name)
                end
            end

            if player.PlayerData then
                local charinfo = player.PlayerData.charinfo or {}
                local name = joinName(charinfo.firstname, charinfo.lastname)
                    or nonEmpty(player.PlayerData.name)
                    or nonEmpty(player.PlayerData.charName)

                if name then
                    return name
                end
            end

            local name = joinName(player.firstname or player.firstName, player.lastname or player.lastName)
                or nonEmpty(player.name)
                or nonEmpty(player.charName)

            if name then
                return name
            end
        end

        local fallback = GetPlayerName(src)
        if fallback and trim(fallback) ~= '' then
            return trim(fallback)
        end

        return 'Unknown'
    end

    function Bridge.GetJob(src)
        src = validSource(src)
        if not src then return nil, nil end

        local fw = SGX.Framework
        if fw and fw.GetJob then
            local ok, name, job = pcall(fw.GetJob, src)
            if ok then return name, job end
            Shared.Warn(('GetJob failed: %s'):format(tostring(name)))
        end
        return nil, nil
    end

    function Bridge.HasJob(src, jobName)
        src = validSource(src)
        if not src then return false end

        if type(jobName) == 'table' then
            for name, allowed in pairs(jobName) do
                if allowed == true and Bridge.HasJob(src, name) then return true end
                if type(allowed) == 'string' and Bridge.HasJob(src, allowed) then return true end
            end
            return false
        end

        if type(jobName) ~= 'string' or jobName == '' then return false end

        local fw = SGX.Framework
        if fw and fw.HasJob then
            local ok, result = pcall(fw.HasJob, src, jobName)
            if ok then return result == true end
            Shared.Warn(('HasJob failed: %s'):format(tostring(result)))
        end
        local name = Bridge.GetJob(src)
        return name == jobName
    end

    function Bridge.CanAfford(src, amount)
        src = validSource(src)
        amount = validAmount(amount, 1)
        if not src or not amount then return false end

        local fw = SGX.Framework
        if fw and fw.CanAfford then
            local ok, result = pcall(fw.CanAfford, src, amount)
            if ok then return result == true end
            Shared.Warn(('CanAfford failed: %s'):format(tostring(result)))
        end
        return false
    end

    function Bridge.AddMoney(src, account, amount, reason)
        -- SERVER ONLY: call after the owning server resource validates the action.
        src = validSource(src)
        amount = validAmount(amount, 1)
        if not src or not amount then return false end

        local fw = SGX.Framework
        if fw and fw.AddMoney then
            local ok, result = pcall(fw.AddMoney, src, account, amount, reason)
            if ok then return result == true end
            Shared.Warn(('AddMoney failed: %s'):format(tostring(result)))
        end
        return false
    end

    function Bridge.RemoveMoney(src, account, amount, reason)
        -- SERVER ONLY: call after the owning server resource validates the action.
        src = validSource(src)
        amount = validAmount(amount, 1)
        if not src or not amount then return false end

        local fw = SGX.Framework
        if fw and fw.RemoveMoney then
            local ok, result = pcall(fw.RemoveMoney, src, account, amount, reason)
            if ok then return result == true end
            Shared.Warn(('RemoveMoney failed: %s'):format(tostring(result)))
        end
        return false
    end

    -- Inventory
    function Bridge.HasItem(src, item, amount)
        src = validSource(src)
        item = validItem(item)
        amount = validAmount(amount, 1)
        if not src or not item or not amount then return false end

        local inv = SGX.Inventory
        if inv and inv.HasItem then
            local ok, result = safeCall(inv.HasItem, src, item, amount)
            if ok then return result == true end
            Shared.Warn(('HasItem failed for %s: %s'):format(tostring(item), tostring(result)))
        end
        return false
    end

    function Bridge.AddItem(src, item, amount, metadata)
        -- SERVER ONLY: never expose this through client callbacks/events.
        src = validSource(src)
        item = validItem(item)
        amount = validAmount(amount, 1)
        if not src or not item or not amount then return false end

        local inv = SGX.Inventory
        if inv and inv.AddItem then
            local ok, result = safeCall(inv.AddItem, src, item, amount, metadata or {})
            if ok then return result == true end
            Shared.Warn(('AddItem failed for %s: %s'):format(tostring(item), tostring(result)))
        end
        return false
    end

    function Bridge.RemoveItem(src, item, amount, metadata)
        -- SERVER ONLY: call after the owning server resource validates the action.
        src = validSource(src)
        item = validItem(item)
        amount = validAmount(amount, 1)
        if not src or not item or not amount then return false end

        local inv = SGX.Inventory
        if inv and inv.RemoveItem then
            local ok, result = safeCall(inv.RemoveItem, src, item, amount, metadata or {})
            if ok then return result == true end
            Shared.Warn(('RemoveItem failed for %s: %s'):format(tostring(item), tostring(result)))
        end
        return false
    end

    function Bridge.GetInventorySlot(src, slot)
        src = validSource(src)
        slot = validSlot(slot)
        if not src or not slot then return nil end

        local inv = SGX.Inventory
        if inv and inv.GetInventorySlot then
            local ok, result = safeCall(inv.GetInventorySlot, src, slot)
            if ok then return result end
            Shared.Warn(('GetInventorySlot failed for slot %s: %s'):format(tostring(slot), tostring(result)))
        end

        Shared.Warn('GetInventorySlot unsupported for inventory backend.')
        return nil
    end

    function Bridge.GetItemSlot(src, slot)
        return Bridge.GetInventorySlot(src, slot)
    end

    function Bridge.RemoveItemFromSlot(src, item, amount, slot)
        -- SERVER ONLY: call after validating the action and expected slot item.
        src = validSource(src)
        item = validItem(item)
        amount = validAmount(amount, 1)
        slot = validSlot(slot)
        if not src or not item or not amount or not slot then return false end

        local inv = SGX.Inventory
        if inv and inv.RemoveItemFromSlot then
            local ok, result = safeCall(inv.RemoveItemFromSlot, src, item, amount, slot)
            if ok then return result == true end
            Shared.Warn(('RemoveItemFromSlot failed for %s slot %s: %s'):format(tostring(item), tostring(slot), tostring(result)))
        end

        Shared.Warn('RemoveItemFromSlot unsupported for inventory backend.')
        return false
    end

    function Bridge.CanCarryItem(src, item, amount, metadata)
        -- SERVER ONLY: capacity precheck before attempting AddItem.
        src = validSource(src)
        item = validItem(item)
        amount = validAmount(amount, 1)
        if not src or not item or not amount then return false end

        local inv = SGX.Inventory
        if inv and inv.CanCarryItem then
            local ok, result = safeCall(inv.CanCarryItem, src, item, amount, metadata or {})
            if ok then return result == true end
            Shared.Warn(('CanCarryItem failed for %s: %s'):format(tostring(item), tostring(result)))
        end

        Shared.Warn(('CanCarryItem unsupported for inventory backend; refusing %s x%s for %s.'):format(item, amount, src))
        return false
    end

    function Bridge.GetItemCount(src, item, metadata)
        src = validSource(src)
        item = validItem(item)
        if not src or not item then return 0 end

        local inv = SGX.Inventory
        if inv and inv.GetItemCount then
            local ok, count = safeCall(inv.GetItemCount, src, item, metadata)
            if ok then
                return tonumber(count) or 0
            end

            Shared.Warn(('GetItemCount failed for %s: %s'):format(tostring(item), tostring(count)))
        end

        if inv and inv.HasItem then
            local ok, hasItem = safeCall(inv.HasItem, src, item, 1)
            if ok and hasItem then
                return 1
            end
        end

        return 0
    end

    function Bridge.RegisterUsableItem(item, cb)
        item = validItem(item)
        if not item or type(cb) ~= 'function' then return false end

        local inv = SGX.Inventory
        if inv and inv.RegisterUsableItem then
            local ok, result = safeCall(inv.RegisterUsableItem, item, function(src, payload, slot, metadata)
                local normalized = normalizeUsablePayload(src, item, payload, slot, metadata)
                return cb(normalized.source or src, normalized)
            end)
            if ok then
                return result == true
            end

            Shared.Warn(('RegisterUsableItem failed for %s: %s'):format(tostring(item), tostring(result)))
        end

        return false
    end

    -- Appearance
    function Bridge.SaveAppearance(src)
        src = validSource(src)
        if not src then return false end

        TriggerClientEvent('sgx_bridge:client:saveAppearance', src)
        return true
    end

    -- Dispatch (server-side wrapper; dispatch resources differ wildly)
    function Bridge.Dispatch(jobType, payload)
        local d = SGX.Dispatch
        if d and d.Send then
            return d.Send(jobType, payload)
        end
        return false
    end

    -- Notify (server -> client)
    function Bridge.Notify(src, message, ntype)
        if type(src) ~= 'number' then return end
        if type(message) == 'table' then
            TriggerClientEvent('sgx_bridge:client:notify', src, message.description or message.message or message.text, message.type or message.ntype or ntype or 'info')
            return
        end
        TriggerClientEvent('sgx_bridge:client:notify', src, message, ntype or 'info')
    end

    return Bridge
end

--========================================================
-- Cache bridge once
--========================================================
local BRIDGE
local function getBridge()
    if BRIDGE then return BRIDGE end
    local ok, b = safeCall(buildBridge)
    if ok and b then
        BRIDGE = b
        Shared.DebugPrint('Server Bridge export ready')
        return BRIDGE
    end
    Shared.Error(('Server Bridge build failed: %s'):format(tostring(b)))
    BRIDGE = {}
    return BRIDGE
end

--========================================================
-- Exports (server)
--========================================================
exports('Get', function()
    return getBridge()
end)

exports('HasItem', function(src, item, amount)
    return getBridge().HasItem(src, item, amount)
end)

exports('AddItem', function(src, item, amount, metadata)
    return getBridge().AddItem(src, item, amount, metadata)
end)

exports('RemoveItem', function(src, item, amount, metadata)
    return getBridge().RemoveItem(src, item, amount, metadata)
end)

exports('GetInventorySlot', function(src, slot)
    return getBridge().GetInventorySlot(src, slot)
end)

exports('GetItemSlot', function(src, slot)
    return getBridge().GetItemSlot(src, slot)
end)

exports('RemoveItemFromSlot', function(src, item, amount, slot)
    return getBridge().RemoveItemFromSlot(src, item, amount, slot)
end)

exports('CanCarryItem', function(src, item, amount, metadata)
    return getBridge().CanCarryItem(src, item, amount, metadata)
end)

exports('Notify', function(src, message, ntype)
    return getBridge().Notify(src, message, ntype)
end)

exports('GetIdentifier', function(src)
    return getBridge().GetIdentifier(src)
end)

exports('GetPlayerIdentifier', function(src)
    return getBridge().GetPlayerIdentifier(src)
end)

exports('GetCharacterName', function(src)
    return getBridge().GetCharacterName(src)
end)

exports('GetJob', function(src)
    return getBridge().GetJob(src)
end)

exports('HasJob', function(src, jobName)
    return getBridge().HasJob(src, jobName)
end)

exports('Dispatch', function(jobType, payload)
    return getBridge().Dispatch(jobType, payload)
end)

exports('GetItemCount', function(src, item, metadata)
    return getBridge().GetItemCount(src, item, metadata)
end)

exports('RegisterUsableItem', function(item, cb)
    return getBridge().RegisterUsableItem(item, cb)
end)

exports('SaveAppearance', function(src)
    return getBridge().SaveAppearance(src)
end)

--========================================================
-- Client callbacks (ox_lib)
--========================================================
CreateThread(function()
    if GetResourceState('ox_lib') ~= 'started' then
        Shared.Warn('ox_lib not started; client callbacks for sgx_bridge will be unavailable.')
        return
    end

    -- Read-only client callback. Mutating inventory/money from client callbacks is intentionally blocked.
    lib.callback.register('sgx_bridge:hasItem', function(src, item, amount)
        return getBridge().HasItem(src, item, amount)
    end)
end)
