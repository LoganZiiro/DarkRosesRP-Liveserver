fx_version 'cerulean'
games { 'gta5' }
lua54 'yes'




ui_page 'html/index.html'

client_scripts {
	'client.lua'
}

server_scripts {
	'server.lua',
	'@mysql-async/lib/MySQL.lua'
}

files {
    'html/index.html',
    'html/webfonts/*',
    'html/js/*',
    'html/img/*',
    'html/css/*'
}
