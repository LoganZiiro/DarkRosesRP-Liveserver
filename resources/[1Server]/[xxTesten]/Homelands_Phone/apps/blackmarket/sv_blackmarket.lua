-- Schwarzmarkt - Server (geheime App, erreichbar ueber #06#)
-- Bezahlt wird mit Coins aus der Wallet-App (sv_wallet.lua stellt
-- CryptoTakeCoins/CryptoGetBalance/CryptoFormat global bereit).
-- Datenbank-Helper -----------------------------------------------------------

local CFG = Config.Blackmarket

local function dbFetchAll(query, params)
  local p = promise.new()
  MySQL.Async.fetchAll(query, params or {}, function(result)
    p:resolve(result)
  end)
  return Citizen.Await(p)
end

local function dbFetchScalar(query, params)
  local p = promise.new()
  MySQL.Async.fetchScalar(query, params or {}, function(result)
    p:resolve(result)
  end)
  return Citizen.Await(p)
end

local function dbExecute(query, params)
  local p = promise.new()
  MySQL.Async.execute(query, params or {}, function(affected)
    p:resolve(affected)
  end)
  return Citizen.Await(p)
end

-- Helper ----------------------------------------------------------------------

local function round4(value)
  return math.floor((tonumber(value) or 0) * 10000 + 0.5) / 10000
end

local function findConfigItem(name)
  for _, item in ipairs(CFG.items) do
    if item.name == name then return item end
  end
  return nil
end

-- Drop-Standort waehlen: Standorte, an denen der Spieler schon eine offene
-- Bestellung hat, werden gemieden (sonst stapeln sich die Kisten).
local function pickDropLocation(identifier)
  local rows = dbFetchAll([[
    SELECT x, y FROM homelands_blackmarket_orders
    WHERE identifier = @me AND status IN ('pending', 'ready')
  ]], { ["@me"] = identifier })

  local used = {}
  for _, row in ipairs(rows) do
    used[("%.1f_%.1f"):format(row.x, row.y)] = true
  end

  local free = {}
  for _, loc in ipairs(CFG.dropLocations) do
    if not used[("%.1f_%.1f"):format(loc.x, loc.y)] then
      free[#free + 1] = loc
    end
  end
  if #free < 1 then free = CFG.dropLocations end

  return free[math.random(1, #free)]
end

-- Bestellungen fuer die App aufbereiten (Koordinaten gibts erst ab 'ready')
local function getOrders(identifier)
  local rows = dbFetchAll([[
    SELECT id, label, amount, price, status, x, y,
      UNIX_TIMESTAMP(created_at) AS created
    FROM homelands_blackmarket_orders
    WHERE identifier = @me
    ORDER BY id DESC LIMIT 30
  ]], { ["@me"] = identifier })

  local orders = {}
  for _, row in ipairs(rows) do
    orders[#orders + 1] = {
      id = row.id,
      label = row.label,
      amount = row.amount,
      price = tonumber(row.price) or 0,
      status = row.status,
      created = row.created,
      x = row.status == "ready" and row.x or nil,
      y = row.status == "ready" and row.y or nil
    }
  end
  return orders
end

-- App-Events ---------------------------------------------------------------------

Phone.API.RegisterServerEvent("blackmarket:getOrders", function(src)
  if not CFG.enabled then return nil end
  local phone = GetPlayerPhone(src)
  if not phone then return nil end

  return {
    orders = getOrders(phone.identifier),
    balance = CryptoGetBalance(phone.identifier)
  }
end)

-- Bestellung aufgeben: Coins abbuchen, Lieferzeit + Drop-Punkt auswuerfeln
Phone.API.RegisterServerEvent("blackmarket:order", function(src, itemName, amount)
  if not CFG.enabled then return { error = "Nicht verfuegbar." } end
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Kein Handy." } end

  local item = findConfigItem(tostring(itemName or ""))
  if not item then return { error = "Artikel nicht gefunden." } end

  local maxAmount = item.maxAmount or 5
  amount = math.floor(tonumber(amount) or 1)
  if amount < 1 or amount > maxAmount then
    return { error = ("Menge muss zwischen 1 und %d liegen."):format(maxAmount) }
  end

  local active = dbFetchScalar([[
    SELECT COUNT(*) FROM homelands_blackmarket_orders
    WHERE identifier = @me AND status IN ('pending', 'ready')
  ]], { ["@me"] = phone.identifier })
  if active >= CFG.maxActiveOrders then
    return { error = ("Maximal %d offene Bestellungen."):format(CFG.maxActiveOrders) }
  end

  local total = round4(item.price * amount)
  if not CryptoTakeCoins(phone.identifier, total, ("Schwarzmarkt: %dx %s"):format(amount, item.label)) then
    return { error = ("Nicht genug %s in der Wallet."):format(Config.CryptoWallet.coinSymbol) }
  end

  local seconds = math.random(CFG.deliveryMinMinutes * 60, CFG.deliveryMaxMinutes * 60)
  local loc = pickDropLocation(phone.identifier)

  dbExecute([[
    INSERT INTO homelands_blackmarket_orders
      (identifier, item, label, amount, price, status, deliver_at, x, y, z, heading)
    VALUES
      (@identifier, @item, @label, @amount, @price, 'pending', DATE_ADD(NOW(), INTERVAL @seconds SECOND), @x, @y, @z, @heading)
  ]], {
    ["@identifier"] = phone.identifier,
    ["@item"] = item.name,
    ["@label"] = item.label,
    ["@amount"] = amount,
    ["@price"] = total,
    ["@seconds"] = seconds,
    ["@x"] = loc.x,
    ["@y"] = loc.y,
    ["@z"] = loc.z,
    ["@heading"] = loc.w or 0.0
  })

  return {
    ok = true,
    orders = getOrders(phone.identifier),
    balance = CryptoGetBalance(phone.identifier)
  }
end)

-- Abholbereite Drops (fuer die clientseitigen Kisten-Props)
Phone.API.RegisterServerEvent("blackmarket:getDrops", function(src)
  if not CFG.enabled then return {} end
  local phone = GetPlayerPhone(src)
  if not phone then return {} end

  local rows = dbFetchAll([[
    SELECT id, x, y, z, heading FROM homelands_blackmarket_orders
    WHERE identifier = @me AND status = 'ready'
  ]], { ["@me"] = phone.identifier })

  return rows
end)

-- Kiste oeffnen: Distanz + Platz pruefen, dann Items ins Inventar
Phone.API.RegisterServerEvent("blackmarket:collect", function(src, orderId)
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Kein Handy." } end

  orderId = math.floor(tonumber(orderId) or 0)
  local rows = dbFetchAll([[
    SELECT * FROM homelands_blackmarket_orders
    WHERE id = @id AND identifier = @me AND status = 'ready'
  ]], { ["@id"] = orderId, ["@me"] = phone.identifier })
  local order = rows[1]
  if not order then return { error = "Bestellung nicht gefunden." } end

  local coords = GetEntityCoords(GetPlayerPed(src))
  if #(coords - vector3(order.x + 0.0, order.y + 0.0, order.z + 0.0)) > CFG.collectRadius then
    return { error = "Du bist zu weit von der Kiste entfernt." }
  end

  if not exports["tgiann-inventory"]:CanCarryItem(src, order.item, order.amount) then
    return { error = "Nicht genug Platz im Inventar." }
  end

  -- Atomar auf 'collected' setzen, damit niemand doppelt abholen kann
  local affected = dbExecute([[
    UPDATE homelands_blackmarket_orders
    SET status = 'collected', collected_at = NOW()
    WHERE id = @id AND status = 'ready'
  ]], { ["@id"] = orderId })
  if not affected or affected < 1 then
    return { error = "Bestellung nicht gefunden." }
  end

  exports["tgiann-inventory"]:AddItem(src, order.item, order.amount)

  TriggerClientEvent("phone:notify", src, {
    app = "blackmarket",
    title = "Schwarzmarkt",
    content = ("%dx %s entnommen."):format(order.amount, order.label),
    sound = "notify.mp3"
  })

  return { ok = true }
end)

-- Lieferungs-Loop: prueft jede Minute, ob Bestellungen faellig sind ----------------

CreateThread(function()
  if not CFG.enabled then return end
  Wait(15000) -- kurz warten, bis der Server komplett hochgefahren ist

  while true do
    local due = dbFetchAll([[
      SELECT id, identifier FROM homelands_blackmarket_orders
      WHERE status = 'pending' AND deliver_at <= NOW()
    ]])

    for _, order in ipairs(due) do
      local affected = dbExecute([[
        UPDATE homelands_blackmarket_orders
        SET status = 'ready' WHERE id = @id AND status = 'pending'
      ]], { ["@id"] = order.id })

      if affected and affected > 0 then
        -- Spieler online? -> Standort-Benachrichtigung + Kiste spawnen
        local target = GetPlayerFromIdentifier(order.identifier)
        if target then
          TriggerClientEvent("phone:notify", target, {
            app = "blackmarket",
            title = "Unbekannter Absender",
            content = "Deine Ware liegt bereit. Der Standort steht in der App.",
            sound = "notify.mp3"
          })
          TriggerClientEvent("blackmarket:refreshDrops", target)
        end
      end
    end

    Wait(60000)
  end
end)
