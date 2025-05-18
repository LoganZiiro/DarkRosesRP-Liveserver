function openInventory(id, password, level)
    local name = "selftrorage" .. id
    local storageData = config.stash[level]
    if not storageData then return end
    tgiCore.OpenStash({ stashName = name, label = "Storage", maxWeight = storageData.maxweight, slots = storageData.slots, password = password })
end

local function notify(text, type, time)
    if not time then time = 5000 end
    sendNui("app-main", "notify", {
        text = text,
        type = type,
        time = time
    })
end

RegisterNetEvent('tgiann-self-storage-v2:notify')
AddEventHandler('tgiann-self-storage-v2:notify', notify)

RegisterNUICallback("notify", function(data, cb)
    notify(data.text, data.type, data.time)
    cb("")
end)

function canRaid()
    if config.policeRaid.active then
        if not PlayerData then PlayerData = tgiCoreExports:getPlayerData() end
        local jobName = PlayerData.job.name
        local grade = config.framework == "qb" and tonumber(PlayerData.job.grade.level) or tonumber(PlayerData.job.grade)
        local configJobData = config.policeRaid.jobs[jobName]
        return configJobData?[grade]
    end
    return false
end

function getItemImg(item)
    return item.image or (item.name .. config.itemIMGExtension)
end
