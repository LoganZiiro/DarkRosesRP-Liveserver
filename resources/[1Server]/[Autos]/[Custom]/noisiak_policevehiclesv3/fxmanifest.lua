fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'noisiak/Trippin - LOREWAVE.com'
description 'New generation of Police Vehicles - S3 Package'
version '1.0'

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

data_file 'AUDIO_GAMEDATA' 'audioconfig/aq107gomf150_game.dat'
data_file 'AUDIO_SOUNDDATA' 'audioconfig/aq107gomf150_sounds.dat'
data_file 'AUDIO_WAVEPACK' 'sfx/dlc_aq107gomf150'

data_file "AUDIO_SYNTHDATA" "audioconfig/chevydmaxeng_amp.dat"
data_file "AUDIO_GAMEDATA" "audioconfig/chevydmaxeng_game.dat"
data_file "AUDIO_SOUNDDATA" "audioconfig/chevydmaxeng_sounds.dat"
data_file "AUDIO_WAVEPACK" "sfx/dlc_chevydmaxeng"

client_script 'data/**/vehiclenames.lua'

escrow_ignore {
    "stream/**/*.ytd",
    "data/**/*.meta",
    "data/**/vehiclenames.lua",
    "stream/**/mods/liveries/*.yft"
}
dependency '/assetpacks'