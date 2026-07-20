-- Plug - Server (geheime App, erreichbar ueber #06#)
-- Strassenverkauf an NPC-Kunden mit Reputation-System und Polizei-Befragung.
-- Bezahlt wird direkt auf das Konto aus Config.Plug.paymentAccount.

local CFG = Config.Plug

-- Datenbank-Helper -----------------------------------------------------------

local function dbFetchAll(query, params)
  local p = promise.new()
  MySQL.Async.fetchAll(query, params or {}, function(result)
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

-- Reputation-Helper ----------------------------------------------------------

local function clampRep(rep)
  return math.max(CFG.reputation.min, math.min(CFG.reputation.max, math.floor(rep)))
end

-- Dealer-Zeile laden, bei Bedarf mit Startwerten anlegen
local function getDealer(identifier)
  local rows = dbFetchAll("SELECT * FROM homelands_plug_dealers WHERE identifier = @me", {
    ["@me"] = identifier
  })
  if rows[1] then return rows[1] end

  dbExecute("INSERT IGNORE INTO homelands_plug_dealers (identifier, reputation) VALUES (@me, @rep)", {
    ["@me"] = identifier,
    ["@rep"] = CFG.reputation.start
  })
  return {
    identifier = identifier,
    reputation = CFG.reputation.start,
    sales = 0,
    failed = 0,
    earned = 0
  }
end

-- Aktuelles Level zum Ruf (Levels sind aufsteigend nach minRep sortiert)
local function getLevel(rep)
  local level, index = CFG.reputation.levels[1], 1
  for i, lvl in ipairs(CFG.reputation.levels) do
    if rep >= lvl.minRep then
      level, index = lvl, i
    end
  end
  return level, index
end

local function addRep(identifier, delta)
  local dealer = getDealer(identifier)
  local newRep = clampRep((tonumber(dealer.reputation) or 0) + delta)
  dbExecute("UPDATE homelands_plug_dealers SET reputation = @rep WHERE identifier = @me", {
    ["@rep"] = newRep,
    ["@me"] = identifier
  })
  return newRep
end

-- Auftrags-Helper -------------------------------------------------------------

-- Offener Auftrag (waiting/active) eines Dealers
local function getOpenOrder(identifier)
  local rows = dbFetchAll([[
    SELECT *, GREATEST(0, TIMESTAMPDIFF(SECOND, NOW(), expires_at)) AS expires_in
    FROM homelands_plug_orders
    WHERE identifier = @me AND status IN ('waiting', 'active')
    ORDER BY id DESC LIMIT 1
  ]], { ["@me"] = identifier })
  return rows[1]
end

-- Kunden-Anfrage wuerfeln: Item, Menge, Gesamtpreis (inkl. Level-Preisbonus)
local function rollRequest(rep)
  local item = CFG.items[math.random(1, #CFG.items)]
  local amount = math.random(item.minAmount or 1, item.maxAmount or 1)
  local level = getLevel(rep)
  local price = math.floor(item.price * amount * (level.priceMultiplier or 1.0) + 0.5)
  return item, amount, price
end

-- Standort waehlen: Spots mit bereits wartendem Kunden werden gemieden
local function pickLocation()
  local rows = dbFetchAll("SELECT x, y FROM homelands_plug_orders WHERE status = 'active'")

  local used = {}
  for _, row in ipairs(rows) do
    used[("%.1f_%.1f"):format(row.x, row.y)] = true
  end

  local free = {}
  for _, loc in ipairs(CFG.locations) do
    if not used[("%.1f_%.1f"):format(loc.x, loc.y)] then
      free[#free + 1] = loc
    end
  end
  if #free < 1 then free = CFG.locations end

  return free[math.random(1, #free)]
end

-- NPC-Sync an alle Clients ------------------------------------------------------

-- Alle Kunden, die gerade in der Welt stehen sollen:
-- aktive Auftraege + kuerzlich verkaufte (linger = Befragungs-Fenster)
local function getWorldPeds()
  local rows = dbFetchAll(([[
    SELECT id, identifier, status, x, y, z, heading, ped_model
    FROM homelands_plug_orders
    WHERE status = 'active'
       OR (status = 'sold' AND sold_at >= DATE_SUB(NOW(), INTERVAL %d SECOND))
  ]]):format(CFG.ped.lingerAfterSaleSeconds))

  local peds = {}
  for _, row in ipairs(rows) do
    peds[#peds + 1] = {
      id = row.id,
      status = row.status,
      x = row.x,
      y = row.y,
      z = row.z,
      heading = row.heading,
      model = row.ped_model,
      owner = GetPlayerFromIdentifier(row.identifier) or 0
    }
  end
  return peds
end

local lastPedSync = ""

local function broadcastPeds(force)
  local peds = getWorldPeds()
  local encoded = json.encode(peds)
  if not force and encoded == lastPedSync then return end
  lastPedSync = encoded
  TriggerClientEvent("plug:syncPeds", -1, peds)
end

-- Datenpaket fuer die App ---------------------------------------------------------

local function buildState(identifier)
  local dealer = getDealer(identifier)
  local rep = tonumber(dealer.reputation) or 0
  local level, levelIndex = getLevel(rep)

  local nextLevel = CFG.reputation.levels[levelIndex + 1]

  local order = getOpenOrder(identifier)
  local orderData = nil
  if order then
    orderData = {
      id = order.id,
      status = order.status,
      label = order.label,
      amount = order.amount,
      price = tonumber(order.price) or 0,
      expiresIn = order.status == "active" and (tonumber(order.expires_in) or 0) or nil,
      x = order.status == "active" and order.x or nil,
      y = order.status == "active" and order.y or nil
    }
  end

  local historyRows = dbFetchAll([[
    SELECT label, amount, price, status, UNIX_TIMESTAMP(created_at) AS created
    FROM homelands_plug_orders
    WHERE identifier = @me AND status IN ('sold', 'expired', 'cancelled')
    ORDER BY id DESC LIMIT 8
  ]], { ["@me"] = identifier })

  local history = {}
  for _, row in ipairs(historyRows) do
    history[#history + 1] = {
      label = row.label,
      amount = row.amount,
      price = tonumber(row.price) or 0,
      status = row.status,
      created = row.created
    }
  end

  return {
    rep = rep,
    repMin = CFG.reputation.min,
    repMax = CFG.reputation.max,
    levelLabel = level.label,
    levelIndex = levelIndex,
    nextLevelRep = nextLevel and nextLevel.minRep or nil,
    sales = tonumber(dealer.sales) or 0,
    failed = tonumber(dealer.failed) or 0,
    earned = tonumber(dealer.earned) or 0,
    order = orderData,
    history = history
  }
end

-- Inventar-Helper -----------------------------------------------------------------

local function countItem(src, name)
  local playerItems = exports["tgiann-inventory"]:GetPlayerItems(src)
  local count = 0
  if playerItems then
    for _, item in pairs(playerItems) do
      if item and item.name == name then
        count = count + (tonumber(item.amount) or 0)
      end
    end
  end
  return count
end

local function notify(src, title, content)
  TriggerClientEvent("phone:notify", src, {
    app = "plug",
    title = title,
    content = content,
    sound = "notify.mp3"
  })
end

-- App-Events ----------------------------------------------------------------------

Phone.API.RegisterServerEvent("plug:getState", function(src)
  if not CFG.enabled then return nil end
  local phone = GetPlayerPhone(src)
  if not phone then return nil end

  return buildState(phone.identifier)
end)

-- Dienst starten: neuen Auftrag mit zufaelliger Wartezeit anlegen
Phone.API.RegisterServerEvent("plug:start", function(src)
  if not CFG.enabled then return { error = "Nicht verfuegbar." } end
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Kein Handy." } end

  if getOpenOrder(phone.identifier) then
    return { error = "Du hast bereits einen offenen Auftrag." }
  end

  local dealer = getDealer(phone.identifier)
  local rep = tonumber(dealer.reputation) or 0
  local level = getLevel(rep)

  local item, amount, price = rollRequest(rep)
  local seconds = math.floor(
    math.random(CFG.waitMinMinutes * 60, CFG.waitMaxMinutes * 60) * (level.waitMultiplier or 1.0)
  )

  dbExecute([[
    INSERT INTO homelands_plug_orders
      (identifier, phone_number, item, label, amount, price, status, due_at)
    VALUES
      (@me, @number, @item, @label, @amount, @price, 'waiting', DATE_ADD(NOW(), INTERVAL @seconds SECOND))
  ]], {
    ["@me"] = phone.identifier,
    ["@number"] = phone.number and tostring(phone.number) or "",
    ["@item"] = item.name,
    ["@label"] = item.label,
    ["@amount"] = amount,
    ["@price"] = price,
    ["@seconds"] = seconds
  })

  return { ok = true, state = buildState(phone.identifier) }
end)

-- Dienst beenden: wartenden Auftrag abbrechen (bei aktivem Kunden gibt es Minuspunkte)
Phone.API.RegisterServerEvent("plug:stop", function(src)
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Kein Handy." } end

  local order = getOpenOrder(phone.identifier)
  if not order then
    return { error = "Kein offener Auftrag." }
  end

  dbExecute("UPDATE homelands_plug_orders SET status = 'cancelled' WHERE id = @id AND status IN ('waiting', 'active')", {
    ["@id"] = order.id
  })

  if order.status == "active" then
    addRep(phone.identifier, -CFG.reputation.perAborted)
    dbExecute("UPDATE homelands_plug_dealers SET failed = failed + 1 WHERE identifier = @me", {
      ["@me"] = phone.identifier
    })
    broadcastPeds()
  end

  return { ok = true, state = buildState(phone.identifier) }
end)

-- Verkauf: Distanz + Items pruefen, Ware abziehen, Geld + Ruf gutschreiben
Phone.API.RegisterServerEvent("plug:sell", function(src, orderId)
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Kein Handy." } end

  orderId = math.floor(tonumber(orderId) or 0)
  local rows = dbFetchAll([[
    SELECT * FROM homelands_plug_orders
    WHERE id = @id AND identifier = @me AND status = 'active'
  ]], { ["@id"] = orderId, ["@me"] = phone.identifier })
  local order = rows[1]
  if not order then return { error = "Auftrag nicht gefunden." } end

  local coords = GetEntityCoords(GetPlayerPed(src))
  if #(coords - vector3(order.x + 0.0, order.y + 0.0, order.z + 0.0)) > CFG.sellRadius then
    return { error = "Du bist zu weit vom Kunden entfernt." }
  end

  if countItem(src, order.item) < order.amount then
    return { error = ("Du brauchst %dx %s."):format(order.amount, order.label) }
  end

  -- Atomar auf 'sold' setzen, damit nichts doppelt verkauft wird
  local affected = dbExecute([[
    UPDATE homelands_plug_orders
    SET status = 'sold', sold_at = NOW()
    WHERE id = @id AND status = 'active'
  ]], { ["@id"] = orderId })
  if not affected or affected < 1 then
    return { error = "Auftrag nicht gefunden." }
  end

  exports["tgiann-inventory"]:RemoveItem(src, order.item, order.amount)

  local price = math.floor(tonumber(order.price) or 0)
  local xPlayer = ESX.GetPlayerFromId(src)
  if xPlayer then
    if CFG.paymentAccount == "money" or CFG.paymentAccount == "cash" then
      xPlayer.addMoney(price)
    else
      xPlayer.addAccountMoney(CFG.paymentAccount, price)
    end
  end

  local newRep = addRep(phone.identifier, CFG.reputation.perSale)
  dbExecute("UPDATE homelands_plug_dealers SET sales = sales + 1, earned = earned + @price WHERE identifier = @me", {
    ["@price"] = price,
    ["@me"] = phone.identifier
  })

  notify(src, "Plug", ("%dx %s verkauft. +%s%s"):format(order.amount, order.label, CFG.currency, price))
  broadcastPeds()

  return { ok = true, rep = newRep, state = buildState(phone.identifier) }
end)

-- NPC-Liste fuer Clients (Login / Resource-Restart)
Phone.API.RegisterServerEvent("plug:getPeds", function(src)
  if not CFG.enabled then return {} end
  return getWorldPeds()
end)

-- Polizei-Befragung ------------------------------------------------------------------

local interrogations = {} -- src -> { orderId, deadline }

local function isPoliceJob(src)
  local xPlayer = ESX.GetPlayerFromId(src)
  local job = xPlayer and xPlayer.job and xPlayer.job.name
  if not job then return false end
  for _, allowed in ipairs(CFG.police.jobs) do
    if allowed == job then return true end
  end
  return false
end

-- Befragung starten: Job/Distanz pruefen, Auftrag als befragt markieren
Phone.API.RegisterServerEvent("plug:startInterrogation", function(src, orderId)
  if not CFG.enabled then return { error = "Nicht verfuegbar." } end
  if not isPoliceJob(src) then return { error = "Keine Berechtigung." } end

  orderId = math.floor(tonumber(orderId) or 0)
  local rows = dbFetchAll(([[
    SELECT * FROM homelands_plug_orders
    WHERE id = @id AND (
      status = 'active'
      OR (status = 'sold' AND sold_at >= DATE_SUB(NOW(), INTERVAL %d SECOND))
    )
  ]]):format(CFG.ped.lingerAfterSaleSeconds), { ["@id"] = orderId })
  local order = rows[1]
  if not order then return { error = "Der Kunde ist schon weg." } end

  if (tonumber(order.interrogated) or 0) > 0 then
    return { error = "Dieser Kunde wurde bereits befragt." }
  end

  local coords = GetEntityCoords(GetPlayerPed(src))
  if #(coords - vector3(order.x + 0.0, order.y + 0.0, order.z + 0.0)) > CFG.sellRadius then
    return { error = "Du bist zu weit vom Kunden entfernt." }
  end

  -- Atomar markieren, damit nicht zwei Beamte gleichzeitig befragen
  local affected = dbExecute("UPDATE homelands_plug_orders SET interrogated = 1 WHERE id = @id AND interrogated = 0", {
    ["@id"] = orderId
  })
  if not affected or affected < 1 then
    return { error = "Dieser Kunde wurde bereits befragt." }
  end

  interrogations[src] = {
    orderId = orderId,
    deadline = os.time() + CFG.police.memory.timeSeconds + 10 -- kleine Toleranz fuer Latenz
  }

  return {
    ok = true,
    pairs = math.min(CFG.police.memory.pairs, 12),
    timeSeconds = CFG.police.memory.timeSeconds
  }
end)

-- Gewichtete Belohnung auswuerfeln
local function rollReward()
  local total = 0
  for _, weight in pairs(CFG.police.rewards) do
    total = total + weight
  end
  local roll = math.random(1, math.max(1, total))
  for rewardType, weight in pairs(CFG.police.rewards) do
    roll = roll - weight
    if roll <= 0 then return rewardType end
  end
  return "none"
end

-- Telefonnummer teilweise aufdecken: einige Ziffern sichtbar, Rest maskiert
local function maskNumber(number)
  local digits = {}
  for c in tostring(number):gmatch("%d") do
    digits[#digits + 1] = c
  end
  if #digits < 1 then return nil end

  local revealCount = math.min(#digits, math.random(CFG.police.digitsMin, CFG.police.digitsMax))
  local reveal = {}
  while revealCount > 0 do
    local pos = math.random(1, #digits)
    if not reveal[pos] then
      reveal[pos] = true
      revealCount = revealCount - 1
    end
  end

  local out = {}
  for i = 1, #digits do
    out[#out + 1] = reveal[i] and digits[i] or "•"
  end
  return table.concat(out, " ")
end

-- Befragung abschliessen: Minispiel-Ergebnis auswerten und ggf. Infos rausgeben
Phone.API.RegisterServerEvent("plug:finishInterrogation", function(src, success)
  local session = interrogations[src]
  interrogations[src] = nil
  if not session then return { info = { type = "fail" } } end
  if os.time() > session.deadline then return { info = { type = "fail" } } end
  if not success then return { info = { type = "fail" } } end

  local rows = dbFetchAll("SELECT * FROM homelands_plug_orders WHERE id = @id", {
    ["@id"] = session.orderId
  })
  local order = rows[1]
  if not order then return { info = { type = "none" } } end

  local reward = rollReward()

  if reward == "digits" then
    local masked = order.phone_number and maskNumber(order.phone_number) or nil
    if masked then
      return { info = { type = "digits", text = masked } }
    end
    reward = "item" -- Dealer hatte keine Nummer -> auf Item-Info ausweichen
  end

  if reward == "item" then
    return {
      info = {
        type = "item",
        text = ("%dx %s"):format(order.amount, order.label)
      }
    }
  end

  return { info = { type = "none" } }
end)

AddEventHandler("playerDropped", function()
  interrogations[source] = nil
end)

-- Auftrags-Loop: Kunden erscheinen lassen / auslaufen lassen ---------------------------

CreateThread(function()
  if not CFG.enabled then return end
  Wait(15000) -- kurz warten, bis der Server komplett hochgefahren ist

  while true do
    -- 1) Faellige Auftraege: Kunde erscheint (nur wenn der Dealer online ist,
    --    sonst bleibt der Auftrag liegen, bis er wieder da ist)
    local due = dbFetchAll([[
      SELECT id, identifier FROM homelands_plug_orders
      WHERE status = 'waiting' AND due_at <= NOW()
    ]])

    for _, order in ipairs(due) do
      local target = GetPlayerFromIdentifier(order.identifier)
      if target then
        local loc = pickLocation()
        local model = CFG.ped.models[math.random(1, #CFG.ped.models)]

        local affected = dbExecute(([[
          UPDATE homelands_plug_orders
          SET status = 'active',
              expires_at = DATE_ADD(NOW(), INTERVAL %d SECOND),
              x = @x, y = @y, z = @z, heading = @heading, ped_model = @model
          WHERE id = @id AND status = 'waiting'
        ]]):format(CFG.expireMinutes * 60), {
          ["@id"] = order.id,
          ["@x"] = loc.x,
          ["@y"] = loc.y,
          ["@z"] = loc.z,
          ["@heading"] = loc.w or 0.0,
          ["@model"] = model
        })

        if affected and affected > 0 then
          notify(target, "Unbekannte Nummer",
            ("Ein Kunde wartet auf dich. Du hast %d Minuten. Standort in der App."):format(CFG.expireMinutes))
          TriggerClientEvent("plug:refresh", target)
        end
      end
    end

    -- 2) Abgelaufene Kunden: weg + Minuspunkte
    local expired = dbFetchAll([[
      SELECT id, identifier FROM homelands_plug_orders
      WHERE status = 'active' AND expires_at <= NOW()
    ]])

    for _, order in ipairs(expired) do
      local affected = dbExecute("UPDATE homelands_plug_orders SET status = 'expired' WHERE id = @id AND status = 'active'", {
        ["@id"] = order.id
      })

      if affected and affected > 0 then
        addRep(order.identifier, -CFG.reputation.perExpired)
        dbExecute("UPDATE homelands_plug_dealers SET failed = failed + 1 WHERE identifier = @me", {
          ["@me"] = order.identifier
        })

        local target = GetPlayerFromIdentifier(order.identifier)
        if target then
          notify(target, "Unbekannte Nummer", "Der Kunde ist abgehauen. Dein Ruf leidet.")
          TriggerClientEvent("plug:refresh", target)
        end
      end
    end

    -- 3) NPC-Liste an alle Clients verteilen (nur bei Aenderungen)
    broadcastPeds()

    Wait(20000)
  end
end)
