fx_version 'cerulean'
games { 'gta5' }
lua54 'yes'

escrow_ignore {
  'config.lua',
  'client.lua', 
  'server.lua'
}


ui_page 'html/index.html'

client_scripts {
	'config.lua',
	'client.lua'
}

server_scripts {
	'config.lua',
	'server.lua',
	'@mysql-async/lib/MySQL.lua'
}

dependency {

	'esx_status'

}

files {
    'html/index.html',
    'html/webfonts/*',
    'html/js/*',
    'html/img/*',
    'html/css/*'
}

dependency '/assetpacks'