fx_version 'cerulean'
game 'gta5'

lua54 'yes'

name 'DarkRoses_Dealersystem'
author 'DarkRosesRP'
description 'Dealer- und Reputation-System mit ox_lib Menüs'
version '0.1.0'

locale 'de'

dependencies {
    'es_extended',
    'oxmysql',
    'ox_lib',
    'phone'
}

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

files {
    'locales/*.json'
}

ox_lib 'locale'

