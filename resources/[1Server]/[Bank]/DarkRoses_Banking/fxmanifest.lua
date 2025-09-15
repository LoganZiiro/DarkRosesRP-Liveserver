-- fxmanifest.lua - Erweitert um Dauerauftrag-Dateien mit separater DB-Init

fx_version 'cerulean'
game 'gta5'

author 'DarkRoses Development'
description 'DarkRoses Banking System - Banking & ATM System mit Daueraufträgen für ESX'
version '2.3.0'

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
    'shared/atm_config.lua',
    'shared/standing_orders_config.lua'  -- NEU: Dauerauftrag Config
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/database/init.lua',
    'server/database/atm_init.lua',
    'server/database/standing_orders_init.lua',  -- NEU: Separate DB-Init für Daueraufträge
    'server/functions/iban_generator.lua',
    'server/functions/account_creation.lua',
    'server/functions/account_management.lua',
    'server/functions/fee_system.lua',
    'server/functions/atm_system.lua',
    'server/functions/standing_orders.lua',  -- NEU: Dauerauftrag Functions
    'server/callbacks.lua',
    'server/callbacks/standing_orders_callbacks.lua', -- NEU: Dauerauftrag Callbacks
    'server/callbacks/atm_callbacks.lua', -- NEU: Separater ATM Callback
    'server/events/atm_events.lua',
    'server/events/standing_orders_events.lua',  -- NEU: Dauerauftrag Events
    'server/main.lua'
}

client_scripts {
    'client/functions/target_system.lua',
    'client/functions/notifications.lua',
    'client/functions/ui_handler.lua',
    'client/functions/atm_handler_separate.lua',
    'client/functions/standing_orders_ui.lua',  -- NEU: Dauerauftrag UI Handler
    'client/main.lua'
}

-- NUR EINE UI PAGE (Banking mit ATM und Daueraufträgen integriert)
ui_page 'client/nui/index.html'

files {
    'client/nui/index.html',
    'client/nui/style.css',
    'client/nui/script.js',
    'client/nui/atm.css',
    'client/nui/atm.js'
}