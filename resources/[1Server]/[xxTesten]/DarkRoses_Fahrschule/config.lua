Config = {}

-- Framework Einstellungen
Config.Framework = 'esx' -- 'esx' oder 'qb-core'

-- Allgemeine Einstellungen
Config.Debug = false
Config.UseMythicNotify = false -- Wenn du Mythic Notify verwendest
Config.UseOxTarget = true -- Wenn du ox_target verwendest

-- NEU: Cooldown Einstellungen
Config.PracticeCooldown = {
    enabled = true, -- 24h Cooldown aktivieren/deaktivieren
    hours = 24, -- Anzahl Stunden für Cooldown
    showRemainingTime = true -- Verbleibende Zeit in Fehlermeldung anzeigen
}

-- NPC und Standort Einstellungen
Config.DMVPed = {
    model = 'a_m_y_business_03',
    coords = vector4(297.4955, -1160.9581, 29.2897, 269.1913),
    scenario = 'WORLD_HUMAN_CLIPBOARD'
}

-- Theorietest Einstellungen
Config.TheoryTest = {
    timePerQuestion = 30, -- Sekunden pro Frage
    passingScore = 80, -- Mindestpunktzahl in Prozent
    maxAttempts = 3, -- Maximale Versuche
    price = 500 -- Kosten für den Theorietest
}

-- ERWEITERTE Praktischer Test Einstellungen
Config.PracticalTest = {
    timeLimit = 600, -- 10 Minuten (in Sekunden)
    price = 1000, -- Kosten für den praktischen Test
    maxErrors = 3, -- Maximale Fehler bevor Test fehlschlägt
    speedCheckInterval = 3000, -- Alle 3 Sekunden Geschwindigkeit prüfen (in ms)
    cooldownOnFail = true, -- Cooldown bei Fehlschlag aktivieren
    
    -- Spawn-Locations (Primary und Backup)
    spawnLocations = {
        primary = vector4(316.8874, -1163.5779, 29.5255, 0.9055),
        backup = vector4(313.1059, -1163.6683, 29.5256, 0.1474)
    },
    
    -- DETAILLIERTE ROUTE mit Geschwindigkeitsbegrenzungen
    route = {
        {
            coords = vector3(267.8291, -1133.9264, 29.5921),
            speedLimit = 20, -- km/h für diesen Abschnitt
            description = "Startpunkt - Langsam anfahren"
        },
        {
            coords = vector3(262.4147, -1155.6210, 29.5133),
            speedLimit = 50,
            description = "Erste Gerade - Geschwindigkeit erhöhen"
        }
    },
    
    -- NPC Prüfer Einstellungen
    examinerNpc = {
        model = 'a_m_m_business_01',
        animations = {
            normal = 'anim@amb@business@bgen@bgen_no_work@',
            checkClipboard = 'sit_phone_phoneputdown_idle_nowork',
            disappointed = 'react_shock_variations@'
        }
    },
    
    -- Fahrzeug-spezifische Einstellungen
    vehicleSettings = {
        ['motorrad'] = {
            -- Für Motorrad: NPC Auto folgt dem Spieler
            followVehicle = {
                model = 'police2',
                distance = 15.0, -- Meter Abstand
                speed = 1.0 -- Relative Geschwindigkeit
            }
        },
        ['auto'] = {
            -- Für Auto: NPC Prüfer als Beifahrer
            examinerSeat = 0 -- Beifahrersitz
        },
        ['lkw'] = {
            -- Für LKW: NPC Prüfer als Beifahrer
            examinerSeat = 0 -- Beifahrersitz
        }
    }
}

-- Lizenz-Typen und ihre Einstellungen (GEÄNDERTE REIHENFOLGE: A, B, C)
Config.LicenseTypes = {
    ['motorrad'] = {
        label = 'Motorrad Führerschein (Klasse A)',
        price = 1200,
        vehicle = 'bati',
        license = 'drive_bike'
    },
    ['auto'] = {
        label = 'PKW Führerschein (Klasse B)',
        price = 1500,
        vehicle = 'blista',
        license = 'drive'
    },
    ['lkw'] = {
        label = 'LKW Führerschein (Klasse C)',
        price = 2500,
        vehicle = 'mule',
        license = 'drive_truck'
    }
}

-- Theorietest Fragen nach Fahrzeugtyp (GEÄNDERTE REIHENFOLGE: A, B, C)
Config.Questions = {
    ['motorrad'] = {
        {
            label = "Ab welchem Alter darf man ein Motorrad der Klasse A fahren?",
            options = {
                {label = "16 Jahre", correct = false},
                {label = "18 Jahre", correct = false},
                {label = "21 Jahre", correct = false},
                {label = "24 Jahre", correct = true}
            }
        },
        {
            label = "Was ist beim Motorradfahren besonders wichtig?",
            options = {
                {label = "Geschwindigkeit", correct = false},
                {label = "Schutzkleidung", correct = true},
                {label = "Laute Musik", correct = false},
                {label = "Offene Kleidung", correct = false}
            }
        },
        {
            label = "Welche Schutzausrüstung ist beim Motorradfahren Pflicht?",
            options = {
                {label = "Nur Helm", correct = true},
                {label = "Helm und Handschuhe", correct = false},
                {label = "Komplette Schutzkleidung", correct = false},
                {label = "Nichts davon", correct = false}
            }
        },
        {
            label = "Wie sollten Sie in Kurven fahren?",
            options = {
                {label = "Schnell", correct = false},
                {label = "Konstante Geschwindigkeit", correct = false},
                {label = "Vor der Kurve bremsen", correct = true},
                {label = "In der Kurve beschleunigen", correct = false}
            }
        },
        {
            label = "Was ist der größte Risikofaktor für Motorradfahrer?",
            options = {
                {label = "Regen", correct = false},
                {label = "Andere Verkehrsteilnehmer", correct = true},
                {label = "Geschwindigkeit", correct = false},
                {label = "Seitenwind", correct = false}
            }
        }
    },
    
    ['auto'] = {
        {
            label = "Was ist die Höchstgeschwindigkeit innerhalb geschlossener Ortschaften?",
            options = {
                {label = "30 km/h", correct = false},
                {label = "50 km/h", correct = true},
                {label = "60 km/h", correct = false},
                {label = "70 km/h", correct = false}
            }
        },
        {
            label = "Bei welcher Promillegrenze ist das Fahren verboten?",
            options = {
                {label = "0,3 ‰", correct = false},
                {label = "0,5 ‰", correct = true},
                {label = "0,8 ‰", correct = false},
                {label = "1,0 ‰", correct = false}
            }
        },
        {
            label = "Wie groß muss der Mindestabstand zum vorausfahrenden Fahrzeug sein?",
            options = {
                {label = "1 Meter", correct = false},
                {label = "3 Meter", correct = false},
                {label = "Halber Tachostand", correct = true},
                {label = "Ganzer Tachostand", correct = false}
            }
        },
        {
            label = "Was bedeutet ein rotes Verkehrszeichen?",
            options = {
                {label = "Warnung", correct = false},
                {label = "Verbot", correct = true},
                {label = "Gebot", correct = false},
                {label = "Information", correct = false}
            }
        },
        {
            label = "Wann müssen Sie abblenden?",
            options = {
                {label = "Bei Regen", correct = false},
                {label = "Bei Gegenverkehr", correct = true},
                {label = "Bei Nebel", correct = false},
                {label = "Immer", correct = false}
            }
        },
        {
            label = "Was ist beim Überholen zu beachten?",
            options = {
                {label = "Nur links überholen", correct = false},
                {label = "Blinker setzen", correct = false},
                {label = "Ausreichend Platz", correct = false},
                {label = "Alle Antworten sind richtig", correct = true}
            }
        },
        {
            label = "Wie verhalten Sie sich an einer Ampel mit Gelblicht?",
            options = {
                {label = "Beschleunigen", correct = false},
                {label = "Anhalten wenn möglich", correct = true},
                {label = "Weiterfahren", correct = false},
                {label = "Hupen", correct = false}
            }
        },
        {
            label = "Was ist die Mindestprofiltiefe für Sommerreifen?",
            options = {
                {label = "1,0 mm", correct = false},
                {label = "1,6 mm", correct = true},
                {label = "2,0 mm", correct = false},
                {label = "3,0 mm", correct = false}
            }
        },
        {
            label = "Wann ist das Telefonieren am Steuer erlaubt?",
            options = {
                {label = "Nie", correct = false},
                {label = "Mit Freisprechanlage", correct = true},
                {label = "Bei langsamer Fahrt", correct = false},
                {label = "Im Stau", correct = false}
            }
        },
        {
            label = "Was müssen Sie bei einem Stoppschild tun?",
            options = {
                {label = "Langsamer fahren", correct = false},
                {label = "Vollständig anhalten", correct = true},
                {label = "Vorfahrt beachten", correct = false},
                {label = "Hupen", correct = false}
            }
        }
    },
    
    ['lkw'] = {
        {
            label = "Ab welchem zulässigen Gesamtgewicht benötigt man einen LKW-Führerschein?",
            options = {
                {label = "3,5 t", correct = true},
                {label = "7,5 t", correct = false},
                {label = "12 t", correct = false},
                {label = "16 t", correct = false}
            }
        },
        {
            label = "Wie viele Stunden darf ein LKW-Fahrer maximal am Tag fahren?",
            options = {
                {label = "8 Stunden", correct = false},
                {label = "9 Stunden", correct = true},
                {label = "10 Stunden", correct = false},
                {label = "12 Stunden", correct = false}
            }
        },
        {
            label = "Welche Pause ist nach 4,5 Stunden Fahrt vorgeschrieben?",
            options = {
                {label = "15 Minuten", correct = false},
                {label = "30 Minuten", correct = false},
                {label = "45 Minuten", correct = true},
                {label = "60 Minuten", correct = false}
            }
        },
        {
            label = "Was ist beim Beladen des LKW zu beachten?",
            options = {
                {label = "Nur Gewicht", correct = false},
                {label = "Nur Ladungssicherung", correct = false},
                {label = "Gewicht und Ladungssicherung", correct = true},
                {label = "Nichts besonderes", correct = false}
            }
        },
        {
            label = "Welche Höchstgeschwindigkeit gilt für LKW auf Autobahnen?",
            options = {
                {label = "80 km/h", correct = true},
                {label = "90 km/h", correct = false},
                {label = "100 km/h", correct = false},
                {label = "120 km/h", correct = false}
            }
        }
    }
}

-- UI Übersetzungen (nur Deutsch)
Config.Translations = {
    -- Allgemeine Texte
    ['dmv'] = 'Fahrschule Los Santos',
    ['welcome'] = 'Willkommen bei der Fahrschule',
    ['select_license'] = 'Wählen Sie den gewünschten Führerschein:',
    ['press_e'] = 'Drücken Sie [E] um mit dem Fahrlehrer zu sprechen',
    
    -- Tests
    ['start_theory'] = 'Theorie starten',
    ['start_practice'] = 'Praxis starten',
    ['theory_before'] = 'Theorie zuerst',
    ['already_done'] = 'Bereits bestanden',
    ['test_passed'] = 'Bestanden',
    
    -- Ergebnisse
    ['theory_success'] = 'Theorieprüfung bestanden!',
    ['theory_error'] = 'Theorieprüfung nicht bestanden!',
    ['practice_success'] = 'Praktische Prüfung bestanden!',
    ['practice_error'] = 'Praktische Prüfung nicht bestanden!',
    
    -- UI Elemente
    ['point'] = 'Punkte',
    ['error'] = 'Fehler',
    ['ok'] = 'OK',
    
    -- Fehler
    ['money_error'] = 'Sie benötigen noch %s$ mehr!',
    ['not_enough_money'] = 'Sie haben nicht genug Geld.',
    ['already_have_license'] = 'Sie besitzen bereits diese Lizenz.',
    
    -- NEU: Cooldown Meldungen
    ['practice_cooldown_active'] = 'Sie müssen noch %s Stunde(n) warten, bevor Sie die praktische Prüfung wiederholen können.',
    ['practice_failed_cooldown'] = 'Praktische Prüfung nicht bestanden! Sie müssen 24 Stunden warten, bevor Sie es erneut versuchen können.',
    
    -- Praktische Prüfung - ERWEITERT
    ['follow_route'] = 'Folgen Sie der gelben Route auf der Karte.',
    ['speed_limit_exceeded'] = 'Geschwindigkeitsbegrenzung überschritten! (%s/%s km/h)',
    ['vehicle_damaged'] = 'Fahrzeugschaden! Vorsichtiger fahren.',
    ['not_driver'] = 'Sie sind nicht der Fahrer! Test beendet.',
    ['waypoint_reached'] = 'Wegpunkt erreicht: %s',
    ['current_speed_limit'] = 'Aktuelle Geschwindigkeitsbegrenzung: %s km/h',
    
    -- Spawn Fehler
    ['spawn_blocked_primary'] = 'Primärer Spawn-Platz ist blockiert. Versuche Ausweichplatz...',
    ['spawn_blocked_both'] = 'Beide Spawn-Plätze sind blockiert! Bitte warten Sie einen Moment.',
    ['vehicle_spawned_backup'] = 'Fahrzeug am Ausweichplatz gespawnt.',
    
    -- Test Fehler Gründe
    ['test_failed_speed'] = 'Test aufgrund von Geschwindigkeitsüberschreitung fehlgeschlagen.',
    ['test_failed_collision'] = 'Test aufgrund eines Unfalls fehlgeschlagen.',
    ['test_failed_time'] = 'Test aufgrund von Zeitüberschreitung fehlgeschlagen.',
    ['test_failed_not_driver'] = 'Test aufgrund falschen Fahrers fehlgeschlagen.',
    ['test_failed_max_errors'] = 'Test aufgrund zu vieler Fehler fehlgeschlagen.',
    ['practical_passed'] = 'Praktische Prüfung bestanden! Herzlichen Glückwunsch!',
    ['practical_failed'] = 'Praktische Prüfung nicht bestanden. Mehr Übung erforderlich.',
    
    -- NPC Prüfer
    ['examiner_intro'] = 'Guten Tag! Ich bin Ihr Fahrprüfer. Folgen Sie bitte der Route und fahren Sie vorsichtig.',
    ['examiner_speed_warning'] = 'Bitte halten Sie die Geschwindigkeitsbegrenzung ein!',
    ['examiner_good_driving'] = 'Sehr gut! Weiter so.',
    ['examiner_final_comment_pass'] = 'Ausgezeichnete Fahrt! Sie haben bestanden.',
    ['examiner_final_comment_fail'] = 'Leider haben Sie zu viele Fehler gemacht.',
    
    -- Blip
    ['dmv_blip'] = 'Fahrschule'
}

-- Blip Einstellungen
Config.Blip = {
    enabled = true,
    sprite = 408,
    color = 46,
    scale = 0.7,
    shortRange = true
}

return Config