SGX = SGX or {}
SGX.Bridge = SGX.Bridge or {}
SGX.Bridge.Minigames = SGX.Bridge.Minigames or {}

function SGX.Bridge.Minigames.SkillCheck(data)
    if GetResourceState('sgx_minigames') == 'started' then
        return exports.sgx_minigames:SkillCheck(data)
    end

    print('[sgx_bridge] sgx_minigames is not started, SkillCheck returning false')
    return false
end