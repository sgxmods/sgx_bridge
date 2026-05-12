SGX = SGX or {}
SGX.Config = SGX.Config or {}

local RES_NAME = GetCurrentResourceName()

local Shared = {}

---@param ... any
function Shared.DebugPrint(...)
    if not SGX.Config.Debug then return end

    local args = { ... }
    for i = 1, #args do
        args[i] = tostring(args[i])
    end

    print(('[%s][DEBUG] %s'):format(RES_NAME, table.concat(args, ' ')))
end

---@param msg any
function Shared.Warn(msg)
    print(('[%s][WARN] %s'):format(RES_NAME, tostring(msg)))
end

---@param msg any
function Shared.Error(msg)
    print(('[%s][ERROR] %s'):format(RES_NAME, tostring(msg)))
end

SGX.Shared = Shared

AddEventHandler('onResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    print(('[%s] v1.0.0 loaded successfully.'):format(res))
end)