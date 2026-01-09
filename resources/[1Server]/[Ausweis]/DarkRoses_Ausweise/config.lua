cfg = {}
Translation = {}

cfg.Locale = 'de'
cfg.cardsPosition = "right top" -- Combinations of left, middle, right and top, bottom
-- 'de' or 'us' time format
-- de: DD.MM.YYYY | hh:mm
-- us: MM/DD/YYYY | hh:mm
cfg.dateFormat = 'de' 

-- PROPERTIES --
cfg.useMyProperties = true
cfg.useQuasarHousing = false
-- PROPERTIES --

-- USABLE ITEMS
cfg.enableUseableItems = true
-- you have to add those items to your database/inventory in order to use it!
cfg.useableItems = { 
    {item = 'personalausweis', type = 'idcard'},
}

--

-- CONTROLS --
--
cfg.Command = 'documents'
cfg.useChangeMailCommand = false
cfg.changeMailCommand = 'changeMail'

-- Key
cfg.useKey = false
cfg.Key = 311

-- OPEN TRIGGER
-- TriggerClientEvent('myDocuments:open')
-- Can be used from every script

cfg.AbortKey = 177
cfg.AbortKeyName = 'INPUT_CELLPHONE_CANCEL'
cfg.ScreenshotKey = 38 -- E-Taste (38)
cfg.ScreenshotKeyName = 'E'
--
-- CONTROLS --

cfg.defaultMailSuffix = '@ls.com'

-- PHONE --
cfg.phoneNumberColumn = 'phone_number' -- in users

-- Some phones do not use a coulumn only for the phone number and use a column like 'charinfo' instead. Then enable this
-- Example: qs_phone
cfg.useSpecialPhoneColumn = false
cfg.specialPhoneColumn = 'charinfo'
cfg.useQSSmartphone = false
cfg.phoneEntry = 'phone'
-- PHONE --

-- AUTOMATISCHES PERSONALAUSWEIS-FOTO
cfg.persoPhoto = {
    enabled = true,
    command = 'persobild',
    adminGroups = {'admin', 'superadmin'},
    capturePosition = { x = -1299.2642, y = -574.2675, z = 34.3749, heading = 48.0836 },
    animation = 'airforce01',
    captureDelay = 2000, -- Millisekunden bis der Screenshot ausgelöst wird
    lockPlayer = true, -- Bewegung während des Fotos sperren
    zipline = {
        url = 'https://files.darkroses-rp.de/',
        apiToken = 'MTc2NDg2NTI1NTI4MQ==.NjU4NTkxMDEyZmVlYzQyN2Y3MjkyNmIzNTljOWJlNDQuMTIzYTg1OTk4OTQ1NTZhNWQ3NzQwMTg5YmY3MjBiNzhiZGE3Y2RlYjhlMmVhMzBlODVjODhmNzc2NDcxNzk1ZjRkMjY0MzM3MzA0NDE4MjE4Yjg4NzNkZTk5NjdjM2E4NDczYmJhMDE5NGU4MDkxNGVlYTg2ODgxZWFjMzlhYWRlNGViMWNhMTcyYmJjZjk0YzFiOGE3NzY5ZGFlOWVhMg==',
        folderId = 'cmirn6rcg00oi01pgs2feipn4',
        fieldName = 'file'
    },
    camera = {
        offset = { x = 0.0, y = 0.55, z = 0.75 }, -- relative Position der Kamera zum Spieler
        lookAtOffset = { x = 0.0, y = 0.05, z = 0.65 }, -- Zielpunkt, auf den die Kamera schaut
        fov = 36.0 -- kleinerer Wert = näher am Gesicht
    }
}

Translation = {
    ['de'] = {
        ['idcard'] = 'Personalausweis',
        ['visa'] = 'Visum',
        ['drive'] = 'Führerschein',
        ['hunting'] = 'Jagdschein',
        ['fly'] = 'Pilotenlizenz',
        ['boat'] = 'Bootführerschein',
        ['weapon'] = 'Waffenschein',
        ['lawyer'] = 'Anwaltsausweis',
        ['lspd'] = 'Dienstausweis (LSPD)',
        ['lsmd'] = 'Dienstausweis (LSMD)',
        ['business'] = 'Visitenkarte',
        ['car'] = 'Auto',
        ['bike'] = 'Motorrad',
        ['truck'] = 'LKW',
        ['dmv'] = 'Theoretischer Führerschein',
        ['infobar_1'] = ' um das Dokument zu speichern',
        ['infobar_2'] = ' um das Dokument zu schließen',
        ['keymapping_desc'] = 'Open Documents',
        ['no_nearby'] = '~r~Es ist niemand in deiner Nähe!',
        ['no_property'] = 'No property',
        ["giveLicenseTarget"] = "Deine Lizenzen wurden ~y~verändert~s~!",
        ["giveLicenseSender"] = "Lizenzen ~g~ergfolgreich~s~ aktualisiert!",
        ["mail_changed"] = '~g~Mail wurde erfolgreich geändert!',
    },

    ['en'] = {
        ['idcard'] = 'ID Card',
        ['visa'] = 'Visa',
        ['drive'] = 'Driving License',
        ['hunting'] = 'Hunting License',
        ['fly'] = 'Aircraft License',
        ['boat'] = 'Boating License',
        ['weapon'] = 'Weapon License',
        ['lawyer'] = 'Lawyers License',
        ['lspd'] = 'LSPD ID Card',
        ['lsmd'] = 'LSMD ID Card',
        ['business'] = 'Business Card',
        ['car'] = 'Car',
        ['bike'] = 'Bike',
        ['truck'] = 'Truck',
        ['dmv'] = 'Theoretical drivers license',
        ['infobar_1'] = ' to save the document',
        ['infobar_2'] = ' to close the document',
        ['keymapping_desc'] = 'Open Documents',
        ['no_nearby'] = '~r~There is nobody nearby!',
        ['no_property'] = 'No property',
        ["giveLicenseTarget"] = "You licenses were ~y~updated~s~!",
        ["giveLicenseSender"] = "Licenses ~g~successfully~s~ updated!",
        ["mail_changed"] = '~g~Mail successfully changed!',
    },
}

cfg.documentlist = {
    {label = Translation[cfg.Locale]['idcard'], requiredLicense = {'idcard'}, requiredJob = nil, type = 'idcard'},
    {label = Translation[cfg.Locale]['visa'], requiredLicense = nil, requiredJob = nil, type = 'visa'},
    {label = Translation[cfg.Locale]['drive'], requiredLicense = {'dmv', 'drive_a', 'drive_b'}, requiredJob = nil, type = 'drive'},
    {label = Translation[cfg.Locale]['hunting'], requiredLicense = {'hunting'}, requiredJob = nil, type = 'hunting'},
    {label = Translation[cfg.Locale]['fly'], requiredLicense = {'aircraft'}, requiredJob = nil, type = 'fly'},
    {label = Translation[cfg.Locale]['boat'], requiredLicense = {'boating'}, requiredJob = nil, type = 'boat'},
    {label = Translation[cfg.Locale]['weapon'], requiredLicense = {'weapon'}, requiredJob = nil, type = 'weapon'},
    {label = Translation[cfg.Locale]['lawyer'], requiredLicense = nil, requiredJob = {'lawyer', 'police'}, type = 'lawyer'},
    {label = Translation[cfg.Locale]['lspd'], requiredLicense = nil, requiredJob = {'police', 'lspd'}, type = 'pd'},
    {label = Translation[cfg.Locale]['lsmd'], requiredLicense = nil, requiredJob = {'ambulance'}, type = 'md'},
    {label = Translation[cfg.Locale]['business'], requiredLicense = nil, requiredJob = nil, type = 'businessCard'},
}

cfg.giveableLicenses = {
    {label = Translation[cfg.Locale]['idcard'], type = "idcard", requiredJob = {"police"}, requiredLicense = ""},
    {label = Translation[cfg.Locale]['weapon'], type = "weapon", requiredJob = {"police"}, requiredRank = {"officer"}, requiredLicense = ""},
    {label = Translation[cfg.Locale]['hunting'], type = "hunting", requiredJob = {"police"}, requiredLicense = ""},
    {label = Translation[cfg.Locale]['fly'], type = "aircraft", requiredJob = {"police"}, requiredLicense = ""},
    {label = Translation[cfg.Locale]['bike'], type = "bike", requiredJob = {"police"}, requiredLicense = ""},
    {label = Translation[cfg.Locale]['truck'], type = "truck", requiredJob = {"police"}, requiredLicense = ""},
    {label = Translation[cfg.Locale]['dmv'], type = "dmv", requiredJob = {"police"}, requiredLicense = ""},
    {label = Translation[cfg.Locale]['car'], type = "drive", requiredJob = {"police"}, requiredLicense = ""},
    {label = Translation[cfg.Locale]['boat'], type = "boat", requiredJob = {"police"}, requiredLicense = ""},
}

cfg.drivingLicenseContent = {
    {databasename = 'drive', label = Translation[cfg.Locale]['car']},
    {databasename = 'drive_bike', label = Translation[cfg.Locale]['bike']},
    {databasename = 'drive_truck', label = Translation[cfg.Locale]['truck']},
}

-- If you enable this also go to the fxmanifest and reenable the NativeUI line at client scripts
cfg.useNativeUI = true -- not recommended