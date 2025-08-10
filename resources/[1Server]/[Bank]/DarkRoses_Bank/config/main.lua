-- Main Configuration File

Config = {}
Config.Debug = true
Config.Currency = "$"
Config.BankName = "Los Santos Bank"

-- Framework Settings
Config.Framework = "esx" -- esx, qb-core
Config.Inventory = "ox_inventory" -- ox_inventory, qb-inventory

-- UI Settings
Config.UI = {
    Theme = "dark", -- dark, light
    Language = "de", -- de, en, fr, es
    EnableAnimations = true,
    LoadingTimeout = 10000 -- 10 seconds
}

-- Performance Settings
Config.Performance = {
    UpdateInterval = 1000, -- ms
    MaxTransactionsPerPage = 50,
    CachePlayerData = true,
    OptimizeQueries = true
}