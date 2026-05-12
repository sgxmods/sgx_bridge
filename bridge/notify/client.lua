if not SGX or not SGX.Config then return end

local Shared = SGX.Shared
local Notify = {}

local __lastNotify = {}

local function __notifyKey(message, ntype)
    message = tostring(message or '')
    ntype = tostring(ntype or 'info')
    message = message:gsub('~.-~', ''):gsub('%s+', ' '):lower()
    return ntype .. '|' .. message
end

local function normaliseType(ntype)
    ntype = ntype or 'info'

    if ntype == 'warning' then
        return 'warning'
    elseif ntype == 'error' or ntype == 'danger' or ntype == 'fail' then
        return 'error'
    elseif ntype == 'success' or ntype == 'ok' then
        return 'success'
    end

    return ntype
end

function Notify.Send(src, message, ntype)
    local backend = SGX.Config.Notify or 'ox'
    ntype = normaliseType(ntype)

    local now = GetGameTimer()
    local key = __notifyKey(message, ntype)
    local last = __lastNotify[key]
    if last and (now - last) < 900 then
        return
    end
    __lastNotify[key] = now

    -- 1) Framework-based notify (optional hook)
    if backend == 'framework' and Notify.Framework and Notify.Framework(message, ntype) then
        return
    end

    -- 2) codem-notification
    if backend == 'codem-notification' then
        TriggerEvent('codem-notification:Create', message, ntype, nil, 4000)
        return
    end

    -- 3) okokNotify
    if backend == 'okokNotify' then
        local ok, exp = pcall(function()
            return exports['okokNotify']
        end)

        if ok and exp and exp.Alert then
            exp:Alert('Notification', message, 4000, ntype, false)
            return
        end
        Shared.Warn('okokNotify selected but export missing, falling back.')
    end

    -- 4) mythic_notify
    if backend == 'mythic' then
        local ok, exp = pcall(function()
            return exports['mythic_notify']
        end)

        if ok and exp and exp.DoHudText then
            exp:DoHudText(ntype, message)
            return
        end
        Shared.Warn('mythic_notify selected but export missing, falling back.')
    end

    -- 5) 17mov HUD
    if backend == '17mov' then
        local ok, exp = pcall(function()
            return exports['17mov_Hud']
        end)

        if ok and exp and exp.ShowNotification then
            exp:ShowNotification(message, ntype)
            return
        end
        Shared.Warn('17mov_Hud selected but export missing, falling back.')
    end

    -- 6) ox_lib notify (your current stack)
    if backend == 'ox' then
        if lib and lib.notify then
            lib.notify({
                description = message,
                type = ntype,
                duration = 4000,
            })
            return
        end
        Shared.Warn('ox_lib notify selected but lib.notify missing, falling back.')
    end

    -- 7) Chat fallback
    if backend == 'chat' then
        TriggerEvent('chat:addMessage', {
            args = { ('[NOTIFY] %s'):format(message) }
        })
        return
    end

    -- 8) Final fallback - GTA help text
    if ntype == 'error' then
        message = '~r~' .. message
    elseif ntype == 'warning' then
        message = '~y~' .. message
    elseif ntype == 'success' then
        message = '~g~' .. message
    end

    SetTextComponentFormat("STRING")
    AddTextComponentString(message)
    EndTextCommandDisplayHelp(0, false, false, 4000)
end

RegisterNetEvent('sgx_bridge:client:notify', function(message, ntype)
    Notify.Send(nil, message, ntype or 'info')
end)

SGX.Notify = Notify
Shared.DebugPrint('Notify bridge loaded: SGX multi-backend notify')
