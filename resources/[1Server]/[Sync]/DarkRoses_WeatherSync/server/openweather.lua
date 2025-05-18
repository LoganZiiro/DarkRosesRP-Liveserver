-- server/openweather.lua - Enhanced OpenWeatherMap API Integration

-- Get weather variation based on weather ID
function GetWeatherVariation(weatherId)
    -- Default return value
    local result = {
        category = "CLEAR",
        variation = "CLEAR",
        intensity = "medium"
    }
    
    -- Check each category
    for category, data in pairs(Config.WeatherCategories) do
        -- If this category has intensity levels
        if data.intensity then
            -- Check each intensity level
            for level, ids in pairs(data.intensity) do
                -- Check if this weather ID is in this intensity level
                for _, id in ipairs(ids) do
                    if id == weatherId then
                        return {
                            category = category,
                            variation = data.variations[math.random(#data.variations)],
                            intensity = level
                        }
                    end
                end
            end
        end
    end
    
    -- If we didn't find a specific match, use the original OpenWeatherMap mapping
    if Config.OpenWeatherCodes[weatherId] then
        local weatherType = Config.OpenWeatherCodes[weatherId]
        
        -- Find the corresponding category
        for category, data in pairs(Config.WeatherCategories) do
            for _, variation in ipairs(data.variations) do
                if variation == weatherType then
                    return {
                        category = category,
                        variation = weatherType,
                        intensity = "medium" -- Default intensity
                    }
                end
            end
        end
    end
    
    return result
end

-- Function to fetch weather data from OpenWeatherMap
function FetchOpenWeatherData(zone)
    local zoneData = Config.WeatherZones[zone]
    local cityName = zoneData.openWeatherCity
    
    -- Check OpenWeather API key
    local apiKey = Config.OpenWeather.APIKey
    if apiKey == "" then
        if Config.Debug then
            print("Kein OpenWeather API-Key in der Konfiguration gesetzt")
        end
        return
    end
    
    -- Check city name
    if cityName == "" then
        if Config.Debug then
            print("Keine Stadt für Zone " .. zone .. " gesetzt")
        end
        return
    end
    
    -- Send API request
    local url = "http://api.openweathermap.org/data/2.5/weather?q=" .. cityName .. "&appid=" .. apiKey
    
    PerformHttpRequest(url, function(statusCode, responseText, headers)
        if statusCode ~= 200 then
            if Config.Debug then
                print("OpenWeatherMap-Fehler: " .. statusCode)
                print("Versuch mit Stadt: " .. cityName)
            end
            return
        end
        
        local response = json.decode(responseText)
        if not response or not response.weather or #response.weather == 0 then
            if Config.Debug then
                print("Ungültige OpenWeatherMap-Antwort")
            end
            return
        end
        
        local weatherId = response.weather[1].id
        
        -- Regular mode uses standard mapping
        if Config.WeatherMode == Config.SyncModes.REAL then
            local gtaWeather = "CLEAR"
            
            -- Convert weather code to GTA weather
            if Config.OpenWeatherCodes[weatherId] then
                gtaWeather = Config.OpenWeatherCodes[weatherId]
            end
            
            -- Set weather for the zone
            zoneData.currentWeather = gtaWeather
            zoneData.transitionWeather = gtaWeather
            
            -- Notify players about weather change
            for _, playerId in ipairs(GetPlayers()) do
                local playerZone = GetPlayerZone(playerId)
                if playerZone == zone then
                    TriggerClientEvent("darkroses_weathersync:setWeather", playerId, gtaWeather, gtaWeather, 0)
                end
            end
            
            if Config.Debug then
                print("Zone " .. zone .. " (Stadt: " .. cityName .. ") Wetter auf " .. gtaWeather .. 
                    " gesetzt (OpenWeather ID: " .. weatherId .. ", Beschreibung: " .. 
                    response.weather[1].description .. ")")
            end
        
        -- Hybrid mode uses enhanced weather variations
        elseif Config.WeatherMode == Config.SyncModes.HYBRID then
            local weatherInfo = GetWeatherVariation(weatherId)
            
            -- Store the real weather data for this zone
            zoneData.realWeatherCategory = weatherInfo.category
            zoneData.realWeatherIntensity = weatherInfo.intensity
            zoneData.weatherVariations = Config.WeatherCategories[weatherInfo.category].variations
            
            -- Set initial weather
            zoneData.currentWeather = weatherInfo.variation
            zoneData.transitionWeather = weatherInfo.variation
            
            -- Notify players in this zone about the weather change
            for _, playerId in ipairs(GetPlayers()) do
                local playerZone = GetPlayerZone(playerId)
                if playerZone == zone then
                    TriggerClientEvent("darkroses_weathersync:setWeather", playerId, 
                                      weatherInfo.variation, weatherInfo.variation, 0)
                end
            end
            
            if Config.Debug then
                print("Zone " .. zone .. " (Stadt: " .. cityName .. ") Wetter auf " .. weatherInfo.variation .. 
                      " gesetzt (OpenWeather ID: " .. weatherId .. ", Kategorie: " .. weatherInfo.category .. 
                      ", Intensität: " .. weatherInfo.intensity .. ", Beschreibung: " .. 
                      response.weather[1].description .. ")")
            end
            
            -- Store the weather information for this zone
            zoneData.openWeatherId = weatherId
            zoneData.openWeatherDescription = response.weather[1].description
        end
    end, "GET", "", {["User-Agent"] = "DarkRoses_WeatherSync (+https://github.com/DarkRoses/DarkRoses_WeatherSync)"})
end

-- Function to get the next dynamic weather within the same category
function GetNextDynamicWeather(zone)
    local zoneData = Config.WeatherZones[zone]
    
    -- If we have real weather category data
    if zoneData.realWeatherCategory and zoneData.weatherVariations then
        -- Get a random variation from the same weather category
        local variations = zoneData.weatherVariations
        return variations[math.random(#variations)]
    else
        -- Fallback to the original dynamic weather system
        return GetNextWeather(zone)
    end
end

-- Set OpenWeather API key
function SetOpenWeatherAPIKey(apiKey)
    if not apiKey or apiKey == "" then
        return false
    end
    
    Config.OpenWeather.APIKey = apiKey
    return true
end

-- Export functions
exports("fetchOpenWeatherData", FetchOpenWeatherData)
exports("setOpenWeatherAPIKey", SetOpenWeatherAPIKey)
exports("getWeatherVariation", GetWeatherVariation)
exports("getNextDynamicWeather", GetNextDynamicWeather)