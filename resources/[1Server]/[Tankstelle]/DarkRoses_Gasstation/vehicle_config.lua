-- ========================================
-- FAHRZEUG-SPEZIFISCHE KONFIGURATION
-- ========================================
--
-- Hier kannst du für einzelne Fahrzeuge individuelle Werte definieren
-- WICHTIG: model = Spawn-Name des Fahrzeugs (muss KLEINGESCHRIEBEN sein!)
-- 
-- Wie finde ich den Fahrzeug-Namen?
-- 1. Setze dich ins Fahrzeug und schaue in vehicles.meta
-- 2. Nutze GetDisplayNameFromVehicleModel() - der Name ist meist ähnlich
-- 3. Siehe HOW_TO_ADD_VEHICLES.md für eine ausführliche Anleitung
--
-- Wenn ein Fahrzeug nicht hier gelistet ist, verwendet es die Standard-Werte
-- (Config.MaxFuel und Config.DefaultConsumptionMultiplier aus config.lua)
--
-- ========================================

VehicleConfig = {}

VehicleConfig.Settings = {
    ['driftdominator10'] = {
        fuelCapacity = 45,
        consumptionMultiplier = 0.3,
        fuelType = 'petrol'  -- Benzin
    },

    ['neon'] = {
        fuelCapacity = 100,           -- Batterie-Größe (100%)
        consumptionMultiplier = 0.8,  -- Wie schnell entlädt sich Batterie
        fuelType = 'electric',        -- Für UI/HUD Anzeige
        displayName = "Pfister Neon"  -- Name im Menü
    },
    
    -- ========================================
    -- SPORTWAGEN (Hoher Verbrauch, mittlerer Tank)
    -- ========================================
    ['adder'] = {
        fuelCapacity = 65,
        consumptionMultiplier = 1.8,
        fuelType = 'petrol'  -- Benzin
    },
    ['t20'] = {
        fuelCapacity = 60,
        consumptionMultiplier = 1.7
    },
    ['zentorno'] = {
        fuelCapacity = 65,
        consumptionMultiplier = 1.6
    },
    ['entityxf'] = {
        fuelCapacity = 68,
        consumptionMultiplier = 1.7
    },
    ['turismor'] = {
        fuelCapacity = 65,
        consumptionMultiplier = 1.8
    },
    
    -- ========================================
    -- KOMPAKTWAGEN (Niedriger Verbrauch, kleiner Tank)
    -- ========================================
    ['blista'] = {
        fuelCapacity = 45,
        consumptionMultiplier = 0.6
    },
    ['panto'] = {
        fuelCapacity = 35,
        consumptionMultiplier = 0.5
    },
    ['issi2'] = {
        fuelCapacity = 40,
        consumptionMultiplier = 0.6
    },
    ['asea'] = {
        fuelCapacity = 42,
        consumptionMultiplier = 0.6
    },
    ['dilettante'] = {
        fuelCapacity = 38,
        consumptionMultiplier = 0.5
    },
    
    -- ========================================
    -- LIMOUSINEN / SEDANS (Mittlerer Verbrauch, mittlerer Tank)
    -- ========================================
    ['primo'] = {
        fuelCapacity = 55,
        consumptionMultiplier = 0.9
    },
    ['fugitive'] = {
        fuelCapacity = 58,
        consumptionMultiplier = 1.0
    },
    ['tailgater'] = {
        fuelCapacity = 60,
        consumptionMultiplier = 1.1
    },
    ['schafter2'] = {
        fuelCapacity = 62,
        consumptionMultiplier = 1.0
    },
    
    -- ========================================
    -- SUVs (Mittlerer Verbrauch, großer Tank)
    -- ========================================
    ['baller'] = {
        fuelCapacity = 80,
        consumptionMultiplier = 1.3
    },
    ['dubsta'] = {
        fuelCapacity = 85,
        consumptionMultiplier = 1.4
    },
    ['granger'] = {
        fuelCapacity = 90,
        consumptionMultiplier = 1.5
    },
    ['cavalcade'] = {
        fuelCapacity = 85,
        consumptionMultiplier = 1.3
    },
    ['gresley'] = {
        fuelCapacity = 82,
        consumptionMultiplier = 1.4
    },
    ['patriot'] = {
        fuelCapacity = 88,
        consumptionMultiplier = 1.5
    },
    ['serrano'] = {
        fuelCapacity = 80,
        consumptionMultiplier = 1.3
    },
    
    -- ========================================
    -- GELÄNDEWAGEN / OFFROAD
    -- ========================================
    ['sandking'] = {
        fuelCapacity = 95,
        consumptionMultiplier = 1.6
    },
    ['rebel'] = {
        fuelCapacity = 70,
        consumptionMultiplier = 1.4
    },
    ['mesa'] = {
        fuelCapacity = 75,
        consumptionMultiplier = 1.2
    },
    ['kamacho'] = {
        fuelCapacity = 85,
        consumptionMultiplier = 1.5
    },
    
    -- ========================================
    -- LKWs (Sehr hoher Verbrauch, sehr großer Tank)
    -- ========================================
    ['phantom'] = {
        fuelCapacity = 150,
        consumptionMultiplier = 2.5
    },
    ['hauler'] = {
        fuelCapacity = 140,
        consumptionMultiplier = 2.3
    },
    ['packer'] = {
        fuelCapacity = 130,
        consumptionMultiplier = 2.2
    },
    ['benson'] = {
        fuelCapacity = 120,
        consumptionMultiplier = 2.0
    },
    ['mule'] = {
        fuelCapacity = 110,
        consumptionMultiplier = 1.9
    },
    ['pounder'] = {
        fuelCapacity = 125,
        consumptionMultiplier = 2.1
    },
    
    -- ========================================
    -- TRANSPORTER / VANS
    -- ========================================
    ['rumpo'] = {
        fuelCapacity = 85,
        consumptionMultiplier = 1.2
    },
    ['speedo'] = {
        fuelCapacity = 80,
        consumptionMultiplier = 1.1
    },
    ['burrito'] = {
        fuelCapacity = 75,
        consumptionMultiplier = 1.0
    },
    ['youga'] = {
        fuelCapacity = 78,
        consumptionMultiplier = 1.1
    },
    
    -- ========================================
    -- MOTORRÄDER (Sehr niedriger Verbrauch, sehr kleiner Tank)
    -- ========================================
    ['bati'] = {
        fuelCapacity = 20,
        consumptionMultiplier = 0.4
    },
    ['akuma'] = {
        fuelCapacity = 18,
        consumptionMultiplier = 0.4
    },
    ['pcj'] = {
        fuelCapacity = 22,
        consumptionMultiplier = 0.5
    },
    ['thrust'] = {
        fuelCapacity = 20,
        consumptionMultiplier = 0.4
    },
    ['hakuchou'] = {
        fuelCapacity = 21,
        consumptionMultiplier = 0.5
    },
    ['ruffian'] = {
        fuelCapacity = 19,
        consumptionMultiplier = 0.4
    },
    ['sanchez'] = {
        fuelCapacity = 15,
        consumptionMultiplier = 0.3
    },
    
    -- ========================================
    -- ELEKTROFAHRZEUGE (Sehr niedriger "Verbrauch")
    -- ========================================
    ['voltic'] = {
        fuelCapacity = 100,
        consumptionMultiplier = 0.3
    },
    ['raiden'] = {
        fuelCapacity = 100,
        consumptionMultiplier = 0.3
    },
    ['neon'] = {
        fuelCapacity = 100,           -- Batterie-Kapazität für E-Fahrzeug
        consumptionMultiplier = 0.8,  -- Batterie-Verbrauch (angepasst für Elektro)
        fuelType = 'electric',        -- Markiert als Elektrofahrzeug
        displayName = "Pfister Neon"  -- Anzeige-Name
    },
    ['cyclone'] = {
        fuelCapacity = 100,
        consumptionMultiplier = 0.35
    },
    
    -- ========================================
    -- MUSCLE CARS (Hoher Verbrauch, mittlerer Tank)
    -- ========================================
    ['dominator'] = {
        fuelCapacity = 70,
        consumptionMultiplier = 1.4
    },
    ['gauntlet'] = {
        fuelCapacity = 68,
        consumptionMultiplier = 1.5
    },
    ['sabregt'] = {
        fuelCapacity = 72,
        consumptionMultiplier = 1.6
    },
    ['phoenix'] = {
        fuelCapacity = 70,
        consumptionMultiplier = 1.5
    },
    ['vigero'] = {
        fuelCapacity = 68,
        consumptionMultiplier = 1.4
    },
    
    -- ========================================
    -- BUSSE (Sehr hoher Verbrauch, sehr großer Tank)
    -- ========================================
    ['bus'] = {
        fuelCapacity = 200,
        consumptionMultiplier = 2.8
    },
    ['coach'] = {
        fuelCapacity = 220,
        consumptionMultiplier = 3.0
    },
    ['airbus'] = {
        fuelCapacity = 180,
        consumptionMultiplier = 2.6
    },
    
    -- ========================================
    -- PICKUPS
    -- ========================================
    ['bobcatxl'] = {
        fuelCapacity = 80,
        consumptionMultiplier = 1.3
    },
    ['sadler'] = {
        fuelCapacity = 75,
        consumptionMultiplier = 1.2
    },
    ['bison'] = {
        fuelCapacity = 70,
        consumptionMultiplier = 1.1
    },
    
    -- ========================================
    -- NOTFALL-FAHRZEUGE
    -- ========================================
    ['police'] = {
        fuelCapacity = 65,
        consumptionMultiplier = 1.2
    },
    ['police2'] = {
        fuelCapacity = 65,
        consumptionMultiplier = 1.2
    },
    ['police3'] = {
        fuelCapacity = 65,
        consumptionMultiplier = 1.2
    },
    ['sheriff'] = {
        fuelCapacity = 70,
        consumptionMultiplier = 1.3
    },
    ['ambulance'] = {
        fuelCapacity = 90,
        consumptionMultiplier = 1.4
    },
    ['firetruk'] = {
        fuelCapacity = 150,
        consumptionMultiplier = 2.5
    },
    
    -- ========================================
    -- WEITERE FAHRZEUGE
    -- ========================================
    -- Füge hier weitere Fahrzeuge nach dem gleichen Muster hinzu:
    --
    -- ['fahrzeugname'] = {
    --     fuelCapacity = XX,              -- Tankvolumen in Liter
    --     consumptionMultiplier = X.X     -- Verbrauchsmultiplier
    -- },
}

