Locales = Locales or {}
Locales['de'] = {
    -- Allgemein
    ['currency'] = '$',
    ['system_title'] = 'Lager System',
    
    -- Menü Hauptoptionen
    ['main_menu_title'] = 'Lager System',
    ['rent_new_storage'] = 'Neues Lager mieten',
    ['rent_new_storage_desc'] = 'Miete ein neues Schließfach',
    ['open_storage'] = 'Lager öffnen',
    ['open_storage_desc'] = 'Öffne ein bestehendes Lager mit Nummer und Passwort',
    ['manage_storages'] = 'Meine Lager verwalten',
    ['manage_storages_desc'] = 'Verwalte deine eigenen Lager',
    
    -- Lagergröße
    ['select_size'] = 'Lagergröße wählen',
    ['small_storage'] = 'Kleines Lager (%s Slots, %skg)',
    ['medium_storage'] = 'Mittleres Lager (%s Slots, %skg)',
    ['large_storage'] = 'Großes Lager (%s Slots, %skg)',
    ['xlarge_storage'] = 'Extra Großes Lager (%s Slots, %skg)',
    ['price_per_week'] = 'Kosten pro Woche: %s%s',
    
    -- Mietzeitraum
    ['select_weeks'] = 'Mietzeitraum wählen',
    ['weeks_label'] = 'Anzahl Wochen (1-%s)',
    ['weeks_description'] = 'Wie viele Wochen möchtest du im Voraus bezahlen?',
    ['invalid_weeks'] = 'Ungültige Wochenanzahl!',
    
    -- Passwort
    ['set_password'] = 'Passwort festlegen',
    ['password_label'] = 'Passwort',
    ['password_description'] = 'Wähle ein sicheres Passwort für dein Lager',
    ['password_confirm'] = 'Passwort bestätigen',
    ['password_confirm_desc'] = 'Gib dein Passwort erneut ein',
    ['passwords_dont_match'] = 'Passwörter stimmen nicht überein!',
    ['old_password'] = 'Altes Passwort',
    ['old_password_desc'] = 'Gib dein aktuelles Passwort ein',
    ['new_password'] = 'Neues Passwort',
    ['new_password_desc'] = 'Wähle ein neues Passwort',
    ['new_password_confirm'] = 'Neues Passwort bestätigen',
    ['new_password_confirm_desc'] = 'Gib dein neues Passwort erneut ein',
    ['new_passwords_dont_match'] = 'Neue Passwörter stimmen nicht überein!',
    ['wrong_old_password'] = 'Altes Passwort ist falsch',
    ['password_changed'] = 'Passwort erfolgreich geändert',
    
    -- Lager öffnen
    ['open_storage_title'] = 'Lager öffnen',
    ['storage_number'] = 'Schließfachnummer',
    ['storage_number_desc'] = 'Gib die 6-stellige Schließfachnummer ein',
    ['password'] = 'Passwort',
    ['password_desc'] = 'Gib das Passwort ein',
    ['storage_opened'] = 'Lager geöffnet',
    ['storage_info'] = 'Besitzer: %s | Größe: %s',
    ['wrong_password'] = 'Falsches Passwort',
    ['storage_not_found'] = 'Schließfach nicht gefunden',
    ['rent_expired'] = 'Die Miete für dieses Lager ist abgelaufen',
    
    -- Lager erstellen
    ['invalid_data'] = 'Ungültige Daten',
    ['invalid_storage_size'] = 'Ungültige Lagergröße',
    ['not_enough_money'] = 'Du hast nicht genug Bargeld! Benötigt: %s%s',
    ['storage_created'] = 'Lager erfolgreich erstellt! Deine Schließfachnummer: %s',
    ['storage_creation_failed'] = 'Fehler beim Erstellen des Lagers',
    
    -- Miete verlängern
    ['extend_rent'] = 'Miete verlängern',
    ['extend_rent_desc'] = 'Kosten: %s%s pro Woche',
    ['extend_rent_title'] = 'Miete verlängern',
    ['extend_weeks_label'] = 'Anzahl Wochen',
    ['extend_weeks_desc'] = 'Kosten: %s%s pro Woche',
    ['max_weeks_exceeded'] = 'Du kannst maximal für %s Wochen im Voraus bezahlen',
    ['rent_extended'] = 'Miete erfolgreich um %s Woche(n) verlängert',
    ['not_owner'] = 'Lager nicht gefunden oder du bist nicht der Besitzer',
    
    -- Passwort ändern
    ['change_password'] = 'Passwort ändern',
    ['change_password_desc'] = 'Ändere das Passwort für dieses Lager',
    ['change_password_title'] = 'Passwort ändern',
    
    -- Anonymisierung
    ['anonymize'] = 'Anonymisieren / De-anonymisieren',
    ['anonymize_desc'] = 'Status: %s\nKosten: %s%s',
    ['anonymize_title'] = 'Lager anonymisieren',
    ['anonymize_content'] = 'Möchtest du dein Lager anonymisieren?\n\nKosten: %s%s\nCooldown: %s Stunden',
    ['anonymized'] = 'Anonymisiert',
    ['visible'] = 'Sichtbar',
    ['storage_anonymized'] = 'Lager wurde anonymisiert',
    ['storage_deanonymized'] = 'Anonymisierung wurde entfernt',
    ['deanonymize'] = 'De-anonymisieren',
    ['anonymize_cooldown'] = 'Du musst noch %s Stunde(n) warten',
    ['cooldown_active'] = 'Cooldown aktiv',
    ['hidden_name'] = '███████',
    
    -- Meine Lager
    ['my_storages'] = 'Meine Lager',
    ['no_storages'] = 'Du besitzt keine Lager!',
    ['storage_details'] = 'Lager #%s',
    ['storage_location'] = 'Standort: %s | Größe: %s\nBesitzer: %s\nMiete bis: %s',
    ['unknown_location'] = 'Unbekannt',
    ['storage_size_not_found'] = 'Fehler beim Laden der Lagergröße',
    
    -- Verwaltungsoptionen
    ['owner_options'] = 'Lager Optionen',
    ['change_password_option'] = 'Passwort ändern',
    ['change_password_option_desc'] = 'Ändere das Passwort für dieses Lager',
    ['anonymize_option'] = 'Lager anonymisieren',
    ['anonymize_option_desc'] = 'Kosten: %s%s (Cooldown: %sh)',
    
    -- Standorte
    ['sandy_shores'] = 'Sandy Shores Lager',
    ['paleto_bay'] = 'Paleto Bay Lager',
    ['la_mesa'] = 'La Mesa Lager',
    ['vespucci_beach'] = 'Vespucci Beach Lager',
    
    -- Target
    ['target_label'] = 'Lager verwalten',
    
    -- Fehler
    ['player_not_found'] = 'Spieler nicht gefunden',
    
    -- Größennamen
    ['size_small'] = 'Klein',
    ['size_medium'] = 'Mittel',
    ['size_large'] = 'Groß',
    ['size_xlarge'] = 'Extra Groß',
}

