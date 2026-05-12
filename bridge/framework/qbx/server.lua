if not SGX or not SGX.Config then return end
if SGX.Config.Framework ~= 'qbx' and SGX.Config.Framework ~= 'qbox' then return end

local Shared = SGX.Shared
local Framework = {}

local function core()
    local ok, c = pcall(function()
        return exports.qbx_core
    end)
    if not ok or not c then
        Shared.Warn('qbx_core export not found – QBOX/QBX framework bridge may fail.')
        return nil
    end
    return c
end

function Framework.GetPlayer(src)
    local c = core()
    if not c then return nil end
    return c:GetPlayer(src)
end

function Framework.GetIdentifier(src)
    local xPlayer = Framework.GetPlayer(src)
    if not xPlayer or not xPlayer.PlayerData then return nil end
    return xPlayer.PlayerData.citizenid
end

function Framework.GetJob(src)
    local xPlayer = Framework.GetPlayer(src)
    if not xPlayer or not xPlayer.PlayerData or not xPlayer.PlayerData.job then
        return nil, nil
    end

    local job = xPlayer.PlayerData.job
    return job.name, job
end

function Framework.HasJob(src, jobName)
    local name = Framework.GetJob(src)
    return name == jobName
end

function Framework.CanAfford(src, amount)
    local c = core()
    if not c then return false end

    local cash = c:GetMoney(src, 'cash') or 0
    if cash >= amount then return true end

    local bank = c:GetMoney(src, 'bank') or 0
    if bank >= amount then return true end

    return false
end

function Framework.AddMoney(src, account, amount, reason)
    local xPlayer = Framework.GetPlayer(src)
    if not xPlayer or not xPlayer.Functions or not xPlayer.Functions.AddMoney then
        return false
    end

    account = account or 'cash'
    return xPlayer.Functions.AddMoney(account, amount, reason or 'sgx_bridge')
end

function Framework.RemoveMoney(src, account, amount, reason)
    local c = core()
    if not c then return false end

    reason = reason or 'sgx_bridge'

    if account then
        c:RemoveMoney(src, account, amount, reason)
        return true
    end

    local cash = c:GetMoney(src, 'cash') or 0
    if cash >= amount then
        c:RemoveMoney(src, 'cash', amount, reason)
        return true
    end

    local bank = c:GetMoney(src, 'bank') or 0
    if bank >= amount then
        c:RemoveMoney(src, 'bank', amount, reason)
        return true
    end

    return false
end

SGX.Framework = Framework
Shared.DebugPrint('Framework bridge loaded: QBOX / QBX (server)')