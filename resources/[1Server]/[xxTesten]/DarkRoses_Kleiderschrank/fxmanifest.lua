fx_version 'cerulean'
game 'gta5'

author 'DarkRosesRP'
description 'Kleiderschrank System für ESX mit tgiann-clothing'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    '@es_extended/imports.lua',
    'config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

dependencies {
    'es_extended',
    'ox_lib',
    'tgiann-clothing'
}

lua54 'yes'

