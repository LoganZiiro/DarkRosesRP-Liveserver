
fx_version "cerulean"
games { "gta5" }
dependency "kimi_callbacks"

lua54 "yes"

escrow_ignore {
	"Log.lua",
	"localization/*.lua",
	"config.lua",

	"server/sql_helper.lua",
	"server/server.lua",

	"client/client.lua",
	"client/contextMenu.lua",
	"client/nativeUI.lua",
	"client/oxTarget.lua"
}

server_scripts {
	"@mysql-async/lib/MySQL.lua",

	"Log.lua",
	"server/sql_helper.lua",
	"shared/init_encrypted.lua",
	"localization/*.lua",
	"config.lua",
	"shared/shared_encrypted.lua",

	"server/server_encrypted.lua",
	"server/server.lua"
}

client_scripts {
	"@NativeUI/NativeUI.lua",

	"Log.lua",
	"shared/init_encrypted.lua",
	"localization/*.lua",
	"config.lua",
	"shared/shared_encrypted.lua",

	"client/client_encrypted.lua",
	"client/client.lua",

	"client/contextMenu.lua",
	"client/nativeUI.lua",
	"client/oxTarget.lua"
}

dependency '/assetpacks'