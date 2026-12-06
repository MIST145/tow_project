fx_version 'cerulean'
game 'gta5'

author 'Eviate (merged)'
description 'Flatbed + Tow Rope in a single resource'
version '1.2.0'

lua54 'yes'

-- files {
-- 	'stream/flatbed.ytyp',
-- }

-- data_file 'DLC_ITYP_REQUEST' 'stream/flatbed.ytyp'

shared_scripts {
	'@ox_lib/init.lua',
	'config.lua',
	'config.js',
}

client_scripts {
	'flatbed/client/cl_*.lua',
	'flatbed/bridge/cl_bridge.lua',
	'towrope/client/cl_*.js',
}

server_scripts {
	'flatbed/server/sv_*.lua',
	'towrope/sv_main.js',
}

dependency 'ox_lib'
