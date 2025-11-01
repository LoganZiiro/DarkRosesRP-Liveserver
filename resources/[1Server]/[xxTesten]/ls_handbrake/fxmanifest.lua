fx_version 'cerulean'
games      { 'gta5' }
lua54 'yes'

author 'Lith Studios | Swizz'
description 'Manual handbrake script'
version '1.0.4'

ui_page 'sound/nui.html'

client_scripts {
    'config.lua',
    'client/editables/editable.lua',
    'client/client.lua',
    'client/cache.lua'
}

files {
    'sound/nui.html',
    'sound/handbrake_release.mp3',
    'sound/handbrake_tighten.mp3'
}

escrow_ignore {
    'client/editables/*',
    'sound/*',
    'config.lua'
}
dependency '/assetpacks'