SGX = SGX or {}
SGX.ProgressAdapters = SGX.ProgressAdapters or {}

SGX.ProgressAdapters.fallback = {
    available = function()
        return true
    end,

    ProgressBar = function()
        return false
    end,

    ProgressCircle = function()
        return false
    end,

    CancelProgress = function()
        return false
    end,

    IsProgressActive = function()
        return false
    end,
}

SGX.ProgressAdapters.none = {
    available = function()
        return true
    end,

    ProgressBar = function(data)
        local duration = tonumber(data and data.duration) or 0
        if duration > 0 then
            Wait(duration)
        end
        return true
    end,

    ProgressCircle = function(data)
        return SGX.ProgressAdapters.none.ProgressBar(data)
    end,

    CancelProgress = function()
        return false
    end,

    IsProgressActive = function()
        return false
    end,
}
