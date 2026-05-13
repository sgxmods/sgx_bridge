local SGX    = SGX or {}
local Shared = SGX.Shared or {}

local function safe(...)
    local ok, res = pcall(...)
    return ok, res
end

local function attachClientWrappers(Bridge)
    Bridge = Bridge or {}

    Bridge.AddLocalEntity = Bridge.AddLocalEntity or function(entity, options)
        return SGX.Target and SGX.Target.AddLocalEntity and SGX.Target.AddLocalEntity(entity, options) or false
    end

    Bridge.RemoveLocalEntity = Bridge.RemoveLocalEntity or function(entity, names)
        return SGX.Target and SGX.Target.RemoveLocalEntity and SGX.Target.RemoveLocalEntity(entity, names) or false
    end

    Bridge.AddModel = Bridge.AddModel or function(models, options)
        return SGX.Target and SGX.Target.AddModel and SGX.Target.AddModel(models, options) or false
    end

    Bridge.RemoveModel = Bridge.RemoveModel or function(models, names)
        return SGX.Target and SGX.Target.RemoveModel and SGX.Target.RemoveModel(models, names) or false
    end

    Bridge.AddBoxZone = Bridge.AddBoxZone or function(name, coords, size, options)
        return SGX.Target and SGX.Target.AddBoxZone and SGX.Target.AddBoxZone(name, coords, size, options) or false
    end

    Bridge.AddSphereZone = Bridge.AddSphereZone or function(name, coords, radius, options)
        return SGX.Target and SGX.Target.AddSphereZone and SGX.Target.AddSphereZone(name, coords, radius, options) or false
    end

    Bridge.RemoveZone = Bridge.RemoveZone or function(name)
        return SGX.Target and SGX.Target.RemoveZone and SGX.Target.RemoveZone(name) or false
    end

    Bridge.ProgressBar = Bridge.ProgressBar or function(data)
        return SGX.Progress and SGX.Progress.ProgressBar and SGX.Progress.ProgressBar(data) or false
    end

    Bridge.ProgressCircle = Bridge.ProgressCircle or function(data)
        return SGX.Progress and SGX.Progress.ProgressCircle and SGX.Progress.ProgressCircle(data) or false
    end

    Bridge.CancelProgress = Bridge.CancelProgress or function()
        return SGX.Progress and SGX.Progress.CancelProgress and SGX.Progress.CancelProgress() or false
    end

    Bridge.IsProgressActive = Bridge.IsProgressActive or function()
        return SGX.Progress and SGX.Progress.IsProgressActive and SGX.Progress.IsProgressActive() or false
    end

    return Bridge
end

--========================================================
-- Build Bridge object (client)
--========================================================
local function buildBridge()
    local Bridge = {}

    --====================================================
    -- Notify
    --====================================================
    function Bridge.Notify(a, b, c)
        local message, ntype

        if type(a) == 'number' then
            message = b
            ntype   = c
        else
            message = a
            ntype   = b
        end

        if type(message) == 'table' then
            ntype = message.type or message.ntype or ntype
            message = message.description or message.message or message.text
        end

        if SGX.Notify and SGX.Notify.Send then
            return SGX.Notify.Send(nil, message, ntype)
        end

        TriggerEvent('chat:addMessage', {
            args = { '[SGX]', tostring(message) }
        })
    end

    --====================================================
    -- Framework helpers
    --====================================================
    function Bridge.GetClientJob()
        local fw = SGX.FrameworkClient
        if fw and fw.GetJob then
            return fw.GetJob()
        end

        return nil, nil
    end

    --====================================================
    -- Inventory helpers
    --====================================================
    function Bridge.HasItem(item, amount)
        amount = amount or 1

        if SGX.Config and SGX.Config.Inventory == 'ox' then
            local ok, inv = safe(function()
                return exports.ox_inventory
            end)

            if ok and inv and inv.Search then
                local searchOk, count = pcall(function()
                    return inv:Search('count', item)
                end)
                return searchOk and ((count or 0) >= amount)
            end
        end

        if GetResourceState('ox_lib') == 'started' and lib and lib.callback then
            return lib.callback.await('sgx_bridge:hasItem', false, item, amount)
        end

        return false
    end

    function Bridge.AddItem(item, amount, metadata)
        if Shared and Shared.Warn then
            Shared.Warn('Client AddItem is blocked. Use the server AddItem export after server-side validation.')
        else
            print('[sgx_bridge][client] Client AddItem is blocked. Use the server AddItem export after server-side validation.')
        end
        return false
    end

    function Bridge.RemoveItem(item, amount, metadata)
        if Shared and Shared.Warn then
            Shared.Warn('Client RemoveItem is blocked. Use the server RemoveItem export after server-side validation.')
        else
            print('[sgx_bridge][client] Client RemoveItem is blocked. Use the server RemoveItem export after server-side validation.')
        end
        return false
    end

    function Bridge.UseItem(data, cb)
        local function fail()
            if type(cb) == 'function' then
                cb(false)
            end
            return false
        end

        if not (SGX.Config and SGX.Config.Inventory == 'ox') then
            return fail()
        end

        if GetResourceState('ox_inventory') ~= 'started' then
            return fail()
        end

        local ok, inv = safe(function()
            return exports.ox_inventory
        end)

        if not ok or not inv or type(inv.useItem) ~= 'function' then
            return fail()
        end

        local success, result = pcall(function()
            inv:useItem(data, function(used)
                if type(cb) == 'function' then
                    cb(used)
                end
            end)
        end)

        if not success then
            return fail()
        end

        return result
    end

    --====================================================
    -- Appearance helpers
    --====================================================
    function Bridge.SaveAppearance()
        -- illenium-appearance compatibility:
        -- Standard/current illenium builds expose getPedAppearance on the client,
        -- then persist via illenium-appearance:server:saveAppearance.
        -- Older/non-standard builds without getPedAppearance are treated as
        -- unsupported and return false instead of calling guessed exports.
        if GetResourceState('illenium-appearance') ~= 'started' then
            if Shared and Shared.Warn then
                Shared.Warn('illenium-appearance is not started; SaveAppearance returning false.')
            else
                print('[sgx_bridge][client] illenium-appearance is not started; SaveAppearance returning false.')
            end
            return false
        end

        local ok, result = pcall(function()
            return exports['illenium-appearance']:getPedAppearance(PlayerPedId())
        end)

        if not ok or type(result) ~= 'table' then
            if Shared and Shared.Warn then
                Shared.Warn(('illenium-appearance getPedAppearance unavailable; SaveAppearance returning false: %s'):format(tostring(result)))
            else
                print(('[sgx_bridge][client] illenium-appearance getPedAppearance unavailable; SaveAppearance returning false: %s'):format(tostring(result)))
            end
            return false
        end

        TriggerServerEvent('illenium-appearance:server:saveAppearance', result)
        return true
    end

    function Bridge.AddLocalEntity(entity, options)
        return SGX.Target and SGX.Target.AddLocalEntity and SGX.Target.AddLocalEntity(entity, options) or false
    end

    function Bridge.RemoveLocalEntity(entity, names)
        return SGX.Target and SGX.Target.RemoveLocalEntity and SGX.Target.RemoveLocalEntity(entity, names) or false
    end

    function Bridge.AddModel(models, options)
        return SGX.Target and SGX.Target.AddModel and SGX.Target.AddModel(models, options) or false
    end

    function Bridge.RemoveModel(models, names)
        return SGX.Target and SGX.Target.RemoveModel and SGX.Target.RemoveModel(models, names) or false
    end

    function Bridge.AddBoxZone(name, coords, size, options)
        return SGX.Target and SGX.Target.AddBoxZone and SGX.Target.AddBoxZone(name, coords, size, options) or false
    end

    function Bridge.AddSphereZone(name, coords, radius, options)
        return SGX.Target and SGX.Target.AddSphereZone and SGX.Target.AddSphereZone(name, coords, radius, options) or false
    end

    function Bridge.RemoveZone(name)
        return SGX.Target and SGX.Target.RemoveZone and SGX.Target.RemoveZone(name) or false
    end

    --====================================================
    -- Progress helpers
    --====================================================
    function Bridge.ProgressBar(data)
        return SGX.Progress and SGX.Progress.ProgressBar and SGX.Progress.ProgressBar(data) or false
    end

    function Bridge.ProgressCircle(data)
        return SGX.Progress and SGX.Progress.ProgressCircle and SGX.Progress.ProgressCircle(data) or false
    end

    function Bridge.CancelProgress()
        return SGX.Progress and SGX.Progress.CancelProgress and SGX.Progress.CancelProgress() or false
    end

    function Bridge.IsProgressActive()
        return SGX.Progress and SGX.Progress.IsProgressActive and SGX.Progress.IsProgressActive() or false
    end

    --====================================================
    -- Minigames
    --====================================================
    function Bridge.SkillCheck(data)
        if GetResourceState('sgx_minigames') == 'started' then
            return exports.sgx_minigames:SkillCheck(data or {})
        end

        if Shared and Shared.Warn then
            Shared.Warn('sgx_minigames is not started, SkillCheck returning false')
        else
            print('[sgx_bridge][client] sgx_minigames is not started, SkillCheck returning false')
        end

        return false
    end

    function Bridge.SkillBar(data)
        return Bridge.SkillCheck(data)
    end

    return attachClientWrappers(Bridge)
end

--========================================================
-- Exports (client)
--========================================================
exports('Get', function()
    local ok, bridge = pcall(buildBridge)
    if not ok then
        if Shared and Shared.Warn then
            Shared.Warn(('sgx_bridge client build failed: %s'):format(bridge))
        else
            print(('[sgx_bridge][client] build failed: %s'):format(bridge))
        end
        return attachClientWrappers({})
    end

    return attachClientWrappers(bridge)
end)

exports('Notify', function(a, b, c)
    local ok, bridge = pcall(buildBridge)
    if ok and bridge and bridge.Notify then
        return bridge.Notify(a, b, c)
    end
end)

exports('HasItem', function(item, amount)
    local ok, bridge = pcall(buildBridge)
    if ok and bridge and bridge.HasItem then
        return bridge.HasItem(item, amount)
    end

    return false
end)

exports('AddItem', function(item, amount, metadata)
    local ok, bridge = pcall(buildBridge)
    if ok and bridge and bridge.AddItem then
        return bridge.AddItem(item, amount, metadata)
    end

    return false
end)

exports('RemoveItem', function(item, amount, metadata)
    local ok, bridge = pcall(buildBridge)
    if ok and bridge and bridge.RemoveItem then
        return bridge.RemoveItem(item, amount, metadata)
    end

    return false
end)

exports('UseItem', function(data, cb)
    local ok, bridge = pcall(buildBridge)
    if ok and bridge and bridge.UseItem then
        return bridge.UseItem(data, cb)
    end

    if type(cb) == 'function' then
        cb(false)
    end

    return false
end)

exports('AddLocalEntity', function(entity, options)
    local ok, bridge = pcall(buildBridge)
    if ok and bridge and bridge.AddLocalEntity then
        return bridge.AddLocalEntity(entity, options)
    end

    return SGX.Target and SGX.Target.AddLocalEntity and SGX.Target.AddLocalEntity(entity, options) or false
end)

exports('RemoveLocalEntity', function(entity, names)
    local ok, bridge = pcall(buildBridge)
    if ok and bridge and bridge.RemoveLocalEntity then
        return bridge.RemoveLocalEntity(entity, names)
    end

    return SGX.Target and SGX.Target.RemoveLocalEntity and SGX.Target.RemoveLocalEntity(entity, names) or false
end)

exports('AddModel', function(models, options)
    local ok, bridge = pcall(buildBridge)
    if ok and bridge and bridge.AddModel then
        return bridge.AddModel(models, options)
    end

    return false
end)

exports('RemoveModel', function(models, names)
    local ok, bridge = pcall(buildBridge)
    if ok and bridge and bridge.RemoveModel then
        return bridge.RemoveModel(models, names)
    end

    return false
end)

exports('AddBoxZone', function(name, coords, size, options)
    local ok, bridge = pcall(buildBridge)
    if ok and bridge and bridge.AddBoxZone then
        return bridge.AddBoxZone(name, coords, size, options)
    end

    return false
end)

exports('AddSphereZone', function(name, coords, radius, options)
    local ok, bridge = pcall(buildBridge)
    if ok and bridge and bridge.AddSphereZone then
        return bridge.AddSphereZone(name, coords, radius, options)
    end

    return false
end)

exports('RemoveZone', function(name)
    local ok, bridge = pcall(buildBridge)
    if ok and bridge and bridge.RemoveZone then
        return bridge.RemoveZone(name)
    end

    return false
end)

exports('ProgressBar', function(data)
    local ok, bridge = pcall(buildBridge)
    if ok and bridge and bridge.ProgressBar then
        return bridge.ProgressBar(data)
    end

    return false
end)

exports('ProgressCircle', function(data)
    local ok, bridge = pcall(buildBridge)
    if ok and bridge and bridge.ProgressCircle then
        return bridge.ProgressCircle(data)
    end

    return false
end)

exports('CancelProgress', function()
    local ok, bridge = pcall(buildBridge)
    if ok and bridge and bridge.CancelProgress then
        return bridge.CancelProgress()
    end

    return false
end)

exports('IsProgressActive', function()
    local ok, bridge = pcall(buildBridge)
    if ok and bridge and bridge.IsProgressActive then
        return bridge.IsProgressActive()
    end

    return false
end)

exports('SkillCheck', function(data)
    local ok, bridge = pcall(buildBridge)
    if ok and bridge and bridge.SkillCheck then
        return bridge.SkillCheck(data)
    end

    return false
end)

exports('SkillBar', function(data)
    local ok, bridge = pcall(buildBridge)
    if ok and bridge and bridge.SkillBar then
        return bridge.SkillBar(data)
    end

    return false
end)

exports('SaveAppearance', function()
    local ok, bridge = pcall(buildBridge)
    if ok and bridge and bridge.SaveAppearance then
        return bridge.SaveAppearance()
    end

    return false
end)

RegisterNetEvent('sgx_bridge:client:saveAppearance', function()
    local ok, bridge = pcall(buildBridge)
    if ok and bridge and bridge.SaveAppearance then
        bridge.SaveAppearance()
    end
end)

if Shared and Shared.DebugPrint then
    Shared.DebugPrint('Client Bridge export ready')
end
