fx_version 'adamant'
lua54 'yes'
game 'gta5'

client_scripts {
    'config.lua',
    'client.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/assets/akrobat/*',
    'html/assets/Gilroy/*',
    'html/assets/img/*.png',
    'html/assets/img/*.svg'
}

escrow_ignore { 'config.lua' }
dependency '/assetpacks'
dependency '/assetpacks'