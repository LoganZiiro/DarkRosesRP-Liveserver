-- Krypto-Wallet (geheime App, erreichbar ueber #06# im Waehlfeld)
--
-- Jede Wallet bekommt eine einzigartige Adresse (z.B. NC-8F3K-92LQ-7MX1).
-- Ueber die Adresse koennen Spieler sich gegenseitig Coins senden.
-- Ein- und Auszahlung laeuft ueber das ESX-Konto (siehe `account`).
Config.CryptoWallet = {
  enabled = true,

  -- Waehrung
  coinName = "NullCoin",
  coinSymbol = "NC",
  addressPrefix = "NC", -- Wallet-Adressen: <prefix>-XXXX-XXXX-XXXX

  -- Wechselkurs
  coinPrice = 1000,   -- Preis fuer 1 Coin in $
  buyFeePercent = 5,  -- Gebuehr beim Kauf (Geld -> Coins)
  sellFeePercent = 10, -- Gebuehr beim Auszahlen (Coins -> Geld)

  -- Limits
  minBuyAmount = 100,        -- Mindestbetrag in $ beim Einzahlen
  minSellCoins = 0.01,       -- Mindestmenge Coins beim Auszahlen
  minTransferCoins = 0.0001, -- Mindestmenge Coins beim Senden

  -- ESX-Konto fuer Ein-/Auszahlung: "bank" oder "money" (Bargeld)
  account = "bank",
}
