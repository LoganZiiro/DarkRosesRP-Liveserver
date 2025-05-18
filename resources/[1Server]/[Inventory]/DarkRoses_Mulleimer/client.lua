local Debug = false
ESX = exports.es_extended:getSharedObject()

-- Configuration for all trash types in one place
local trashTypes = {
    {
        name = "Müllcontainer",
        prefix = "m1_",
        props = {
            684586828, 577432224, 2707782415, 218085040, 666561306, 4236481708, 
            4088277111, 1511880420, 682791951, 651101403, 3494622444, 2198652888, 
            4236875256, 122303831, 3792063141, 998415499, 1748268526
        },
        maxWeight = 1100000,
        slots = 100,
        icon = "fa-solid fa-dumpster"
    },
    {
        name = "Mülleimer",
        prefix = "m2_",
        props = {
            1614656839, 1437508529, 1329570871, 1143474856, 865150065, 682422711, 
            2285017066, 234941195, 4164154385, 4250026252, 1792999139, 1951313592, 
            122303831, 2880576501, 2634705893, 1919238784, 2785812097, 2316817925, 
            1081399034, 3977789650, 1233216915, 3953524871, 74073934, 274859350, 
            437765445, 275188277, 16567861, 1291456491, 3145026922, 2822763352, 
            2464174121, 234941195, 2488130301, 751349707, 4179196157, 2198842852, 
            3106234174, 3368015847, 3965551402, 1380691550, 3070327566, 4212938575, 673826957
        },
        maxWeight = 60000,
        slots = 20,
        icon = "fa-solid fa-trash-can"
    },
    {
        name = "Mülltonne",
        prefix = "m3_",
        props = {
            3198190107, 354692929, 2012837021, 2051806701, 2868958492, 3826337632, 
            3640092973, 3107680657, 4201147406, 909943734, 173513051, 3198190107, 
            4164154385, 474896541, 4066370557, 3881769092, 3881769092
        },
        maxWeight = 120000,
        slots = 30,
        icon = "fa-solid fa-trash"
    }
}

-- Function to register all trash bins with ox_target
local function RegisterTrashBins()
    if Debug then
        print("Registering trash bins with ox_target")
    end
    
    -- Register each trash type
    for trashTypeIndex, trashType in ipairs(trashTypes) do
        -- Register target for this trash type
        exports.ox_target:addModel(trashType.props, {
            {
                name = 'trash_' .. trashTypeIndex,
                icon = trashType.icon,
                label = trashType.name .. ' öffnen',
                distance = 2.0,
                onSelect = function(data)
                    -- Get coords of the targeted entity to create a unique ID
                    local coords = GetEntityCoords(data.entity)
                    local invID = coords.x + coords.y + coords.z + 10000
                    
                    if Debug then
                        print('Opening ' .. trashType.name .. ' with ID: ' .. trashType.prefix .. invID)
                    end
                    
                    -- Open the inventory with the appropriate settings
                    local other = {
                        maxweight = trashType.maxWeight,
                        slots = trashType.slots
                    }
                    
                    TriggerServerEvent("inventory:server:OpenInventory", "stash", trashType.prefix .. invID, other)
                    TriggerEvent("inventory:client:SetCurrentStash", trashType.prefix .. invID)
                    
                    -- Send notification
                    exports['DarkRoses_Notify']:Notify(
                        trashType.name, 
                        "Du durchsuchst den " .. trashType.name, 
                        "primary", 
                        3000, 
                        trashType.icon
                    )
                end
            }
        })
        
        if Debug then
            print("Registered " .. #trashType.props .. " models for " .. trashType.name)
        end
    end
end

-- Register trash incineration point with ox_target
local function RegisterTrashIncinerator()
    -- Add permanent object to mark the incinerator location
    local incineratorPos = vector3(-345.91, -1556.38, 25.23)
    
    -- Create a permanent object for the incineration point
    if not HasModelLoaded(`prop_dumpster_01a`) then
        RequestModel(`prop_dumpster_01a`)
        while not HasModelLoaded(`prop_dumpster_01a`) do
            Wait(10)
        end
    end
    
    if not DoesObjectOfTypeExistAtCoords(incineratorPos.x, incineratorPos.y, incineratorPos.z, 1.0, `prop_dumpster_01a`, true) then
        local incineratorObj = CreateObject(`prop_dumpster_01a`, incineratorPos.x, incineratorPos.y, incineratorPos.z - 1.0, false, false, false)
        SetEntityHeading(incineratorObj, 0.0)
        FreezeEntityPosition(incineratorObj, true)
        SetEntityAsMissionEntity(incineratorObj, true, true)
    end
    
    -- Add a target zone that's more visible
    exports.ox_target:addBoxZone({
        coords = incineratorPos,
        size = vector3(2.5, 2.5, 2.5),
        rotation = 0,
        debug = Debug,
        name = 'trash_incinerator',
        options = {
            {
                name = 'trash_incinerator_open',
                icon = 'fa-solid fa-fire',
                label = 'Müllverbrennung öffnen',
                distance = 3.0,
                onSelect = function()
                    local other = {
                        maxweight = 9990000,
                        slots = 100
                    }
                    
                    TriggerServerEvent("inventory:server:OpenInventory", "stash", "muellverbrennungsanlage", other)
                    TriggerEvent("inventory:client:SetCurrentStash", "muellverbrennungsanlage")
                    
                    -- Send notification
                    exports['DarkRoses_Notify']:Notify(
                        "Müllverbrennungsanlage", 
                        "Die Verbrennung dauert bis zu 7 Tagen. Also kommt später wieder und überprüfe ob der Müll komplett verbrannt ist", 
                        "primary", 
                        8000, 
                        "fa-solid fa-fire"
                    )
                end
            }
        }
    })
    
    if Debug then
        print("Registered trash incinerator at -345.91, -1556.38, 25.23")
    end
end

-- Initialize everything when resource starts
CreateThread(function()
    -- Wait a moment for other resources to load
    Wait(1000)
    
    -- Register all the targets
    RegisterTrashBins()
    RegisterTrashIncinerator()
    
    if Debug then
        print("DarkRoses_Mulleimer initialized with ox_target integration")
    end
end)