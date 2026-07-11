Phone.API.RegisterServerEvent("getContacts", function(source)
  local phone = GetPlayerPhone(source)
  local contacts = phone.getContacts()

  local formattedContacts = {}
  for k, v in pairs(Config.DefaultContacts) do
    v.default = true
    v.favourite = false  -- Default contacts cannot be favorites
    table.insert(formattedContacts, v)
  end

  for k, v in pairs(contacts) do
    table.insert(formattedContacts, v)
  end

  return formattedContacts
end)

Phone.API.RegisterServerEvent("addContact", function(source, contact)
  local phone = GetPlayerPhone(source)

  -- Kontakte liegen auf der SIM - ohne aktive SIM nicht speicherbar
  if not phone.getActiveSimId() then
    TriggerClientEvent("phone:notify", source, {
      title = "Kontakte",
      description = Locales.simNoSim or "Keine aktive SIM-Karte",
      type = "error"
    })
    return
  end

  phone.addContact(contact.id, contact.name, contact.number, contact.profile, contact.favourite)
end)

Phone.API.RegisterServerEvent("removeContact", function(source, contactId)
  local phone = GetPlayerPhone(source)
  phone.removeContact(contactId)
end)

Phone.API.RegisterServerEvent("editContact", function(source, contact)
  local phone = GetPlayerPhone(source)
  phone.editContact(contact.id, contact.name, contact.number, contact.profile, contact.favourite)
end)

Phone.API.RegisterServerEvent("toggleFavorite", function(source, contactId)
  local phone = GetPlayerPhone(source)
  local isFavorite = phone.toggleFavorite(contactId)
  
  -- Save the phone data to database immediately
  SavePhone(phone, function()
    -- Phone saved successfully
  end)
  
  return isFavorite
end)
