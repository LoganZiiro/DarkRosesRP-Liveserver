fx_version "cerulean"
game { "gta5" }
lua54 'yes'

version "1.0.1"
author "Homelands"
description "Homelands Phone for FiveM"

escrow_ignore {
  'config/*',
  'locales.lua',
  'framework.lua'
--   'apps/**/*',
--   'config/*',
--   'locales.lua',
--   'framework.lua'
}

ui_page "web/dist/index.html"
-- ui_page "http://localhost:3000" -- dev mode

files {
  "web/dist/index.html",
  "web/dist/case.svg",
  "web/dist/tabletcase.svg",
  "web/dist/loader.svg",
  "web/dist/apps/*.svg",
  "web/dist/assets/**",
  "web/dist/backgrounds/*",
  "web/dist/sounds/**"
}

shared_scripts {
  "config/config.lua",
  "config/config.*.lua",
  "locales.lua",
  "framework.lua",
  "api.lua",
}

client_scripts {
  "client/main.lua",
  "client/functions.lua",
  "client/nui.lua",
  "apps/**/cl_*.lua"
}

server_scripts {
  "@mysql-async/lib/MySQL.lua",
  "server/main.lua",
  "server/functions.lua",
  "server/classes/phone.lua",
  "server/voicemail_upload.lua",
  "apps/**/sv_*.lua"
}

dependencies {
  'mysql-async'
}
