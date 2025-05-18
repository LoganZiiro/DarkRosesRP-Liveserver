
fx_version "cerulean"
games { "gta5" }

lua54 "yes"
use_experimental_fxv2_oal "yes"

dependencies {
	"/onesync"
}

client_scripts {
	"config.lua",
	"client/deformation.lua",
	"client/client.lua"
}

server_scripts {
	"server/server.lua"
}
