fx_version 'cerulean'
game 'gta5'
lua54 'yes'

description 'Modulares Bank System mit ox_target'
author 'LoganZiro'
version '2.3.0'

-- ===========================
-- SHARED SCRIPTS (zuerst laden!)
-- ===========================
shared_scripts {
    'config/main.lua',
    'config/locations.lua',
    'config/accounts.lua',
    'config/savings.lua',
    'config/fees.lua'
}

-- ===========================
-- SERVER SCRIPTS (kritische Reihenfolge!)
-- ===========================
server_scripts {
    '@oxmysql/lib/MySQL.lua',
    
    -- 1. Core Database (absolut zuerst!)
    'server/core/database.lua',
    
    -- 2. Core Main (nach Database)
    'server/core/main.lua',
    
    -- 3. Account System (nach Core)
    'server/accounts/account_system.lua',
    'server/accounts/account_creation.lua',
    'server/accounts/account_management.lua',
    'server/accounts/balance_operations.lua',
    
    -- 4. Transaction System (nach Accounts)
    'server/transactions/transaction_manager.lua',
    'server/transactions/transaction_history.lua',
    
    -- 5. Savings System (nach Accounts & Transactions)
    'server/savings/savings_system.lua',
    'server/savings/savings_creation.lua',
    'server/savings/savings_management.lua',
    'server/savings/savings_interest.lua',
    
    -- 6. Banking Features (nach Core Systems)
    'server/banking/fees_system.lua',
    'server/banking/transfer_system.lua',
    
    -- 7. Utils & Bridge (vor Banking Features!)
    'server/utils/data_bridge.lua',
    'server/utils/notifications.lua',
    
    -- 8. Banking Features (nach DataBridge!)
    'server/banking/fees_system.lua',
    'server/banking/transfer_system.lua',
    
    -- 9. Admin (zuletzt)
    'server/admin/admin_commands.lua'
}

-- ===========================
-- CLIENT SCRIPTS (KRITISCHSTE Reihenfolge!)
-- ===========================
client_scripts {
    -- 1. Core Main (ESX + Basis) - ABSOLUT ZUERST
    'client/core/main.lua',
    
    -- 2. UI Manager (vor allen UI-abhängigen Modulen!) - KRITISCH
    'client/core/ui_manager.lua',
    
    -- 3. Helper Functions (nach Core, vor Banking)
    'client/utils/helpers.lua',
    
    -- 4. Banking Features (nach UI Manager verfügbar ist)
    'client/banking/account_manager.lua',
    'client/banking/transaction_handler.lua',
    'client/banking/savings_handler.lua',
    
    -- 5. Target System (ganz zuletzt, braucht alle anderen Module)
    'client/target/bank_targets.lua'
}

-- ===========================
-- UI FILES (nur das funktionierende Frontend)
-- ===========================
ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
    
    -- WICHTIG: Keine anderen HTML/CSS/JS Files!
    -- Sonst entstehen Konflikte
}

-- ===========================
-- DEPENDENCIES
-- ===========================
dependencies {
    'oxmysql',
    'ox_target',
    'es_extended'
}

-- ===========================
-- EXPORTS (für andere Scripts)
-- ===========================
client_exports {
    'openBankUI',
    'closeBankUI',
    'isUIOpen'
}

server_exports {
    'getBankAccounts',
    'getBankSavings',
    'createBankAccount',
    'transferMoney'
}