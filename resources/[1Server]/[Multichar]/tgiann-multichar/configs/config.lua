--[[
  - this script needs tgiann-core script to work, you can download the script from your keymaster account
    Start tgiann-core script after es_extented/qb-core script and before tgiann-* scripts
    Adjust the tgiann-core config file according to the framework you are using

    ⚠️ INSTALLATION ⚠️; https://tgiann.gitbook.io/tgiann/scripts/tgiann-multicharacter-+-spawn-selector/installation

]]

tgiCoreExports                = exports["tgiann-core"]
config                        = tgiCoreExports:getConfig()

config.tgiann_clothing        = GetResourceState("tgiann-clothing") ~= "missing" -- https://tgiann.tebex.io/package/6271462
config.tgiann_house           = GetResourceState("tgiann-house") ~= "missing"    -- https://tgiann.tebex.io/package/4946760
config.qb_apartments          = GetResourceState("qb-apartments") ~= "missing"   -- if you are using qb-aparment, start the multichar script after qb-aparment
config.qb_houses              = GetResourceState("qb-houses") ~= "missing"
config.illenium_appearance    = GetResourceState("illenium-appearance") ~= "missing"
config.qs_housing             = GetResourceState("qs-housing") ~= "missing"
config.origen_housing         = GetResourceState("origen_housing") ~= "missing"
config.crm_appearance         = GetResourceState("crm-appearance") ~= "missing"
config.rcore_clothing         = GetResourceState("rcore_clothing") ~= "missing"
config.nolag_properties       = GetResourceState("nolag_properties") ~= "missing"
config.ps_housing             = GetResourceState("ps-housing") ~= "missing"

config.identifier             = {
  column = "license",
  -- if you are using qbox make it type to "license2" because qbox uses license2(you can check from your players table)
  type = "license" -- "license"  -  "steam"  -  "fivem"  -  "discord"
}

config.databaseBirthDayFormat = "DD/MM/YYYY"                       -- Format of the birth date in the database, you can change it to "MM/DD/YYYY" or "YYYY/MM/DD" or "DD-MM-YYYY" etc. (Only works when creating a character)
config.defaultSpawn           = vector3(-1035.71, -2731.87, 12.86) -- Default spawn coords if you have start apartments disabled on qb or using esx
config.randomHat              = false                              -- Wear random hats on the character on the identy screen
config.face                   = {                                  -- Face number of the character on the identy screen - https://imgur.com/JE3gAn6
  male = 4,
  female = 40
}

config.selectableLanguages    = {
  active = false,
  languages = {
    {
      value = "en",
      img = "https://cfx-nui-tgiann-core/ui/flags/en.webp",
    },
    {
      value = "tr",
      img = "https://cfx-nui-tgiann-core/ui/flags/tr.webp",
    },
  }
}

config.blackListNames         = {
  "admin",
  "moderator",
  "support",
  "helper",
  "owner",
  "developer",
  "staff",
  "police",
  "sheriff",
  "judge",
  "mayor",
  "god",
  "jesus",
  "allah",
  "buddha",
  "hitler",
  "stalin",
  "fuck",
  "shit",
  "bitch",
  "asshole",
  "nigger",
  "faggot",
  "retard",
  "whore",
  "slut",
  "cunt",
  "pussy",
  "dick",
  "cock",
  "penis",
  "vagina",
  "sex",
  "porn",
  "xxx",
  "anal",
  "oral",
  "masturbate",
  "cumshot",
  "orgasm",
  "69",
  "420",
  "666",
  "911",
  "test",
  "testing",
  "player",
  "user",
  "character",
  "char",
  "npc",
  "bot",
  "noob",
  "newbie",
  "guest",
  "anonymous",
  "unknown",
  "null",
  "undefined",
  "system",
  "server",
  "console"
}


config.test  = false
config.langs = {} -- don't change
