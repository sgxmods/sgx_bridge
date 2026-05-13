SGX = SGX or {}
SGX.TargetAdapters = SGX.TargetAdapters or {}

SGX.TargetAdapters.fallback = {
    available = function()
        return true
    end,

    AddLocalEntity = function()
        return false
    end,

    RemoveLocalEntity = function()
        return false
    end,

    AddModel = function()
        return false
    end,

    RemoveModel = function()
        return false
    end,

    AddBoxZone = function()
        return false
    end,

    AddSphereZone = function()
        return false
    end,

    RemoveZone = function()
        return false
    end,
}
