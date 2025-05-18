fx_version 'cerulean'
game 'gta5'
author 'Pixel Studio'
description 'Advanced Map Editor Menu V2 | Pixel Studio - Support&Docs https://discord.gg/pixelstudio'

version "2.3.0"

dependencies {
    '/onesync',
	'pixel-mapperlib',
}

ui_page {
	'html/index.html',
}

files {
	'html/*.css',
	'html/utils/*.js',
	'html/*.js',
	'html/*.html',
	'html/img/*.png',
	'html/img/props/**',
	'html/img/category/*.svg',
}

shared_script{
	'config.lua',
}

client_scripts {
	'client/dataview.lua',
	'client/main.lua',
	'client/function.lua',
	'client/gizmo.lua',
	'client/freecam.lua',
}

server_scripts {
	'server/*.lua',
}

escrow_ignore {
	"config.lua",
	"html/*",
	"favorite.json",
	"list.json",
}

lua54 'yes'
dependency '/assetpacks'