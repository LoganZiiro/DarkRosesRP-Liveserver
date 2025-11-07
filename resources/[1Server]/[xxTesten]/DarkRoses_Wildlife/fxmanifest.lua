fx_version 'cerulean'
game 'gta5'

lua54 'yes'

author 'DarkRoses'
description 'Synchronisierte NPC-Zonen mit automatischem Respawn'

shared_script 'config.lua'

client_scripts {
    '@PolyZone/client.lua',
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}

dependency 'PolyZone'
dependency 'ox_target'

