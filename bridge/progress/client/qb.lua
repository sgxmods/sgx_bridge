SGX = SGX or {}
SGX.ProgressAdapters = SGX.ProgressAdapters or {}

local active = false

local function getProgressbar()
    if GetResourceState('progressbar') ~= 'started' then
        return nil
    end

    local ok, progress = pcall(function()
        return exports.progressbar
    end)

    if ok then return progress end
    return nil
end

local function normalize(data)
    data = type(data) == 'table' and data or {}
    local disable = data.disable or data.controlDisables or {}
    local anim = data.anim or data.animation or {}
    local prop = data.prop or {}

    return {
        name = data.name or 'sgx_bridge_progress',
        duration = tonumber(data.duration) or 1000,
        label = data.label or data.text or data.message or 'Working...',
        useWhileDead = data.useWhileDead == true,
        canCancel = data.canCancel ~= false,
        controlDisables = {
            disableMovement = disable.move == true or disable.movement == true,
            disableCarMovement = disable.car == true or disable.vehicle == true,
            disableMouse = disable.mouse == true,
            disableCombat = disable.combat == true,
        },
        animation = {
            animDict = anim.dict or anim.animDict,
            anim = anim.clip or anim.anim,
            flags = anim.flag or anim.flags,
            task = anim.scenario or anim.task,
        },
        prop = prop,
        propTwo = data.propTwo,
    }
end

local function run(data)
    local progress = getProgressbar()
    if not progress or type(progress.Progress) ~= 'function' then
        return false
    end

    local p = promise.new()
    active = true

    local ok = pcall(function()
        progress:Progress(normalize(data), function(cancelled)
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

SGX.ProgressAdapters.qb = {
    available = function()
        return getProgressbar() ~= nil
    end,

    ProgressBar = run,

    ProgressCircle = run,

    CancelProgress = function()
        local progress = getProgressbar()
        if not progress or type(progress.ProgressCancel) ~= 'function' then
            return false
        end

        local ok = pcall(function()
            progress:ProgressCancel()
        end)

        return ok == true
    end,

    IsProgressActive = function()
        return active == true
    end,
}

SGX.ProgressAdapters.progressbar = SGX.ProgressAdapters.qb
