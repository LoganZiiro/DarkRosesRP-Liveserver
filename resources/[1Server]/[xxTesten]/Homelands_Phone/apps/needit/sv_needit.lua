-- Need it ? - Kleinanzeigen App - Server
-- Anzeigen, Direktverkauf (Escrow am Handelspunkt), Auktionen, App-Guthaben

local CFG = Config.NeedIt

-- Datenbank-Helper -----------------------------------------------------------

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

local function dbInsert(query, params)
  local p = promise.new()
  MySQL.Async.insert(query, params or {}, function(insertId)
    p:resolve(insertId)
  end)
  return Citizen.Await(p)
end

-- INSERT nur mit gesetzten Spalten (mysql-async kann keine nil-Parameter)
local function dbInsertRow(tableName, fields)
  local cols, placeholders, params = {}, {}, {}
  for col, value in pairs(fields) do
    if value ~= nil then
      cols[#cols + 1] = "`" .. col .. "`"
      placeholders[#placeholders + 1] = "@" .. col
      params["@" .. col] = value
    end
  end
  return dbInsert(("INSERT INTO `%s` (%s) VALUES (%s)"):format(
    tableName, table.concat(cols, ", "), table.concat(placeholders, ", ")), params)
end

-- Allgemeine Helper ----------------------------------------------------------

local function sanitizeAmount(value)
  local amount = math.floor(tonumber(value) or 0)
  if amount < 0 then amount = 0 end
  return amount
end

local function trim(str)
  if type(str) ~= "string" then return "" end
  return str:gsub("^%s+", ""):gsub("%s+$", "")
end

local function getFullName(src)
  local firstName, lastName = GetPlayerName(src)
  return firstName .. " " .. lastName
end

-- Ist der Spieler (serverseitig geprueft) an einem Handelspunkt?
local function getNearPoint(src)
  local ped = GetPlayerPed(src)
  if not ped or ped == 0 then return nil end
  local coords = GetEntityCoords(ped)

  for index, point in ipairs(CFG.points) do
    if #(coords - point.coords) <= (CFG.radius + 5.0) then
      return index, point
    end
  end
  return nil
end

-- Benachrichtigung + UI-Refresh an einen Spieler (falls online)
local function notifyIdentifier(identifier, title, content)
  local src = GetPlayerFromIdentifier(identifier)
  if src then
    TriggerClientEvent("phone:notify", src, {
      app = "needit",
      title = title,
      content = content,
      sound = "notify.mp3"
    })
  end
end

-- Feed-Refresh fuer alle Spieler mit offenem Handy
local function broadcastRefresh()
  TriggerClientEvent("needit:refresh", -1)
end

-- Wallet (App-Guthaben) ------------------------------------------------------

local function getWalletBalance(identifier)
  local balance = dbFetchScalar("SELECT balance FROM needit_wallet WHERE identifier = @identifier", {
    ["@identifier"] = identifier
  })
  return tonumber(balance) or 0
end

local function logWallet(identifier, amount, label)
  dbExecute("INSERT INTO needit_wallet_log (identifier, amount, label) VALUES (@identifier, @amount, @label)", {
    ["@identifier"] = identifier,
    ["@amount"] = amount,
    ["@label"] = label
  })
end

local function addWallet(identifier, amount, label)
  if amount <= 0 then return end
  dbExecute([[
    INSERT INTO needit_wallet (identifier, balance) VALUES (@identifier, @amount)
    ON DUPLICATE KEY UPDATE balance = balance + @amount
  ]], {
    ["@identifier"] = identifier,
    ["@amount"] = amount
  })
  logWallet(identifier, amount, label)
end

local function takeWallet(identifier, amount, label)
  if amount <= 0 then return true end
  local affected = dbExecute("UPDATE needit_wallet SET balance = balance - @amount WHERE identifier = @identifier AND balance >= @amount", {
    ["@identifier"] = identifier,
    ["@amount"] = amount
  })
  if affected and affected > 0 then
    logWallet(identifier, -amount, label)
    return true
  end
  return false
end

-- Zahlung: erst App-Guthaben, Rest vom Bankkonto (nur wenn online)
local function chargePlayer(identifier, amount, label)
  if amount <= 0 then return true end

  local walletBalance = getWalletBalance(identifier)
  local fromWallet = math.min(walletBalance, amount)
  local fromBank = amount - fromWallet

  if fromBank > 0 then
    local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
    if not xPlayer then
      return false, "offline"
    end

    local bankAccount = xPlayer.getAccount("bank")
    if not bankAccount or bankAccount.money < fromBank then
      return false, "insufficient"
    end

    xPlayer.removeAccountMoney("bank", fromBank)
  end

  if fromWallet > 0 then
    if not takeWallet(identifier, fromWallet, label) then
      -- Guthaben hat sich zwischenzeitlich geaendert -> Bankabzug zurueckgeben
      if fromBank > 0 then
        local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
        if xPlayer then
          xPlayer.addAccountMoney("bank", fromBank)
        end
      end
      return false, "insufficient"
    end
  end

  return true
end

-- Listing-Helper -------------------------------------------------------------

local function isValidCategory(category)
  for _, cat in ipairs(CFG.categories) do
    if cat.id == category then
      return true
    end
  end
  return false
end

local function isBlockedItem(name)
  for _, blocked in ipairs(CFG.blockedItems or {}) do
    if blocked == name then
      return true
    end
  end
  return false
end

local function prettifyItemName(name)
  local label = tostring(name):gsub("_", " ")
  return label:gsub("(%a)([%w]*)", function(first, rest)
    return first:upper() .. rest
  end)
end

-- Aggregiertes Inventar eines Spielers (fuer die Item-Auswahl in der App)
local function getAggregatedInventory(src)
  local playerItems = exports["tgiann-inventory"]:GetPlayerItems(src)
  local aggregated = {}
  local order = {}

  if playerItems then
    for _, item in pairs(playerItems) do
      if item and item.name and (tonumber(item.amount) or 0) > 0 and not isBlockedItem(item.name) then
        if not aggregated[item.name] then
          aggregated[item.name] = {
            name = item.name,
            label = item.label or prettifyItemName(item.name),
            amount = 0
          }
          order[#order + 1] = item.name
        end
        aggregated[item.name].amount = aggregated[item.name].amount + math.floor(tonumber(item.amount) or 0)
      end
    end
  end

  local list = {}
  for _, name in ipairs(order) do
    list[#list + 1] = aggregated[name]
  end
  table.sort(list, function(a, b) return a.label < b.label end)
  return list
end

local function getListingRow(listingId)
  local rows = dbFetchAll([[
    SELECT *, UNIX_TIMESTAMP(created_at) AS created_ts FROM needit_listings WHERE id = @id
  ]], { ["@id"] = listingId })
  return rows[1]
end

local function getHighestBid(listingId)
  local rows = dbFetchAll([[
    SELECT * FROM needit_bids WHERE listing_id = @id AND refunded = 0
    ORDER BY amount DESC LIMIT 1
  ]], { ["@id"] = listingId })
  return rows[1]
end

local function getBidCount(listingId)
  local count = dbFetchScalar("SELECT COUNT(*) FROM needit_bids WHERE listing_id = @id", { ["@id"] = listingId })
  return tonumber(count) or 0
end

-- Listing fuer die UI aufbereiten
local function formatListing(row, viewerIdentifier, withDetails)
  local now = os.time()
  local listing = {
    id = row.id,
    type = row.type,
    category = row.category,
    title = row.title,
    description = row.description,
    image = row.image,
    price = tonumber(row.price) or 0,
    status = row.status,
    escrowState = row.escrow_state,
    sellerName = row.seller_name,
    mine = row.seller_identifier == viewerIdentifier,
    boughtByMe = row.buyer_identifier == viewerIdentifier,
    buyerName = row.buyer_name,
    soldPrice = tonumber(row.sold_price),
    createdAt = row.created_ts,
    items = row.items and json.decode(row.items) or nil,
  }

  -- Fahrzeugdaten ohne Props (Props braucht nur die Abholung)
  if row.vehicle then
    local vehicle = json.decode(row.vehicle)
    listing.vehicle = {
      label = vehicle.label,
      model = vehicle.model,
      plate = vehicle.plate
    }
  end

  if row.type == "auction" then
    listing.endsIn = math.max(0, (tonumber(row.ends_at) or now) - now)
    local highest = getHighestBid(row.id)
    listing.highestBid = highest and tonumber(highest.amount) or nil
    listing.highestBidderMe = highest and highest.bidder_identifier == viewerIdentifier or false
    listing.bidCount = getBidCount(row.id)
    listing.minBid = highest and (tonumber(highest.amount) + CFG.auction.minRaise) or (tonumber(row.price) or 0)

    if withDetails then
      local bids = dbFetchAll([[
        SELECT bidder_name, amount, UNIX_TIMESTAMP(created_at) AS time FROM needit_bids
        WHERE listing_id = @id ORDER BY amount DESC LIMIT 10
      ]], { ["@id"] = row.id })
      listing.bids = bids
    end
  end

  return listing
end

-- Unterhaltungen -------------------------------------------------------------

local function getConversationRow(conversationId)
  local rows = dbFetchAll("SELECT * FROM needit_conversations WHERE id = @id", { ["@id"] = conversationId })
  return rows[1]
end

local function getOrCreateConversation(listing, buyerIdentifier, buyerName)
  local rows = dbFetchAll("SELECT * FROM needit_conversations WHERE listing_id = @listing AND buyer_identifier = @buyer", {
    ["@listing"] = listing.id,
    ["@buyer"] = buyerIdentifier
  })
  if rows[1] then
    return rows[1]
  end

  local insertId = dbInsert([[
    INSERT INTO needit_conversations (listing_id, buyer_identifier, buyer_name, seller_identifier, seller_name)
    VALUES (@listing, @buyer, @buyerName, @seller, @sellerName)
  ]], {
    ["@listing"] = listing.id,
    ["@buyer"] = buyerIdentifier,
    ["@buyerName"] = buyerName,
    ["@seller"] = listing.seller_identifier,
    ["@sellerName"] = listing.seller_name
  })
  return getConversationRow(insertId)
end

-- Nachricht einfuegen + Unread-Zaehler + Benachrichtigung
local function addMessage(conversation, sender, msgType, content, amount, status, notifyTitle)
  dbInsertRow("needit_messages", {
    conversation_id = conversation.id,
    sender = sender,
    type = msgType,
    content = content,
    amount = amount,
    status = status
  })

  -- Empfaenger bestimmen und Unread-Zaehler erhoehen
  local targets = {}
  if sender == "buyer" then
    targets = { { field = "unread_seller", identifier = conversation.seller_identifier } }
  elseif sender == "seller" then
    targets = { { field = "unread_buyer", identifier = conversation.buyer_identifier } }
  else
    targets = {
      { field = "unread_seller", identifier = conversation.seller_identifier },
      { field = "unread_buyer", identifier = conversation.buyer_identifier }
    }
  end

  for _, target in ipairs(targets) do
    dbExecute(("UPDATE needit_conversations SET %s = %s + 1 WHERE id = @id"):format(target.field, target.field), {
      ["@id"] = conversation.id
    })
    if notifyTitle then
      notifyIdentifier(target.identifier, notifyTitle, content or "")
    end
  end
end

-- Escrow ---------------------------------------------------------------------

-- Items einziehen (bei Erstellung von Direktverkauf/Auktion)
local function escrowItems(src, requestedItems)
  if type(requestedItems) ~= "table" or #requestedItems == 0 then
    return nil, "Keine Items ausgewählt."
  end
  if #requestedItems > CFG.maxItemsPerListing then
    return nil, ("Maximal %s verschiedene Items pro Anzeige."):format(CFG.maxItemsPerListing)
  end

  local inventory = getAggregatedInventory(src)
  local byName = {}
  for _, item in ipairs(inventory) do
    byName[item.name] = item
  end

  local toRemove = {}
  local seen = {}
  for _, requested in ipairs(requestedItems) do
    local name = tostring(requested.name or "")
    local amount = sanitizeAmount(requested.amount)

    if name == "" or amount <= 0 then
      return nil, "Ungültige Item-Auswahl."
    end
    if seen[name] then
      return nil, "Item doppelt ausgewählt."
    end
    seen[name] = true

    if isBlockedItem(name) then
      return nil, "Dieses Item kann nicht verkauft werden."
    end

    local owned = byName[name]
    if not owned or owned.amount < amount then
      return nil, ("Nicht genug %s im Inventar."):format(owned and owned.label or name)
    end

    toRemove[#toRemove + 1] = { name = name, label = owned.label, amount = amount }
  end

  for _, item in ipairs(toRemove) do
    exports["tgiann-inventory"]:RemoveItem(src, item.name, item.amount)
  end

  return toRemove
end

-- Fahrzeug einziehen: Besitz pruefen + owner auf Escrow-Marker setzen
local function escrowVehicle(identifier, vehicleData, listingId)
  if type(vehicleData) ~= "table" or type(vehicleData.plate) ~= "string" then
    return nil, "Ungültige Fahrzeugdaten."
  end

  local plate = trim(vehicleData.plate)
  local rows = dbFetchAll("SELECT owner, plate FROM owned_vehicles WHERE TRIM(plate) = @plate", {
    ["@plate"] = plate
  })

  if not rows[1] then
    return nil, "Dieses Fahrzeug ist nicht registriert."
  end
  if rows[1].owner ~= identifier then
    return nil, "Dieses Fahrzeug gehört dir nicht."
  end

  local affected = dbExecute("UPDATE owned_vehicles SET owner = @escrow WHERE TRIM(plate) = @plate AND owner = @owner", {
    ["@escrow"] = "needit:" .. listingId,
    ["@plate"] = plate,
    ["@owner"] = identifier
  })
  if not affected or affected == 0 then
    return nil, "Fahrzeug konnte nicht eingezogen werden."
  end

  return {
    label = tostring(vehicleData.label or "Fahrzeug"),
    model = vehicleData.model,
    plate = plate,
    props = vehicleData.props
  }
end

-- Fahrzeug-Besitz nach Verkauf/Abbruch umschreiben
local function transferEscrowVehicle(listing, newOwner)
  if not listing.vehicle then return end
  local vehicle = json.decode(listing.vehicle)
  dbExecute("UPDATE owned_vehicles SET owner = @owner WHERE TRIM(plate) = @plate AND owner = @escrow", {
    ["@owner"] = newOwner,
    ["@plate"] = trim(vehicle.plate),
    ["@escrow"] = "needit:" .. listing.id
  })
end

-- Verkauf abschliessen --------------------------------------------------------

-- Andere offene Preisvorschlaege einer Anzeige ablehnen
local function declineOtherOffers(listing, exceptConversationId)
  local conversations = dbFetchAll("SELECT * FROM needit_conversations WHERE listing_id = @listing", {
    ["@listing"] = listing.id
  })

  for _, conversation in ipairs(conversations) do
    if conversation.id ~= exceptConversationId then
      local affected = dbExecute([[
        UPDATE needit_messages SET status = 'expired'
        WHERE conversation_id = @id AND status IN ('pending', 'accepted')
      ]], { ["@id"] = conversation.id })

      if affected and affected > 0 then
        addMessage(conversation, "system", "system", "Der Artikel wurde anderweitig verkauft.", nil, nil, nil)
        notifyIdentifier(conversation.buyer_identifier, "Need it ?",
          ("Der Artikel \"%s\" wurde anderweitig verkauft."):format(listing.title))
      end
    end
  end
end

-- alreadyPaid = true, wenn das Geld schon eingezogen wurde (Auktionsgebote)
local function completeSale(listing, buyerIdentifier, buyerName, amount, alreadyPaid, conversationId)
  amount = sanitizeAmount(amount)

  if not alreadyPaid then
    local ok, reason = chargePlayer(buyerIdentifier, amount, "Kauf: " .. listing.title)
    if not ok then
      return false, reason
    end
  end

  local fee = math.floor(amount * (CFG.saleFeePercent or 0) / 100)
  local payout = amount - fee

  dbExecute([[
    UPDATE needit_listings SET status = 'sold', buyer_identifier = @buyer, buyer_name = @buyerName, sold_price = @amount
    WHERE id = @id
  ]], {
    ["@buyer"] = buyerIdentifier,
    ["@buyerName"] = buyerName,
    ["@amount"] = amount,
    ["@id"] = listing.id
  })

  -- Erloes als App-Guthaben gutschreiben
  local payoutLabel = "Verkauf: " .. listing.title
  if fee > 0 then
    payoutLabel = payoutLabel .. (" (abzgl. %s%% Gebühr)"):format(CFG.saleFeePercent)
  end
  addWallet(listing.seller_identifier, payout, payoutLabel)

  -- Fahrzeug direkt auf den Kaeufer umschreiben (Abholung spawnt es nur noch)
  transferEscrowVehicle(listing, buyerIdentifier)

  -- Offene Preisvorschlaege anderer Interessenten ablehnen
  declineOtherOffers(listing, conversationId)

  -- Systemnachricht in der Verkaufs-Unterhaltung
  if conversationId then
    local conversation = getConversationRow(conversationId)
    if conversation then
      local info = "Verkauf abgeschlossen für $" .. amount .. "."
      if listing.type ~= "ad" then
        info = info .. " Die Ware liegt am Handelspunkt zur Abholung bereit."
      end
      addMessage(conversation, "system", "system", info, nil, nil, nil)
    end
  end

  notifyIdentifier(listing.seller_identifier, "Need it ?",
    ("\"%s\" verkauft für $%s. $%s wurden deinem Guthaben gutgeschrieben."):format(listing.title, amount, payout))
  notifyIdentifier(buyerIdentifier, "Need it ?",
    ("Du hast \"%s\" für $%s gekauft. Hole deine Ware am Handelspunkt ab."):format(listing.title, amount))

  broadcastRefresh()
  return true
end

-- Server-Events: Konfiguration & Feed -----------------------------------------

Phone.API.RegisterServerEvent("needit:getListings", function(src, filters)
  local phone = GetPlayerPhone(src)
  if not phone then return nil end

  filters = filters or {}
  local where = "status IN ('active', 'reserved')"
  local params = {}

  if filters.type and filters.type ~= "all" then
    where = where .. " AND type = @type"
    params["@type"] = filters.type
  end
  if filters.category and filters.category ~= "all" then
    where = where .. " AND category = @category"
    params["@category"] = filters.category
  end
  if filters.search and trim(filters.search) ~= "" then
    where = where .. " AND (title LIKE @search OR description LIKE @search)"
    params["@search"] = "%" .. trim(filters.search) .. "%"
  end
  if filters.mine then
    where = "seller_identifier = @me"
    params["@me"] = phone.identifier
  end

  local rows = dbFetchAll(([[
    SELECT *, UNIX_TIMESTAMP(created_at) AS created_ts FROM needit_listings
    WHERE %s ORDER BY created_at DESC LIMIT 100
  ]]):format(where), params)

  local listings = {}
  for _, row in ipairs(rows) do
    listings[#listings + 1] = formatListing(row, phone.identifier, false)
  end

  return { listings = listings, now = os.time() }
end)

Phone.API.RegisterServerEvent("needit:getListing", function(src, listingId)
  local phone = GetPlayerPhone(src)
  if not phone then return nil end

  local row = getListingRow(tonumber(listingId))
  if not row then return { error = "Anzeige nicht gefunden." } end

  local listing = formatListing(row, phone.identifier, true)

  -- Bestehende Unterhaltung des Betrachters (als Kaeufer)
  if not listing.mine then
    local conversationId = dbFetchScalar(
      "SELECT id FROM needit_conversations WHERE listing_id = @listing AND buyer_identifier = @buyer", {
        ["@listing"] = row.id,
        ["@buyer"] = phone.identifier
      })
    listing.conversationId = conversationId and tonumber(conversationId) or nil

    -- Wurde mein Preisvorschlag akzeptiert? (Kauf abschliessen)
    if listing.conversationId and row.status == "reserved" then
      local accepted = dbFetchScalar([[
        SELECT amount FROM needit_messages
        WHERE conversation_id = @id AND status = 'accepted' ORDER BY id DESC LIMIT 1
      ]], { ["@id"] = listing.conversationId })
      listing.acceptedAmount = accepted and tonumber(accepted) or nil
    end
  end

  return { listing = listing, now = os.time() }
end)

-- Server-Events: Erstellen & Verwalten ----------------------------------------

Phone.API.RegisterServerEvent("needit:getInventory", function(src)
  local phone = GetPlayerPhone(src)
  if not phone then return nil end
  return getAggregatedInventory(src)
end)

Phone.API.RegisterServerEvent("needit:createListing", function(src, data)
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Kein Handy." } end
  if type(data) ~= "table" then return { error = "Ungültige Daten." } end

  local listingType = data.type
  if listingType ~= "ad" and listingType ~= "direct" and listingType ~= "auction" then
    return { error = "Ungültiger Anzeigentyp." }
  end

  local title = trim(tostring(data.title or ""))
  if #title < 3 or #title > 100 then
    return { error = "Der Titel muss 3-100 Zeichen lang sein." }
  end

  local description = trim(tostring(data.description or ""))
  if #description > 500 then
    return { error = "Die Beschreibung darf maximal 500 Zeichen lang sein." }
  end

  local category = tostring(data.category or "sonstiges")
  if not isValidCategory(category) then
    return { error = "Ungültige Kategorie." }
  end

  local image = data.image and tostring(data.image) or nil
  if image and #image > 500 then image = nil end

  local price = sanitizeAmount(data.price)
  if listingType ~= "ad" then
    if price < CFG.minPrice or price > CFG.maxPrice then
      return { error = ("Der Preis muss zwischen $%s und $%s liegen."):format(CFG.minPrice, CFG.maxPrice) }
    end
  elseif price > CFG.maxPrice then
    return { error = ("Der Preis darf maximal $%s betragen."):format(CFG.maxPrice) }
  end

  -- Limit aktiver Anzeigen
  local activeCount = dbFetchScalar([[
    SELECT COUNT(*) FROM needit_listings
    WHERE seller_identifier = @identifier AND status IN ('active', 'reserved')
  ]], { ["@identifier"] = phone.identifier })
  if (tonumber(activeCount) or 0) >= CFG.maxActiveListings then
    return { error = ("Du kannst maximal %s aktive Anzeigen haben."):format(CFG.maxActiveListings) }
  end

  local endsAt = nil
  if listingType == "auction" then
    local duration = sanitizeAmount(data.duration)
    local valid = false
    for _, allowed in ipairs(CFG.auction.durations) do
      if allowed == duration then valid = true break end
    end
    if not valid then
      return { error = "Ungültige Auktionslaufzeit." }
    end
    endsAt = os.time() + duration * 60
  end

  -- Direktverkauf & Auktion nur am Handelspunkt + Ware wird eingezogen
  local itemsJson = nil
  if listingType ~= "ad" then
    if not getNearPoint(src) then
      return { error = "Du musst an einem Need it ? Handelspunkt stehen." }
    end

    if data.vehicle then
      -- Fuer den Escrow-Marker brauchen wir die Listing-ID -> deshalb:
      -- anlegen, dann Fahrzeug einziehen, bei Fehler Listing wieder loeschen.
      local insertId = dbInsertRow("needit_listings", {
        seller_identifier = phone.identifier,
        seller_name = getFullName(src),
        type = listingType,
        category = "fahrzeuge",
        title = title,
        description = description,
        image = image,
        price = price,
        status = "active",
        escrow_state = "held",
        ends_at = endsAt
      })

      local vehicle, err = escrowVehicle(phone.identifier, data.vehicle, insertId)
      if not vehicle then
        dbExecute("DELETE FROM needit_listings WHERE id = @id", { ["@id"] = insertId })
        return { error = err }
      end

      dbExecute("UPDATE needit_listings SET vehicle = @vehicle WHERE id = @id", {
        ["@vehicle"] = json.encode(vehicle),
        ["@id"] = insertId
      })

      broadcastRefresh()
      return { ok = true, id = insertId, deleteVehicle = true }
    else
      local items, err = escrowItems(src, data.items)
      if not items then
        return { error = err }
      end
      itemsJson = json.encode(items)
    end
  end

  local insertId = dbInsertRow("needit_listings", {
    seller_identifier = phone.identifier,
    seller_name = getFullName(src),
    type = listingType,
    category = category,
    title = title,
    description = description,
    image = image,
    price = price,
    items = itemsJson,
    status = "active",
    escrow_state = itemsJson and "held" or nil,
    ends_at = endsAt
  })

  broadcastRefresh()
  return { ok = true, id = insertId }
end)

Phone.API.RegisterServerEvent("needit:cancelListing", function(src, listingId)
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Kein Handy." } end

  local listing = getListingRow(tonumber(listingId))
  if not listing or listing.seller_identifier ~= phone.identifier then
    return { error = "Anzeige nicht gefunden." }
  end

  if listing.status ~= "active" and listing.status ~= "reserved" then
    return { error = "Diese Anzeige kann nicht mehr zurückgezogen werden." }
  end

  if listing.type == "auction" and getBidCount(listing.id) > 0 then
    return { error = "Auktionen mit Geboten können nicht abgebrochen werden." }
  end

  dbExecute("UPDATE needit_listings SET status = 'cancelled' WHERE id = @id", { ["@id"] = listing.id })

  -- Fahrzeug zurueck auf den Verkaeufer umschreiben (Abholung am Punkt)
  transferEscrowVehicle(listing, listing.seller_identifier)

  -- Offene Preisvorschlaege beenden + Interessenten informieren
  local conversations = dbFetchAll("SELECT * FROM needit_conversations WHERE listing_id = @listing", {
    ["@listing"] = listing.id
  })
  for _, conversation in ipairs(conversations) do
    dbExecute([[
      UPDATE needit_messages SET status = 'expired'
      WHERE conversation_id = @id AND status IN ('pending', 'accepted')
    ]], { ["@id"] = conversation.id })
    addMessage(conversation, "system", "system", "Die Anzeige wurde zurückgezogen.", nil, nil, nil)
    notifyIdentifier(conversation.buyer_identifier, "Need it ?",
      ("Die Anzeige \"%s\" wurde zurückgezogen."):format(listing.title))
  end

  broadcastRefresh()
  return { ok = true, reclaim = listing.escrow_state == "held" }
end)

-- Server-Events: Kaufen & Verhandeln ------------------------------------------

Phone.API.RegisterServerEvent("needit:buyNow", function(src, listingId)
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Kein Handy." } end

  local listing = getListingRow(tonumber(listingId))
  if not listing or listing.status ~= "active" or listing.type ~= "direct" then
    return { error = "Dieser Artikel ist nicht mehr verfügbar." }
  end
  if listing.seller_identifier == phone.identifier then
    return { error = "Du kannst deine eigene Anzeige nicht kaufen." }
  end

  local buyerName = getFullName(src)
  local conversation = getOrCreateConversation(listing, phone.identifier, buyerName)

  local ok, reason = completeSale(listing, phone.identifier, buyerName, tonumber(listing.price), false, conversation.id)
  if not ok then
    return { error = reason == "insufficient" and "Nicht genug Geld (Guthaben + Bank)." or "Zahlung fehlgeschlagen." }
  end

  return { ok = true }
end)

Phone.API.RegisterServerEvent("needit:makeOffer", function(src, listingId, amount, text)
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Kein Handy." } end

  amount = sanitizeAmount(amount)
  if amount < 1 then return { error = "Ungültiger Betrag." } end

  local listing = getListingRow(tonumber(listingId))
  if not listing or listing.status ~= "active" or listing.type ~= "direct" then
    return { error = "Für diesen Artikel sind keine Preisvorschläge möglich." }
  end
  if listing.seller_identifier == phone.identifier then
    return { error = "Du kannst dir selbst kein Angebot machen." }
  end

  local conversation = getOrCreateConversation(listing, phone.identifier, getFullName(src))

  -- Nur ein offener Vorschlag pro Unterhaltung
  dbExecute([[
    UPDATE needit_messages SET status = 'expired'
    WHERE conversation_id = @id AND status = 'pending'
  ]], { ["@id"] = conversation.id })

  if text and trim(text) ~= "" then
    addMessage(conversation, "buyer", "text", trim(text):sub(1, 500), nil, nil, nil)
  end
  addMessage(conversation, "buyer", "offer", ("Preisvorschlag: $%s"):format(amount), amount, "pending",
    ("Neuer Preisvorschlag für \"%s\""):format(listing.title))

  return { ok = true, conversationId = conversation.id }
end)

Phone.API.RegisterServerEvent("needit:respondOffer", function(src, messageId, action, counterAmount)
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Kein Handy." } end

  local rows = dbFetchAll("SELECT * FROM needit_messages WHERE id = @id", { ["@id"] = tonumber(messageId) })
  local message = rows[1]
  if not message or message.status ~= "pending" then
    return { error = "Dieses Angebot ist nicht mehr offen." }
  end

  local conversation = getConversationRow(message.conversation_id)
  if not conversation then return { error = "Unterhaltung nicht gefunden." } end

  local myRole = nil
  if conversation.seller_identifier == phone.identifier then myRole = "seller" end
  if conversation.buyer_identifier == phone.identifier then myRole = "buyer" end
  if not myRole or message.sender == myRole then
    return { error = "Du kannst auf dieses Angebot nicht reagieren." }
  end

  local listing = getListingRow(conversation.listing_id)
  if not listing or (listing.status ~= "active" and listing.status ~= "reserved") then
    return { error = "Dieser Artikel ist nicht mehr verfügbar." }
  end

  if action == "decline" then
    dbExecute("UPDATE needit_messages SET status = 'declined' WHERE id = @id", { ["@id"] = message.id })
    addMessage(conversation, myRole, "text", "Angebot abgelehnt.", nil, nil,
      ("Angebot zu \"%s\" abgelehnt"):format(listing.title))
    return { ok = true }
  end

  if action == "counter" then
    counterAmount = sanitizeAmount(counterAmount)
    if counterAmount < 1 then return { error = "Ungültiger Betrag." } end

    dbExecute("UPDATE needit_messages SET status = 'declined' WHERE id = @id", { ["@id"] = message.id })
    addMessage(conversation, myRole, "counter", ("Gegenangebot: $%s"):format(counterAmount), counterAmount, "pending",
      ("Gegenangebot für \"%s\""):format(listing.title))
    return { ok = true }
  end

  if action == "accept" then
    local amount = sanitizeAmount(message.amount)

    if myRole == "buyer" then
      -- Kaeufer akzeptiert Gegenangebot -> sofort bezahlen (Kaeufer ist online)
      dbExecute("UPDATE needit_messages SET status = 'accepted' WHERE id = @id", { ["@id"] = message.id })
      local ok, reason = completeSale(listing, conversation.buyer_identifier, conversation.buyer_name, amount, false, conversation.id)
      if not ok then
        dbExecute("UPDATE needit_messages SET status = 'pending' WHERE id = @id", { ["@id"] = message.id })
        return { error = "Nicht genug Geld (Guthaben + Bank)." }
      end
      return { ok = true, sold = true }
    else
      -- Verkaeufer akzeptiert -> Kaufversuch, sonst Reservierung
      dbExecute("UPDATE needit_messages SET status = 'accepted' WHERE id = @id", { ["@id"] = message.id })

      local ok = completeSale(listing, conversation.buyer_identifier, conversation.buyer_name, amount, false, conversation.id)
      if ok then
        return { ok = true, sold = true }
      end

      -- Kaeufer offline oder pleite -> reservieren, Kaeufer schliesst den Kauf ab
      dbExecute("UPDATE needit_listings SET status = 'reserved' WHERE id = @id", { ["@id"] = listing.id })
      addMessage(conversation, "system", "system",
        "Angebot akzeptiert. Der Käufer muss den Kauf jetzt in der Anzeige abschließen.", nil, nil,
        ("Angebot für \"%s\" akzeptiert!"):format(listing.title))
      broadcastRefresh()
      return { ok = true, reserved = true }
    end
  end

  return { error = "Unbekannte Aktion." }
end)

-- Kaeufer schliesst reservierten Kauf ab (Angebot war akzeptiert)
Phone.API.RegisterServerEvent("needit:completePurchase", function(src, listingId)
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Kein Handy." } end

  local listing = getListingRow(tonumber(listingId))
  if not listing or listing.status ~= "reserved" then
    return { error = "Dieser Artikel ist nicht reserviert." }
  end

  local conversation = dbFetchAll(
    "SELECT * FROM needit_conversations WHERE listing_id = @listing AND buyer_identifier = @buyer", {
      ["@listing"] = listing.id,
      ["@buyer"] = phone.identifier
    })[1]
  if not conversation then
    return { error = "Dieser Artikel ist für einen anderen Käufer reserviert." }
  end

  local accepted = dbFetchAll([[
    SELECT * FROM needit_messages WHERE conversation_id = @id AND status = 'accepted'
    ORDER BY id DESC LIMIT 1
  ]], { ["@id"] = conversation.id })[1]
  if not accepted then
    return { error = "Dieser Artikel ist für einen anderen Käufer reserviert." }
  end

  local ok, reason = completeSale(listing, phone.identifier, conversation.buyer_name, tonumber(accepted.amount), false, conversation.id)
  if not ok then
    return { error = reason == "insufficient" and "Nicht genug Geld (Guthaben + Bank)." or "Zahlung fehlgeschlagen." }
  end

  return { ok = true }
end)

-- Verkaeufer hebt Reservierung wieder auf
Phone.API.RegisterServerEvent("needit:unreserve", function(src, listingId)
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Kein Handy." } end

  local listing = getListingRow(tonumber(listingId))
  if not listing or listing.seller_identifier ~= phone.identifier or listing.status ~= "reserved" then
    return { error = "Anzeige nicht gefunden." }
  end

  dbExecute("UPDATE needit_listings SET status = 'active' WHERE id = @id", { ["@id"] = listing.id })

  local conversations = dbFetchAll("SELECT * FROM needit_conversations WHERE listing_id = @listing", {
    ["@listing"] = listing.id
  })
  for _, conversation in ipairs(conversations) do
    local affected = dbExecute([[
      UPDATE needit_messages SET status = 'expired' WHERE conversation_id = @id AND status = 'accepted'
    ]], { ["@id"] = conversation.id })
    if affected and affected > 0 then
      addMessage(conversation, "system", "system", "Die Reservierung wurde aufgehoben.", nil, nil, nil)
      notifyIdentifier(conversation.buyer_identifier, "Need it ?",
        ("Die Reservierung für \"%s\" wurde aufgehoben."):format(listing.title))
    end
  end

  broadcastRefresh()
  return { ok = true }
end)

-- Server-Events: Auktionen ----------------------------------------------------

Phone.API.RegisterServerEvent("needit:placeBid", function(src, listingId, amount)
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Kein Handy." } end

  amount = sanitizeAmount(amount)
  local now = os.time()

  local listing = getListingRow(tonumber(listingId))
  if not listing or listing.type ~= "auction" or listing.status ~= "active" or (tonumber(listing.ends_at) or 0) <= now then
    return { error = "Diese Auktion ist bereits beendet." }
  end
  if listing.seller_identifier == phone.identifier then
    return { error = "Du kannst nicht auf deine eigene Auktion bieten." }
  end

  local highest = getHighestBid(listing.id)
  local minBid = highest and (tonumber(highest.amount) + CFG.auction.minRaise) or tonumber(listing.price)
  if amount < minBid then
    return { error = ("Das Gebot muss mindestens $%s betragen."):format(minBid) }
  end

  -- Geld sofort einziehen (Escrow)
  local ok, reason = chargePlayer(phone.identifier, amount, ("Gebot: %s"):format(listing.title))
  if not ok then
    return { error = reason == "insufficient" and "Nicht genug Geld (Guthaben + Bank)." or "Zahlung fehlgeschlagen." }
  end

  -- Vorheriges Hoechstgebot als App-Guthaben zurueckerstatten
  if highest then
    dbExecute("UPDATE needit_bids SET refunded = 1 WHERE id = @id", { ["@id"] = highest.id })
    addWallet(highest.bidder_identifier, tonumber(highest.amount), ("Überboten: %s"):format(listing.title))
    if highest.bidder_identifier ~= phone.identifier then
      notifyIdentifier(highest.bidder_identifier, "Need it ?",
        ("Du wurdest bei \"%s\" überboten! Dein Gebot wurde deinem Guthaben gutgeschrieben."):format(listing.title))
    end
  end

  dbInsert([[
    INSERT INTO needit_bids (listing_id, bidder_identifier, bidder_name, amount)
    VALUES (@listing, @bidder, @name, @amount)
  ]], {
    ["@listing"] = listing.id,
    ["@bidder"] = phone.identifier,
    ["@name"] = getFullName(src),
    ["@amount"] = amount
  })

  -- Anti-Snipe: Gebot in der letzten Minute -> Countdown zurueck auf 1 Minute
  local endsAt = tonumber(listing.ends_at)
  if endsAt - now < CFG.auction.antiSnipeSeconds then
    endsAt = now + CFG.auction.antiSnipeSeconds
    dbExecute("UPDATE needit_listings SET ends_at = @endsAt WHERE id = @id", {
      ["@endsAt"] = endsAt,
      ["@id"] = listing.id
    })
  end

  notifyIdentifier(listing.seller_identifier, "Need it ?",
    ("Neues Gebot über $%s auf \"%s\"."):format(amount, listing.title))

  broadcastRefresh()
  return { ok = true, endsIn = endsAt - now }
end)

-- Auktionen abschliessen (laeuft dauerhaft)
CreateThread(function()
  while true do
    Wait(10000)

    local now = os.time()
    local rows = dbFetchAll([[
      SELECT *, UNIX_TIMESTAMP(created_at) AS created_ts FROM needit_listings
      WHERE type = 'auction' AND status = 'active' AND ends_at IS NOT NULL AND ends_at <= @now
    ]], { ["@now"] = now })

    for _, listing in ipairs(rows) do
      local highest = getHighestBid(listing.id)
      if highest then
        -- Geld wurde beim Bieten eingezogen -> alreadyPaid
        completeSale(listing, highest.bidder_identifier, highest.bidder_name, tonumber(highest.amount), true, nil)
        notifyIdentifier(highest.bidder_identifier, "Need it ?",
          ("Du hast die Auktion \"%s\" für $%s gewonnen! Hole deine Ware am Handelspunkt ab."):format(listing.title, highest.amount))
      else
        dbExecute("UPDATE needit_listings SET status = 'expired' WHERE id = @id", { ["@id"] = listing.id })
        -- Fahrzeug zurueck auf den Verkaeufer umschreiben (Abholung am Punkt)
        transferEscrowVehicle(listing, listing.seller_identifier)
        notifyIdentifier(listing.seller_identifier, "Need it ?",
          ("Deine Auktion \"%s\" ist ohne Gebote abgelaufen. Hole deine Ware am Handelspunkt zurück."):format(listing.title))
        broadcastRefresh()
      end
    end
  end
end)

-- Server-Events: Abholung -----------------------------------------------------

local function deliverEscrow(src, listing, receiverLabel)
  local _, point = getNearPoint(src)
  if not point then
    return { error = "Du musst an einem Need it ? Handelspunkt stehen." }
  end

  if listing.items then
    local items = json.decode(listing.items)

    for _, item in ipairs(items) do
      if not exports["tgiann-inventory"]:CanCarryItem(src, item.name, item.amount) then
        return { error = ("Nicht genug Platz im Inventar für %sx %s."):format(item.amount, item.label) }
      end
    end
    for _, item in ipairs(items) do
      exports["tgiann-inventory"]:AddItem(src, item.name, item.amount)
    end

    dbExecute("UPDATE needit_listings SET escrow_state = @state WHERE id = @id", {
      ["@state"] = receiverLabel,
      ["@id"] = listing.id
    })
    return { ok = true }
  end

  if listing.vehicle then
    local vehicle = json.decode(listing.vehicle)
    dbExecute("UPDATE needit_listings SET escrow_state = @state WHERE id = @id", {
      ["@state"] = receiverLabel,
      ["@id"] = listing.id
    })
    return { ok = true, vehicle = vehicle, spawn = point.vehicleSpawn }
  end

  return { error = "Keine Ware hinterlegt." }
end

-- Kaeufer holt gekaufte Ware ab
Phone.API.RegisterServerEvent("needit:pickup", function(src, listingId)
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Kein Handy." } end

  local listing = getListingRow(tonumber(listingId))
  if not listing or listing.buyer_identifier ~= phone.identifier
    or listing.status ~= "sold" or listing.escrow_state ~= "held" then
    return { error = "Hier gibt es nichts abzuholen." }
  end

  local result = deliverEscrow(src, listing, "delivered")
  if result.ok then
    notifyIdentifier(listing.seller_identifier, "Need it ?",
      ("%s hat die Ware aus \"%s\" abgeholt."):format(listing.buyer_name or "Der Käufer", listing.title))
  end
  return result
end)

-- Verkaeufer holt Ware nach Abbruch/Ablauf zurueck
Phone.API.RegisterServerEvent("needit:reclaim", function(src, listingId)
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Kein Handy." } end

  local listing = getListingRow(tonumber(listingId))
  if not listing or listing.seller_identifier ~= phone.identifier
    or (listing.status ~= "cancelled" and listing.status ~= "expired")
    or listing.escrow_state ~= "held" then
    return { error = "Hier gibt es nichts zurückzuholen." }
  end

  return deliverEscrow(src, listing, "returned")
end)

-- Server-Events: Nachrichten --------------------------------------------------

Phone.API.RegisterServerEvent("needit:getConversations", function(src)
  local phone = GetPlayerPhone(src)
  if not phone then return nil end

  local rows = dbFetchAll([[
    SELECT c.*, UNIX_TIMESTAMP(c.updated_at) AS updated_ts,
           l.title AS listing_title, l.image AS listing_image, l.type AS listing_type,
           l.status AS listing_status, l.price AS listing_price,
           (SELECT m.content FROM needit_messages m WHERE m.conversation_id = c.id ORDER BY m.id DESC LIMIT 1) AS last_message
    FROM needit_conversations c
    JOIN needit_listings l ON l.id = c.listing_id
    WHERE c.buyer_identifier = @me OR c.seller_identifier = @me
    ORDER BY c.updated_at DESC LIMIT 50
  ]], { ["@me"] = phone.identifier })

  local conversations = {}
  for _, row in ipairs(rows) do
    local isBuyer = row.buyer_identifier == phone.identifier
    conversations[#conversations + 1] = {
      id = row.id,
      listingId = row.listing_id,
      title = row.listing_title,
      image = row.listing_image,
      listingType = row.listing_type,
      listingStatus = row.listing_status,
      price = tonumber(row.listing_price) or 0,
      partnerName = isBuyer and row.seller_name or row.buyer_name,
      role = isBuyer and "buyer" or "seller",
      unread = isBuyer and row.unread_buyer or row.unread_seller,
      lastMessage = row.last_message,
      updatedAt = row.updated_ts
    }
  end

  return conversations
end)

Phone.API.RegisterServerEvent("needit:getMessages", function(src, conversationId)
  local phone = GetPlayerPhone(src)
  if not phone then return nil end

  local conversation = getConversationRow(tonumber(conversationId))
  if not conversation then return { error = "Unterhaltung nicht gefunden." } end

  local myRole = nil
  if conversation.buyer_identifier == phone.identifier then myRole = "buyer" end
  if conversation.seller_identifier == phone.identifier then myRole = "seller" end
  if not myRole then return { error = "Kein Zugriff." } end

  -- Als gelesen markieren
  dbExecute(("UPDATE needit_conversations SET %s = 0 WHERE id = @id")
    :format(myRole == "buyer" and "unread_buyer" or "unread_seller"), {
    ["@id"] = conversation.id
  })

  local messages = dbFetchAll([[
    SELECT id, sender, type, content, amount, status, UNIX_TIMESTAMP(created_at) AS time
    FROM needit_messages WHERE conversation_id = @id ORDER BY id ASC LIMIT 200
  ]], { ["@id"] = conversation.id })

  local listing = getListingRow(conversation.listing_id)

  return {
    id = conversation.id,
    role = myRole,
    partnerName = myRole == "buyer" and conversation.seller_name or conversation.buyer_name,
    listing = listing and formatListing(listing, phone.identifier, false) or nil,
    messages = messages
  }
end)

Phone.API.RegisterServerEvent("needit:sendMessage", function(src, data)
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Kein Handy." } end
  if type(data) ~= "table" then return { error = "Ungültige Daten." } end

  local content = trim(tostring(data.content or "")):sub(1, 500)
  if content == "" then return { error = "Leere Nachricht." } end

  local conversation = nil
  if data.conversationId then
    conversation = getConversationRow(tonumber(data.conversationId))
  elseif data.listingId then
    local listing = getListingRow(tonumber(data.listingId))
    if not listing then return { error = "Anzeige nicht gefunden." } end
    if listing.seller_identifier == phone.identifier then
      return { error = "Du kannst dir nicht selbst schreiben." }
    end
    conversation = getOrCreateConversation(listing, phone.identifier, getFullName(src))
  end

  if not conversation then return { error = "Unterhaltung nicht gefunden." } end

  local myRole = nil
  if conversation.buyer_identifier == phone.identifier then myRole = "buyer" end
  if conversation.seller_identifier == phone.identifier then myRole = "seller" end
  if not myRole then return { error = "Kein Zugriff." } end

  addMessage(conversation, myRole, "text", content, nil, nil, "Neue Nachricht")

  return { ok = true, conversationId = conversation.id }
end)

-- Server-Events: Meins & Guthaben ---------------------------------------------

Phone.API.RegisterServerEvent("needit:getMy", function(src)
  local phone = GetPlayerPhone(src)
  if not phone then return nil end

  local listingRows = dbFetchAll([[
    SELECT *, UNIX_TIMESTAMP(created_at) AS created_ts FROM needit_listings
    WHERE seller_identifier = @me ORDER BY created_at DESC LIMIT 50
  ]], { ["@me"] = phone.identifier })

  local purchaseRows = dbFetchAll([[
    SELECT *, UNIX_TIMESTAMP(created_at) AS created_ts FROM needit_listings
    WHERE buyer_identifier = @me AND status = 'sold' ORDER BY created_at DESC LIMIT 50
  ]], { ["@me"] = phone.identifier })

  local listings, purchases = {}, {}
  for _, row in ipairs(listingRows) do
    listings[#listings + 1] = formatListing(row, phone.identifier, false)
  end
  for _, row in ipairs(purchaseRows) do
    purchases[#purchases + 1] = formatListing(row, phone.identifier, false)
  end

  return {
    listings = listings,
    purchases = purchases,
    balance = getWalletBalance(phone.identifier),
    now = os.time()
  }
end)

Phone.API.RegisterServerEvent("needit:getWallet", function(src)
  local phone = GetPlayerPhone(src)
  if not phone then return nil end

  local log = dbFetchAll([[
    SELECT amount, label, UNIX_TIMESTAMP(created_at) AS time FROM needit_wallet_log
    WHERE identifier = @me ORDER BY id DESC LIMIT 30
  ]], { ["@me"] = phone.identifier })

  return {
    balance = getWalletBalance(phone.identifier),
    log = log
  }
end)

Phone.API.RegisterServerEvent("needit:withdraw", function(src, amount)
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Kein Handy." } end

  amount = sanitizeAmount(amount)
  if amount < 1 then return { error = "Ungültiger Betrag." } end

  local xPlayer = ESX.GetPlayerFromId(src)
  if not xPlayer then return { error = "Spieler nicht gefunden." } end

  if not takeWallet(phone.identifier, amount, "Auszahlung aufs Bankkonto") then
    return { error = "Nicht genug Guthaben." }
  end

  xPlayer.addAccountMoney("bank", amount)

  return { ok = true, balance = getWalletBalance(phone.identifier) }
end)

-- Ungelesene Nachrichten (App-Badge)
Phone.API.RegisterServerEvent("needit:getNotifications", function(src)
  local phone = GetPlayerPhone(src)
  if not phone then return 0 end

  local unread = dbFetchScalar([[
    SELECT COALESCE(SUM(CASE WHEN buyer_identifier = @me THEN unread_buyer ELSE 0 END), 0)
         + COALESCE(SUM(CASE WHEN seller_identifier = @me THEN unread_seller ELSE 0 END), 0)
    FROM needit_conversations
    WHERE buyer_identifier = @me OR seller_identifier = @me
  ]], { ["@me"] = phone.identifier })

  return tonumber(unread) or 0
end)
