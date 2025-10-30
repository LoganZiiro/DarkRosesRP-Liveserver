fx_version 'adamant'
game 'gta5'
lua54 'yes'


client_script {
    'client/main.lua',
	'client/gizmo.lua',
	'client/itemsystem.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'shared/apiKeys.lua',
    'server/functions/database.lua',
    'server/functions/discordLogs.lua',
    'server/main.lua',
    'server/functions/projects.lua',
    -- Automatic Inventory Bridges
    'server/bridge/tgiann_inventory.lua',
    'server/bridge/ox_inventory.lua',
    'server/bridge/qb_inventory.lua',
}

shared_script {
    '@ox_lib/init.lua',
    'shared/config.lua'
}

files {
	'locales/*.json',
	'client/dataview.lua',
    'stream/**.ymap'
}

dependency 'ox_lib' -- https://github.com/CommunityOx/ox_lib/releases
