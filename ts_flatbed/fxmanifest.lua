fx_version 'cerulean'
game 'gta5'
author 'TroyScripts'
description 'Vaste laadbak met oprijplaten, geleide lier en voertuigtransport'
version '1.0.3'
config_version '1.1.2'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'shared/config_version.lua',
    'shared/math.lua',
    'shared/bridge.lua'
}
client_scripts { 'client/main.lua', 'client/wheellift.lua', 'client/passengers.lua' }
server_scripts { 'server/main.lua', 'server/update_check.lua' }
dependencies { 'ts_bridge', 'ox_lib', 'ox_target', '/onesync' }
escrow_ignore {
    'config/config.lua',
    'config/webhook_config.lua'
}
escrow_ignore {
    'config.lua',
}

dependency '/assetpacks'