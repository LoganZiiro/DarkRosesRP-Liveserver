Config = {}

-- Framework Einstellungen
Config.Framework = 'esx' -- 'esx' oder 'qb-core'

-- Allgemeine Einstellungen
Config.Debug = false
Config.UseMythicNotify = false -- Wenn du Mythic Notify verwendest
Config.UseOxTarget = false -- Wenn du ox_target verwendest

-- NPC und Standort Einstellungen
Config.DMVPed = {
    model = 'a_m_y_business_03',
    coords = vector4(240.32, -1379.89, 33.74, 138.9),
    scenario = 'WORLD_HUMAN_CLIPBOARD'
}

-- Theorietest Einstellungen
Config.TheoryTest = {
    timePerQuestion = 30, -- Sekunden pro Frage
    passingScore = 80, -- Mindestpunktzahl in Prozent
    maxAttempts = 3, -- Maximale Versuche
    price = 500 -- Kosten für den Theorietest
}

-- Praktischer Test Einstellungen
Config.PracticalTest = {
    timeLimit = 300, -- 5 Minuten
    speedLimit = 50, -- km/h
    price = 1000, -- Kosten für den praktischen Test
    vehicle = 'blista', -- Standard Fahrzeug für praktischen Test
    spawnLocation = vector4(240.0, -1400.0, 30.0, 0.0),
    route = {
        vector3(240.0, -1400.0, 30.0),
        vector3(350.0, -1400.0, 30.0),
        vector3(350.0, -1300.0, 30.0),
        vector3(240.0, -1300.0, 30.0),
        vector3(240.0, -1379.0, 30.0)
    }
}

-- Lizenz-Typen und ihre Einstellungen
Config.LicenseTypes = {
    ['auto'] = {
        label = 'PKW Führerschein (Klasse B)',
        price = 1500,
        vehicle = 'blista',
        license = 'drive'
    },
    ['motorrad'] = {
        label = 'Motorrad Führerschein (Klasse A)',
        price = 1200,
        vehicle = 'bati',
        license = 'drive_bike'
    },
    ['lkw'] = {
        label = 'LKW Führerschein (Klasse C)',
        price = 2500,
        vehicle = 'mule',
        license = 'drive_truck'
    }
}

-- Theorietest Fragen nach Fahrzeugtyp
Config.Questions = {
    ['auto'] = {
        {
            question = "Was ist die Höchstgeschwindigkeit innerhalb geschlossener Ortschaften?",
            answers = {"30 km/h", "50 km/h", "60 km/h", "70 km/h"},
            correct = 2
        },
        {
            question = "Bei welcher Promillegrenze ist das Fahren verboten?",
            answers = {"0,3 ‰", "0,5 ‰", "0,8 ‰", "1,0 ‰"},
            correct = 2
        },
        {
            question = "Wie groß muss der Mindestabstand zum vorausfahrenden Fahrzeug sein?",
            answers = {"1 Meter", "3 Meter", "Halber Tachostand", "Ganzer Tachostand"},
            correct = 3
        },
        {
            question = "Was bedeutet ein rotes Verkehrszeichen?",
            answers = {"Warnung", "Verbot", "Gebot", "Information"},
            correct = 2
        },
        {
            question = "Wann müssen Sie abblenden?",
            answers = {"Bei Regen", "Bei Gegenverkehr", "Bei Nebel", "Immer"},
            correct = 2
        },
        {
            question = "Was ist beim Überholen zu beachten?",
            answers = {"Nur links überholen", "Blinker setzen", "Ausreichend Platz", "Alle Antworten sind richtig"},
            correct = 4
        },
        {
            question = "Wie verhalten Sie sich an einer Ampel mit Gelblicht?",
            answers = {"Beschleunigen", "Anhalten wenn möglich", "Weiterfahren", "Hupen"},
            correct = 2
        },
        {
            question = "Was ist die Mindestprofiltiefe für Sommerreifen?",
            answers = {"1,0 mm", "1,6 mm", "2,0 mm", "3,0 mm"},
            correct = 2
        },
        {
            question = "Wann ist das Telefonieren am Steuer erlaubt?",
            answers = {"Nie", "Mit Freisprechanlage", "Bei langsamer Fahrt", "Im Stau"},
            correct = 2
        },
        {
            question = "Was müssen Sie bei einem Stoppschild tun?",
            answers = {"Langsamer fahren", "Vollständig anhalten", "Vorfahrt beachten", "Hupen"},
            correct = 2
        }
    },
    
    ['motorrad'] = {
        {
            question = "Ab welchem Alter darf man ein Motorrad der Klasse A fahren?",
            answers = {"16 Jahre", "18 Jahre", "21 Jahre", "24 Jahre"},
            correct = 4
        },
        {
            question = "Was ist beim Motorradfahren besonders wichtig?",
            answers = {"Geschwindigkeit", "Schutzkleidung", "Laute Musik", "Offene Kleidung"},
            correct = 2
        },
        {
            question = "Welche Schutzausrüstung ist beim Motorradfahren Pflicht?",
            answers = {"Nur Helm", "Helm und Handschuhe", "Komplette Schutzkleidung", "Nichts davon"},
            correct = 1
        },
        {
            question = "Wie sollten Sie in Kurven fahren?",
            answers = {"Schnell", "Konstante Geschwindigkeit", "Vor der Kurve bremsen", "In der Kurve beschleunigen"},
            correct = 3
        },
        {
            question = "Was ist der größte Risikofaktor für Motorradfahrer?",
            answers = {"Regen", "Andere Verkehrsteilnehmer", "Geschwindigkeit", "Seitenwind"},
            correct = 2
        },
        {
            question = "Wie verhalten Sie sich bei Aquaplaning?",
            answers = {"Bremsen", "Lenken", "Gas geben", "Auskuppeln und geradeaus"},
            correct = 4
        },
        {
            question = "Was sollten Sie bei Fahrten im Dunkeln beachten?",
            answers = {"Schneller fahren", "Reflektierende Kleidung tragen", "Licht ausschalten", "Musik lauter stellen"},
            correct = 2
        },
        {
            question = "Welcher Abstand zu anderen Fahrzeugen ist empfohlen?",
            answers = {"1 Sekunde", "2 Sekunden", "3 Sekunden", "5 Sekunden"},
            correct = 3
        },
        {
            question = "Was ist beim Überholen mit dem Motorrad zu beachten?",
            answers = {"Sehr schnell überholen", "Sicherheitsabstand halten", "Dicht auffahren", "Nicht überholen"},
            correct = 2
        },
        {
            question = "Wie oft sollte die Kette geprüft werden?",
            answers = {"Täglich", "Wöchentlich", "Monatlich", "Jährlich"},
            correct = 2
        }
    },
    
    ['lkw'] = {
        {
            question = "Ab welchem zulässigen Gesamtgewicht benötigt man einen LKW-Führerschein?",
            answers = {"3,5 t", "7,5 t", "12 t", "16 t"},
            correct = 1
        },
        {
            question = "Wie viele Stunden darf ein LKW-Fahrer maximal am Tag fahren?",
            answers = {"8 Stunden", "9 Stunden", "10 Stunden", "12 Stunden"},
            correct = 2
        },
        {
            question = "Welche Pause ist nach 4,5 Stunden Fahrt vorgeschrieben?",
            answers = {"15 Minuten", "30 Minuten", "45 Minuten", "60 Minuten"},
            correct = 3
        },
        {
            question = "Was ist beim Beladen des LKW zu beachten?",
            answers = {"Nur Gewicht", "Nur Ladungssicherung", "Gewicht und Ladungssicherung", "Nichts besonderes"},
            correct = 3
        },
        {
            question = "Welcher Abstand zu anderen Fahrzeugen ist bei LKW vorgeschrieben?",
            answers = {"3 Meter", "5 Meter", "50 Meter bei über 50 km/h", "100 Meter"},
            correct = 3
        },
        {
            question = "Was ist beim Abbiegen mit einem LKW besonders zu beachten?",
            answers = {"Geschwindigkeit", "Toter Winkel", "Hupe", "Licht"},
            correct = 2
        },
        {
            question = "Welche Höchstgeschwindigkeit gilt für LKW auf Autobahnen?",
            answers = {"80 km/h", "90 km/h", "100 km/h", "120 km/h"},
            correct = 1
        },
        {
            question = "Was muss vor jeder Fahrt geprüft werden?",
            answers = {"Radio", "Fahrzeug und Ladung", "Nur der Tank", "Nichts"},
            correct = 2
        },
        {
            question = "Welche Papiere müssen mitgeführt werden?",
            answers = {"Nur Führerschein", "Führerschein und Fahrzeugschein", "Alle Fahrzeugpapiere", "Personalausweis"},
            correct = 3
        },
        {
            question = "Was ist bei Gefahrguttransporten zusätzlich erforderlich?",
            answers = {"Nichts", "ADR-Schein", "Besondere Kleidung", "Begleitperson"},
            correct = 2
        }
    }
}

-- UI Übersetzungen (nur Deutsch)
Config.Translations = {
    ['welcome'] = 'Willkommen bei der Fahrschule',
    ['select_license'] = 'Wählen Sie den gewünschten Führerschein:',
    ['theory_test'] = 'Theorieprüfung',
    ['practical_test'] = 'Praktische Prüfung',
    ['start_theory'] = 'Theorieprüfung starten',
    ['start_practical'] = 'Praktische Prüfung starten',
    ['question'] = 'Frage',
    ['of'] = 'von',
    ['time_left'] = 'Verbleibende Zeit:',
    ['next_question'] = 'Nächste Frage',
    ['finish_test'] = 'Test beenden',
    ['theory_passed'] = 'Theorieprüfung bestanden!',
    ['theory_failed'] = 'Theorieprüfung nicht bestanden. Versuchen Sie es erneut.',
    ['practical_passed'] = 'Praktische Prüfung bestanden! Herzlichen Glückwunsch!',
    ['practical_failed'] = 'Praktische Prüfung nicht bestanden. Mehr Übung erforderlich.',
    ['not_enough_money'] = 'Sie haben nicht genug Geld.',
    ['already_have_license'] = 'Sie besitzen bereits diese Lizenz.',
    ['follow_route'] = 'Folgen Sie der gelben Route auf der Karte.',
    ['speed_limit_exceeded'] = 'Geschwindigkeitsbegrenzung überschritten!',
    ['test_failed_speed'] = 'Test aufgrund von Geschwindigkeitsüberschreitung fehlgeschlagen.',
    ['test_failed_collision'] = 'Test aufgrund eines Unfalls fehlgeschlagen.',
    ['test_failed_time'] = 'Test aufgrund von Zeitüberschreitung fehlgeschlagen.',
    ['return_vehicle'] = 'Bringen Sie das Fahrzeug zurück zum Startpunkt.',
    ['test_completed'] = 'Test abgeschlossen! Kehren Sie zum Prüfer zurück.',
    ['press_e'] = 'Drücken Sie [E] um mit dem Fahrlehrer zu sprechen',
    ['dmv_blip'] = 'Fahrschule'
}

-- Blip Einstellungen
Config.Blip = {
    enabled = true,
    sprite = 408,
    color = 46,
    scale = 0.7,
    shortRange = false
}

return Config