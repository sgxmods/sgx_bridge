if not SGX or not SGX.Config then return end
if SGX.Config.Dispatch ~= 'ps' then return end

local Shared   = SGX.Shared
local Dispatch = {}
function Dispatch.Send(jobType, payload)
    if GetResourceState('ps-dispatch') == 'missing' then
        Shared.Warn('ps-dispatch selected but resource is missing.')
        return false
    end

    payload = payload or {}

    local coords = payload.coords or vector3(0.0, 0.0, 0.0)

    local jobs
    if type(payload.jobs) == 'table' then
        jobs = payload.jobs
    elseif type(jobType) == 'table' then
        jobs = jobType
    elseif type(jobType) == 'string' then
        jobs = { jobType }
    else
        jobs = { 'police' } 
    end

    local blip = payload.blip or {}

    local alert = {
        radius = blip.radius or 0,
        sprite = blip.sprite or 1,
        color  = blip.color  or 1,
        scale  = blip.scale  or 0.5,
        length = blip.length or 2,
        sound  = blip.sound  or 'Lose_1st',
        sound2 = blip.sound2 or 'GTAO_FM_Events_Soundset',
        flash  = blip.flash  or false,
    }

    local data = {
        jobs     = jobs,
        message  = payload.message or payload.title or 'SGX Alert',
        codeName = payload.codeName or 'sgx_custom',
        code     = payload.code or '10-90',
        icon     = payload.icon or 'fas fa-question',
        priority = payload.priority or 2,
        coords   = coords,

        alert    = alert,     
        blip     = alert,      
    }

    TriggerEvent('ps-dispatch:server:notify', data)
    return true
end

SGX.Dispatch = Dispatch
Shared.DebugPrint('Dispatch bridge loaded: ps-dispatch')
