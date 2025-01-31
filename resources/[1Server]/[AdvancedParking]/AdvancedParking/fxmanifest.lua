
fx_version "cerulean"
games { "gta5" }
lua54 "yes"
use_experimental_fxv2_oal "yes"

escrow_ignore {
	"Log.lua",
	"config.lua",
	"server/timerTasks.lua",
	"server/sv_utils.lua",
	"server/server.lua",
	"client/cl_utils.lua",
	"client/client.lua",
	"fixDeleteVehicle.lua"
}

dependencies {
	"/onesync",
	"mysql-async",
	"kimi_callbacks"
}

server_scripts {
	"@mysql-async/lib/MySQL.lua",

	"Log.lua",
	"server/timerTasks.lua",
	"server/versionChecker.lua",

	"config.lua",

	"server/server_encrypted.lua",

	"server/sv_utils.lua",
	"server/server.lua"
}

client_scripts {
	"Log.lua",

	"config.lua",

	"client/client_encrypted.lua",

	"client/cl_utils.lua",
	"client/client.lua"
}

dependency '/assetpacks'