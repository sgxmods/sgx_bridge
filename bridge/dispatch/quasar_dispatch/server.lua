if not SGX or not SGX.Config then return end
if SGX.Config.Dispatch ~= 'qs' and SGX.Config.Dispatch ~= 'quasar' then return end

local Shared   = SGX.Shared
local Dispatch = {}

-- @param jobType string|table  e.g. 'police' or { 'police', 'ambulance' }
-- @param payload table         { coords, code, message, blip = { sprite, scale, color, flash, text, time } }
function Dispatch.Send(jobType, payload)
    if GetResourceState('qs-dispatch') == 'missing' then
        Shared.Warn('qs-dispatch selected but resource is missing.')
        return false
    end

    payload = payload or {}

    local coords = payload.coords or vector3(0.0, 0.0, 0.0)
    local jobs   = payload.jobs or jobType or { 'police' }

    local blip = payload.blip or {}

    local data = {
        job          = jobs,
        callLocation = coords,
        callCode     = payload.code or '10-35',
        message      = payload.message or payload.info or 'Unknown call',
        blip = {
            sprite  = blip.sprite or 58,
            scale   = blip.scale  or 1.0,
            colour  = blip.color  or 3,
            flashes = blip.flash  or false,
            text    = blip.text   or 'Dispatch Alert',
            time    = blip.time   or 120000,
        },
    }

    TriggerEvent('qs-dispatch:server:CreateDispatchCall', data)
    return true
end

SGX.Dispatch = Dispatch
Shared.DebugPrint('Dispatch bridge loaded: qs-dispatch')
