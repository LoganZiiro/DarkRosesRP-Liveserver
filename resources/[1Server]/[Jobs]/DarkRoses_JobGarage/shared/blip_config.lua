-- Vereinheitlichte Blip-Einstellungen (Config + gespeicherte Werte)
function MergeGarageBlipConfig(storedBlip)
    local d = Config.DefaultBlip
    if not storedBlip then
        return {
            enabled = d.enabled,
            sprite = d.sprite,
            color = d.color,
            scale = d.scale,
            shortRange = d.shortRange,
            display = d.display,
            name = nil
        }
    end
    -- Hinweis: Booleans dürfen nicht mit "x and y or default" gemerged werden (false würde ignoriert).
    local enabled = d.enabled
    if storedBlip.enabled ~= nil then
        enabled = storedBlip.enabled
    end
    local shortRange = d.shortRange
    if storedBlip.shortRange ~= nil then
        shortRange = storedBlip.shortRange
    end
    return {
        enabled = enabled,
        sprite = storedBlip.sprite or d.sprite,
        color = storedBlip.color ~= nil and storedBlip.color or d.color,
        scale = storedBlip.scale or d.scale,
        shortRange = shortRange,
        display = storedBlip.display ~= nil and storedBlip.display or d.display,
        name = (storedBlip.name and storedBlip.name ~= '') and storedBlip.name or nil
    }
end
