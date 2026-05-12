if not SGX or not SGX.Config then return end
if SGX.Config.Framework ~= 'standalone' then return end

local Shared = SGX.Shared
local FrameworkClient = {}

function FrameworkClient.GetJob()
    return nil, nil
end

SGX.FrameworkClient = FrameworkClient
Shared.DebugPrint('Framework bridge loaded: Standalone (client)')
