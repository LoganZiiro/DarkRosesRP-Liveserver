-- Krypto-Wallet - Server (geheime App, erreichbar ueber #06#)
-- Datenbank-Helper -----------------------------------------------------------

local CFG = Config.CryptoWallet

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

-- Coins immer auf 4 Nachkommastellen runden (mehr speichert die DB nicht)
local function round4(value)
  return math.floor((tonumber(value) or 0) * 10000 + 0.5) / 10000
end

-- Coins huebsch formatieren: 1.5000 -> "1.5", 2.0000 -> "2"
function CryptoFormat(amount)
  local str = string.format("%.4f", tonumber(amount) or 0)
  str = str:gsub("0+$", ""):gsub("%.$", "")
  return str
end

-- Adressen ohne verwechselbare Zeichen (0/O, 1/I)
local ADDRESS_CHARS = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"

local function randomSegment()
  local segment = ""
  for _ = 1, 4 do
    local n = math.random(1, #ADDRESS_CHARS)
    segment = segment .. ADDRESS_CHARS:sub(n, n)
  end
  return segment
end

local function generateAddress()
  return ("%s-%s-%s-%s"):format(CFG.addressPrefix, randomSegment(), randomSegment(), randomSegment())
end

-- Wallet-Kernfunktionen ---------------------------------------------------------
-- Global, damit andere Apps (z.B. Schwarzmarkt) mit Coins bezahlen koennen.

-- Holt die Wallet des Spielers, legt sie beim ersten Oeffnen an
-- (mit garantiert einzigartiger Adresse).
function CryptoGetWallet(identifier)
  local rows = dbFetchAll("SELECT * FROM homelands_crypto_wallets WHERE identifier = @identifier", {
    ["@identifier"] = identifier
  })
  if rows[1] then return rows[1] end

  for _ = 1, 25 do
    local address = generateAddress()
    local taken = dbFetchScalar("SELECT COUNT(*) FROM homelands_crypto_wallets WHERE address = @address", {
      ["@address"] = address
    }) > 0

    if not taken then
      dbExecute("INSERT INTO homelands_crypto_wallets (identifier, address) VALUES (@identifier, @address)", {
        ["@identifier"] = identifier,
        ["@address"] = address
      })
      rows = dbFetchAll("SELECT * FROM homelands_crypto_wallets WHERE identifier = @identifier", {
        ["@identifier"] = identifier
      })
      return rows[1]
    end
  end

  return nil
end

function CryptoGetBalance(identifier)
  local wallet = CryptoGetWallet(identifier)
  return wallet and tonumber(wallet.balance) or 0
end

local function logTx(walletId, amount, label)
  dbExecute("INSERT INTO homelands_crypto_transactions (wallet_id, amount, label) VALUES (@wallet_id, @amount, @label)", {
    ["@wallet_id"] = walletId,
    ["@amount"] = amount,
    ["@label"] = label
  })
end

function CryptoAddCoins(identifier, amount, label)
  amount = round4(amount)
  if amount <= 0 then return false end

  local wallet = CryptoGetWallet(identifier)
  if not wallet then return false end

  dbExecute("UPDATE homelands_crypto_wallets SET balance = balance + @amount WHERE id = @id", {
    ["@amount"] = amount,
    ["@id"] = wallet.id
  })
  logTx(wallet.id, amount, label)
  return true
end

-- Atomar: bucht nur ab, wenn genug Guthaben da ist
function CryptoTakeCoins(identifier, amount, label)
  amount = round4(amount)
  if amount <= 0 then return false end

  local wallet = CryptoGetWallet(identifier)
  if not wallet then return false end

  local affected = dbExecute("UPDATE homelands_crypto_wallets SET balance = balance - @amount WHERE id = @id AND balance >= @amount", {
    ["@amount"] = amount,
    ["@id"] = wallet.id
  })
  if affected and affected > 0 then
    logTx(wallet.id, -amount, label)
    return true
  end
  return false
end

-- App-Events ---------------------------------------------------------------------

-- Kompletter App-Zustand: Wallet + Kontoauszug + Kurs-Infos fuer die UI
local function getWalletPayload(identifier)
  local wallet = CryptoGetWallet(identifier)
  if not wallet then return nil end

  local rows = dbFetchAll([[
    SELECT amount, label, UNIX_TIMESTAMP(created_at) AS time
    FROM homelands_crypto_transactions
    WHERE wallet_id = @wallet_id ORDER BY id DESC LIMIT 40
  ]], { ["@wallet_id"] = wallet.id })

  -- DECIMAL-Spalten koennen als String ankommen -> immer in Zahlen umwandeln,
  -- sonst crasht die UI beim Formatieren
  local transactions = {}
  for _, row in ipairs(rows) do
    transactions[#transactions + 1] = {
      amount = tonumber(row.amount) or 0,
      label = row.label,
      time = tonumber(row.time) or 0
    }
  end

  return {
    address = wallet.address,
    balance = tonumber(wallet.balance) or 0,
    transactions = transactions,
    config = {
      coinName = CFG.coinName,
      coinSymbol = CFG.coinSymbol,
      coinPrice = CFG.coinPrice,
      buyFeePercent = CFG.buyFeePercent,
      sellFeePercent = CFG.sellFeePercent,
      minBuyAmount = CFG.minBuyAmount,
      minSellCoins = CFG.minSellCoins,
      minTransferCoins = CFG.minTransferCoins
    }
  }
end

Phone.API.RegisterServerEvent("wallet:get", function(src)
  if not CFG.enabled then return nil end
  local phone = GetPlayerPhone(src)
  if not phone then return nil end

  return getWalletPayload(phone.identifier)
end)

-- Geld -> Coins
Phone.API.RegisterServerEvent("wallet:buy", function(src, dollars)
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Kein Handy." } end

  dollars = math.floor(tonumber(dollars) or 0)
  if dollars < CFG.minBuyAmount then
    return { error = ("Mindestbetrag: $%d"):format(CFG.minBuyAmount) }
  end

  local xPlayer = ESX.GetPlayerFromId(src)
  if not xPlayer then return { error = "Spieler nicht gefunden." } end

  local account = xPlayer.getAccount(CFG.account)
  if not account or account.money < dollars then
    return { error = "Nicht genug Geld auf dem Konto." }
  end

  -- Gebuehr wird vom eingezahlten Betrag abgezogen, Rest wird zu Coins
  local coins = round4((dollars * (1 - CFG.buyFeePercent / 100)) / CFG.coinPrice)
  if coins <= 0 then
    return { error = "Betrag zu klein." }
  end

  xPlayer.removeAccountMoney(CFG.account, dollars)
  CryptoAddCoins(phone.identifier, coins, ("Eingezahlt: $%d"):format(dollars))

  return { ok = true, wallet = getWalletPayload(phone.identifier) }
end)

-- Coins -> Geld
Phone.API.RegisterServerEvent("wallet:sell", function(src, coins)
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Kein Handy." } end

  coins = round4(coins)
  if coins < CFG.minSellCoins then
    return { error = ("Mindestmenge: %s %s"):format(CryptoFormat(CFG.minSellCoins), CFG.coinSymbol) }
  end

  local xPlayer = ESX.GetPlayerFromId(src)
  if not xPlayer then return { error = "Spieler nicht gefunden." } end

  local payout = math.floor(coins * CFG.coinPrice * (1 - CFG.sellFeePercent / 100))
  if payout < 1 then
    return { error = "Menge zu klein." }
  end

  if not CryptoTakeCoins(phone.identifier, coins, ("Ausgezahlt: $%d"):format(payout)) then
    return { error = "Nicht genug Coins in der Wallet." }
  end

  xPlayer.addAccountMoney(CFG.account, payout)

  return { ok = true, wallet = getWalletPayload(phone.identifier) }
end)

-- Coins an eine andere Wallet-Adresse senden
Phone.API.RegisterServerEvent("wallet:send", function(src, toAddress, coins)
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Kein Handy." } end

  coins = round4(coins)
  if coins < CFG.minTransferCoins then
    return { error = "Betrag zu klein." }
  end

  toAddress = tostring(toAddress or ""):gsub("%s+", ""):upper()
  if #toAddress < 4 then
    return { error = "Gib eine Wallet-Adresse ein." }
  end

  local myWallet = CryptoGetWallet(phone.identifier)
  if not myWallet then return { error = "Wallet konnte nicht geladen werden." } end

  if toAddress == myWallet.address then
    return { error = "Das ist deine eigene Adresse." }
  end

  local targetRows = dbFetchAll("SELECT * FROM homelands_crypto_wallets WHERE address = @address", {
    ["@address"] = toAddress
  })
  local target = targetRows[1]
  if not target then
    return { error = "Keine Wallet mit dieser Adresse gefunden." }
  end

  if not CryptoTakeCoins(phone.identifier, coins, ("Gesendet an %s"):format(toAddress)) then
    return { error = "Nicht genug Coins in der Wallet." }
  end

  CryptoAddCoins(target.identifier, coins, ("Erhalten von %s"):format(myWallet.address))

  -- Empfaenger online? Dann Benachrichtigung + App-Refresh
  local targetSrc = GetPlayerFromIdentifier(target.identifier)
  if targetSrc then
    TriggerClientEvent("phone:notify", targetSrc, {
      app = "wallet",
      title = "Geldbörse",
      content = ("%s %s erhalten"):format(CryptoFormat(coins), CFG.coinSymbol),
      sound = "notify.mp3"
    })
    TriggerClientEvent("wallet:refresh", targetSrc)
  end

  return { ok = true, wallet = getWalletPayload(phone.identifier) }
end)
