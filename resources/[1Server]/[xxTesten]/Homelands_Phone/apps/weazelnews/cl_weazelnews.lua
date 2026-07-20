-- Weazel News App (Client) - NUI-Bruecke zu den Server-Events

RegisterNUICallback("weazelnews:getFeed", function(data, cb)
  cb(Phone.API.TriggerServerEvent("weazelnews:getFeed"))
end)

RegisterNUICallback("weazelnews:getArticle", function(data, cb)
  cb(Phone.API.TriggerServerEvent("weazelnews:getArticle", data))
end)

RegisterNUICallback("weazelnews:getMyDrafts", function(data, cb)
  cb(Phone.API.TriggerServerEvent("weazelnews:getMyDrafts"))
end)

RegisterNUICallback("weazelnews:saveArticle", function(data, cb)
  cb(Phone.API.TriggerServerEvent("weazelnews:saveArticle", data))
end)

RegisterNUICallback("weazelnews:deleteArticle", function(data, cb)
  cb(Phone.API.TriggerServerEvent("weazelnews:deleteArticle", data))
end)

RegisterNUICallback("weazelnews:getComments", function(data, cb)
  cb(Phone.API.TriggerServerEvent("weazelnews:getComments", data))
end)

RegisterNUICallback("weazelnews:addComment", function(data, cb)
  cb(Phone.API.TriggerServerEvent("weazelnews:addComment", data))
end)

RegisterNUICallback("weazelnews:deleteComment", function(data, cb)
  cb(Phone.API.TriggerServerEvent("weazelnews:deleteComment", data))
end)

-- Server-Push: Artikel/Kommentare haben sich geaendert -> UI neu laden
RegisterNetEvent("weazelnews:refresh", function(payload)
  if Phone.Open then
    payload = payload or {}
    SendNUIMessage({ type = "weazelnewsRefresh", what = payload.what, articleId = payload.articleId })
  end
end)
