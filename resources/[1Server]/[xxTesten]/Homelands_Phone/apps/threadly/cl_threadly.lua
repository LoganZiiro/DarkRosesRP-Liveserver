-- Threadly App - Client

local function RefreshNotifications()
  local notifications = Phone.API.TriggerServerEvent("threadly:getNotifications")
  SetNotifications("threadly", notifications)
end

AddEventHandler("phone:open", function()
  RefreshNotifications()
end)

AddEventHandler("phone:onNotify", function(notification)
  if notification.app == "threadly" then
    RefreshNotifications()
    if Phone.Open then
      local notifications = Phone.API.TriggerServerEvent("threadly:getNotifications")
      SendNUIMessage({
        type = "threadlyBadge",
        notifications = notifications
      })
    end
  end
end)

AddEventHandler("phone:uninstallApp", function(app)
  if app == "threadly" then
    Phone.API.TriggerServerEvent("threadly:logout")
  end
end)

-- Server sagt: Inhalte haben sich geaendert -> UI laedt neu (Filterung ist pro Nutzer)
RegisterNetEvent("threadly:refresh", function(what)
  SendNUIMessage({
    type = "threadlyRefresh",
    what = what
  })
end)

-- Account
RegisterNUICallback("threadly:getAccount", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:getAccount"))
end)

RegisterNUICallback("threadly:create", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:create", data.username, data.password, data.displayName, data.avatar))
end)

RegisterNUICallback("threadly:login", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:login", data.username, data.password))
end)

RegisterNUICallback("threadly:logout", function(data, cb)
  Phone.API.TriggerServerEvent("threadly:logout")
  cb("OK")
end)

RegisterNUICallback("threadly:updateProfile", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:updateProfile", data))
end)

-- Multi-Account System
RegisterNUICallback("threadly:getUserAccounts", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:getUserAccounts"))
end)

RegisterNUICallback("threadly:switchAccount", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:switchAccount", data.accountId))
end)

RegisterNUICallback("threadly:removeLinkedAccount", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:removeLinkedAccount", data.accountId))
end)

-- Feed & Posts
RegisterNUICallback("threadly:getFeed", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:getFeed", data.offset))
end)

RegisterNUICallback("threadly:getFollowingFeed", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:getFollowingFeed"))
end)

RegisterNUICallback("threadly:getMentions", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:getMentions"))
end)

RegisterNUICallback("threadly:getUserPosts", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:getUserPosts", data.username))
end)

RegisterNUICallback("threadly:createPost", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:createPost", data))
end)

RegisterNUICallback("threadly:deletePost", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:deletePost", data.postId))
end)

RegisterNUICallback("threadly:likePost", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:likePost", data.postId))
end)

RegisterNUICallback("threadly:repost", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:repost", data.postId))
end)

-- Antworten / Kommentare
RegisterNUICallback("threadly:getReplies", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:getReplies", data.postId))
end)

RegisterNUICallback("threadly:reply", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:reply", data.postId, data.content, data.images))
end)

RegisterNUICallback("threadly:deleteReply", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:deleteReply", data.replyId))
end)

-- Profile, Follows, Blockieren, Suche
RegisterNUICallback("threadly:getProfile", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:getProfile", data.username))
end)

RegisterNUICallback("threadly:follow", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:follow", data.username))
end)

RegisterNUICallback("threadly:block", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:block", data.username))
end)

RegisterNUICallback("threadly:getBlockedUsers", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:getBlockedUsers"))
end)

RegisterNUICallback("threadly:search", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:search", data.query))
end)

-- Badge
RegisterNUICallback("threadly:getUnread", function(data, cb)
  cb(Phone.API.TriggerServerEvent("threadly:getNotifications"))
end)

RegisterNUICallback("threadly:markRead", function(data, cb)
  Phone.API.TriggerServerEvent("threadly:markRead")
  RefreshNotifications()
  cb("OK")
end)
