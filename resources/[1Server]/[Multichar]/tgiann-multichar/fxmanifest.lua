fx_version "cerulean"
game "gta5"
lua54 "yes"
version "1.6.2"

dependencies {
	"ox_lib",
	"tgiann-core",
}

ui_page "ui/build/index.html"

files {
	"ui/assets/**.*",
	"ui/build/**.*",
}

escrow_ignore {
	"client/editable.lua",
	"configs/*.lua",
	"languages/*.lua",
	"server/editable.lua",
	"server/webhooks.lua",
	"server/commands.lua",
	"server/qsHousing.lua"
}

shared_scripts {
	"@ox_lib/init.lua",
	"@qb-apartments/config.lua", -- if you are using esx delete this line
	"configs/*.lua",
	"languages/*.lua",
	"shared/*.lua",
}

client_scripts {
	"client/*.lua",
}

server_scripts {
	"@oxmysql/lib/MySQL.lua",
	"@tgiann-core/server/databaseCreator/main.lua",
	"server/*.lua",
}

dependency '/assetpacks'