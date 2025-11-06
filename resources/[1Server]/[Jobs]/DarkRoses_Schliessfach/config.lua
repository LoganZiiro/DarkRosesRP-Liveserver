Config = {}
Config.Locale = 'de'

Config.DebugMode = false -- Enable this mode to use the command /createLocker! You can restart the script without any problems

-- Admin Settings
Config.UseAdminCheck = true -- Wenn true, können Admins den /createLocker Command nutzen (unabhängig vom DebugMode)
Config.AdminCheckType = 'group' -- 'ace' für ACE Permissions oder 'group' für ESX Gruppen
Config.AdminAcePermission = 'mylockers.admin' -- ACE Permission für Admins (wenn AdminCheckType = 'ace')
Config.AdminGroups = {'superadmin', 'admin'} -- ESX Gruppen mit Admin-Rechten (wenn AdminCheckType = 'group')

Config.useESXClothesData = false -- Clothing is saved in esx_addonaccount. 
Config.useMyClothesAPI = false -- Optimized API to work with a Multichar script. If you don't use myProperties, you need to edit your property script!
Config.useESXWeightSystem = true

Config.MaxWeight = 25000
Config.MaxSlots = 20

-- Jobgrade Settings für Schließfach-Erstellung
Config.AllowedJobGrades = {8, 9, 10, 11, 12} -- Jobgrades, die Schließfächer erstellen können
Config.LockerCreatePrice = 100 -- Preis für die Erstellung eines Schließfachs

-- JD_Logs Settings
Config.UseJDLogs = false -- Setze auf true, wenn JD_logsV3 aktiviert ist, sonst false

Translation = {
    ['de'] = {
        ['ammo'] = 'Munition',
        ['how_much'] = 'Wie viel soll entnommen werden?',
        ['how_much_deposit'] = 'Wie viel soll weggelegt werden?',
        ['not_enough_money'] = '~r~Du hast nicht genügend Geld!',
        ['not_enough_money_in_locker'] = '~r~Du hast nicht genügend Geld im Schließfach!',
        ['money_withdraw_from_locker'] = '$ aus dem Schleißfach genommen',
        ['money_added_to_locker'] = '$ wurden in das Schleißfach gelegt',
        ['infobar_open'] = 'Drücke ~g~E~s~, um auf das Schließfach zuzugreifen',
        ['wrong_password'] = '~o~Falsches Passwort',
        ['insert_password'] = 'Passwort eingeben',
        ['collector_title'] = 'Schließfächer',
        ['locker_id'] = 'Locker-ID: ',
        ['locker_desc'] = 'Passwort oder Keycard zum Öffnen benötigt!',
        ['access'] = 'Zugreifen',
        ['access_desc'] = 'Das Schleißfach öffnen',
        ['money'] = '~g~Geld',
        ['money_desc'] = 'Geld nehmen oder weglegen',
        ['blackmoney'] = '~o~Schwarzgeld',
        ['blackmoney_desc'] = 'Schwarzgeld nehmen oder weglegen',
        ['deposit'] = 'Hineinlegen',
        ['withdraw'] = 'Herausnehmen',
        ['how_much_money_deposit'] = 'Wie viel möchtest du weglegen',
        ['how_much_money_withdraw'] = 'Wie viel möchtest du herausnehmen?',
        ['how_many_items'] = 'Wie viel?',
        ['not_enough_items_in_locker'] = '~r~Es sind nicht genügend Items im Schließfach',
        ['store_items'] = '~b~Gegenstände einlagern',
        ['change_password'] = 'Passwort ändern',
        ['enter_new_password'] = 'Neues Passwort eingeben',
        ['change_spindname'] = 'Beschriftung ändern',
        ['enter_new_spindname'] = 'Neue Beschriftung eingeben',
        ['password_changed'] = '~g~Neues Passwort zu ~w~',
        ['password_changed2'] = ' ~g~geändert.',
        ['close'] = 'Schließen',
        ['create_locker'] = 'Schließfach erstellen',
        ['too_heavy'] = '~r~Du kannst nicht so viel tragen!',
        ['not_enough_items'] = '~r~Du hast nicht genug davon!',
        ['outfit_use'] = 'Klamotten anziehen',
        ['outfit_remove'] = 'Klamotten löschen',
        ['outfit_removed'] = 'Das Outfit ~y~',
        ['outfit_removed2'] = ' ~s~wurde gelöscht.',
        ['saved_outfits'] = 'Gespeicherte Outfits',
    },
    ['en'] = {
        ['ammo'] = 'ammo',
        ['how_much'] = 'How much you want to take?',
        ['how_much_deposit'] = 'How much you want to put in the locker?',
        ['not_enough_money'] = '~r~You do not have enough money!',
        ['not_enough_money_in_locker'] = '~r~You do not have enough money in the locker!',
        ['money_withdraw_from_locker'] = '$ removed from the locker',
        ['money_added_to_locker'] = '$ put in the locker',
        ['infobar_open'] = 'Press ~g~E~s~, to access the locker',
        ['wrong_password'] = '~o~Wrong password! Try again..',
        ['insert_password'] = 'Enter password',
        ['collector_title'] = 'Select a locker',
        ['locker_id'] = 'Locker-ID: ',
        ['locker_desc'] = 'Password or keycard required to open!',
        ['access'] = 'Access',
        ['access_desc'] = 'Access money, items and weapons from this locker',
        ['money'] = '~g~Money',
        ['money_desc'] = 'Deposit or withdraw money',
        ['blackmoney'] = '~o~Blackmoney',
        ['blackmoney_desc'] = 'Deposit or withdraw blackmoney',
        ['deposit'] = 'Put',
        ['withdraw'] = 'Take',
        ['how_much_money_deposit'] = 'How much you want to deposit?',
        ['how_much_money_withdraw'] = 'How much you want to withdraw?',
        ['how_many_items'] = 'How many?',
        ['not_enough_items_in_locker'] = '~r~There are not enough items in the locker!',
        ['store_items'] = '~b~Store items',
        ['change_password'] = 'Change password',
        ['enter_new_password'] = 'Enter new password',
        ['password_changed'] = '~g~The password was changed to ~w~',
        ['password_changed2'] = '~g~.',
        ['close'] = 'Close',
        ['create_locker'] = 'Create locker',
        ['too_heavy'] = '~r~You can not carry that much!',
        ['not_enough_items'] = '~r~You do not have enough items!',
        ['outfit_use'] = 'Put on clothes',
        ['outfit_remove'] = 'Remove clothes',
        ['outfit_removed'] = 'The outfit ~y~',
        ['outfit_removed2'] = ' ~s~was removed.',
        ['saved_outfits'] = 'Saved outfits',
    },
}