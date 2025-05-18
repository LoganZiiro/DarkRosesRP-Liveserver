DarkRoses_WeatherSync/
├── fxmanifest.lua                # Manifest Datei
├── config.lua                    # Gemeinsame Konfigurationsdatei
│
├── client/                       # Client-Dateien
│   ├── main.lua                  # Hauptdatei, die alle anderen lädt
│   ├── weather.lua               # Wetter-Client-Code
│   ├── time.lua                  # Zeit-Client-Code
│   ├── lights.lua                # Beleuchtungs-Client-Code
│   └── zones.lua                 # Zonen-Verwaltung mit PolyZone
│
└── server/                       # Server-Dateien
    ├── main.lua                  # Hauptdatei, die alle anderen lädt
    ├── weather.lua               # Wetter-Server-Code
    ├── time.lua                  # Zeit-Server-Code
    ├── lights.lua                # Beleuchtungs-Server-Code
    ├── openweather.lua           # OpenWeather API Kommunikation
    └── commands.lua              # Konsolenbefehle