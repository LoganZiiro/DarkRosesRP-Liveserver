--- RPEmotes by TayMcKenzieNZ, Mathu_lmn and MadsL, maintained by TayMcKenzieNZ ---
--- Download OFFICIAL version and updates ONLY a thttps://www.buymeacoffee.com/taymckenzienz/e/235726 ---
--- PrinceAlbert is a thieving clown ---

fx_version 'cerulean'
game 'gta5'
author 'TayMcKenzieNZ'
description 'OFFICAL RPEmotes V1.5.1 BuyMeaCoffee Edition'
version '1.5.1'
lua54 'yes'

dependencies {
    '/server:7290',
    '/onesync',
}

-- Remove the following lines if you would like to use the SQL keybinds. Requires oxmysql.

--#region oxmysql

-- dependency 'oxmysql'
-- server_script '@oxmysql/lib/MySQL.lua'

--#endregion oxmysql

-- To change which banner is used, you can update the name of the banner file in the 'banners/banner.png' section below:

files {
    'propsets.meta',
    'conditionalanims.meta',
    'banners/bmacbanner.png'
}

data_file 'AMBIENT_PROP_MODEL_SET_FILE' 'propsets.meta'
data_file 'CONDITIONAL_ANIMS_FILE' 'conditionalanims.meta'

shared_scripts {
    'config.lua',
    'Translations.lua',
    'animals.lua',
}

server_scripts {
    'printer.lua',
    'server/Server.lua',
    'server/frameworks/*.lua'
}

client_scripts {
    'NativeUI.lua',
    'client/Utils.lua',
    'client/AnimationList.lua',
    'client/AnimationListCustom.lua',
    'client/Preview.lua',
    'client/Binoculars.lua',
    'client/Crouch.lua',
    'client/EmoteMenu.lua',
    'client/Emote.lua',
    'client/Expressions.lua',
    'client/Keybinds.lua',
    'client/NewsCam.lua',
    'client/NoIdleCam.lua',
    'client/Pointing.lua',
    'client/Ragdoll.lua',
    'client/Syncing.lua',
    'client/Walk.lua',
    'client/frameworks/*.lua'
}


---- Loads all ytyp files for custom props to stream ---
---- You will need to add a data_file 'DLC_ITYP_REQUEST' for your own to work in game ---

data_file 'DLC_ITYP_REQUEST' 'stream/taymckenzienz_rpemotes.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/brummie_props.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/bzzz_props.ytyp'

data_file 'DLC_ITYP_REQUEST' 'bzzz_camp_props.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/apple_1.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/kaykaymods_props.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/knjgh_pizzas.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/natty_props_lollipops.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/ultra_ringcase.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/pata_props.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/vedere_props.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/pnwsigns.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/prop_phone_taymckenzienz.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/prop_cookies_taymckenzienz.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/taymckenzienz_uwu_props.ytyp'

data_file 'DLC_ITYP_REQUEST' 'stream/prop_wedding_taymckenzienz.ytyp'



