SGX = SGX or {}
SGX.Config = SGX.Config or {}
SGX.TargetAdapters = SGX.TargetAdapters or {}

local Shared = SGX.Shared or {}
local Zones = {}

local function debugPrint(...)
    if Shared.DebugPrint then
        Shared.DebugPrint(...)
    end
end

local function selectedBackend()
    local configured = SGX.Config.Target
    if configured == nil or configured == '' then
        configured = 'ox_target'
    end

    configured = tostring(configured)
    if configured == 'ox' then configured = 'ox_target' end
    if configured == 'qb' then configured = 'qb-target' end

    if configured ~= 'none' then
        local adapter = SGX.TargetAdapters[configured]
        if adapter and adapter.available and adapter.available() then
            return configured, adapter
        end

        debugPrint('Target backend unavailable:', configured)
        return 'fallback', SGX.TargetAdapters.fallback
    end

    return 'fallback', SGX.TargetAdapters.fallback
end

local function rememberZone(name, result)
    if name and result then
        Zones[name] = result == true and name or result
    end
    return result ~= false and result ~= nil
end

SGX.Target = {
    AddLocalEntity = function(entity, options)
        local backend, adapter = selectedBackend()
        debugPrint('Target AddLocalEntity via', backend)
        return adapter.AddLocalEntity(entity, options) == true
    end,

    RemoveLocalEntity = function(entity, names)
        local backend, adapter = selectedBackend()
        debugPrint('Target RemoveLocalEntity via', backend)
        return adapter.RemoveLocalEntity(entity, names) == true
    end,

    AddModel = function(models, options)
        local backend, adapter = selectedBackend()
        debugPrint('Target AddModel via', backend)
        return adapter.AddModel(models, options) == true
    end,

    RemoveModel = function(models, names)
        local backend, adapter = selectedBackend()
        debugPrint('Target RemoveModel via', backend)
        return adapter.RemoveModel(models, names) == true
    end,

    AddBoxZone = function(name, coords, size, options)
        local backend, adapter = selectedBackend()
        debugPrint('Target AddBoxZone via', backend)
        local result = adapter.AddBoxZone(name, coords, size, options or {})
        return rememberZone(name, result)
    end,

    AddSphereZone = function(name, coords, radius, options)
        local backend, adapter = selectedBackend()
        debugPrint('Target AddSphereZone via', backend)
        local result = adapter.AddSphereZone(name, coords, radius, options or {})
        return rememberZone(name, result)
    end,

    RemoveZone = function(name)
        local backend, adapter = selectedBackend()
        debugPrint('Target RemoveZone via', backend)
        local zoneId = Zones[name] or name
        Zones[name] = nil
        return adapter.RemoveZone(zoneId) == true
    end,
}
