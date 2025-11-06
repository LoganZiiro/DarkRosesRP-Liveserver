--[[ FX Information ]]--
fx_version   'cerulean'
use_experimental_fxv2_oal 'yes'
lua54        'yes'
game         'gta5'

--[[ Resource Information ]]--
name         'realistic-needs'
author       'devcore'
version      '3.7'
repository   'https://store.devcore.cz/'
description  'https://discord.gg/zcG9KQj3sa'
-- DOCS https://docs.devcore.cz/

data_file 'DLC_ITYP_REQUEST' 'stream/alca_anim_eat.ytyp'

server_scripts {
	'@oxmysql/lib/MySQL.lua',
	'bridge/esx/server.lua',
	'bridge/qb/server.lua',
	'server/*.lua',
}

escrow_ignore {
	'bridge/esx/*.lua',
	'bridge/qb/*.lua',
	'configs/*.lua',
	'upload/sql/*.sql',
	'upload/inventory/*.txt',
	'upload/inventory/*.sql',
	'upload/icons/*.png',
	'fxmanifest.lua',
	'README.md',
	'LICENSE.md',
}

client_scripts {
	'bridge/esx/client.lua',
	'bridge/qb/client.lua',
	'client/*.lua',
}

shared_scripts {
	'configs/*.lua',
	'@ox_lib/init.lua',
}

exports {
    'GetAlcoholValue',
	'RemoveAlcoholEffect',
	'isPlayerConsume',
	'useConsumeItem',
	'useBreathalyzer',
}


dependencies {
	'ox_lib'
}
dependency '/assetpacks'