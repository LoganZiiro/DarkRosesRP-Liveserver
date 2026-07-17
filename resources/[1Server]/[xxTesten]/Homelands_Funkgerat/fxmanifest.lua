fx_version 'cerulean'
game 'gta5'

name 'Homelands_Funkgerat'
author 'DarkRosesRP'
description 'Funkgeraet mit UI fuer YaCA Voice (Primaer/Sekundaer, Lautstaerke, Stereo, Ohrhoerer)'
version '1.0.0'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
}

shared_script 'config.lua'
client_script 'client.lua'
server_script 'server.lua'

dependency 'yaca-voice'
