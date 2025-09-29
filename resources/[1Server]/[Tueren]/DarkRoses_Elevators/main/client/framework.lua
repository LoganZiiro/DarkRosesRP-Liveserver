function Notify(type,text, description, position, duration)
    local opts={
        title = text,
        type = type
    };

    if(description ~= nil) then
        opts["description"]=description;
    end

    if(position ~= nil) then
        opts["position"]=position;
    end

    if(duration ~= nil) then
        opts["duration"]=duration;
    end

    return lib.notify(opts)
end
