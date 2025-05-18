fx_version 'bodacious'
game 'gta5'
lua54 'yes'

escrow_ignore {
  'config.lua',
  'client.lua',
  'server.lua', 
}

client_scripts {
	'config.lua',
	'client.lua'
}

server_scripts {
	'config.lua',
	'@mysql-async/lib/MySQL.lua',
	'server.lua'
}

shared_script '@es_extended/imports.lua'

dependency '/assetpacks'