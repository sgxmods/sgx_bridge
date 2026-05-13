local SGX    = SGX or {}
local Shared = SGX.Shared or {}
local Zones  = {}

local function safe(...)
    local ok, res = pcall(...)
    return ok, res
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

    --====================================================
    -- Target helpers
    --====================================================
    local function getTargetBackend()
        return (SGX.Config and SGX.Config.Target) or 'ox_target'
    end

    local function getOxTarget()
        if GetResourceState('ox_target') ~= 'started' then
            return nil
        end

        local ok, target = safe(function()
            return exports.ox_target
        end)

        if ok then return target end

        return nil
    end

    local function warn(message)
        if Shared and Shared.Warn then
            Shared.Warn(message)
        else
            print(('[sgx_bridge][client] %s'):format(tostring(message)))
        end
    end

    local function validZoneName(name)
        if type(name) ~= 'string' then return nil end
        name = name:gsub('^%s*(.-)%s*$', '%1')
        if name == '' then return nil end
        return name
    end

    local function validCoords(coords)
        if type(coords) ~= 'vector3' and type(coords) ~= 'vector4' and type(coords) ~= 'table' then
            return nil
        end

        local x = tonumber(coords.x)
        local y = tonumber(coords.y)
        local z = tonumber(coords.z)
        if not x or not y or not z then return nil end

        return vector3(x, y, z)
    end

    local function buildZoneOptions(name, options, radius)
        if type(options) ~= 'table' then return nil end

        if options[1] ~= nil then
            return options
        end

        local option = {}
        for key, value in pairs(options) do
            option[key] = value
        end

        option.name = option.name or name
        option.distance = option.distance or (radius + 1.0)

        return { option }
    end

    function Bridge.AddLocalEntity(entity, options)
        if not entity or not DoesEntityExist(entity) then
            return false
        end

        if type(options) ~= 'table' then
            return false
        end

        local backend = getTargetBackend()

        if backend == 'none' then
            return false
        end

        if backend == 'ox_target' or backend == 'ox' then
            local target = getOxTarget()
            if not target or type(target.addLocalEntity) ~= 'function' then
                return false
            end

            local ok = pcall(function()
                target:addLocalEntity(entity, options)
            end)

            return ok == true
        end

        return false
    end

    function Bridge.RemoveLocalEntity(entity, names)
        if not entity then
            return false
        end

        local backend = getTargetBackend()

        if backend == 'none' then
            return false
        end

        if backend == 'ox_target' or backend == 'ox' then
            local target = getOxTarget()
            if not target or type(target.removeLocalEntity) ~= 'function' then
                return false
            end

            local ok = pcall(function()
                target:removeLocalEntity(entity, names)
            end)

            return ok == true
        end

        return false
    end

    function Bridge.AddSphereZone(name, coords, radius, options)
        name = validZoneName(name)
        coords = validCoords(coords)
        radius = tonumber(radius)

        if not name or not coords or not radius or radius <= 0.0 or type(options) ~= 'table' then
            return false
        end

        local backend = getTargetBackend()

        if backend == 'none' then
            return false
        end

        if backend == 'qb' or backend == 'qb-target' then
            warn('qb-target sphere zones are not implemented in sgx_bridge; AddSphereZone returning false.')
            return false
        end

        if backend == 'ox_target' or backend == 'ox' then
            local target = getOxTarget()
            if not target or type(target.addSphereZone) ~= 'function' then
                return false
            end

            local zoneOptions = buildZoneOptions(name, options, radius)
            if not zoneOptions then return false end

            local ok, zoneId = pcall(function()
                return target:addSphereZone({
                    name = name,
                    coords = coords,
                    radius = radius,
                    debug = options.debug == true,
                    options = zoneOptions,
                })
            end)

            if not ok or not zoneId then
                warn(('ox_target addSphereZone failed for %s: %s'):format(name, tostring(zoneId)))
                return false
            end

            Zones[name] = zoneId
            return true
        end

        return false
    end

    function Bridge.RemoveZone(name)
        name = validZoneName(name)
        if not name then return false end

        local backend = getTargetBackend()

        if backend == 'none' then
            Zones[name] = nil
            return false
        end

        if backend == 'qb' or backend == 'qb-target' then
            warn('qb-target sphere zones are not implemented in sgx_bridge; RemoveZone returning false.')
            Zones[name] = nil
            return false
        end

        if backend == 'ox_target' or backend == 'ox' then
            local target = getOxTarget()
            if not target or type(target.removeZone) ~= 'function' then
                return false
            end

            local zoneId = Zones[name] or name
            local ok = pcall(function()
                target:removeZone(zoneId)
            end)

            Zones[name] = nil
            return ok == true
        end

        return false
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

    return Bridge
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
        return {}
    end

    return bridge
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

    return false
end)

exports('RemoveLocalEntity', function(entity, names)
    local ok, bridge = pcall(buildBridge)
    if ok and bridge and bridge.RemoveLocalEntity then
        return bridge.RemoveLocalEntity(entity, names)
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
