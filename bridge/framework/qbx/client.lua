if not SGX or not SGX.Config then return end
if SGX.Config.Framework ~= 'qbx' and SGX.Config.Framework ~= 'qbox' then
    return
end

local Shared          = SGX.Shared
local FrameworkClient = {}

local okRequire, requireErr = pcall(function()
    require('@qbx_core.modules.playerdata')
end)

if not okRequire and Shared and Shared.Warn then
    Shared.Warn(('qbx playerdata module unavailable on client: %s'):format(tostring(requireErr)))
end

local PLAYER_DATA = (QBX and QBX.PlayerData) or {
    job = nil,
}

local function refreshPlayerData()
    PLAYER_DATA = (QBX and QBX.PlayerData) or PLAYER_DATA
end

CreateThread(function()
    refreshPlayerData()
end)

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    refreshPlayerData()
end)

RegisterNetEvent('QBCore:Client:OnJobUpdate', function(jobData)
    PLAYER_DATA.job = jobData
end)

function FrameworkClient.GetJob()
    local job = PLAYER_DATA and PLAYER_DATA.job or nil
    if not job then return nil, nil end
    return job.name, job
end

SGX.FrameworkClient = FrameworkClient

if Shared and Shared.DebugPrint then
    Shared.DebugPrint('Framework bridge loaded: QBOX/QBX (client)')
end
