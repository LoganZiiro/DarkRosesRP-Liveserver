fx_version 'cerulean'
games { 'gta5' }

author 'myScripts'
description 'myVending'
version '1.0'

lua54 'yes'

escrow_ignore {
	'config.lua',
	'client.lua',
	'server.lua',
}

shared_script '@ox_lib/init.lua'

client_scripts {
	'@NativeUILua_Reloaded/src/NativeUIReloaded.lua',
	'config.lua',
	'client_escrow.lua',
	'client.lua'
}

server_scripts {
	'@mysql-async/lib/MySQL.lua',
	'config.lua',
	'server_escrow.lua',
	'server.lua'
}
dependency '/assetpacks'