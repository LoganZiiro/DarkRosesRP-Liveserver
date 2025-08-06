fx_version 'cerulean'
games { 'gta5' }

author 'Logan'
description 'Craftingsystem mit ESX-Integration, Workbench-Haltbarkeitssystem und Platzierungssystem'
version '2.0.0'

shared_scripts {
    '@oxmysql/lib/MySQL.lua',
    'config.lua',
    'workbench_placement_config.lua'
}

client_scripts {
    '@NativeUILua_Reloaded/src/NativeUIReloaded.lua',
    'client.lua',
    'workbench_placement_client.lua'
}

server_scripts {
    'server.lua',
    'workbench_placement_server.lua'
}

dependencies {
    'oxmysql',
    'NativeUILua_Reloaded',
    'es_extended'
}

-- Client Exports
exports {
    'LearnRecipeWithAnimation',
    'LearnRandomRecipe'
}

-- Server Exports
server_exports {
    'LearnRecipe',
    'GetPlayerRecipes',
    'AddItem',
    'RemoveItem',
    'HasMaterials',
    'RepairWorkbench',
    'GetWorkbenchStatus',
    'GetWorkbenchData',
    'GetAllWorkbenches',
    'OnCraftingFinished',
    'UseWorkbench'
}

lua54 'yes'