-- Lovely App (Dating) - Client

local function RefreshBadge()
  local badge = Phone.API.TriggerServerEvent("lovely:getBadge")
  SetNotifications("lovely", badge and badge.total or 0)
end

AddEventHandler("phone:open", function()
  RefreshBadge()
end)

AddEventHandler("phone:onNotify", function(notification)
  if notification.app == "lovely" then
    RefreshBadge()
    if Phone.Open then
      local badge = Phone.API.TriggerServerEvent("lovely:getBadge")
      SendNUIMessage({
        type = "lovelyBadge",
        badge = badge
      })
    end
  end
end)

-- Server sagt: Daten haben sich geaendert -> UI laedt neu
RegisterNetEvent("lovely:refresh", function(what)
  SendNUIMessage({
    type = "lovelyRefresh",
    what = what
  })
end)

-- Profil
RegisterNUICallback("lovely:getProfile", function(data, cb)
  cb(Phone.API.TriggerServerEvent("lovely:getProfile"))
end)

RegisterNUICallback("lovely:createProfile", function(data, cb)
  cb(Phone.API.TriggerServerEvent("lovely:createProfile", data))
end)

RegisterNUICallback("lovely:updateProfile", function(data, cb)
  cb(Phone.API.TriggerServerEvent("lovely:updateProfile", data))
end)

RegisterNUICallback("lovely:deleteProfile", function(data, cb)
  cb(Phone.API.TriggerServerEvent("lovely:deleteProfile"))
end)

RegisterNUICallback("lovely:resetSwipes", function(data, cb)
  cb(Phone.API.TriggerServerEvent("lovely:resetSwipes"))
end)

-- Swipe-Deck
RegisterNUICallback("lovely:getDeck", function(data, cb)
  cb(Phone.API.TriggerServerEvent("lovely:getDeck"))
end)

RegisterNUICallback("lovely:swipe", function(data, cb)
  cb(Phone.API.TriggerServerEvent("lovely:swipe", data.targetId, data.action))
end)

RegisterNUICallback("lovely:rewind", function(data, cb)
  cb(Phone.API.TriggerServerEvent("lovely:rewind", data.targetId))
end)

-- Likes
RegisterNUICallback("lovely:getLikes", function(data, cb)
  cb(Phone.API.TriggerServerEvent("lovely:getLikes"))
end)

RegisterNUICallback("lovely:markLikesSeen", function(data, cb)
  Phone.API.TriggerServerEvent("lovely:markLikesSeen")
  RefreshBadge()
  cb("OK")
end)

-- Matches & Chat
RegisterNUICallback("lovely:getMatches", function(data, cb)
  cb(Phone.API.TriggerServerEvent("lovely:getMatches"))
end)

RegisterNUICallback("lovely:getMessages", function(data, cb)
  local result = Phone.API.TriggerServerEvent("lovely:getMessages", data.matchId)
  RefreshBadge()
  cb(result)
end)

RegisterNUICallback("lovely:sendMessage", function(data, cb)
  cb(Phone.API.TriggerServerEvent("lovely:sendMessage", data.matchId, data.content))
end)

RegisterNUICallback("lovely:unmatch", function(data, cb)
  cb(Phone.API.TriggerServerEvent("lovely:unmatch", data.matchId))
end)

-- Badge
RegisterNUICallback("lovely:getBadge", function(data, cb)
  local badge = Phone.API.TriggerServerEvent("lovely:getBadge")
  SetNotifications("lovely", badge and badge.total or 0)
  cb(badge)
end)
