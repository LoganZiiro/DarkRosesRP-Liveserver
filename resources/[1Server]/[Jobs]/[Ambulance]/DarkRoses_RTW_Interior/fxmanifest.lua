fx_version 'cerulean'
game 'gta5'
lua54 'yes'

shared_scripts {
    'cfg.lua',
    'utils.lua',
    'shared.lua'
}

ui_page 'nui/index.html'
files {
    'nui/*',
}

client_script 'client.lua'
server_script 'server.lua'

escrow_ignore {
    'cfg.lua',
    'utils.lua',
    'shared.lua'
}

dependencies {
    '/onesync',
    'sh-ambulanceEssentialsAssets'
}

dependency '/assetpacks'