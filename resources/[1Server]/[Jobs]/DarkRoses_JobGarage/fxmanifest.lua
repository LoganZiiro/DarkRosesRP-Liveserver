fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Homelands Studio'
description 'Garagesystem'
version '1.0.0'

shared_scripts {
    '@es_extended/imports.lua',
    '@ox_lib/init.lua',
    'config.lua',
    'shared/blip_config.lua',
    'locales/locale.lua',
    'locales/de.lua',
    'locales/en.lua',
    'version.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'modules/server/SendNotification.lua',
    'modules/server/GarageVehicleAccess.lua',
    'server/main.lua',
    'server/admin.lua'
}

client_scripts {
    'modules/client/GarageAccess.lua',
    'modules/client/GetVehicleFuel.lua',
    'modules/client/SetVehicleFuel.lua',
    'modules/client/GetVehicleDeformation.lua',
    'modules/client/SetVehicleDeformation.lua',
    'modules/client/ShowNotification.lua',
    'client/main.lua',
    'client/admin.lua'
}

dependencies {
    'es_extended',
    'oxmysql',
    'ox_lib',
    'ox_target'
}

escrow_ignore {
    'modules/**/*.lua',
    'shared/**/*.lua',
    'config.lua',
    'locales/*.lua',
    'version.lua'
}

