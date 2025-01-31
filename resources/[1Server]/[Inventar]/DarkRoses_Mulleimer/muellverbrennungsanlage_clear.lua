-- Funktion zum Zurücksetzen der Items
local function resetInventory()
  MySQL.Async.execute("UPDATE inventory_stash SET items = '[]' WHERE id = 1", {}, function(result)
    if result then
      print("Inventar zurückgesetzt!")
    else
      print("Fehler beim Zurücksetzen des Inventars!")
    end
  end)
end

-- Funktion zum Überprüfen der Uhrzeit
Citizen.CreateThread(function()
  while true do
    Citizen.Wait(60000) -- Warte 1 Minute

    local hour, minute = GetClockHours(), GetClockMinutes()

    -- Überprüfe, ob es 05:50 Uhr ist
    if hour == 5 and minute == 50 then
      resetInventory()
    end
  end
end)