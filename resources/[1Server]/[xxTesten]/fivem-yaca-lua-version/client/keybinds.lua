-- client/keybinds.lua

function YACA.Keybinds.Init()
    if Config.Debug then
        print('^[YACA-LUA]^: Keybinds-Modul initialisiert.')
    end

    -- Push-To-Talk (PTT) Taste registrieren
    -- RegisterKeyMapping(commandName, description, inputType, defaultKey)
    -- commandName: Muss mit + beginnen für Tasten, die gehalten werden können.
    -- description: Was im Keybind-Menü von FiveM angezeigt wird.
    -- inputType: 'keyboard', 'mouse', 'controller'
    -- defaultKey: Die Standardtaste (siehe https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/)
    -- Wir holen den Standardtasten-Namen aus der Config mithilfe von GetControlInstructionalButton
    -- Dies stellt sicher, dass der Benutzer im Menü die Taste sieht, die er in seiner GTA-Steuerung für diese Kontrollnummer festgelegt hat.
    -- Beachte: Config.Keybinds.PushToTalk enthält die *Kontrollnummer*, nicht den direkten Tastennamen.

    local pttKeyName = GetControlInstructionalButton(0, Config.Keybinds.PushToTalk, false)
    RegisterKeyMapping('+yaca_ptt', 'YACA: Sprechen (PTT)', 'keyboard', pttKeyName)
    RegisterCommand('+yaca_ptt', function()
        if YACA.Core and YACA.Core.SetTalking then
            YACA.Core.SetTalking(true)
        end
    end, false) -- false = nicht als restricted Command registrieren
    RegisterCommand('-yaca_ptt', function()
        if YACA.Core and YACA.Core.SetTalking then
            YACA.Core.SetTalking(false)
        end
    end, false)

    -- Sprachreichweite ändern Taste registrieren
    local changeRangeKeyName = GetControlInstructionalButton(0, Config.Keybinds.ChangeVoiceRange, false)
    RegisterKeyMapping('yaca_change_range', 'YACA: Sprachreichweite ändern', 'keyboard', changeRangeKeyName)
    RegisterCommand('yaca_change_range', function()
        if YACA.Core and YACA.Core.CycleVoiceRange then
            YACA.Core.CycleVoiceRange()
        end
    end, false)

    if Config.Debug then
        print('^[YACA-LUA]^: PTT-Taste registriert für Kommando "+yaca_ptt" mit Standardtaste: ' .. pttKeyName)
        print('^[YACA-LUA]^: Sprachreichweite-Taste registriert für Kommando "yaca_change_range" mit Standardtaste: ' .. changeRangeKeyName)
    end
end