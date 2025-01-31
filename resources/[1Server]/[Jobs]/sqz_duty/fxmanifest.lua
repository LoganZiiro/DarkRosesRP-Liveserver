fx_version 'cerulean'
game 'gta5'
lua54 'yes'
version '2.0.2'
description 'Advanced duty system that can also count your total time spent in duty.'
author 'Squizer#3020'

ui_page('html/main.html')
files {
    'html/main.html',
    'html/vue.min.js',
    'html/app.js',
    'html/style.css'
}

shared_scripts {
    '@es_extended/locale.lua',
    'configs/locales.lua',
    'configs/sh_config.lua'
}

client_scripts {
    'configs/client_edit.lua',
    'client/main.lua',
}

server_scripts {
    '@mysql-async/lib/MySQL.lua',
    'configs/s_config.lua',
    'configs/server_edit.lua',
    'server/main.lua',
    'server/data.lua'
}

escrow_ignore {
	'configs/*.lua',
}

dependency '/server:4700' -- You must have server artifact at least 4700

dependency '/assetpacks'