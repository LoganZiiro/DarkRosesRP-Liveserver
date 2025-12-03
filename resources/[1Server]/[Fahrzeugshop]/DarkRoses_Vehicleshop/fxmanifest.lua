fx_version 'cerulean'
games { 'gta5' }
lua54 'yes'

escrow_ignore {
  'config.lua',
  'client.lua',
  'server.lua',
}

client_scripts {
	'@NativeUILua_Reloaded/src/NativeUIReloaded.lua',
	'config.lua',
	'client.lua'
}

server_scripts {
	'@mysql-async/lib/MySQL.lua',
	'config.lua',
	'escrow_server.lua',
	'server.lua'
}

export 'GeneratePlate'
export 'SetVehiclePlate'
dependency '/assetpacks'
dependency 'ox_target'