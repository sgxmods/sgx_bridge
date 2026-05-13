SGX = SGX or {}
SGX.TargetAdapters = SGX.TargetAdapters or {}

local function getTarget()
    if GetResourceState('qb-target') ~= 'started' then
        return nil
    end

    local ok, target = pcall(function()
        return exports['qb-target']
    end)

    if ok then return target end
    return nil
end

local function normalizeModels(models)
    if type(models) ~= 'table' then
        return models
    end

    local out = {}
    for k, v in pairs(models) do
        local entry = (type(k) == 'number') and v or k
        out[#out + 1] = entry
    end
    return out
end

local function normalizeOptions(options)
    if type(options) ~= 'table' then return nil, 2.0 end

    local source = options[1] ~= nil and options or { options }
    local normalized = {}
    local distance = tonumber(options.distance) or 2.0

    for i = 1, #source do
        local option = source[i]
        if type(option) == 'table' then
            local out = {}
            local optDistance = tonumber(option.distance)
            if optDistance then distance = optDistance end

            out.num = option.num
            out.type = option.type
            out.event = option.event
            out.icon = option.icon
            out.label = option.label or option.title or option.name or 'Interact'
            out.item = option.item or option.items
            out.job = option.job or option.jobs or option.groups
            out.gang = option.gang
            out.canInteract = option.canInteract

            local cb = option.action or option.onSelect
            if type(cb) == 'function' then
                out.action = function(entity)
                    return cb({
                        entity = entity,
                    })
                end
            end

            if option.serverEvent then
                out.type = out.type or 'server'
                out.event = option.serverEvent
            end

            normalized[#normalized + 1] = out
        end
    end

    if #normalized == 0 then return nil, distance end
    return normalized, distance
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

local function normalizeSize(size)
    if type(size) ~= 'vector3' and type(size) ~= 'vector4' and type(size) ~= 'table' then
        return nil
    end

    local x = tonumber(size.x or size[1] or size.length) or 1.0
    local y = tonumber(size.y or size[2] or size.width) or 1.0
    local z = tonumber(size.z or size[3] or size.height) or 1.0

    return x, y, z
end

SGX.TargetAdapters['qb-target'] = {
    available = function()
        return getTarget() ~= nil
    end,

    AddLocalEntity = function(entity, options)
        local target = getTarget()
        local opts, distance = normalizeOptions(options)
        if not target or type(target.AddTargetEntity) ~= 'function' or not entity or not DoesEntityExist(entity) or not opts then
            return false
        end

        local ok = pcall(function()
            target:AddTargetEntity(entity, {
                options = opts,
                distance = distance,
            })
        end)

        return ok == true
    end,

    RemoveLocalEntity = function(entity, names)
        local target = getTarget()
        if not target or type(target.RemoveTargetEntity) ~= 'function' or not entity then
            return false
        end

        local ok = pcall(function()
            target:RemoveTargetEntity(entity, names)
        end)

        return ok == true
    end,

    AddModel = function(models, options)
        local target = getTarget()
        local opts, distance = normalizeOptions(options)
        if not target or type(target.AddTargetModel) ~= 'function' or not models or not opts then
            return false
        end

        local ok = pcall(function()
            target:AddTargetModel(normalizeModels(models), {
                options = opts,
                distance = distance,
            })
        end)

        return ok == true
    end,

    RemoveModel = function(models, names)
        local target = getTarget()
        if not target or type(target.RemoveTargetModel) ~= 'function' or not models then
            return false
        end

        local ok = pcall(function()
            target:RemoveTargetModel(normalizeModels(models), names)
        end)

        return ok == true
    end,

    AddBoxZone = function(name, coords, size, options)
        local target = getTarget()
        local pos = validCoords(coords)
        local opts, distance = normalizeOptions(options)
        local length, width, height = normalizeSize(size)
        if not target or type(target.AddBoxZone) ~= 'function' or type(name) ~= 'string' or not pos or not length or not opts then
            return false
        end

        local minZ = tonumber(size.minZ) or (pos.z - (height / 2.0))
        local maxZ = tonumber(size.maxZ) or (pos.z + (height / 2.0))

        local ok = pcall(function()
            target:AddBoxZone(name, pos, length, width, {
                name = name,
                heading = tonumber(options.heading or options.rotation) or 0.0,
                debugPoly = options.debug == true,
                minZ = minZ,
                maxZ = maxZ,
            }, {
                options = opts,
                distance = distance,
            })
        end)

        return ok == true
    end,

    AddSphereZone = function()
        return false
    end,

    RemoveZone = function(name)
        local target = getTarget()
        if not target or type(target.RemoveZone) ~= 'function' or not name then
            return false
        end

        local ok = pcall(function()
            target:RemoveZone(name)
        end)

        return ok == true
    end,
}

SGX.TargetAdapters.qb = SGX.TargetAdapters['qb-target']
