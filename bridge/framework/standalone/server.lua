if not SGX or not SGX.Config then return end
if SGX.Config.Framework ~= 'standalone' then return end

local Shared = SGX.Shared
local Framework = {}

function Framework.GetPlayer(src)
    return { source = src }
end

function Framework.GetIdentifier(src)
    return ('standalone:%d'):format(src)
end

function Framework.GetJob(src)
    return nil, nil
end

function Framework.HasJob(src, jobName)
    return false
end

function Framework.CanAfford(src, amount)
    Shared.DebugPrint(('Standalone.CanAfford(%s, %s) – always true in stub'):format(src, amount))
    return false
end

function Framework.AddMoney(src, account, amount, reason)
    Shared.DebugPrint(('Standalone.AddMoney(%s, %s, %s, %s)'):format(src, account or 'cash', amount, reason or ''))
    return false
end

function Framework.RemoveMoney(src, account, amount, reason)
    Shared.DebugPrint(('Standalone.RemoveMoney(%s, %s, %s, %s)'):format(src, account or 'cash', amount, reason or ''))
    return false
end

SGX.Framework = Framework
Shared.DebugPrint('Framework bridge loaded: Standalone (server)')
