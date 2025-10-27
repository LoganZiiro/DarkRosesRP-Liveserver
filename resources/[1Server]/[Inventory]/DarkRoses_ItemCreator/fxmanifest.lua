fx_version 'cerulean'
game 'gta5'

author 'DarkRosesRP'
description 'Item Creator & Manager für Tgiann-Inventory'
version '1.0.0'

lua54 'yes'

shared_scripts {
    '@es_extended/imports.lua'
}

shared_script 'config.lua'

server_scripts {
    'server/*.lua'
}

client_scripts {
    'client/*.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/assets/*'
}

escrow_ignore {
    'config.lua',
    'server/*.lua',
    'client/*.lua'
}
