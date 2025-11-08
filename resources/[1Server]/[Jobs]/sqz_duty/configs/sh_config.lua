Config = {}


Config.ESXVersion = 'legacy' -- legacy/old
Config.CustomEvents = {
    ['esx:getSharedObject'] = 'esx:getSharedObject', -- keep it like this if you have Config.ESXVersion = 'legacy'
    ['esx:setJob'] = 'esx:setJob'
}

Config.Locale = 'de' -- Language [en / cs]
Config.DrawDistance = 1.5 -- Distance from which will be the point visible
Config.AllowReportInEveryWhere = false -- Enables /duty which can be used from anywhere on the map
Config.UseTarget = true -- Whether to use qtarget or a normal marker
-- If you use qtarget, you must use the latest version from overextended, or you might have to edit the client_edit.lua to make it work properly
-- Also there is a dependency PolyZone (https://github.com/mkafrin/PolyZone)
-- You can create multiple locations for all the points, just follow the Mission Row template
-- To create a new location, it is suggested to use the creation script from PolyZone (https://github.com/mkafrin/PolyZone/wiki/Using-the-creation-script)
Config.Points = { -- Locations where the players will be able to go on/off duty

    {
        Loc = vector3(605.89227294922, 5.4733834266663, 71.136749267578),
        BoxZones = {
            ['oxtarget'] = {
                {
                    vector3(605.89227294922, 5.4733834266663, 71.136749267578), 3, 3, {
                        name="Polizei",
                        heading=340,
                        size = vector3(10, 10, 10)
                    }
                }
            },
        },
        Jobs = {
            ['police'] = 0,
            ['offpolice'] = 0
        }
    }

}

Config.TrackedJobs = { -- Time of players with these jobs will be counted to the database + Discord daily report
    ['police'] = true
}

Config.SpecialJobs = { -- List of jobs that will go to other job
    ['mafia'] = 'ballas' -- For example, if you are mafia, you will go to ballas if this is enabled
}

Config.BossGrades = { -- You can add as much boss job grades as you want to
    ['rang12'] = true,
    ['you other boss grade if you have'] = true
}
