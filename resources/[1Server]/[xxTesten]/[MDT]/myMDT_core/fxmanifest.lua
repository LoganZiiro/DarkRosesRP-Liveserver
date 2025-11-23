fx_version 'bodacious'
game 'gta5'

name 'myMDT_core'
author 'DaBurnerGermany for myScripts'
version '1.1.4'

lua54 'yes'


shared_scripts{
	'config.sync.lua',
	'config.exports.lua',
}


escrow_ignore {
	'config.lua',
	'config.sync.lua',
	'config.exports.lua',
	'client/client.lua',
	'server/server.lua',
	'server/database_functions.lua',
	'server/database.lua',
	'server/fw_Wrapper.lua',
	'server/sync/*',
	'server/sync.lua',
}

-- What to run
client_scripts{
	'config.lua',
	'client/client.lua'
}

server_scripts {
	'@mysql-async/lib/MySQL.lua',
	'config.lua',
	'config.sync.lua',
	'server/fw_wrapper.lua',
	'server/shared/*',
	'server/sync/*',
	'server/functions.lua',
	'server/DatabaseFunctions.lua',
	'server/database.lua',
	'server/server.lua',
	'server/sync.lua'
}

exports {
	'isTabletOpen'
}
dependency '/assetpacks'