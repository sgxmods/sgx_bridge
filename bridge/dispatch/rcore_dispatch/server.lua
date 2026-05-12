if not SGX or not SGX.Config then return end
if SGX.Config.Dispatch ~= 'rcore' then return end

local Shared   = SGX.Shared
local Dispatch = {}

function Dispatch.Send(jobType, payload)
    if GetResourceState('rcore_dispatch') == 'missing' then
        Shared.Warn('rcore_dispatch selected but resource is missing.')
        return false
    end

    payload = payload or {}

    local coords = payload.coords or vector3(0.0, 0.0, 0.0)
    local jobs   = payload.jobs or jobType or { 'police' }
    local blip   = payload.blip or {}

    local data = {
        code             = payload.code or '10-35',
        default_priority = payload.priority or 'medium',
        coords           = coords,
        job              = jobs,
        text             = payload.message or payload.info or 'Unknown call',
        type             = payload.type or 'alerts',
        blip_time        = blip.time or 120000,
        blip = {
            sprite  = blip.sprite or 58,
            colour  = blip.color  or 3,
            scale   = blip.scale  or 1.0,
            text    = blip.text   or 'Dispatch Alert',
            flashes = blip.flash  or false,
            radius  = blip.radius or 0,
        }
    }

    TriggerEvent('rcore_dispatch:server:sendAlert', data)
    return true
end

SGX.Dispatch = Dispatch
Shared.DebugPrint('Dispatch bridge loaded: rcore_dispatch')
