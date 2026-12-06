fx_version "cerulean"
game "gta5"
lua54 "yes"

author "Proky"
description "Be able to move a bed from a truck"

files {
	"locales/*.json"
}

shared_scripts {
	"@ox_lib/init.lua",
	"shared/*.lua"
}

client_scripts {
	"client/editor.lua",
	"client/events.lua",
	"client/function.lua",
	"client/menu.lua",
	"client/winch.lua",
	"client/ramp.lua",
	"client/feedback.lua",
	"client/sync.lua"
}
server_scripts { "server/*.lua" }