fx_version 'cerulean'
games { 'gta5' }
lua54 'yes'

escrow_ignore {
	'config.lua',

	'server/server.lua',

	'client/functions/functions.lua',
	'client/functions/lock.lua',
	'client/functions/doors.lua',
	'client/functions/engine.lua',
	'client/functions/radio.lua',
	'client/functions/lights.lua',

	'client/main.lua',

	'client/menu.lua'
}

dependencies {
	'ContextMenu',
	'kimi_callbacks'
}

server_scripts {
	'@mysql-async/lib/MySQL.lua',


	'config.lua',

	'server/server_encrypted.lua',
	'server/server.lua'
}

client_scripts {
	'config.lua',

	'client/client_encrypted.lua',

	'client/functions/functions.lua',
	'client/functions/lock.lua',
	'client/functions/doors.lua',
	'client/functions/engine.lua',
	'client/functions/radio.lua',
	'client/functions/lights.lua',

	'client/main.lua',

	'client/menu.lua'
}

dependency '/assetpacks'