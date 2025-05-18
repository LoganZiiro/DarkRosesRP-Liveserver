fx_version 'cerulean'
games { 'gta5' }
lua54 'yes'


shared_scripts {
}

client_scripts {
	'client.lua',
}

server_scripts {
	'@oxmysql/lib/MySQL.lua',
	'muellverbrennungsanlage_clear.lua'
}