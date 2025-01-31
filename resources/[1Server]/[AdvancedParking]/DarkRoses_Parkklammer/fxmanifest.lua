
fx_version "cerulean"
games { "gta5" }
lua54 "yes"
use_experimental_fxv2_oal "yes"

dependencies {
	"/onesync",
	"kimi_callbacks"
}

escrow_ignore {
	"shared/Log.lua",
	"localization/*.lua",
	"config.lua",

	"server/server.lua",
	"server/integrations.lua",
	"client/client.lua"
}

file "stream/*.ytyp"
data_file "DLC_ITYP_REQUEST" "stream/*.ytyp"

server_scripts {
	"shared/Log.lua",
	"server/versionChecker.lua",
	"shared/init_encrypted.lua",

	"localization/*.lua",
	"config.lua",
	"shared/shared_encrypted.lua",

	"server/integrations.lua",

	"server/server_encrypted.lua",
	"server/server.lua"
}

client_scripts {
	"shared/Log.lua",
	"shared/init_encrypted.lua",

	"localization/*.lua",
	"config.lua",
	"shared/shared_encrypted.lua",

	"client/client_encrypted.lua",
	"client/client.lua"
}

dependency '/assetpacks'