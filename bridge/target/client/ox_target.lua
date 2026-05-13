SGX = SGX or {}
SGX.TargetAdapters = SGX.TargetAdapters or {}

local function getTarget()
    if GetResourceState('ox_target') ~= 'started' then
        return nil
    end

    local ok, target = pcall(function()
        return exports.ox_target
    end)

    if ok then return target end
    return nil
end

local function copyList(value)
    if type(value) ~= 'table' then return value end

    local out = {}
    for k, v in pairs(value) do
        out[k] = v
    end
    return out
end

local function normalizeOptions(options)
    if type(options) ~= 'table' then return nil end

    local source = options[1] ~= nil and options or { options }
    local normalized = {}

    for i = 1, #source do
        local option = source[i]
        if type(option) == 'table' then
            local out = {}

            for key, value in pairs(option) do
                out[key] = value
            end

            out.name = out.name or out.id
            out.label = out.label or out.title
            out.icon = out.icon
            out.distance = tonumber(out.distance)
            out.onSelect = out.onSelect or out.action
            out.event = out.event
            out.serverEvent = out.serverEvent
            out.canInteract = out.canInteract
            out.items = out.items or out.item
            out.groups = out.groups or out.jobs or out.job

            normalized[#normalized + 1] = out
        end
    end

    if #normalized == 0 then return nil end
    return normalized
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

SGX.TargetAdapters.ox_target = {
    available = function()
        return getTarget() ~= nil
    end,

    AddLocalEntity = function(entity, options)
        local target = getTarget()
        local opts = normalizeOptions(options)
        if not target or type(target.addLocalEntity) ~= 'function' or not entity or not DoesEntityExist(entity) or not opts then
            return false
        end

        local ok = pcall(function()
            target:addLocalEntity(entity, opts)
        end)

        return ok == true
    end,

    RemoveLocalEntity = function(entity, names)
        local target = getTarget()
        if not target or type(target.removeLocalEntity) ~= 'function' or not entity then
            return false
        end

        local ok = pcall(function()
            target:removeLocalEntity(entity, names)
        end)

        return ok == true
    end,

    AddModel = function(models, options)
        local target = getTarget()
        local opts = normalizeOptions(options)
        if not target or type(target.addModel) ~= 'function' or not models or not opts then
            return false
        end

        local ok = pcall(function()
            target:addModel(models, opts)
        end)

        return ok == true
    end,

    RemoveModel = function(models, names)
        local target = getTarget()
        if not target or type(target.removeModel) ~= 'function' or not models then
            return false
        end

        local ok = pcall(function()
            target:removeModel(models, names)
        end)

        return ok == true
    end,

    AddBoxZone = function(name, coords, size, options)
        local target = getTarget()
        local pos = validCoords(coords)
        local opts = normalizeOptions(options)
        if not target or type(target.addBoxZone) ~= 'function' or type(name) ~= 'string' or not pos or not opts then
            return false
        end

        local zoneSize = copyList(size)
        if type(zoneSize) ~= 'vector3' and type(zoneSize) ~= 'table' then
            zoneSize = vector3(1.0, 1.0, 1.0)
        elseif type(zoneSize) == 'table' then
            zoneSize = vector3(tonumber(zoneSize.x or zoneSize[1]) or 1.0, tonumber(zoneSize.y or zoneSize[2]) or 1.0, tonumber(zoneSize.z or zoneSize[3]) or 1.0)
        end

        local ok, zoneId = pcall(function()
            return target:addBoxZone({
                name = name,
                coords = pos,
                size = zoneSize,
                rotation = tonumber(options.rotation or options.heading) or 0.0,
                debug = options.debug == true,
                options = opts,
            })
        end)

        return ok and zoneId or false
    end,

    AddSphereZone = function(name, coords, radius, options)
        local target = getTarget()
        local pos = validCoords(coords)
        local opts = normalizeOptions(options)
        radius = tonumber(radius)
        if not target or type(target.addSphereZone) ~= 'function' or type(name) ~= 'string' or not pos or not radius or radius <= 0.0 or not opts then
            return false
        end

        local ok, zoneId = pcall(function()
            return target:addSphereZone({
                name = name,
                coords = pos,
                radius = radius,
                debug = options.debug == true,
                options = opts,
            })
        end)

        return ok and zoneId or false
    end,

    RemoveZone = function(name)
        local target = getTarget()
        if not target or type(target.removeZone) ~= 'function' or not name then
            return false
        end

        local ok = pcall(function()
            target:removeZone(name)
        end)

        return ok == true
    end,
}
