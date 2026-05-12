if not SGX or not SGX.Config then return end
if SGX.Config.Dispatch ~= 'none' then return end

local Shared = SGX.Shared
local Dispatch = {}

function Dispatch.Send(jobType, payload)
    Shared.DebugPrint('Dispatch disabled (Config.Dispatch = "none")')
    return false
end

SGX.Dispatch = Dispatch
Shared.DebugPrint('Dispatch bridge loaded: none')
