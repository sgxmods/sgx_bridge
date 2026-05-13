SGX = SGX or {}
SGX.ProgressAdapters = SGX.ProgressAdapters or {}

SGX.ProgressAdapters.custom = {
    available = function()
        return type(SGX.CustomProgress) == 'table'
    end,

    ProgressBar = function(data)
        if SGX.CustomProgress and type(SGX.CustomProgress.ProgressBar) == 'function' then
            local ok, result = pcall(SGX.CustomProgress.ProgressBar, data)
            return ok and result == true
        end
        return false
    end,

    ProgressCircle = function(data)
        if SGX.CustomProgress and type(SGX.CustomProgress.ProgressCircle) == 'function' then
            local ok, result = pcall(SGX.CustomProgress.ProgressCircle, data)
            return ok and result == true
        end
        if SGX.CustomProgress and type(SGX.CustomProgress.ProgressBar) == 'function' then
            local ok, result = pcall(SGX.CustomProgress.ProgressBar, data)
            return ok and result == true
        end
        return false
    end,

    CancelProgress = function()
        if SGX.CustomProgress and type(SGX.CustomProgress.CancelProgress) == 'function' then
            local ok, result = pcall(SGX.CustomProgress.CancelProgress)
            return ok and result == true
        end
        return false
    end,

    IsProgressActive = function()
        if SGX.CustomProgress and type(SGX.CustomProgress.IsProgressActive) == 'function' then
            local ok, result = pcall(SGX.CustomProgress.IsProgressActive)
            return ok and result == true
        end
        return false
    end,
}
