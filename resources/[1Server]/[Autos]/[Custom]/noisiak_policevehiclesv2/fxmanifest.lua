fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'noisiak - LOREWAVE.com'
description 'New generation of Police Vehicles - S2 Package'
version '1.1'

files {
	'data/**/*.meta',
    'audioconfig/*.dat151.rel',
    'audioconfig/*.dat54.rel',
    'sfx/**/*.awc'
}

-- Do not change
data_file 'VEHICLE_LAYOUTS_FILE' 'data/**/vehiclelayouts.meta'
data_file 'HANDLING_FILE' 'data/**/handling.meta'
data_file 'VEHICLE_METADATA_FILE' 'data/**/vehicles.meta'
data_file 'CARCOLS_FILE' 'data/**/carcols.meta'
data_file 'VEHICLE_VARIATION_FILE' 'data/**/carvariations.meta'

data_file 'AUDIO_GAMEDATA' 'audioconfig/lg247hemi57_game.dat'
data_file 'AUDIO_SOUNDDATA' 'audioconfig/lg247hemi57_sounds.dat'
data_file 'AUDIO_WAVEPACK' 'sfx/dlc_lg247hemi57'

data_file "AUDIO_SYNTHDATA" "audioconfig/lgcl04gomstangrtr_amp.dat"
data_file "AUDIO_GAMEDATA" "audioconfig/lgcl04gomstangrtr_game.dat"
data_file "AUDIO_SOUNDDATA" "audioconfig/lgcl04gomstangrtr_sounds.dat"
data_file "AUDIO_WAVEPACK" "sfx/dlc_lgcl04gomstangrtr"

data_file 'AUDIO_GAMEDATA' 'audioconfig/ecoboostv6_game.dat'
data_file 'AUDIO_SOUNDDATA' 'audioconfig/ecoboostv6_sounds.dat'
data_file 'AUDIO_WAVEPACK' 'sfx/dlc_ecoboostv6'

client_script 'data/**/vehiclenames.lua'

escrow_ignore {
    "stream/**/*.ytd",
    "data/**/*.meta",
    "data/**/vehiclenames.lua",
    "stream/**/mods/liveries/*.yft"
}
dependency '/assetpacks'