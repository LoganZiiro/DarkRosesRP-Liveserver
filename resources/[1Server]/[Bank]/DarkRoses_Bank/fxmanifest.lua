fx_version 'cerulean'
game 'gta5'
lua54 'yes'

description 'Modulares Bank System mit ox_target - Finale Version'
author 'LoganZiro'
version '2.2.0'

-- Shared Scripts (zuerst laden)
shared_scripts {
    'config/main.lua',
    'config/locations.lua',
    'config/accounts.lua',
    'config/savings.lua',
    'config/fees.lua'
}

-- Server Scripts (Reihenfolge wichtig!)
server_scripts {
    '@oxmysql/lib/MySQL.lua',
    
    -- Core System (zuerst)
    'server/core/database.lua',
    'server/core/main.lua',
    
    -- Account System
    'server/accounts/account_system.lua',
    'server/accounts/account_creation.lua',
    'server/accounts/account_management.lua',
    'server/accounts/balance_operations.lua',
    
    -- Transaction System
    'server/transactions/transaction_manager.lua',
    'server/transactions/transaction_history.lua',
    
    -- Savings System
    'server/savings/savings_system.lua',
    'server/savings/savings_creation.lua',
    'server/savings/savings_management.lua',
    'server/savings/savings_interest.lua',
    
    -- Banking Features
    'server/banking/fees_system.lua',
    'server/banking/transfer_system.lua',
    
    -- Admin & Utils
    'server/admin/admin_commands.lua',
    'server/utils/notifications.lua'
}

-- Client Scripts (KRITISCHE Reihenfolge!)
client_scripts {
    -- 1. Core System (absolut zuerst)
    'client/core/main.lua',
    
    -- 2. UI Manager (vor allen anderen UI-abhängigen Modulen)
    'client/core/ui_manager.lua',
    
    -- 3. Bank Features (nach UI Manager)
    'client/banking/account_manager.lua',
    'client/banking/transaction_handler.lua',
    'client/banking/savings_handler.lua',
    
    -- 4. Target System (nach UI Manager, damit UIManager verfügbar ist)
    'client/target/bank_targets.lua',
    
    -- 5. Utils (zuletzt)
    'client/utils/helpers.lua'
}

-- UI Files (NUR die korrigierten Dateien!)
ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
    
    -- WICHTIG: Keine zusätzlichen HTML/CSS/JS Dateien einbinden!
    -- Das verursacht Konflikte und SyntaxErrors
}

-- Dependencies
dependencies {
    'oxmysql',
    'ox_target',
    'es_extended'
}

-- Lua 5.4 spezifische Einstellungen
lua54 'yes'

-- Provide exports
provide {
    'openBankUI',
    'closeBankUI',
    'isUIOpen',
    'initializeBankTargets',
    'removeBankTargets',
    'getBankTargetsStatus'
}