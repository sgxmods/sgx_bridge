if not SGX or not SGX.Config then return end
if SGX.Config.Framework ~= 'qbcore' then return end

local Shared = SGX.Shared
local FrameworkClient = {}

local QBCore = nil

local function core()
    if QBCore then return QBCore end

    local ok, obj = pcall(function()
        return exports['qb-core']:GetCoreObject()
    end)

    if not ok or not obj then
        Shared.Warn('qb-core not found on client – QBCore client bridge may fail.')
        return nil
    end

    QBCore = obj
    return QBCore
end

local PLAYER_DATA = {
    job = nil,
}

local function refreshPlayerData()
    local c = core()
    if not c or not c.Functions or not c.Functions.GetPlayerData then return end
    PLAYER_DATA = c.Functions.GetPlayerData() or PLAYER_DATA
end

CreateThread(function()
    refreshPlayerData()
end)

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    refreshPlayerData()
end)

RegisterNetEvent('QBCore:Client:OnJobUpdate', function(job)
    PLAYER_DATA.job = job
end)

---@return string|nil, table|nil
function FrameworkClient.GetJob()
    local job = PLAYER_DATA.job
    if not job then return nil, nil end
    return job.name, job
end

SGX.FrameworkClient = FrameworkClient
Shared.DebugPrint('Framework bridge loaded: QBCore (client)')
