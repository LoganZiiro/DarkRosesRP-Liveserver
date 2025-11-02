# 📚 Beispiel-Konfigurationen

## Standard-Jobs

### Polizei-Garage (LSPD)
```lua
['lspd_mission_row'] = {
    label = 'LSPD Mission Row',
    coords = vector3(452.6, -1017.4, 28.4),
    heading = 90.0,
    radius = 50.0,
    parkingTimeout = 7200,
    allowedJobs = {'police'},
    allowedVehicles = {
        'police',
        'police2',
        'police3',
        'police4',
        'policeb',
        'policet',
        'riot'
    },
    spawnPoints = {
        {coords = vector3(454.6, -1017.4, 28.4), heading = 90.0},
        {coords = vector3(454.6, -1020.4, 28.4), heading = 90.0}
    },
    blip = {
        enabled = true,
        sprite = 357,
        color = 29,
        scale = 0.8
    }
}
```

### Krankenhaus-Garage (Pillbox)
```lua
['pillbox_hospital'] = {
    label = 'Pillbox Medical Center',
    coords = vector3(294.3, -574.3, 43.2),
    heading = 70.0,
    radius = 50.0,
    parkingTimeout = 7200,
    allowedJobs = {'ambulance', 'doctor'},
    allowedVehicles = {
        'ambulance',
        'firetruk'
    },
    spawnPoints = {
        {coords = vector3(297.0, -574.0, 43.2), heading = 70.0},
        {coords = vector3(297.0, -577.0, 43.2), heading = 70.0}
    },
    blip = {
        enabled = true,
        sprite = 357,
        color = 1,
        scale = 0.8
    }
}
```

### Mechaniker-Garage (Benny's)
```lua
['bennys_garage'] = {
    label = "Benny's Original Motor Works",
    coords = vector3(-205.6, -1308.0, 31.3),
    heading = 180.0,
    radius = 60.0,
    parkingTimeout = 7200,
    allowedJobs = {'mechanic'},
    allowedVehicles = {
        'flatbed',
        'towtruck',
        'towtruck2',
        'tiptruck',
        'slamvan3'
    },
    spawnPoints = {
        {coords = vector3(-203.0, -1308.0, 31.3), heading = 180.0},
        {coords = vector3(-207.0, -1308.0, 31.3), heading = 180.0}
    },
    blip = {
        enabled = true,
        sprite = 357,
        color = 5,
        scale = 0.8
    }
}
```

### Taxi-Firma
```lua
['downtown_taxi'] = {
    label = 'Downtown Taxi',
    coords = vector3(903.3, -191.7, 74.0),
    heading = 60.0,
    radius = 40.0,
    parkingTimeout = 7200,
    allowedJobs = {'taxi'},
    allowedVehicles = {
        'taxi'
    },
    spawnPoints = {
        {coords = vector3(905.0, -192.0, 73.8), heading = 60.0},
        {coords = vector3(907.0, -194.0, 73.8), heading = 60.0}
    },
    blip = {
        enabled = true,
        sprite = 357,
        color = 46,
        scale = 0.8
    }
}
```

### Sheriff-Garage (Sandy Shores)
```lua
['sandy_sheriff'] = {
    label = 'Sandy Shores Sheriff',
    coords = vector3(1869.0, 3695.6, 33.5),
    heading = 210.0,
    radius = 50.0,
    parkingTimeout = 7200,
    allowedJobs = {'sheriff'},
    allowedVehicles = {
        'sheriff',
        'sheriff2'
    },
    spawnPoints = {
        {coords = vector3(1868.0, 3693.0, 33.5), heading = 210.0},
        {coords = vector3(1864.0, 3693.0, 33.5), heading = 210.0}
    },
    blip = {
        enabled = true,
        sprite = 357,
        color = 29,
        scale = 0.8
    }
}
```

### Feuerwehr
```lua
['fire_station'] = {
    label = 'Feuerwache Los Santos',
    coords = vector3(212.9, -1641.6, 29.8),
    heading = 320.0,
    radius = 50.0,
    parkingTimeout = 7200,
    allowedJobs = {'firefighter'},
    allowedVehicles = {
        'firetruk'
    },
    spawnPoints = {
        {coords = vector3(214.0, -1639.0, 29.8), heading = 320.0},
        {coords = vector3(217.0, -1636.0, 29.8), heading = 320.0}
    },
    blip = {
        enabled = true,
        sprite = 357,
        color = 1,
        scale = 0.8
    }
}
```

### Müllabfuhr
```lua
['garbage_depot'] = {
    label = 'Müllabfuhr Depot',
    coords = vector3(-322.3, -1545.9, 31.0),
    heading = 270.0,
    radius = 50.0,
    parkingTimeout = 7200,
    allowedJobs = {'garbage'},
    allowedVehicles = {
        'trash',
        'trash2'
    },
    spawnPoints = {
        {coords = vector3(-325.0, -1546.0, 31.0), heading = 270.0},
        {coords = vector3(-325.0, -1550.0, 31.0), heading = 270.0}
    },
    blip = {
        enabled = true,
        sprite = 357,
        color = 2,
        scale = 0.8
    }
}
```

### LKW-Fahrer
```lua
['trucking_depot'] = {
    label = 'Trucking Depot',
    coords = vector3(1240.0, -3206.0, 6.0),
    heading = 270.0,
    radius = 60.0,
    parkingTimeout = 7200,
    allowedJobs = {'trucker'},
    allowedVehicles = {
        'packer',
        'phantom',
        'hauler'
    },
    spawnPoints = {
        {coords = vector3(1235.0, -3206.0, 6.0), heading = 270.0},
        {coords = vector3(1235.0, -3210.0, 6.0), heading = 270.0}
    },
    blip = {
        enabled = true,
        sprite = 357,
        color = 17,
        scale = 0.8
    }
}
```

## Blip-Farben Referenz

Häufig verwendete Farben:
- `0` = Weiß
- `1` = Rot (Krankenhaus, Feuerwehr)
- `2` = Grün (Müll)
- `3` = Blau (Standard)
- `5` = Gelb (Mechaniker)
- `17` = Orange
- `29` = Dunkelblau (Polizei)
- `46` = Hellgelb (Taxi)

Alle Farben: https://docs.fivem.net/docs/game-references/blips/

## Blip-Sprites Referenz

Häufig verwendete Sprites:
- `357` = Standard-Garage-Icon
- `50` = Garage (alt)
- `361` = Mechaniker
- `524` = Werkstatt

Alle Sprites: https://docs.fivem.net/docs/game-references/blips/

## Tipps

### Mehrere Garagen für einen Job
Du kannst mehrere Garagen für den gleichen Job erstellen:
```lua
['police_mrpd'] = { ... allowedJobs = {'police'} ... },
['police_vespucci'] = { ... allowedJobs = {'police'} ... },
['police_sandy'] = { ... allowedJobs = {'police'} ... }
```

### Öffentliche Garage (alle Jobs)
Lasse `allowedJobs` leer für öffentliche Garagen:
```lua
['public_parking'] = {
    label = 'Öffentlicher Parkplatz',
    allowedJobs = {}, -- Leer = Alle haben Zugriff
    allowedVehicles = {}, -- Leer = Alle Fahrzeuge erlaubt
    -- ...
}
```

### Längere/Kürzere Auto-Park-Zeit
```lua
parkingTimeout = 3600,  -- 1 Stunde
parkingTimeout = 7200,  -- 2 Stunden (Standard)
parkingTimeout = 14400, -- 4 Stunden
parkingTimeout = 86400, -- 24 Stunden
```

### Größerer Erkennungsradius
Für große Garagen oder Parkplätze:
```lua
radius = 100.0, -- Sehr großer Bereich
```

