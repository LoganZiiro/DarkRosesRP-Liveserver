fx_version 'cerulean'
games { 'gta5' }
lua54 'yes'

escrow_ignore {
    'config.lua',
    'client.lua',
    'server.lua'
}

client_scripts {
    'config.lua',
    'client.lua'
}

ui_page "html/index.html"

files {
    'html/index.html',
    'html/webfonts/*',
    'html/js/*',
    'html/img/*',
    'html/css/*',
}
dependency '/assetpacks'