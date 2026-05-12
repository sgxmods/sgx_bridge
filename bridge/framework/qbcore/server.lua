if not SGX or not SGX.Config then return end
if SGX.Config.Framework ~= 'qbcore' then return end

local Shared = SGX.Shared
local Framework = {}

local QBCore = nil

local function core()
    if QBCore then return QBCore end

    local ok, obj = pcall(function()
        return exports['qb-core']:GetCoreObject()
    end)

    if not ok or not obj then
        Shared.Warn('qb-core not found – QBCore framework bridge may fail.')
        return nil
    end

    QBCore = obj
    return QBCore
end

---@param src number
---@return table|nil
function Framework.GetPlayer(src)
    local c = core()
    if not c then return nil end
    return c.Functions.GetPlayer(src)
end

---@param src number
---@return string|nil
function Framework.GetIdentifier(src)
    local player = Framework.GetPlayer(src)
    if not player or not player.PlayerData then return nil end
    return player.PlayerData.citizenid
end

---@param src number
---@return string|nil, table|nil
function Framework.GetJob(src)
    local player = Framework.GetPlayer(src)
    if not player or not player.PlayerData or not player.PlayerData.job then
        return nil, nil
    end

    local job = player.PlayerData.job
    return job.name, job
end

function Framework.HasJob(src, jobName)
    local name = Framework.GetJob(src)
    return name == jobName
end

---@param src number
---@param amount number
---@return boolean
function Framework.CanAfford(src, amount)
    local player = Framework.GetPlayer(src)
    if not player or not player.Functions or not player.Functions.GetMoney then
        return false
    end

    local cash = player.Functions.GetMoney('cash') or 0
    if cash >= amount then return true end

    local bank = player.Functions.GetMoney('bank') or 0
    if bank >= amount then return true end

    return false
end

---@param src number
---@param account string|nil
---@param amount number
---@param reason string|nil
---@return boolean
function Framework.AddMoney(src, account, amount, reason)
    local player = Framework.GetPlayer(src)
    if not player or not player.Functions or not player.Functions.AddMoney then
        return false
    end

    account = account or 'cash'
    return player.Functions.AddMoney(account, amount, reason or 'sgx_bridge') == true
end

---@param src number
---@param account string|nil
---@param amount number
---@param reason string|nil
---@return boolean
function Framework.RemoveMoney(src, account, amount, reason)
    local player = Framework.GetPlayer(src)
    if not player or not player.Functions or not player.Functions.RemoveMoney or not player.Functions.GetMoney then
        return false
    end

    reason = reason or 'sgx_bridge'

    if account then
        return player.Functions.RemoveMoney(account, amount, reason) == true
    end

    local cash = player.Functions.GetMoney('cash') or 0
    if cash >= amount then
        return player.Functions.RemoveMoney('cash', amount, reason) == true
    end

    local bank = player.Functions.GetMoney('bank') or 0
    if bank >= amount then
        return player.Functions.RemoveMoney('bank', amount, reason) == true
    end

    return false
end

SGX.Framework = Framework
Shared.DebugPrint('Framework bridge loaded: QBCore (server)')
