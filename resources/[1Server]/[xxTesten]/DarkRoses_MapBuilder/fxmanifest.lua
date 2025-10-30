fx_version 'adamant'
game 'gta5'
lua54 'yes'


client_script {
    'client/main.lua',
	"client/gizmo.lua",
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'shared/apiKeys.lua',
    'server/functions/database.lua',
    'server/functions/discordLogs.lua',
    'server/main.lua',
    'server/functions/projects.lua',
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
