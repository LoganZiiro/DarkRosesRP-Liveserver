fx_version 'cerulean'
games { 'gta5' }

author 'Musiker15 - MSK Scripts'
name 'msk_handcuffs'
description 'Realistic Handcuffs'
version '2.3.2'

lua54 'yes'

escrow_ignore {
	'config.lua',
	'translation.lua',
    'server/discordlog.lua',
    'server/commands.lua',

    'client/main.lua',
    -- 'client/functions.lua',
    'server/main.lua',
    -- 'server/functions.lua',
}

data_file 'DLC_ITYP_REQUEST' 'stream/prop_gaffertape.ytyp'

shared_script {
    '@es_extended/imports.lua',
    '@msk_core/import.lua',
    'config.lua',
    'translation.lua'
}

client_scripts {
    'client/**/*.*'
}

server_scripts {
    'server/**/*.*'
}

ui_page 'html/index.html'

files {
	"html/**/*.*"
}

dependencies {
	'es_extended',
    'msk_core'
}
dependency '/assetpacks'