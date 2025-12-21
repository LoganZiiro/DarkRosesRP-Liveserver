fx_version 'cerulean'
game 'gta5'

author 'noisiak - LOREWAVE.com'
description 'Police Vehicle Pack for FiveM'
version '1.3'

files {
	'data/**/*.meta'
}

data_file "VEHICLE_LAYOUTS_FILE" "data/**/vehiclelayouts.meta"
data_file 'HANDLING_FILE' 'data/**/handling.meta'
data_file 'VEHICLE_METADATA_FILE' 'data/**/vehicles.meta'
data_file 'CARCOLS_FILE' 'data/**/carcols.meta'
data_file 'VEHICLE_VARIATION_FILE' 'data/**/carvariations.meta'

escrow_ignore {
    "stream/**/*.ytd",
    "data/**/*.meta"
}
dependency '/assetpacks'