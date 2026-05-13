SGX = SGX or {}
SGX.Config = SGX.Config or {}
SGX.ProgressAdapters = SGX.ProgressAdapters or {}

local Shared = SGX.Shared or {}

local function debugPrint(...)
    if Shared.DebugPrint then
        Shared.DebugPrint(...)
    end
end

local function configuredBackend()
    local backend = SGX.Config.Progress

    if backend == nil or backend == '' then
        if GetResourceState('ox_lib') == 'started' then
            backend = 'ox_lib'
        else
            backend = 'fallback'
        end
    end

    backend = tostring(backend)
    if backend == 'ox' then backend = 'ox_lib' end

    return backend
end

local function selectedAdapter()
    local backend = configuredBackend()
    local adapter = SGX.ProgressAdapters[backend]

    if adapter and adapter.available and adapter.available() then
        return backend, adapter
    end

    if backend ~= 'fallback' then
        debugPrint('Progress backend unavailable:', backend)
    end

    return 'fallback', SGX.ProgressAdapters.fallback
end

SGX.Progress = {
    ProgressBar = function(data)
        local backend, adapter = selectedAdapter()
        debugPrint('ProgressBar via', backend)
        return adapter.ProgressBar(data or {}) == true
    end,

    ProgressCircle = function(data)
        local backend, adapter = selectedAdapter()
        debugPrint('ProgressCircle via', backend)
        return adapter.ProgressCircle(data or {}) == true
    end,

    CancelProgress = function()
        local backend, adapter = selectedAdapter()
        debugPrint('CancelProgress via', backend)
        return adapter.CancelProgress() == true
    end,

    IsProgressActive = function()
        local backend, adapter = selectedAdapter()
        return adapter.IsProgressActive() == true
    end,
}
