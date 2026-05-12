if not SGX or not SGX.Config then return end
if SGX.Config.Dispatch ~= 'cd' then return end

local Shared = SGX.Shared
local Dispatch = {}

function Dispatch.Send(jobType, payload)
    if GetResourceState('cd_dispatch') == 'missing' then
        Shared.Warn('cd_dispatch selected but resource is missing.')
        return false
    end

    payload = payload or {}
    local coords = payload.coords or vector3(0.0, 0.0, 0.0)
    local jobs = payload.jobs or jobType or { 'police' }
    if type(jobs) == 'string' then jobs = { jobs } end

    TriggerEvent('cd_dispatch:AddNotification', {
        job_table = jobs,
        coords    = coords,
        title     = payload.title or (payload.code or 'Dispatch Call'),
        message   = payload.message or payload.info or '',
        flash     = payload.flash ~= false,
        sound     = payload.sound or 1,
        blip      = {
            sprite  = payload.blip and payload.blip.sprite or 431,
            scale   = payload.blip and payload.blip.scale or 1.2,
            colour  = payload.blip and (payload.blip.color or payload.blip.colour) or 3,
            flashes = payload.blip and payload.blip.flash or true,
            text    = payload.blip and payload.blip.text or payload.title or 'Call',
            time    = payload.blip and payload.blip.time or 5,
            radius  = payload.blip and payload.blip.radius or 0,
        }
    })
    return true
end

SGX.Dispatch = Dispatch
Shared.DebugPrint('Dispatch bridge loaded: cd_dispatch')
