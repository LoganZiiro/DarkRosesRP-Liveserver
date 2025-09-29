Config = Config or {}

Config.General = {
    Target="ox_target",-- ox_target or qb_target
    Debug=true,
    Language="en", --Folder should be present in locales
    TranslatableModules={}, --
    EnableOxLibClientLocale=true, --Wheter or not the language updates for each client according to their own ox_lib set language.
    GizmoResourceName="object_gizmo",
    AcePermAdmin = "tgm:elevators:admin",
    LogLevel = {
        ["error"]=true,
    }
}

function dump(o)
    if type(o) == 'table' then
        local s = '{ '
        for k,v in pairs(o) do
            if type(k) ~= 'number' then k = '"'..k..'"' end
            s = s .. '['..k..'] = ' .. dump(v) .. ','
        end
        return s .. '} '
    else
        return tostring(o)
    end
end

function Log(text,level)
    if(level == nil) then
        level="debug";
    end

    text = "["..level.."] " .. tostring(text);
    if(Config.General.Debug) then
        print(text);
    else
        if(Config.General.LogLevel[level]) then
            print(text);
        end
    end
end
