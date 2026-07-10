-- Instagram App - Client

local function RefreshNotifications()
  local notifications = Phone.API.TriggerServerEvent("instagram:getNotifications")
  SetNotifications("instagram", notifications)
end

AddEventHandler("phone:open", function()
  RefreshNotifications()
end)

AddEventHandler("phone:onNotify", function(notification)
  if notification.app == "instagram" then
    RefreshNotifications()
  end
end)

AddEventHandler("phone:uninstallApp", function(app)
  if app == "instagram" then
    Phone.API.TriggerServerEvent("instagram:logout")
  end
end)

-- Server sagt: Inhalte haben sich geaendert -> UI laedt neu (Filterung ist pro Nutzer)
RegisterNetEvent("instagram:refresh", function(what)
  SendNUIMessage({
    type = "instagramRefresh",
    what = what
  })
end)

-- Account
RegisterNUICallback("instagram:getAccount", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:getAccount"))
end)

RegisterNUICallback("instagram:create", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:create", data.username, data.password, data.displayName, data.avatar))
end)

RegisterNUICallback("instagram:login", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:login", data.username, data.password))
end)

RegisterNUICallback("instagram:logout", function(data, cb)
  Phone.API.TriggerServerEvent("instagram:logout")
  cb("OK")
end)

RegisterNUICallback("instagram:updateProfile", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:updateProfile", data))
end)

-- Multi-Account System
RegisterNUICallback("instagram:getUserAccounts", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:getUserAccounts"))
end)

RegisterNUICallback("instagram:switchAccount", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:switchAccount", data.accountId))
end)

RegisterNUICallback("instagram:removeLinkedAccount", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:removeLinkedAccount", data.accountId))
end)

-- Feed & Posts
RegisterNUICallback("instagram:getFeed", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:getFeed", data.offset))
end)

RegisterNUICallback("instagram:getUserPosts", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:getUserPosts", data.username))
end)

RegisterNUICallback("instagram:createPost", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:createPost", data))
end)

RegisterNUICallback("instagram:deletePost", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:deletePost", data.postId))
end)

RegisterNUICallback("instagram:likePost", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:likePost", data.postId))
end)

-- Kommentare
RegisterNUICallback("instagram:getComments", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:getComments", data.postId))
end)

RegisterNUICallback("instagram:addComment", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:addComment", data.postId, data.content))
end)

RegisterNUICallback("instagram:deleteComment", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:deleteComment", data.commentId))
end)

RegisterNUICallback("instagram:likeComment", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:likeComment", data.commentId))
end)

-- Stories
RegisterNUICallback("instagram:getStories", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:getStories"))
end)

RegisterNUICallback("instagram:createStory", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:createStory", data))
end)

RegisterNUICallback("instagram:deleteStory", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:deleteStory", data.storyId))
end)

RegisterNUICallback("instagram:viewStory", function(data, cb)
  Phone.API.TriggerServerEvent("instagram:viewStory", data.storyId)
  cb("OK")
end)

RegisterNUICallback("instagram:getStoryViewers", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:getStoryViewers", data.storyId))
end)

-- Profile, Follows, Blockieren, Suche
RegisterNUICallback("instagram:getProfile", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:getProfile", data.username))
end)

RegisterNUICallback("instagram:follow", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:follow", data.username))
end)

RegisterNUICallback("instagram:block", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:block", data.username))
end)

RegisterNUICallback("instagram:getBlockedUsers", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:getBlockedUsers"))
end)

RegisterNUICallback("instagram:search", function(data, cb)
  cb(Phone.API.TriggerServerEvent("instagram:search", data.query))
end)

-- Badge
RegisterNUICallback("instagram:markRead", function(data, cb)
  Phone.API.TriggerServerEvent("instagram:markRead")
  RefreshNotifications()
  cb("OK")
end)
