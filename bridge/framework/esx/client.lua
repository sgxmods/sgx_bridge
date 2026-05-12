if not SGX or not SGX.Config then return end
if SGX.Config.Framework ~= 'esx' and SGX.Config.Framework ~= 'es_extended' then return end

local Shared = SGX.Shared
local FrameworkClient = {}

local ESX
local PLAYER_DATA = {}

local function getESX()
    if ESX then return ESX end

    local ok, obj = pcall(function()
        return exports['es_extended']:getSharedObject()
    end)

    if ok and obj then
        ESX = obj
    else
        TriggerEvent('esx:getSharedObject', function(o)
            ESX = o
        end)
    end

    if not ESX then
        Shared.Warn('es_extended not found on client – ESX client bridge may fail.')
    end

    return ESX
end

CreateThread(function()
    local esx = getESX()
    if esx and esx.GetPlayerData then
        PLAYER_DATA = esx.GetPlayerData() or PLAYER_DATA
    end
end)

RegisterNetEvent('esx:playerLoaded', function(xPlayer)
    PLAYER_DATA = xPlayer or PLAYER_DATA
end)

RegisterNetEvent('esx:setJob', function(job)
    PLAYER_DATA.job = job
end)

function FrameworkClient.GetJob()
    local job = PLAYER_DATA.job
    if not job then return nil, nil end
    return job.name, job
end

SGX.FrameworkClient = FrameworkClient
Shared.DebugPrint('Framework bridge loaded: ESX (client)')
