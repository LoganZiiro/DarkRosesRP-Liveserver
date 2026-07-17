Config = {
    -- Befehl zum Oeffnen des Funkgeraets
    Command = 'funk',

    -- Standard-Taste zum Oeffnen (Spieler koennen sie in den GTA-Tastatureinstellungen aendern)
    OpenKey = 'F6',

    -- Anzahl der Kanaele (muss zu radioSettings.channelCount in yaca-voice/config/shared.json5 passen)
    ChannelCount = 9,

    -- Erlaubter Frequenzbereich (nur UI-Validierung, Absicherung macht yaca-voice)
    MinFrequency = 1.0,
    MaxFrequency = 999.9,
}
