fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'DarkRoses'
description 'Advanced Job Garage System with OX Integration'
version '1.0.0'

shared_scripts {
    '@es_extended/imports.lua',
    '@ox_lib/init.lua',
    'config.lua',
    'locales/locale.lua',
    'locales/de.lua',
    'locales/en.lua',
    'version.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
    'server/admin.lua'
}

client_scripts {
    'client/main.lua',
    'client/admin.lua'
}

dependencies {
    'es_extended',
    'oxmysql',
    'ox_lib',
    'ox_target',
    'DarkRoses_Gasstation',
    'VehicleDeformation',
    'VehicleKeyChain'
}

