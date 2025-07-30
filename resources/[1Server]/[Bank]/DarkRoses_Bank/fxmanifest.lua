fx_version 'cerulean'
game 'gta5'
lua54 'yes'

description 'Modulares Bank System mit ox_target'
author 'LoganZiro'
version '1.1.0'

-- Client Scripts
client_scripts {
    'client/main.lua',
    'client/ui.lua',
    'client/account_manager.lua'
}

-- Server Scripts
server_scripts {
    '@oxmysql/lib/MySQL.lua', -- Falls du oxmysql verwendest
    'server/database.lua',
    'server/main.lua',
    'server/account_system.lua',
    'server/fees.lua',
    'server/savings_system.lua'
}

-- Shared Scripts
shared_scripts {
    'shared/config.lua'
}

-- UI Files
ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/sounds/*.ogg'
}

-- Dependencies
dependencies {
    'oxmysql', -- oder 'mysql-async' je nach deiner DB
    'ox_target' -- ox_target Dependency hinzugefügt
}