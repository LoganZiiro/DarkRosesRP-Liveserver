fx_version 'cerulean'

games { 'gta5' }

author 'LoveRP Scripts'
description 'Emergency dispatch system and control center'
version '1.5.4'
lua54 'yes'


client_scripts {
	'config.lua',
	'client/client_custom.lua',
	'client/client.lua',
	'client/client_esx.lua',
	'client/client_qb.lua',
}

server_scripts {
	'@mysql-async/lib/MySQL.lua',
	'config.lua',
	'*.json',
	'server/server_custom.lua',
	'server/server.lua',
	'server/server_esx.lua',
	'server/server_qb.lua',
}

ui_page "html/index.html"

files {
    'html/index.html',
    'html/*.js',
    'html/index.css',
    'html/img/*.png',
    'html/img/*.gif',
    'html/img/**/*.png',
    'html/img/**/*.gif',
    'html/audio/**/*.ogg',
    'html/audio/*.ogg',
    'html/**/*.*',
}

escrow_ignore {
	'server/server_custom.lua',
	'client/client_custom.lua',
	'config.lua',
	'html/*'
}

exports {
    'isemd',
	'funkrufname',
    'notruf',
    'funkstatus',
    'jobs',
    'vehtypes',
    'mannedvehicles',
    'mannedcontrol'
}
dependency '/assetpacks'