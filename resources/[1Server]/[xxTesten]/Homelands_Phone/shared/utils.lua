-- Gemeinsame Hilfsfunktionen

---Gibt die aktuelle Spielzeit als formatierten String zurück
---@return string "HH:MM"
function GetGameTime()
    local h = GetClockHours()
    local m = GetClockMinutes()
    return string.format('%02d:%02d', h, m)
end

---Prüft ob ein Wert in einer Tabelle vorhanden ist
---@param tbl table
---@param val any
---@return boolean
function TableContains(tbl, val)
    for _, v in ipairs(tbl) do
        if v == val then return true end
    end
    return false
end
