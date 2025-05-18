fx_version 'cerulean'
game 'gta5'
version "1.1.1"

lua54 'yes'

dependencies {
	'tgiann-core',
}

escrow_ignore {
	'config.lua',
	'languages/*.lua',
	'client/editable.lua',
	'server/webhooks.lua',
	'server/editable.lua',
	'server/ox.lua',
}

ui_page {
	'ui/build/index.html',
}

files {
	'ui/build/**.*',
}

shared_script {
	"config.lua",
	"languages/*.lua"
}

client_scripts { 'client/*.lua',
}

server_scripts {
	'@oxmysql/lib/MySQL.lua',
	'server/webhooks.lua',
	'server/ox.lua',
	'server/editable.lua',
	'server/main.lua',
}

dependency '/assetpacks'