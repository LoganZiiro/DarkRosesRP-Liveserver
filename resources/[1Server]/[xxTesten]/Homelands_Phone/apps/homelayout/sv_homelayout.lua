-- Homescreen-Layout (App-Reihenfolge + Ordner) pro Charakter UND pro Geraet
-- (Handy und Tablet haben getrennte Layouts, Spalte `device`)

local MAX_LAYOUT_LENGTH = 20000

local function normalizeDevice(data)
  if type(data) == "table" and data.device == "tablet" then
    return "tablet"
  end
  return "phone"
end

-- Migration: device-Spalte anlegen, falls 2_handy_komplett_install.sql noch
-- nicht importiert wurde (bestehende Zeilen bleiben als 'phone' erhalten)
CreateThread(function()
  local checked = promise.new()
  MySQL.Async.fetchScalar([[
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'homelands_phone_layouts'
      AND COLUMN_NAME = 'device'
  ]], {}, function(count) checked:resolve(count) end)
  local hasColumn = Citizen.Await(checked)

  if tonumber(hasColumn) == 0 then
    MySQL.Sync.execute("ALTER TABLE homelands_phone_layouts ADD COLUMN device varchar(16) NOT NULL DEFAULT 'phone'", {})
    MySQL.Sync.execute("ALTER TABLE homelands_phone_layouts DROP PRIMARY KEY, ADD PRIMARY KEY (identifier, device)", {})
    print('[^4Phone^7] homelands_phone_layouts: device-Spalte angelegt (Tablet-Layouts)')
  end
end)

Phone.API.RegisterServerEvent('homelayout:get', function(src, data)
  local phone = GetPlayerPhone(src)
  if not phone then return nil end

  local raw = MySQL.Sync.fetchScalar("SELECT layout FROM homelands_phone_layouts WHERE identifier=@identifier AND device=@device", {
    ["@identifier"] = phone.identifier,
    ["@device"] = normalizeDevice(data)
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
    INSERT INTO homelands_phone_layouts (identifier, device, layout) VALUES (@identifier, @device, @layout)
    ON DUPLICATE KEY UPDATE layout=@layout
  ]], {
    ["@identifier"] = phone.identifier,
    ["@device"] = normalizeDevice(data),
    ["@layout"] = encoded
  })
  return true
end)
