fx_version 'cerulean'
game 'gta5'

author 'DarkRoses Development'
description 'DarkRoses Banking System - Modulares Banking für ESX'
version '1.0.0'

lua54 'yes'

shared_scripts {
    '@es_extended/imports.lua',
    'shared/config.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/functions/database.lua',
    'server/functions/iban_generator.lua',
    'server/functions/account_creation.lua',
    'server/functions/account_management.lua',
    'server/functions/fee_system.lua',
    'server/callbacks.lua',
    'server/main.lua'
}

client_scripts {
    'client/functions/target_system.lua',
    'client/functions/ui_handler.lua',
    'client/functions/notifications.lua',
    'client/main.lua'
}

ui_page 'client/nui/index.html'

files {
    'client/nui/index.html',
    'client/nui/style.css',
    'client/nui/script.js'
}

dependencies {
    'es_extended',
    'oxmysql',
    'ox_target'
}