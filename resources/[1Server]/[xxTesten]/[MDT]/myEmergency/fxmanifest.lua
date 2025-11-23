fx_version 'bodacious'
game 'gta5'

name 'myEmergency'
author 'DaBurnerGermany for myScripts'
version '2.2.0'

lua54 'yes'

ui_page 'html/index.html'

escrow_ignore {
	'config.lua',
	'config.default.lua',
	'client/client.lua',
	'server/server.lua',
	'server/database_functions.lua',
	'server/database.lua',
}

-- What to run
client_scripts{
	'@myMDT_core/config.sync.lua',
	'@myMDT_core/config.exports.lua',
	'config.lua',
	'client/client.lua'
}

server_scripts {
	'@mysql-async/lib/MySQL.lua',
	'@myMDT_core/config.sync.lua',
	'@myMDT_core/config.exports.lua',
	'config.lua',
	'server/modules/*',
	'server/functions.lua',
	'server/database_functions.lua',
	'server/database.lua',
	'server/server.lua'
}


files {
	'html/index.html',
	'html/css/*',
	'html/css/Fontawesome/css/*',
	'html/css/Fontawesome/webfonts/*',
	'html/js/*',
	'html/js/classes/*',
	'html/js/modules/*',
	'html/js/conf/*',
	'html/js/locale/*',
}   

dependencies {
    'myMDT_core'
}

exports {
	'isTabletOpen'
}
dependency '/assetpacks'