fx_version 'cerulean'
game 'gta5'

author 'UnixLib (ESX-Legacy port by King/Mistextreme)'
version '1.1.0'
description 'Unix-Winch - Vehicle Winch System (ESX-Legacy + ox_lib, sem unix_lib)'

lua54 'yes'

dependencies {
    'ox_lib',
    'es_extended',
}

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
}

client_scripts {
    'client/**/*.lua',
}

server_scripts {
    'server/**/*.lua',
}

files {
    'locales/*.json',
}
