SGX = SGX or {}
SGX.ProgressAdapters = SGX.ProgressAdapters or {}

local active = false

local function getTmc()
    if GetResourceState('tmc') ~= 'started' and GetResourceState('TMC') ~= 'started' then
        return nil
    end

    local ok, core = pcall(function()
        return exports['tmc']:getCoreObject()
    end)

    if ok and core then return core end

    ok, core = pcall(function()
        return exports['TMC']:getCoreObject()
    end)

    if ok then return core end
    return nil
end

local function normalize(data)
    data = type(data) == 'table' and data or {}
    return {
        label = data.label or data.text or data.message or 'Working...',
        duration = tonumber(data.duration) or 1000,
        canCancel = data.canCancel ~= false,
        disable = data.disable,
        anim = data.anim or data.animation,
        prop = data.prop,
    }
end

local function run(data)
    local core = getTmc()
    local progress = core and (core.Functions or core.Functions or core)
    local fn = progress and (progress.ProgressBar or progress.Progress or progress.StartProgress)

    if type(fn) ~= 'function' then
        return false
    end

    local p = promise.new()
    active = true

    local ok = pcall(function()
        fn(normalize(data), function(cancelled)
            active = false
            p:resolve(cancelled ~= true)
        end)
    end)

    if not ok then
        active = false
        return false
    end

    return Citizen.Await(p) == true
end

SGX.ProgressAdapters.tmc = {
    available = function()
        return getTmc() ~= nil
    end,

    ProgressBar = run,

    ProgressCircle = run,

    CancelProgress = function()
        return false
    end,

    IsProgressActive = function()
        return active == true
    end,
}
