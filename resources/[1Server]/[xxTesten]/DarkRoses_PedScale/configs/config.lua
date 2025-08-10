config = {}

config.lang = "de"

config.commands = {
    setWeight = { command = "setweight", permission = "group.admin" }, -- command to set weight
    setHeight = { command = "setheight", permission = "group.admin" }, -- command to set height
}

config.height = {
    active = true,
    min = 0.95,
    max = 1.05,
}

-- changing the weight value will cause more animation distortions
config.weight = {
    active = false,
    min = 0.8,
    max = 1.15,
}

config.stateName = "tgiann:pedScale:weightHeight" -- state name for height and weight (used in state bags)
config.langs = {}


-- Performance-Konfiguration für bessere FPS
config.performance = {
    -- Maximale Distanz für Spieler-Skalierung (in Metern)
    maxDistance = 50.0,
    
    -- Cooldown zwischen Updates pro Spieler (in Millisekunden) - niedrig für Stabilität
    updateCooldown = 100,
    
    -- Intervall für den Haupt-Thread (in Millisekunden) - 60 FPS für smooth scaling
    mainInterval = 16,
    
    -- Frame-Skipping: Nur jeden X. Frame ausführen (1 = jeden Frame für Stabilität)
    frameSkip = 1,
    
    -- Thread-Wait Zeit (in Millisekunden)
    threadWait = 1000,
    
    -- Aktiviere optimierte Distanz-Berechnung (weniger genau, aber schneller)
    fastDistanceCheck = true,
    
    -- Deaktiviere Skalierung während bestimmter Animationen (false = weniger Flackern)
    skipDuringAnimations = false,
    
    -- Maximale Anzahl von Spielern die gleichzeitig verarbeitet werden
    maxPlayersPerFrame = 10,
    
    -- Schwellenwert für Matrix-Änderungen (kleinere Werte = stabiler, aber mehr CPU)
    matrixThreshold = 0.01
}