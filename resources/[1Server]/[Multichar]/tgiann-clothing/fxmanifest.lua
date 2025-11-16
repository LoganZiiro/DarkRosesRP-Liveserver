fx_version 'cerulean'
game 'gta5'
lua54 'yes'
version '2.3.1'

dependencies {
	'tgiann-core',
}

ui_page 'ui/build/index.html'

files {
	'tattooList.json',
	'ui/animationIcon/**.*',
	'ui/build/**.*',
	'stream/*.ytyp',
}

data_file 'DLC_ITYP_REQUEST' 'stream/*.ytyp'

shared_scripts {
	'@ox_lib/init.lua',
	"configs/config.lua",
	"configs/configStores.lua",
	"configs/configClothingRoomsOutfits.lua",
	"configs/configHairOverlays.lua",
	"configs/configPedList.lua",
	"configs/blacklist/*.lua",
	"configs/clothelist/**/*.lua",
	"configs/clothingPrice/*.lua",
	"configs/tattoo/*.lua",
	"languages/*.lua",
}

client_scripts {
	"shared/*.lua",
	"client/classs/*.lua",
	"client/utilty/*.lua",
	"client/*.lua",
}

server_scripts {
	"@oxmysql/lib/MySQL.lua",
	"@tgiann-core/server/databaseCreator/main.lua",
	"shared/*.lua",
	"server/*.lua",
}

escrow_ignore {
	"client/editable.lua",
	"configs/**/*.lua",
	"languages/*.lua",
	"server/webhooks.lua",
	"server/editable.lua"
}

dependency '/assetpacks'