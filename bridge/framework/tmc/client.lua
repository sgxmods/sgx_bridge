if not SGX or not SGX.Config then return end
if SGX.Config.Framework ~= 'tmc' then return end

local Shared = SGX.Shared
local FrameworkClient = {}

local TMC
local PLAYER_DATA = {}

local function core()
    if TMC then return TMC end

    local ok, obj = pcall(function()
        return exports.core:getCoreObject()
    end)

    if ok and obj then
        TMC = obj
    else
        Shared.Warn('TMC core export not found on client - TMC client bridge may fail.')
    end

    return TMC
end

CreateThread(function()
    local c = core()
    if c and c.Functions and c.Functions.GetPlayerData then
        PLAYER_DATA = c.Functions.GetPlayerData() or PLAYER_DATA
    end
end)

RegisterNetEvent('TMC:Client:OnPlayerLoaded', function()
    local c = core()
    if c and c.Functions and c.Functions.GetPlayerData then
        PLAYER_DATA = c.Functions.GetPlayerData() or PLAYER_DATA
    end
end)

-- if they have a job update event, you can wire it similarly when you know the exact name

function FrameworkClient.GetJob()
    local jobs = PLAYER_DATA.job
    local primary = jobs and jobs[1] or nil
    if not primary then return nil, nil end
    return primary.name, primary
end

SGX.FrameworkClient = FrameworkClient
Shared.DebugPrint('Framework bridge loaded: TMC (client)')
