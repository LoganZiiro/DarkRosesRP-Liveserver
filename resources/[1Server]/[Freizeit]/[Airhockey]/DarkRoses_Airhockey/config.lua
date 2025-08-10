Config = {
    -- send paddle position to your opponent every 33ms (30x/s)
    -- lower the value for faster sync sync between paddles
    PositionSendRate = 33,
    -- maximum time the puck can stay on one side in ms
    PenaltyTime = 10000,
    -- block these while playing
    RestrictedControls = {37, 157, 159, 160, 161, 162, 163, 164, 165, 158, 101, 337, 53, 54, 47, 140, 141, 263, 264,
                          142, 143, 24, 257, 44, 282, 283, 284, 285, 69, 70, 114, 99, 100, 102, 22, 74, 68, 25, 36, 345,
                          346, 347, 91, 92},
    BounceStrength = 0.05, -- camera bounce effect
    DrawTableScore = true, -- draw actual match score for viewers on top tables
    Framework = 1, -- 0: Standalone (no bets), 1: ESX, 2: QBCore
    EnableBets = true,
    MinBet = 1,
    MaxBet = 100,
    BetType = 1, -- 1: Choose the lower stake for both (P1 choose 1k, P2 choose 2k, stake will be 1k for both), 2: both can set their own stakes
    WinMultiplier = 2, -- winner gets 2x the stake
    SpawnDistance = 30.0,
    UIFontID = 0, -- fontId (used in menus)
    UIFontName = nil, -- name of the font (used in scaleforms and notifications)
    NotifySystem = 1, -- 1: native notify, 2: okokNotify, 3: esx_notify, 4: qb_notify, 5: ox_notify
    -- Enable rcore_stats? (https://store.rcore.cz/package/6273968)
    Rcore_Stats = GetResourceState("rcore_stats") ~= "missing"
}

Objects = {{
    pos = vector3(-1635.939453, -1052.837891, 12.148856),
    heading = 318.0
}, {
    pos = vector3(-1634.047485, -1054.425537, 12.148856),
    heading = 318.0
}}

Translation = {
    MATCH_SETTINGS = "Spiel Einstellungen",
    SLOW = "Langsam",
    MEDIUM = "Mittel",
    FAST = "Schnell",
    PUCK_SPEED = "Puck Geschwindigkeit",
    PUCK_SPEED_DESC = "Die maximale Geschwindigkeit des Pucks.",
    MAX_SCORE = "Maximale Punktzahl",
    MAX_SCORE_DESC = "Das Spiel endet, sobald jemand diese Anzahl an Tore erreicht hat.",
    START = "Start",
    START_DESC = "Drücke das um die Regeln zu speichern & das Spiel zu starten.",
    LATENCY_HIGH = "Es sieht so aus, als ob Deine Latenz (%s) zu hoch ist. Dein Gameplay wird nicht so toll sein.",
    LATENCY_NORMAL = "Deine Latenz ist %s",
    END_WINNER = "Gewinner.",
    END_LOSER = "Verlierer.",
    END_STATS_SAVES = "%s Verteidigungen",
    END_STATS_SHOTS = "%s Schüsse aufs Tor",
    END_STATS_GOALS = "%sTore",
    END_STATS_PLAYER = "%s m Spielerreisen",
    END_STATS_PUCK = "%s m Puck-Reise",
    END_STATS_TITLE = "Air Hockey",
    TIMERBAR_PENALTY = "Elfmeter",
    WAITING_FOR_OP = "Warte auf Gegner.",
    TABLE_USED = "Dieser Air Hockey Tisch ist bereits in Benutzung von jemand anderem.",
    NOT_CLOSE_ENOGUH = "Es scheint, dass du nicht nah genug dran bist. Geh zurück und versuch es erneut.",
    NOT_ENOUGH_PLAYERS = "Um Air Hockey zu starten, frag einen weiteren Spieler, dass er näher an den Tisch kommen soll.",
    WAITING_FOR_OP_TO_JOIN = "Warten auf deinen Gegner bis er dem Spiel beigetreten ist.",
    PRESS_TO_PLAY = "Drücke ~INPUT_CONTEXT~ um Air Hockey zu spielen.",
    MATCH_CANCELLED = "Spiel abgebrochen",
    MATCH_CANCELLED_DESC = "Einer von euch hat die Verbindung verloren oder das Spiel abgebrochen",
    STARTING = "Warten auf Spieler...",
    WAITING_FOR_HOST = "%s ändert die Regeln",
    PRESS_TO_CONFIRM_BET = "Drücke Enter um die Wette %s auf deinen Sieg",
    READY = "Bereit",
    READY_DESC = "Drücke Enter wenn du bereit zum spielen bist.",
    WAITING_FOR_OP_READY = "Bitte warte bis dein Gegner bestätigt hat, dass er bereit ist.",
    BETTINGS_CAPT = "Wetten",
    BETTINGS_INFOPANEL = "EINSATZ: %s",
    BETTING_ACC = "Konto",
    BETTING_STAKE = "Einsatz",
    BETTINGS_USE_ACC_DESC = "Verwende das Konto '%s'um den Einsatz zu bezahlen. Max: %s",
    -- Update 1.1.0
    PADDLE_SKIN = "Schläger Skin",
    PADDLE_SKIN_DESC = "Wähle die Farbe deines Schläger.",
    PUCK_SKIN = "Puck Skin",
    PUCK_SKIN_DESC = "Wähle die Farbe des Puck.",
    COLOR_BLUE = "Blau",
    COLOR_GREEN = "Gruen",
    COLOR_RED = "Rot",
    COLOR_ORANGE = "Orange",
    COLOR_GRAY = "Grau",
    COLOR_PURPLE = "Lila",
    COLOR_PINK = "Pink",
    COLOR_BLACK = "Schwarz",
    
    Get = function(key)
        return Translation[key] or "Missing Translation: " .. key
    end
}
