fx_version 'cerulean'
game 'gta5'

name 'Tugamars Elevator'
version '1.0.1'
description 'Tugamars Elevator'
author 'tugamars'

shared_scripts {
    '@ox_lib/init.lua',
    'main/shared/**/*.lua'
}

client_scripts {
    'config.lua',
    'main/client/**/*.lua',
}

server_scripts {
    'main/server/**/*.lua',
}

ui_page 'nui/index.html'

files {
    'nui/**/*',
    'nui/**/*.html',
    'nui/**/*.png',
    'nui/**/*.jpg',
    'nui/**/*.css',
    'nui/**/*.js',
    'stream/**/*.ydr',
    'stream/**/*.ytd',
    'stream/**/*.ytyp',
    'data/**/*.json',
}

data_file 'DLC_ITYP_REQUEST' 'stream/*.ytyp'

escrow_ignore {
    'main/client/target.lua',
    'main/client/target/**/*.lua',
    'main/client/framework.lua',
    'data/**/*',
    'main/shared/config/global.lua',
    'stream/**/*'
}

lua54 'yes'
dependency '/assetpacks'