# Übersicht aller laufenden Threads im Handy-System

## CLIENT-SEITIGE THREADS

### 1. Initialisierungs-Thread (Nur bei !MultiCharacterSupport)
**Datei:** `client/main.lua` (Zeile 37-47)
**Status:** Läuft einmalig beim Start
**Wait:** 200ms
**Beschreibung:** Wartet bis der Spieler aktiv ist, lädt dann das Handy
```lua
while not NetworkIsPlayerActive(PlayerId()) do
  Wait(200)
end
```

---

### 2. Player Death Check Thread
**Datei:** `client/main.lua` (Zeile 105-127)
**Status:** ✅ Läuft KONTINUIERLICH
**Wait:** 1000ms (normal), 0ms (wenn Tod-Status wechselt)
**Beschreibung:** Überwacht ob der Spieler tot ist
**Performance:** ⚠️ Mittlere Priorität - könnte optimiert werden

```lua
while true do
  local sleep = 1000
  -- prüft IsPedFatallyInjured
  Wait(sleep)
end
```

---

### 3. WalkWhenOpen Controls Thread
**Datei:** `client/main.lua` (Zeile 137-163)
**Status:** ✅ Läuft KONTINUIERLICH (nur wenn Config.WalkWhenOpen = true)
**Wait:** 0ms ⚠️ KRITISCH FÜR PERFORMANCE
**Beschreibung:** Deaktiviert Controls während Handy offen ist
**Performance:** 🔴 HÖCHSTE PRIORITÄT - läuft IMMER mit Wait(0) auch wenn Phone.Open = false

```lua
while true do
  Wait(0)  -- ⚠️ Läuft IMMER, auch wenn Phone.Open = false
  if Phone.Open then
    -- Control-Logik
  end
end
```

---

### 4. Animation Fix Thread (Telefonieren)
**Datei:** `apps/phone/cl_phone.lua` (Zeile 277-294)
**Status:** ✅ Läuft KONTINUIERLICH
**Wait:** 1ms ⚠️ KRITISCH FÜR PERFORMANCE
**Beschreibung:** Fix für Animation beim Telefonieren im Fahrzeug
**Performance:** 🔴 HÖCHSTE PRIORITÄT - läuft IMMER mit Wait(1) auch wenn nicht am Telefonieren

```lua
while true do
  Wait(1)  -- ⚠️ Läuft IMMER, auch wenn calling/onCall = false
  if calling or onCall then
    -- Animation-Logik
  end
end
```

---

### 5. ESX Framework Initialisierung (Nur bei ESX)
**Datei:** `framework.lua` (Zeile 35-41)
**Status:** Läuft einmalig beim Start
**Wait:** 1ms (nur bis ESX geladen)
**Beschreibung:** Wartet auf ESX Framework
```lua
while ESX == nil do
  Wait(1)
end
```

---

## SERVER-SEITIGE THREADS

### 6. Resource Name Check Thread
**Datei:** `server/main.lua` (Zeile 3-7)
**Status:** Läuft einmalig beim Start
**Wait:** Keine (endet sofort)
**Beschreibung:** Prüft ob Resource richtig benannt ist

---

### 7. Auto-Save Thread
**Datei:** `server/functions.lua` (Zeile 155-160)
**Status:** ✅ Läuft KONTINUIERLICH
**Wait:** Config.SaveInterval * 60 * 1000ms (Standard: wahrscheinlich mehrere Minuten)
**Beschreibung:** Speichert alle Handys automatisch
**Performance:** ✅ OK - läuft sehr selten

```lua
while true do
  Wait(Config.SaveInterval * 60 * 1000)
  SavePhones()
end
```

---

### 8. Restart Save Thread (txAdmin)
**Datei:** `server/main.lua` (Zeile 292-295)
**Status:** Läuft einmalig bei Server-Restart (60 Sekunden vorher)
**Wait:** 50000ms
**Beschreibung:** Speichert Handys vor Server-Restart

---

### 9. Voicemail Timeout Thread (Online)
**Datei:** `apps/phone/sv_phone.lua` (Zeile 73-95)
**Status:** Läuft pro Anruf (wenn aktiv)
**Wait:** Config.MailboxSystem.voicemailTimeout * 1000ms
**Beschreibung:** Timer für Voicemail wenn Anruf nicht angenommen wird
**Performance:** ✅ OK - endet nach Timer

---

### 10. Voicemail Timeout Thread (Offline)
**Datei:** `apps/phone/sv_phone.lua` (Zeile 108-117)
**Status:** Läuft pro Anruf (wenn Ziel offline)
**Wait:** Config.MailboxSystem.voicemailTimeout * 1000ms
**Beschreibung:** Timer für Voicemail bei offline Ziel
**Performance:** ✅ OK - endet nach Timer

---

### 11. Call Billing Timer Thread
**Datei:** `apps/phone/sv_phone.lua` (Zeile 201-240)
**Status:** ✅ Läuft pro aktiven Anruf (wenn Balance System aktiv)
**Wait:** 60000ms (1 Minute)
**Beschreibung:** Belastet Guthaben jede Minute während eines Anrufs
**Performance:** ✅ OK - läuft nur während Anrufen

```lua
while CallTimers[callid] do
  Wait(60000)
  -- Billing-Logik
end
```

---

### 12. Voicemail Recording Timer Thread
**Datei:** `apps/phone/sv_phone.lua` (Zeile 531-543)
**Status:** ✅ Läuft während Voicemail-Aufnahme
**Wait:** 1000ms (1 Sekunde)
**Beschreibung:** Überwacht maximale Aufnahme-Dauer für Voicemail
**Performance:** ✅ OK - läuft nur während Aufnahme

```lua
while VoicemailTimers[callid] and Calls[callid] do
  Wait(1000)
  -- Prüft Dauer
end
```

---

## ZUSAMMENFASSUNG

### 🔴 KRITISCH FÜR PERFORMANCE (sollten optimiert werden):
1. **Thread #3** - WalkWhenOpen Controls: Wait(0) läuft IMMER, auch wenn Phone.Open = false
2. **Thread #4** - Animation Fix: Wait(1) läuft IMMER, auch wenn nicht am Telefonieren

### ⚠️ KÖNNTE OPTIMIERT WERDEN:
1. **Thread #2** - Player Death Check: Läuft mit 1000ms, könnte auf 2000ms erhöht werden

### ✅ PERFORMANCE IST OK:
- Alle anderen Threads laufen nur bedingt oder haben ausreichend lange Wait-Zeiten

---

## EMPFOHLENE OPTIMIERUNGEN

### Thread #3 (WalkWhenOpen Controls):
```lua
while true do
  if Phone.Open then
    Wait(0)
    -- Control-Logik
  else
    Wait(500)  -- Nur alle 500ms prüfen wenn Handy geschlossen
  end
end
```

### Thread #4 (Animation Fix):
```lua
while true do
  if calling or onCall then
    Wait(100)  -- Reicht für Animation-Check
    -- Animation-Logik
  else
    Wait(1000)  -- Nur alle Sekunde prüfen wenn nicht am Telefonieren
  end
end
```

