fx_version 'cerulean'
game 'gta5'

author 'DarkRoses Development'
description 'DarkRoses Banking System - Separates Banking & ATM System für ESX'
version '2.2.0'

lua54 'yes'

-- Abhängigkeiten (WICHTIG für Crash-Vermeidung)
dependencies {
    'es_extended',
    'oxmysql',
    'ox_target'
}

shared_scripts {
    '@es_extended/imports.lua',
    'shared/config.lua',
    'shared/atm_config.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/database/init.lua',
    'server/database/atm_init.lua',
    'server/functions/iban_generator.lua',
    'server/functions/account_creation.lua',
    'server/functions/account_management.lua',
    'server/functions/fee_system.lua',
    'server/functions/atm_system.lua',
    'server/callbacks.lua',
    'server/events/atm_events.lua',
    'server/main.lua'
}

client_scripts {
    'client/functions/target_system.lua',
    'client/functions/notifications.lua',
    'client/functions/ui_handler.lua',
    'client/functions/atm_handler_separate.lua',
    'client/main.lua'
}

-- NUR EINE UI PAGE (Banking mit ATM integriert)
ui_page 'client/nui/index.html'

files {
    'client/nui/index.html',
    'client/nui/style.css',
    'client/nui/script.js',
    'client/nui/atm.css',
    'client/nui/atm.js'
}