SGX = SGX or {}
SGX.ProgressAdapters = SGX.ProgressAdapters or {}

local function available()
    return GetResourceState('ox_lib') == 'started' and lib ~= nil
end

local function normalize(data)
    data = type(data) == 'table' and data or {}

    return {
        duration = tonumber(data.duration) or 1000,
        label = data.label or data.text or data.message or 'Working...',
        position = data.position,
        useWhileDead = data.useWhileDead == true,
        canCancel = data.canCancel ~= false,
        disable = data.disable or data.controlDisables,
        anim = data.anim or data.animation,
        prop = data.prop,
    }
end

SGX.ProgressAdapters.ox_lib = {
    available = available,

    ProgressBar = function(data)
        if not available() or type(lib.progressBar) ~= 'function' then
            return false
        end

        local ok, result = pcall(function()
            return lib.progressBar(normalize(data))
        end)

        return ok and result == true
    end,

    ProgressCircle = function(data)
        if not available() then
            return false
        end

        local payload = normalize(data)
        if type(lib.progressCircle) == 'function' then
            local ok, result = pcall(function()
                return lib.progressCircle(payload)
            end)

            return ok and result == true
        end

        if type(lib.progressBar) == 'function' then
            local ok, result = pcall(function()
                return lib.progressBar(payload)
            end)

            return ok and result == true
        end

        return false
    end,

    CancelProgress = function()
        if not available() or type(lib.cancelProgress) ~= 'function' then
            return false
        end

        local ok = pcall(function()
            lib.cancelProgress()
        end)

        return ok == true
    end,

    IsProgressActive = function()
        if not available() or type(lib.progressActive) ~= 'function' then
            return false
        end

        local ok, result = pcall(function()
            return lib.progressActive()
        end)

        return ok and result == true
    end,
}

SGX.ProgressAdapters.ox = SGX.ProgressAdapters.ox_lib
