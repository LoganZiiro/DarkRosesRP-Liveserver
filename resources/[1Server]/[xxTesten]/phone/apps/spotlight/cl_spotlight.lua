-- Spotlight App - Client

local function RefreshNotifications()
  local notifications = Phone.API.TriggerServerEvent("spotlight:getNotifications")
  SetNotifications("spotlight", notifications)
end

AddEventHandler("phone:open", function()
  RefreshNotifications()
end)

AddEventHandler("phone:onNotify", function(notification)
  if notification.app == "spotlight" then
    RefreshNotifications()
  end
end)

AddEventHandler("phone:uninstallApp", function(app)
  if app == "spotlight" then
    Phone.API.TriggerServerEvent("spotlight:logout")
  end
end)

-- Server sagt: Inhalte haben sich geaendert -> UI laedt neu (Filterung ist pro Nutzer)
RegisterNetEvent("spotlight:refresh", function(what)
  SendNUIMessage({
    type = "spotlightRefresh",
    what = what
  })
end)

-- Account
RegisterNUICallback("spotlight:getAccount", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:getAccount"))
end)

RegisterNUICallback("spotlight:create", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:create", data.username, data.password, data.displayName, data.avatar))
end)

RegisterNUICallback("spotlight:login", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:login", data.username, data.password))
end)

RegisterNUICallback("spotlight:logout", function(data, cb)
  Phone.API.TriggerServerEvent("spotlight:logout")
  cb("OK")
end)

RegisterNUICallback("spotlight:updateProfile", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:updateProfile", data))
end)

-- Multi-Account System
RegisterNUICallback("spotlight:getUserAccounts", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:getUserAccounts"))
end)

RegisterNUICallback("spotlight:switchAccount", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:switchAccount", data.accountId))
end)

RegisterNUICallback("spotlight:removeLinkedAccount", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:removeLinkedAccount", data.accountId))
end)

-- Feed & Posts
RegisterNUICallback("spotlight:getFeed", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:getFeed", data.offset))
end)

RegisterNUICallback("spotlight:getUserPosts", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:getUserPosts", data.username))
end)

RegisterNUICallback("spotlight:createPost", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:createPost", data))
end)

RegisterNUICallback("spotlight:deletePost", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:deletePost", data.postId))
end)

RegisterNUICallback("spotlight:likePost", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:likePost", data.postId))
end)

-- Kommentare
RegisterNUICallback("spotlight:getComments", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:getComments", data.postId))
end)

RegisterNUICallback("spotlight:addComment", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:addComment", data.postId, data.content))
end)

RegisterNUICallback("spotlight:deleteComment", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:deleteComment", data.commentId))
end)

RegisterNUICallback("spotlight:likeComment", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:likeComment", data.commentId))
end)

-- Stories
RegisterNUICallback("spotlight:getStories", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:getStories"))
end)

RegisterNUICallback("spotlight:createStory", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:createStory", data))
end)

RegisterNUICallback("spotlight:deleteStory", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:deleteStory", data.storyId))
end)

RegisterNUICallback("spotlight:viewStory", function(data, cb)
  Phone.API.TriggerServerEvent("spotlight:viewStory", data.storyId)
  cb("OK")
end)

RegisterNUICallback("spotlight:getStoryViewers", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:getStoryViewers", data.storyId))
end)

-- Profile, Follows, Blockieren, Suche
RegisterNUICallback("spotlight:getProfile", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:getProfile", data.username))
end)

RegisterNUICallback("spotlight:follow", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:follow", data.username))
end)

RegisterNUICallback("spotlight:block", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:block", data.username))
end)

RegisterNUICallback("spotlight:getBlockedUsers", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:getBlockedUsers"))
end)

RegisterNUICallback("spotlight:search", function(data, cb)
  cb(Phone.API.TriggerServerEvent("spotlight:search", data.query))
end)

-- Badge
RegisterNUICallback("spotlight:markRead", function(data, cb)
  Phone.API.TriggerServerEvent("spotlight:markRead")
  RefreshNotifications()
  cb("OK")
end)
