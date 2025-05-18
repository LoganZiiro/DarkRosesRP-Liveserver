fx_version 'bodacious'
lua54 'yes'
game 'gta5'
use_experimental_fxv2_oal 'yes'

ui_page 'html/index.html'

files {
  'html/index.html',

  'html/css/style.css',

  'html/js/script.js',
  'html/js/jquery-3.5.1.min.js',

  'html/img/full.png',
  'html/img/blank.png',
}

shared_scripts {
  'config.lua'
}

server_scripts {
  'server/server.lua'
}

client_scripts {
  'client/client.lua'
}

escrow_ignore {
  'config.lua',
  'client/client.lua',
  'server/server.lua',
}

dependency '/assetpacks'
dependency '/assetpacks'