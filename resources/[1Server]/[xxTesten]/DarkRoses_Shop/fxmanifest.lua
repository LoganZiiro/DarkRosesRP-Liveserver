fx_version 'cerulean'
game 'gta5'

author 'DarkRosesRP'
description 'Dynamisches Shop-System mit Level- und Upgrade-Mechaniken'

lua54 'yes'

shared_scripts {
    '@es_extended/imports.lua',
    'config/config.lua',
    'config/shops.lua'
}

client_scripts {
    'client/**/*.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/**/*.lua'
}

ui_page 'ui/index.html'

files {
    'ui/index.html',
    'ui/assets/**/*'
}

