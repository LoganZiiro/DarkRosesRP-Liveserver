fx_version 'cerulean'

games { 'gta5' }

author 'LoveRP Scripts'
description 'EmergencyDispatch Platzampel'
version '1.0.0'
lua54 'yes'


client_scripts {
	'config.lua',
	'client.lua'
}

server_scripts {
	'config.lua',
	'server.lua'
}

files {
	'data/vehicles.meta'
}

data_file 'VEHICLE_METADATA_FILE' 'data/vehicles.meta'


escrow_ignore {
	'config.lua'
}
dependency '/assetpacks'