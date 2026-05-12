if not SGX or not SGX.Config then return end
if SGX.Config.Dispatch ~= 'tk' and SGX.Config.Dispatch ~= 'tk_dispatch' then return end

local Shared   = SGX.Shared
local Dispatch = {}

local function tk()
    local ok, exp = pcall(function()
        return exports['tk_dispatch']
    end)
    if not ok or not exp then
        Shared.Warn('tk_dispatch export not found – tk dispatch bridge may fail.')
        return nil
    end
    return exp
end

function Dispatch.Send(jobType, payload)
    payload = payload or {}

    local exp = tk()
    if not exp then return false end

    local coords = payload.coords or vector3(0.0, 0.0, 0.0)
    local jobs   = payload.jobs or jobType or { 'police' }
    local blip   = payload.blip or {}

    local gender, location
    local ok, pData = pcall(function()
        return exp:getPlayerData()
    end)
    if ok and pData then
        gender   = pData.gender
        location = pData.location
    end

    local message = payload.message
        or payload.description
        or ('A ' .. (gender or 'person') .. ' at ' .. (location or 'unknown location'))

    local callData = {
        title       = payload.title    or 'Dispatch Alert',
        code        = payload.code     or '10-35',
        priority    = payload.priority or 'Priority 2',
        message     = message,
        coords      = coords,
        coordsOffset= payload.coordsOffset or 20,
        removeTime  = payload.removeTime  or (1000 * 60 * 10),
        showTime    = payload.showTime    or 10000,
        blip = {
            color  = blip.color  or 3,
            sprite = blip.sprite or 58,
            scale  = blip.scale  or 1.0,
            radius = blip.radius or 0.0,
        },
        jobs = jobs,
    }

    local ok2, err = pcall(function()
        exp:addCall(callData)
    end)

    if not ok2 then
        Shared.Warn(('tk_dispatch:addCall failed: %s'):format(err or 'unknown'))
        return false
    end

    return true
end

SGX.Dispatch = Dispatch
Shared.DebugPrint('Dispatch bridge loaded: tk_dispatch')
