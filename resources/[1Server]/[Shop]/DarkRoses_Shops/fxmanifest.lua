fx_version 'bodacious'
game 'gta5'
lua54 'yes'
version '1.0'

escrow_ignore {
	'config.lua',
	'client.lua',
	'server.lua',
}

client_scripts {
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

files {
	"ui/**",
}

ui_page "ui/index.html" 
dependency '/assetpacks'