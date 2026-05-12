if not SGX or not SGX.Config then return end
if SGX.Config.Framework ~= 'tmc' then return end

local Shared = SGX.Shared
local Framework = {}

local TMC = nil

local function core()
    if TMC then return TMC end

    local ok, obj = pcall(function()
        return exports.core:getCoreObject()
    end)

    if not ok or not obj then
        Shared.Warn('TMC core export not found - TMC framework bridge may fail.')
        return nil
    end

    TMC = obj
    return TMC
end

function Framework.GetPlayer(src)
    local c = core()
    if not c then return nil end
    return c.Functions.GetPlayer(src)
end

function Framework.GetIdentifier(src)
    local xPlayer = Framework.GetPlayer(src)
    return xPlayer and xPlayer.PlayerData and xPlayer.PlayerData.citizenid or nil
end

function Framework.GetJob(src)
    local xPlayer = Framework.GetPlayer(src)
    if not xPlayer or not xPlayer.PlayerData or not xPlayer.PlayerData.job then
        return nil, nil
    end

    local jobs = xPlayer.PlayerData.job
    local primary = jobs and jobs[1] or nil
    if not primary then return nil, nil end

    return primary.name, primary
end

function Framework.HasJob(src, jobName)
    local name = Framework.GetJob(src)
    return name == jobName
end

function Framework.CanAfford(src, amount)
    local xPlayer = Framework.GetPlayer(src)
    if not xPlayer or not xPlayer.Functions or not xPlayer.Functions.GetMoney then
        return false
    end

    if (xPlayer.Functions.GetMoney('cash') or 0) >= amount then
        return true
    end

    if (xPlayer.Functions.GetMoney('bank') or 0) >= amount then
        return true
    end

    return false
end

function Framework.AddMoney(src, account, amount, reason)
    local xPlayer = Framework.GetPlayer(src)
    if not xPlayer or not xPlayer.Functions or not xPlayer.Functions.AddMoney then
        return false
    end

    account = account or 'cash'
    xPlayer.Functions.AddMoney(account, amount, reason or 'sgx_bridge')
    return true
end

function Framework.RemoveMoney(src, account, amount, reason)
    local xPlayer = Framework.GetPlayer(src)
    if not xPlayer or not xPlayer.Functions or not xPlayer.Functions.RemoveMoney or not xPlayer.Functions.GetMoney then
        return false
    end

    reason = reason or 'sgx_bridge'

    if account then
        xPlayer.Functions.RemoveMoney(account, amount, reason)
        return true
    end

    if (xPlayer.Functions.GetMoney('cash') or 0) >= amount then
        xPlayer.Functions.RemoveMoney('cash', amount, reason)
        return true
    end

    if (xPlayer.Functions.GetMoney('bank') or 0) >= amount then
        xPlayer.Functions.RemoveMoney('bank', amount, reason)
        return true
    end

    return false
end

SGX.Framework = Framework
Shared.DebugPrint('Framework bridge loaded: TMC (server)')
