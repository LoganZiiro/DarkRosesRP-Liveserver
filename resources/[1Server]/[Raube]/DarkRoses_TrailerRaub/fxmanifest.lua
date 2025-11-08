fx_version 'cerulean'
game 'gta5'

lua54 'yes'

author 'DarkRoses Development'
description 'Trailer Raub-System mit ox_target und Notifier Integration'
version '1.0.0'

shared_scripts {
    'config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    '@es_extended/locale.lua',
    'server/main.lua'
}

dependencies {
    'es_extended',
    'ox_target',
    'Notifier'
}

