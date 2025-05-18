fx_version 'cerulean'
game 'gta5'
lua54 'yes'

client_script 'client.lua'

ui_page {
    'html/ui.html',
}

files {
    'config.js',
	'html/*.*',
    'html/**/*.*'
}

escrow_ignore { 
    'config.js',
    'client.lua',
    'html/app.min.js',
    'html/style.min.css',
    'html/ui.html',
}
dependency '/assetpacks'