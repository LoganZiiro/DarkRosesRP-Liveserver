-- Homescreen-Layout (App-Reihenfolge + Ordner) pro Charakter

local MAX_LAYOUT_LENGTH = 20000

Phone.API.RegisterServerEvent('homelayout:get', function(src)
  local phone = GetPlayerPhone(src)
  if not phone then return nil end

  local raw = MySQL.Sync.fetchScalar("SELECT layout FROM homelands_phone_layouts WHERE identifier=@identifier", {
    ["@identifier"] = phone.identifier
  })
  if not raw or raw == "" then return nil end

  local ok, layout = pcall(json.decode, raw)
  if not ok or type(layout) ~= "table" then return nil end
  return layout
end)

Phone.API.RegisterServerEvent('homelayout:save', function(src, data)
  local phone = GetPlayerPhone(src)
  if not phone then return false end
  if type(data) ~= "table" or type(data.layout) ~= "table" then return false end

  local ok, encoded = pcall(json.encode, data.layout)
  if not ok or not encoded or #encoded > MAX_LAYOUT_LENGTH then return false end

  MySQL.Sync.execute([[
    INSERT INTO homelands_phone_layouts (identifier, layout) VALUES (@identifier, @layout)
    ON DUPLICATE KEY UPDATE layout=@layout
  ]], {
    ["@identifier"] = phone.identifier,
    ["@layout"] = encoded
  })
  return true
end)
