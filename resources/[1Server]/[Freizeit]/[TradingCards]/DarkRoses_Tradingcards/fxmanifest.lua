fx_version 'cerulean'
game 'gta5'
lua54 'yes'

ui_page 'html/index.html'

client_scripts {
	'client/main.lua',
	'client/grading.lua',
}

server_scripts {
	'@oxmysql/lib/MySQL.lua',
	'server/main.lua',
	'server/grading.lua',
}

shared_scripts {
    '@ox_lib/init.lua',
	'@t3_lib/init.lua',
	'lang.lua',
    'config.lua',
    'gradingconfig.lua',
}

files {
	'html/index.html',
	'html/images/**/*.png',
	'html/images/*.png',
	'html/sounds/*.mp3',
	'html/jquery-3.4.1.min.js',
    'html/script.js',
    'html/style.css',
}

escrow_ignore {
	'lang.lua',
	'config.lua',
    'gradingconfig.lua',
	'stream/*.ydr',
}

exports {
	'boosterpack',
    'album',
}

data_file 'DLC_ITYP_REQUEST' 'stream/t3mpus_poke.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/t3_tradingcard.ytyp'
dependency '/assetpacks'