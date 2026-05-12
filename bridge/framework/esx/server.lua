if not SGX or not SGX.Config then return end
if SGX.Config.Framework ~= 'esx' and SGX.Config.Framework ~= 'es_extended' then return end

local Shared = SGX.Shared
local Framework = {}

local ESX

local function getESX()
    if ESX then return ESX end

    local ok, obj = pcall(function()
        return exports['es_extended']:getSharedObject()
    end)

    if ok and obj then
        ESX = obj
        return ESX
    end

    TriggerEvent('esx:getSharedObject', function(obj)
        ESX = obj
    end)

    if not ESX then
        Shared.Warn('es_extended not found – ESX framework bridge may fail.')
    end

    return ESX
end

function Framework.GetPlayer(src)
    local esx = getESX()
    if not esx then return nil end
    return esx.GetPlayerFromId(src)
end

function Framework.GetIdentifier(src)
    local xPlayer = Framework.GetPlayer(src)
    return xPlayer and xPlayer.identifier or nil
end

function Framework.GetJob(src)
    local xPlayer = Framework.GetPlayer(src)
    if not xPlayer or not xPlayer.job then
        return nil, nil
    end

    local job = xPlayer.job
    return job.name, job
end

function Framework.HasJob(src, jobName)
    local name = Framework.GetJob(src)
    return name == jobName
end

function Framework.CanAfford(src, amount)
    local xPlayer = Framework.GetPlayer(src)
    if not xPlayer or not xPlayer.getAccount then
        return false
    end

    local cashAcc = xPlayer.getAccount('money')
    if cashAcc and (cashAcc.money or 0) >= amount then
        return true
    end

    local bankAcc = xPlayer.getAccount('bank')
    if bankAcc and (bankAcc.money or 0) >= amount then
        return true
    end

    return false
end

function Framework.AddMoney(src, account, amount, reason)
    local xPlayer = Framework.GetPlayer(src)
    if not xPlayer or not xPlayer.addAccountMoney then
        return false
    end

    account = account or 'money'
    xPlayer.addAccountMoney(account, amount, reason or 'sgx_bridge')
    return true
end

function Framework.RemoveMoney(src, account, amount, reason)
    local xPlayer = Framework.GetPlayer(src)
    if not xPlayer or not xPlayer.removeAccountMoney or not xPlayer.getAccount then
        return false
    end

    reason = reason or 'sgx_bridge'

    if account then
        xPlayer.removeAccountMoney(account, amount, reason)
        return true
    end

    local cashAcc = xPlayer.getAccount('money')
    if cashAcc and (cashAcc.money or 0) >= amount then
        xPlayer.removeAccountMoney('money', amount, reason)
        return true
    end

    local bankAcc = xPlayer.getAccount('bank')
    if bankAcc and (bankAcc.money or 0) >= amount then
        xPlayer.removeAccountMoney('bank', amount, reason)
        return true
    end

    return false
end

SGX.Framework = Framework
Shared.DebugPrint('Framework bridge loaded: ESX (server)')
