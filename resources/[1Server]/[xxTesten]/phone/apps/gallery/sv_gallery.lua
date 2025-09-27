Phone.API.RegisterServerEvent("gallery:get", function (source)
  local phone = GetPlayerPhone(source)
  local gallery = phone.getGallery()
  table.sort(gallery, function(a,b) return tonumber(a.date) > tonumber(b.date) end)
  return gallery
end)

Phone.API.RegisterServerEvent("gallery:add", function (source, img)
  local phone = GetPlayerPhone(source)
  phone.addImageToGallery(img.id, img.img, os.time())
end)

Phone.API.RegisterServerEvent("gallery:delete", function (source, img)
  local phone = GetPlayerPhone(source)
  phone.deleteImage(img.id)
end)

-- Alias endpoints for compatibility
Phone.API.RegisterServerEvent("getGallery", function (source)
  local phone = GetPlayerPhone(source)
  local gallery = phone.getGallery()
  table.sort(gallery, function(a,b) return tonumber(a.date) > tonumber(b.date) end)
  return gallery
end)

Phone.API.RegisterServerEvent("saveImg", function (source, data)
  local phone = GetPlayerPhone(source)
  phone.addImageToGallery(tostring(os.time()), data.img, os.time())
end)

Phone.API.RegisterServerEvent("deleteImg", function (source, data)
  local phone = GetPlayerPhone(source)
  phone.deleteImage(data.id)
end)

