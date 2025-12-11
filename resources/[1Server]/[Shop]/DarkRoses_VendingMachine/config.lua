Config = {}
Translation = {}

Config.Locale = 'de'

-- inventory integration
Config.useTgiannInventory = true
Config.TgiannInventoryResource = 'tgiann-inventory'

-- blacklist items that must never be sold via vending machines
Config.BlacklistedItems = {
    'money',
    'black_money',
}

-- 
Config.MenuPosition = {x = 0, y = 0}

-- ox lib support
Config.useOxInputs = true
Config.useOxMenu = true


-- 'de' or 'us' time format
-- de: DD.MM.YYYY | hh:mm
-- us: MM/DD/YYYY | hh:mm
Config.dateFormat = 'de' 

-- this makes it easier to see with which vending machine you are currently interacting
Config.ShowMarker = true

-- if the log is activated the vending owner can see who purchased something from his vending machine
-- this causes more sql requests and inserts -> usually this option can always be enabled. Only when your server has a pretty slow sql you can disable this to optimize your requests.
Config.useLog = true
Config.LogRetentionDays = 30 -- set to 0 to disable automatic cleanup

-- if this option is enabled then you can access the vending machines without an owner (default items below)
Config.enableNotOwnedVendingMachines = true

-- When enabled the money for licenses is being sent to a society
Config.useSociety = true
Config.society = 'society_justiz'
-- When enabled, there is a VAT (Mehrwertsteuer) removed from the profit of every purchase
Config.useVAT = true
Config.VATPercentage = 10
Config.VATSociety = 'society_justiz'

-- the amount of money you'll get back when you sell your vending machine
Config.SellMultiplier = 0.5

-- Auto-release empty vending machines after a certain time
-- When enabled, vending machines that have been empty for the specified time will be automatically released
-- The owner will receive the money from the vending machine's cash register to their bank account
Config.AutoReleaseEmptyMachines = true
Config.AutoReleaseAfterDays = 7 -- Number of days a machine must be empty before it gets released (default: 7 = 1 week)

Config.ignoreAllowedItems = true

Config.vendingObjects = {
    {prop = 'prop_vend_soda_02',
    --  requiredLicense = 'drive',
     banner = 'sprunkbanner',
     allowedItems = {'water', 'coke'},
     price = 1000,
     defaultContent = { -- only relevant when you enable "Config.enableNotOwnedVendingMachines"
        {itemname = 'water', itemlabel = 'Water', amount = 9999, price = 2},
        {itemname = 'bread', itemlabel = 'Bread', amount = 9999, price = 3},
     } 
    },
    {prop = 'prop_vend_coffe_01',
    -- requiredLicense = 'drive',
    banner = 'coffeebanner',
    allowedItems = {'coffee', 'coke'},
    price = 900,
    defaultContent = {} -- only relevant when you enable "Config.enableNotOwnedVendingMachines"
   },
   {prop = 'prop_vend_soda_01',
    banner = 'ecolabanner',
    allowedItems = {'water', 'coke'},
    price = 900,
    defaultContent = {} -- only relevant when you enable "Config.enableNotOwnedVendingMachines"
   },
   {prop = 'prop_vend_fridge01',
    banner = 'ecolabanner',
    allowedItems = {'coffee', 'coke'},
    price = 900,
    defaultContent = {} -- only relevant when you enable "Config.enableNotOwnedVendingMachines"
   },
   {prop = 'prop_vend_snak_01',
    banner = 'snackbanner',
    allowedItems = {'coffee', 'coke'},
    price = 900,
    defaultContent = {} -- only relevant when you enable "Config.enableNotOwnedVendingMachines"
   },
   {prop = 'prop_vend_snak_01_tu',
    banner = 'snackbanner',
    allowedItems = {'coffee', 'coke'},
    price = 900,
    defaultContent = {} -- only relevant when you enable "Config.enableNotOwnedVendingMachines"
   },
}

Config.defaultProp = 'prop_ld_can_01'
Config.itemProps = {
    ['sprunk'] = 'prop_ld_can_01',
    ['coke'] = 'prop_ecola_can',
    ['bread'] = 'prop_candy_pqs',
    ['water'] = 'prop_ld_can_01',

}

-- new allowed items
Config.Licenses = {
    ['alcohol'] = {type = 'alcohol', label = 'Alcohol-License', price = 500, allowedItems = {'beer', 'tequila'}},
    ['cigarett'] = {type = 'cigarett', label = 'Cigarett-License', price = 600, allowedItems = {'cigarett'}},
    ['sprunk'] = {type = 'sprunk', label = 'Sprunk-License', price = 100, allowedItems = {'sprunk'}},
}

Translation = {
    ['de'] = {
        ['infobar'] = 'Drücke ~g~E~s~, um etwas zu kaufen\nDrücke ~p~G~s~, um den Automaten zu verwalten',
        ['not_owned'] = '~y~Dieser Automat gehört noch niemandem! Du kannst ihn mit ~w~G ~y~kaufen',
        ['not_owned_self'] = '~r~Dir gehört dieser Automat nicht!',
        ['vending_owned'] = '~g~Du hast den Automaten erfolgreich für ~w~',
        ['vending_owned2'] = '$ ~g~gekauft!',
        ['not_enough_money'] = '~r~Du hast nicht genug Geld!',
        ['buy_vending'] = 'Automaten kaufen',
        ['price'] = 'Preis: ',
        ['buy_vending2'] = 'Automat kaufen',
        ['buy_vending2_desc'] = 'Der Automat steht zum Verkauf',
        ['buy_vend_confirm'] = '~g~Automaten kaufen',
        ['how_much_buy'] = 'Wie viel möchtest du kaufen?',
        ['not_enough_items'] = '~r~Nicht mehr genug vom gewünschten Artikel vorhanden!',
        ['inventory_full'] = '~r~Du hast nicht genug Platz im Inventar!',
        ['_stored'] = 'x vorrätig',
        ['_stored2'] = 'x ~s~vorrätig',
        ['how_much_pay_out'] = 'Wie viel möchtest du auszahlen?',
        ['payout_complete'] = '~s~ wurden ausgezahlt!',
        ['payout_impossible'] = '~r~Du kannst nicht so viel auszahlen!',
        ['took_from_vending'] = ' ~g~aus der Maschine entnommen',
        ['amount'] = 'Anzahl: ',
        ['price'] = 'Preis: ',
        ['added_to_vending'] = ' ~g~zum Automaten hinzugefügt!',
        ['license_required'] = '~r~Dieses Item kann nicht verkauft werden. Evtl. wird eine Lizenz benötigt!',
        ['blacklisted_item'] = '~r~Dieses Item darf nicht im Automaten verkauft werden!',
        ['license_unlocked'] = '~g~Du hast erfolgreich folgende Lizenz freigeschaltet: \n~w~- ',
        ['vending_sold'] = '~g~Automaten erfolgreich verkauft. Du erhältst ~w~',
        ['manage_income'] = 'Einnahmen verwalten',
        ['items'] = 'Mein Sortiment:',
        ['money_in_vending'] = 'Geld in Kasette: ',
        ['take_money'] = 'Geld abheben',
        ['click_remove'] = 'Klicke, um das Item aus dem Shop zu entfernen',
        ['add_items'] = 'Items hinzufügen',
        ['item_added'] = 'Klicke, um ',
        ['item_added2'] = ' zum Automaten hinzuzufügen',
        ['licenses'] = 'Lizenzen',
        ['unlock_licenses'] = 'Schalte Lizenzen für diesen Automaten frei',
        ['buy_license'] = 'Lizenz kaufen',
        ['log'] = 'Letzte Einkäufe',
        ['log_desc'] = 'Schaue dir deine letzten Käufe an',
        ['log2'] = 'Log',
        ['sell_vending_OX'] = 'Automaten verkaufen',
        ['sell_vending_desc'] = 'Verkaufe den Automaten für ',
        ['manage_vending'] = 'Automaten verwalten',
        ['profit_desc'] = 'Profit (insgesamt): ~g~',
        ['payout_confirm'] = '~r~Geld auszahlen',
        ['items2'] = '~b~Mein Sortiment:',
        ['click_remove2'] = 'Klicke, um die Items aus dem Shop zu ~o~entfernen',
        ['add_item'] = '~b~                        ←← ~s~Item hinzufügen ~b~→→       ',
        ['click_add'] = 'Klicke, um ~b~',
        ['click_add2'] = '~s~ zum Automaten hinzuzufügen',
        ['change_amount'] = 'Anzahl ändern',
        ['confirm_add_item'] = '~g~Item hinzufügen',
        ['no_items'] = '~o~Keine Items',
        ['sell_vending'] = '~r~Automaten verkaufen',
        ['sell_vending_desc2'] = 'Du bekommst ~b~',
        ['sell_vending_desc3'] = '$ ~s~zurück',
        ['confirm'] = '~g~Bestätigen',
        ['confirm_desc'] = 'Klicke hier, um den Automaten wirklich zu verkaufen',
        ['not_enough_sync'] = '~r~Nicht mehr genug vom gewünschten Artikel vorhanden!',
        ['auto_release_warning'] = '~o~Dein Automat ist seit %s Tagen leer! Er wird in %s Tagen automatisch freigegeben.',
        ['auto_release_complete'] = '~r~Dein Automat wurde automatisch freigegeben, da er über 1 Woche leer war. Du hast ~g~%s$~r~ auf dein Konto erhalten.',
    },
    ['en'] = {
        ['infobar'] = 'Press ~g~E~s~, to buy something\nPress ~p~G~s~, to manage the vending machine',
        ['not_owned'] = '~y~This vending machine is not owned! Buy it with ~w~G~y~',
        ['not_owned_self'] = '~r~You do not own this vending machine!',
        ['vending_owned'] = '~g~You successfully purchased this vending machine for ~w~',
        ['vending_owned2'] = '$~g~!',
        ['not_enough_money'] = '~r~You do not have enough money!',
        ['buy_vending'] = 'Buy vending machine',
        ['price'] = 'Price: ',
        ['buy_vending2'] = 'Buy vending machine',
        ['buy_vending2_desc'] = 'This vending machine is for sale',
        ['buy_vend_confirm'] = '~g~Buy vending machine',
        ['how_much_buy'] = 'How much do you want to buy?',
        ['not_enough_items'] = '~r~You can not buy that much!',
        ['inventory_full'] = '~r~You do not have enough inventory space!',
        ['_stored'] = 'x available',
        ['_stored2'] = 'x ~s~available',
        ['how_much_pay_out'] = 'How much do you want to withdraw?',
        ['payout_complete'] = '~s~ were withdrawn!',
        ['payout_impossible'] = '~r~You can not withdraw that much!',
        ['took_from_vending'] = ' ~g~took from vending',
        ['amount'] = 'Amount: ',
        ['price'] = 'Price: ',
        ['added_to_vending'] = ' ~g~added to the vending machine!',
        ['license_required'] = '~r~This item can not be sold! Maybe a license is required',
        ['blacklisted_item'] = '~r~This item can not be sold via vending machines!',
        ['license_unlocked'] = '~g~You have successfully unlocked following license: \n~w~- ',
        ['vending_sold'] = '~g~Vending machine sold. You get ~w~',
        ['manage_income'] = 'Manage income',
        ['items'] = 'My items:',
        ['money_in_vending'] = 'Available money: ',
        ['take_money'] = 'Withdraw',
        ['click_remove'] = 'Click to remove this item from vending',
        ['add_items'] = 'Add new item',
        ['item_added'] = 'Click to add ',
        ['item_added2'] = ' to the vending machine',
        ['licenses'] = 'Licenses',
        ['unlock_licenses'] = 'Unlock licenses for your vending machine',
        ['buy_license'] = 'Buy a license',
        ['log'] = 'Last purchases',
        ['log_desc'] = 'Check out your last purchases',
        ['log2'] = 'Log',
        ['sell_vending_OX'] = 'Sell vending machine',
        ['sell_vending_desc'] = 'Sell the vending machine for ',
        ['manage_vending'] = 'Manage vending machine',
        ['profit_desc'] = 'Profit (total): ~g~',
        ['payout_confirm'] = '~r~Withdraw money',
        ['items2'] = '~b~My items:',
        ['click_remove2'] = 'Cick to ~o~remove ~s~this item from vending',
        ['add_item'] = '~b~                        ←← ~s~Add new item ~b~→→       ',
        ['click_add'] = 'Click to add ~b~',
        ['click_add2'] = '~s~ to the vending machine',
        ['change_amount'] = 'Change amount',
        ['confirm_add_item'] = '~g~Add this item',
        ['no_items'] = '~o~No items',
        ['sell_vending'] = '~r~Sell vending machine',
        ['sell_vending_desc2'] = 'You will get ~b~',
        ['sell_vending_desc3'] = '$ ~s~back',
        ['confirm'] = '~g~Confirm',
        ['confirm_desc'] = 'Click here to sell the vending machine',
        ['not_enough_sync'] = '~r~Not enough of this item available!',
        ['auto_release_warning'] = '~o~Your vending machine has been empty for %s days! It will be automatically released in %s days.',
        ['auto_release_complete'] = '~r~Your vending machine was automatically released because it was empty for over 1 week. You received ~g~%s$~r~ to your bank account.',
    },
}