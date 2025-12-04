fx_version 'cerulean'
games { 'gta5' }

shared_script '@es_extended/imports.lua'
client_scripts {
	"@NativeUILua_Reloaded/src/NativeUIReloaded.lua", -- disable this when you do not want to use NativeUIReloaded
	--'@NativeUI/NativeUI.lua', -- if you want to use NativeUI instead of NativeUI Reloaded -> Activate this!
	'client.lua',
}

server_scripts {
	'@mysql-async/lib/MySQL.lua',
	'server.lua',
}


dependency '/assetpacks'
