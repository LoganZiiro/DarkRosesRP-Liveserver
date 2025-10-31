fx_version 'cerulean'
games { 'gta5' }

author 'Logan'
description 'Craftingsystem mit ESX-Integration und Workbench-Haltbarkeitssystem'
version '2.0.0'

shared_scripts {
    'config.lua'
}

client_scripts {
    '@ox_lib/init.lua',
    'client.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'database.lua',  -- Muss VOR server.lua geladen werden
    'server.lua'
}

dependencies {
    'oxmysql',
    'ox_lib',
    'es_extended',
    'ox_target',
    'DarkRoses_MapBuilder'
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