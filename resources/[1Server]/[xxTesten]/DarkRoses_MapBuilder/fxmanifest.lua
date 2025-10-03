fx_version 'cerulean'
game 'gta5'

author 'DarkRosesRP'
description 'Ingame Map Builder mit Item-System und Object Gizmo'
version '1.0.0'

client_scripts {
    'client/main.lua',
    'client/nativeui.lua',
    'client/gizmo.lua',
    'client/gizmo_integration.lua',
    'client/item_integration.lua',
    'client/item_hooks.lua',
    'client/item_use_hook.lua',
    'client/item_use_functions.lua',
    'client/esx_item_use.lua',
    'client/qbcore_item_use.lua'
}

server_scripts {
    'server/main.lua',
    'server/item_integration.lua'
}

shared_scripts {
    'config.lua'
}

-- NativeUI basiert - keine HTML UI erforderlich

dependencies {
    'object_gizmo'
}
