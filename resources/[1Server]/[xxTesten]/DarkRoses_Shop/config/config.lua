Config = Config or {}

Config.Locale = 'de'
Config.Debug = true

Config.NotifyProgress = true

Config.Framework = 'esx'
Config.InventoryResource = 'tgiann-inventory'
Config.TargetResource = 'ox_target'

Config.UseCashForPurchases = true

Config.Accounts = {
    purchase = 'bank',
    upgrade = 'bank',
    saleDeposit = 'bank'
}

Config.Notify = function(target, message, messageType)
    messageType = messageType or 'info'

    if target == 0 then
        print(('Notify [%s]: %s'):format(messageType, message))
        return
    end

    if messageType == 'success' then
        TriggerClientEvent('esx:showNotification', target, ('~g~%s~s~'):format(message))
    elseif messageType == 'error' then
        TriggerClientEvent('esx:showNotification', target, ('~r~%s~s~'):format(message))
    else
        TriggerClientEvent('esx:showNotification', target, message)
    end
end

Config.ShopDefaults = {
    baseSlots = 5,
    baseMaxStock = 10,
    xpPerItem = 10,
    saleTaxPercent = 0,
    offlinePayout = true,
    allowDefaultListings = true,
    defaultListings = {
        {
            item = 'bread',
            label = 'Brot',
            price = 10,
            slot = 1,
            infinite = true
        },
        {
            item = 'water',
            label = 'Wasser',
            price = 8,
            slot = 2,
            infinite = true
        }
    }
}

Config.Levels = {
    [1] = {
        label = 'Start-up',
        xpRequired = 0,
        description = 'Beginne deine Karriere als Händler',
        unlocks = {}
    },
    [2] = {
        label = 'Verkäufer',
        xpRequired = 500,
        description = 'Schalte zusätzliche Verkaufsslots frei',
        unlocks = { 'slots' }
    },
    [3] = {
        label = 'Händler',
        xpRequired = 1250,
        description = 'Erhöhe dein Lager pro Artikel',
        unlocks = { 'storage' }
    },
    [4] = {
        label = 'Unternehmer',
        xpRequired = 2500,
        description = 'Aktiviere Kartenzahlung für deine Kunden',
        unlocks = { 'card' }
    }
}

Config.Upgrades = {
    slots = {
        label = 'Zusätzliche Verkaufsslots',
        description = 'Erweitert die Anzahl gleichzeitiger Angebote',
        levelRequired = 2,
        cost = 25000,
        addSlots = 3,
        maxPurchases = 3
    },
    storage = {
        label = 'Erweitertes Lager',
        description = 'Erhöht die maximale Stückzahl pro Angebot',
        levelRequired = 3,
        cost = 30000,
        addCapacity = 15,
        maxPurchases = 2
    },
    card = {
        label = 'Kartenzahlung',
        description = 'Erlaubt Kunden mit Karte zu bezahlen',
        levelRequired = 4,
        cost = 45000,
        maxPurchases = 1
    }
}

Config.Management = {
    allowRename = true,
    renameCost = 5000
}

Config.LocaleStrings = {
    noFunds = 'Nicht genügend Geld.',
    notOwner = 'Du besitzt diesen Shop nicht.',
    alreadyOwned = 'Dieser Shop ist bereits vergeben.',
    purchaseSuccess = 'Du hast den Shop erfolgreich gekauft.',
    inventoryMissing = 'Dir fehlen die benötigten Items.',
    listingUpdated = 'Verkaufsplatz aktualisiert.',
    listingRemoved = 'Verkaufsplatz geleert und Ware zurückgegeben.',
    purchaseItem = 'Kauf abgeschlossen.',
    insufficientStock = 'Nicht genügend Bestand verfügbar.',
    upgradePurchased = 'Upgrade erfolgreich gekauft.',
    upgradeUnavailable = 'Dieses Upgrade ist nicht verfügbar.',
    balanceWithdrawn = 'Guthaben ausgezahlt.'
}

Config.InventoryBridge = {}


