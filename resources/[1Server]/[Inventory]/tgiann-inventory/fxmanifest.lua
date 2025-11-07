fx_version "cerulean"
game "gta5"
lua54 "yes"
version '1.43.2'

dependencies {
	"/server:10488",
	"ox_lib",
	"tgiann-core",
	"clothes_images",
	"inventory_images",
	"/onesync",
}

ui_page "ui/build/index.html"

files {
	"ui/icon/**.*",
	"ui/build/**.*",
}

file("json/weapons.json")

escrow_ignore {
	"client/editable.lua",
	"client/topHeader.lua",
	"configs/*.lua",
	"languages/*.lua",
	"server/editable.lua",
	"server/webhooks.lua",
	"server/commands.lua",
	"server/convert.lua",
	"shared/type.lua",
	"items/*.lua"
}

shared_scripts {
	"@ox_lib/init.lua",
	"items/*.lua",
	"configs/config.lua",
	"languages/*.lua",
	"shared/shared.lua",
	"configs/configAmmo.lua",
	"configs/configAntiSwimingItems.lua",
	"configs/configAttachment.lua",
	"configs/configAttachmentName.lua",
	"configs/configBlockItems.lua",
	"configs/configCarryItems.lua",
	"configs/configClothe.lua",
	"configs/configClotheBackpack.lua",
	"configs/configCommands.lua",
	"configs/configCraft.lua",
	"configs/configDecayableItems.lua",
	"configs/configDumpsterSearch.lua",
	"configs/configDrop.lua",
	"configs/configEditableItems.lua",
	"configs/configFilter.lua",
	"configs/configItemStash.lua",
	"configs/configMaxUseAmount.lua",
	"configs/configRealisticArmor.lua",
	"configs/configShop.lua",
	"configs/configStashes.lua",
	"configs/configThrowableItems.lua",
	"configs/configVehicle.lua",
	"configs/configVendingMachine.lua",
	"configs/configWeapon.lua",
	"configs/configMaxStack.lua",
	"configs/configMetadata.lua",
}

client_scripts {
	"shared/itemList.lua",
	"configs/configMetadataAdvance.lua",
	"client/exports.lua",
	"client/dev.lua",
	"client/client.lua",
	"client/ammo.lua",
	"client/attachments.lua",
	"client/craft.lua",
	"client/dropGround.lua",
	"client/playerRender.lua",
	"client/topHeader.lua",
	"client/useItem.lua",
	"client/metadata.lua",
	"client/editable.lua",
	"client/weapon.lua",
	"client/stungunAmmo.lua",
	"client/clothing.lua",
	"client/throwItem.lua",
	"client/drop.lua",
	"client/carryItems.lua",
	"client/realisticArmor.lua",
	"client/shop.lua",
	"client/commands.lua",
	"client/vendingMachine.lua",
	"client/stashes.lua",
	"client/dumpsterSearch.lua",
}

server_scripts {
	"@oxmysql/lib/MySQL.lua",
	'@tgiann-core/server/databaseCreator/main.lua',
	"server/database.lua",
	"shared/itemList.lua",
	"server/hooks.lua",
	"server/webhooks.lua",
	"server/server.lua",
	"server/inventory.lua",
	"server/commands.lua",
	"server/vehicleShopTrunkSync.lua",
	"server/attachments.lua",
	"server/carryItems.lua",
	"server/dropGround.lua",
	"server/craft.lua",
	"server/FWFunctions.lua",
	"server/utils.lua",
	"server/ammo.lua",
	"server/realisticArmor.lua",
	"server/editable.lua",
	"server/convert.lua",
	"server/control.lua",
	"server/clothe.lua",
	"server/vendingMachine.lua",
	"server/stashes.lua",
	"server/dumpsterSearch.lua",
	"server/bridge/*.lua",
}

dependency '/assetpacks'