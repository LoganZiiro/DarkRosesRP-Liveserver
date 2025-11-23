fx_version 'bodacious'
game 'gta5'
lua54 'yes'

escrow_ignore {
  'config.lua',
  'client.lua',
  'server.lua',
}


server_scripts {
    '@mysql-async/lib/MySQL.lua',
    'config.lua',
    'escrow_server.lua',
    'server.lua',
  }
  
  client_scripts {
    '@NativeUI/NativeUI.lua', 
    'config.lua',
    'client.lua',
  }
dependency '/assetpacks'
dependency 'ox_target'