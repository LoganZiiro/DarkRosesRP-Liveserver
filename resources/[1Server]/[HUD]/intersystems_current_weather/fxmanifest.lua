fx_version 'cerulean'
game 'gta5'
author 'International systems'
description 'Current Weather'
version '1.3.1'
lua54 'yes'

client_scripts {
    'client/*.lua'
}

server_scripts {
    'server/*.lua'
}

shared_scripts {
    'config.lua'    
}

ui_page {
    'html/index.html'
}
files {
        'html/index.html',
        'html/icons/extrasunny.png',
        'html/icons/clear.png',
        'html/icons/cloudy.png',
        'html/icons/smog.png',
        'html/icons/foggy.png',
        'html/icons/overcast.png',
        'html/icons/rain.png',
        'html/icons/thunderstorm.png',
        'html/icons/snow.png',
        'html/icons/blizzard.png',
        'html/icons/lightsnow.png',
        'html/icons/xmas.png',
        'html/icons/halloween.png',
        'html/icons/unknown.png',
        'html/config.json'
}

escrow_ignore {
    'config.lua',
    'server/webhooks_config.lua'
}
dependency '/assetpacks'