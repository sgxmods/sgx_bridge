fx_version 'cerulean'
game 'gta5'

name 'sgx_bridge'
author 'SGX Mods'
description 'SGX Bridge | Unified framework, inventory, dispatch & notify layer for SGX resources'
version '1.2.0'
lua54 'yes'

shared_scripts {
    '@ox_lib/init.lua',     
    'config.lua',
    'core/shared.lua'
}

server_scripts {

    -- Framework bridges (server)
    'bridge/framework/qbx/server.lua',
    'bridge/framework/qbcore/server.lua',
    'bridge/framework/esx/server.lua',
    'bridge/framework/tmc/server.lua',
    'bridge/framework/standalone/server.lua',

    -- Inventory bridges (server)
    'bridge/inventory/ox_inventory/server.lua',
    'bridge/inventory/qb_inventory/server.lua',
    'bridge/inventory/ak47_inventory/server.lua',
    'bridge/inventory/codem_inventory/server.lua',
    'bridge/inventory/origen_inventory/server.lua',
    'bridge/inventory/standalone/server.lua',

    -- Dispatch bridges (server)
    'bridge/dispatch/ps_dispatch/server.lua',
    'bridge/dispatch/cd_dispatch/server.lua',
    'bridge/dispatch/quasar_dispatch/server.lua',
    'bridge/dispatch/rcore_dispatch/server.lua',  
    'bridge/dispatch/tk_dispatch/server.lua',
    'bridge/dispatch/none_server.lua',

    'exports/server.lua',
}

client_scripts {

    -- Framework bridges (client)
    'bridge/framework/qbx/client.lua',
    'bridge/framework/qbcore/client.lua',
    'bridge/framework/esx/client.lua',
    'bridge/framework/tmc/client.lua',
    'bridge/framework/standalone/client.lua',

    -- Notify bridge
    'bridge/notify/client.lua',

    -- Minigames bridge
    'bridge/minigames/client.lua',

    -- Target bridge
    'bridge/target/client/fallback.lua',
    'bridge/target/client/ox_target.lua',
    'bridge/target/client/qb_target.lua',
    'bridge/target/client/init.lua',

    -- Progress bridge
    'bridge/progress/client/fallback.lua',
    'bridge/progress/client/ox_lib.lua',
    'bridge/progress/client/qb.lua',
    'bridge/progress/client/tmc.lua',
    'bridge/progress/client/custom.lua',
    'bridge/progress/client/init.lua',

    'exports/client.lua',
}
