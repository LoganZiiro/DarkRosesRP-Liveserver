fx_version "cerulean"
game "gta5"

author 'EnyoScripts'
description 'Enyo\'s Scripts https://discord.gg/qrKzGB9h2W'

version '1.0.2'

shared_script {
    '@qb-core/shared/locale.lua',
    '@es_extended/imports.lua',
    'locales/*',
    'config.lua',
    
} 
-- UI files
ui_page 'html/meter.html'

files {
    'html/*'
}

server_scripts {
	'server/*.lua',
}

client_scripts {
	'client/*.lua'
}

escrow_ignore {
  	'config.lua',
    'locales/*',
    'client/editable-main.lua',
    'server/editable-main.lua',
	}

lua54 'yes'
dependency '/assetpacks'