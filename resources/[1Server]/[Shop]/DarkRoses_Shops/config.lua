Config  = {}
Translations = {}

Config.Locale = 'de'

-- 'de' or 'us' time format
-- de: DD.MM.YYYY | hh:mm
-- us: MM/DD/YYYY | hh:mm
Config.dateFormat = 'de' 

Config.useOxInventory = false

-- Blacklist für Items, die nicht zum Verkauf angeboten werden können
Config.shopItemBlacklist = {
    'money',           -- Geld soll nicht verkauft werden können
    'black_money',     -- Schwarzgeld
}

-- Meta-Daten für Items beim Kauf
-- Hier kannst du für bestimmte Items Meta-Daten definieren, die beim Kauf automatisch gesetzt werden
-- Format: ['itemname'] = { metadata = { key = value, key2 = value2 } }
-- oder mit Funktion für zufällige/dynamische Werte: ['itemname'] = { metadata = function() return { key = value } end }
Config.itemMetadata = {
    ['album_p01'] = {
        metadata = {
            pack = 'po1'
        }
    },
    ['album'] = {
        metadata = {
            pack = 'po1'
        }
    },
    ['boosterpack_p01'] = {
        metadata = {
            pack = 'po1'
        }
    },
    ['boosterpack'] = {
        metadata = {
            pack = 'po1'
        }
    },
}

Config.Marker = {
    color = {r = 53, g = 104, b = 45, a = 0.5}
}

Config.Blip = {
    show = true,
    sprite = 59,
    scale = 0.7,
    color = 11, --2
    corporateBlipColor = 17,
    label = 'Shop',
    shortRange = true,
}

Config.SpecialBlips = {
    [19] = {sprite = 93, color = 27, label = 'Bar'}, -- in [] is the shop id from my247_stores the id column
    [20] = {sprite = 93, color = 27, label = 'Bar'},
    [21] = {sprite = 93, color = 27, label = 'Bar'},
    [22] = {sprite = 93, color = 27, label = 'Bar'},
    [26] = {sprite = 729, color = 2, label = 'Freizeitshop'},
}

-- Buy and sell prices for the shop
Config.BuyPrice = 2000
Config.SellPrice = 1000

Config.RankList = {
    {id = 1, name = 'Owner', label = 'Owner'},
    {id = 2, name = 'Manager', label = 'Manager'},
    {id = 3, name = 'JrManager', label = 'JrManager'},
    {id = 4, name = 'Intern', label = 'Intern'},
} 


-- When this is false you can only buy items at shops, which are owned.
Config.enableDefaultShops = true 
Config.defaultItems = {
    {id = 1, Item = 'bread', label = 'Bread', description = 'Hmmh...Tasty!', amount = 99, price = 3, category = 'Food'},
    {id = 2, Item = 'water', label = 'Water', description = 'FIJI Water with Electrolytes!', amount = 99, price = 4, category = 'Drinks'},
}
-- you can set up those special types in the database my247_stores.default_shop_type
-- Insert 'bar' there f.e. to set up those special default items
Config.specialShopTypes = {
    ['bar'] = {
        --{id = 201, Item = 'water', label = 'Water', description = 'FIJI Water with Electrolytes!', amount = 99, price = 4, category = 'Drinks'},
        --{id = 202, Item = 'sprunk', label = 'Sprunk', description = 'SPRUUUNK!', amount = 99, price = 6, category = 'Drinks'},
    },
    ['freizeit'] = {
        {id = 101, Item = 'spray', label = 'Sprühdose', description = 'Um Graffitis zu sprühen', amount = 99, price = 4, category = 'Graffiti'},
        {id = 102, Item = 'spray_remover', label = 'Putzmittel für Farbe', description = 'Um Farbe ab zu kriegen', amount = 99, price = 6, category = 'Graffiti'},
        {id = 103, Item = 'beerpong_cups', label = 'Set für Bierpong', description = 'Um Bierpong zu spielen', amount = 99, price = 6, category = 'Partyspiele'},
        {id = 104, Item = 'basketball', label = 'Basketball', description = 'Ball zum basketball spielen', amount = 99, price = 6, category = 'Sport'},
        {id = 105, Item = 'basketball_hoop', label = 'Basketball Korb', description = 'Einen Basketball Korb für Zuhause', amount = 99, price = 6, category = 'Sport'},
        {id = 106, Item = 'album', label = 'Album für Sammelkarten', description = 'Verstaue die Sammelkarten in ein Album', amount = 5, price = 6, category = 'Boosterpacks'},
        {id = 107, Item = 'boosterpack_p01', label = 'Boosterpack - P01', description = 'Sammle jetzt Sammelkarte für die Kollektion P01', amount = 5, price = 80, category = 'Boosterpacks'},
        {id = 108, Item = 'boosterpack', label = 'Boosterpack - Test', description = 'Sammle jetzt Sammelkarte für die Kollektion P01', amount = 5, price = 80, category = 'Boosterpacks'},
    },
    -- ['custom'] = {
    --     {id = 1, Item = 'bread', label = 'Bread', description = 'Hmmh...Tasty!', amount = 99, price = 3, category = 'Food'},
    --     {id = 2, Item = 'sandwich', label = 'Sandwich', description = 'Fresh, Fresher, Sandwich!', amount = 99, price = 5, category = 'Food'},
    -- },
}


-- this is the shop which is only accessible for shop owners and employees
Config.enableCorporateMarket = true
Config.corporateMarket = {
    {vec3 = vector3(-167.09, -2649.80, 6.0), name = 'Port Corporate Shop', content = 'food'},
}

Config.corporateMarketItems = {
    ['food'] = {
        {id = 301, Item = 'bread', label = 'Bread', description = 'Hmmh...Tasty!', amount = 99, price = 1, category = 'Food'},
        {id = 302, Item = 'sandwich', label = 'Sandwich', description = 'Fresh, Fresher, Sandwich!', amount = 99, price = 2, category = 'Food'},
    },
    ['drinks'] = {
        {id = 303, Item = 'water', label = 'Water', description = 'FIJI Water with Electrolytes!', amount = 99, price = 2, category = 'Drinks'},
    },
}


Translations = {
    ['de'] = {
        ['infobar_buyitems'] = 'Drücke ~g~E~s~, um einzukaufen',
        ['no_owner'] = 'Kein Besitzer',
        ['shop_not_owned'] = '~r~Dieser Shop ist nicht in Besitz!',
        ['infobar_work'] = 'Press ~g~E ~s~to work at the store',
        ['no_access'] = '~r~Kein Zugriff!',
        ['info_buy'] = 'Drücke ~g~E~s~, um den Shop für ~g~',
        ['info_buy2'] = '$ ~s~zu kaufen',
        ['info_confirm'] = '~g~Halte ~INPUT_FRONTEND_RDOWN~ ~g~für 3 Sekunden gedrückt, um den Shop für ~w~',
        ['info_confirm2'] = '$ ~g~zu kaufen! ',
        ['info_confirm_hold'] = 'Halte ~INPUT_FRONTEND_RDOWN~ für 3 Sekunden gedrückt, um den Shop für ~g~',
        ['info_confirm_hold2'] = '$ ~s~zu kaufen! ',
        ['buy_abort'] = '~r~Kaufvorgang wurde abgebrochen!',
        ['buy_item'] = '~s~Du hast Items für ~g~',
        ['buy_item2'] = '$ ~s~gekauft!',
        ['not_enough_money'] = '~r~Du hast nicht genügend Geld!',
        ['shop_purchased'] = '~y~Glückwunsch!~s~ Du hast den Laden für ~y~',
        ['shop_purchased2'] = '$ ~s~gekauft!',
        ['shop_sold'] = 'Der Shop wurde erfolgreich für ~g~',
        ['shop_sold2'] = '$ ~s~verkauft!',
        ['hired'] = '~g~Du wurdest für einen neuen Job eingestellt!',
        ['item_stored'] = '~g~Items wurden eingelagert!',
        ['item_deleted'] = 'Das Item wurde aus dem Shop ~g~entfernt~s~!',
        ['item_notenough'] = '~r~Du hast nicht so viele Items!',
        ['info_buy_not_possible'] = '~r~Dieser Laden wird nicht verkauft!',
        ['infobar_manage'] = 'Drücke ~g~E ~s~um den Laden zu verwalten',
        ['cannot_carry'] = '~r~Du kannst nichts mehr tragen!',
    },
    ['en'] = {
        ['infobar_buyitems'] = 'Press ~g~E~s~ to buy items',
        ['no_owner'] = 'No owner',
        ['shop_not_owned'] = '~r~This shop is not owned!',
        ['infobar_work'] = 'Press ~g~E ~s~to work at the store',
        ['no_access'] = '~r~No access!',
        ['info_buy'] = 'Press ~g~E~s~ to buy the shop for ~g~',
        ['info_buy2'] = '$ ~s~',
        ['info_confirm'] = '~g~Hold ~INPUT_FRONTEND_RDOWN~ ~g~for 3 seconds to buy the shop for ~w~',
        ['info_confirm2'] = '$ ~g~!',
        ['info_confirm_hold'] = 'Hold ~INPUT_FRONTEND_RDOWN~ for 3 seconds to buy the shop for ~g~',
        ['info_confirm_hold2'] = '$ ~s~!',
        ['buy_abort'] = '~r~Purchase process aborted!',
        ['buy_item'] = '~s~You bought items for ~g~',
        ['buy_item2'] = '$ ~s~!',
        ['not_enough_money'] = '~r~You do not have enough money!',
        ['shop_purchased'] = '~y~Congratulations!~s~ You bought the shop for ~y~',
        ['shop_purchased2'] = '$ ~s~!',
        ['shop_sold'] = 'The shop was successfully sold for ~g~',
        ['shop_sold2'] = '$ ~s~!',
        ['hired'] = '~g~You have been hired for a new job!',
        ['item_stored'] = '~g~Items have been stored!',
        ['item_deleted'] = 'The item has been ~g~removed~s~ from the shop!',
        ['item_notenough'] = '~r~You do not have that much items!',
        ['info_buy_not_possible'] = '~r~You can not buy this store!',
        ['infobar_manage'] = 'Press ~g~E ~s~to manage the store',
        ['cannot_carry'] = '~r~You cannot carry more!',
        
    },
}