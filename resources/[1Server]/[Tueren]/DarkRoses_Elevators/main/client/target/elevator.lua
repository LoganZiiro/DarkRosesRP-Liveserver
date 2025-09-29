function createFloorTarget(coords, elevator, floor, fo)

    Log(">>>>>>>>>>>>>>>>>>>>>>>> Creating floor target");
    Log(coords);

    exports.ox_target:addSphereZone({
        coords = coords,
        name = "floor_"..elevator..floor,
        radius = 0.5,
        debug = false,
        options = {
            {
                name = "call_elevator",
                icon = 'fas fa-elevator',
                label = "Call Elevator",
                distance = 2.0,
                canInteract = function(entity, distance, coords, name)
                    return fo:IsPedNearby(5.0) and not fo.elevator:IsPedInside();
                end,
                onSelect = function(data)
                    openUiCall(elevator,floor);
                    return true;
                end
            },
        }
    });

end

function deleteElevatorFloorTarget(elevator,floor)
    return exports.ox_target:removeZone("floor_"..elevator..floor);
end

function createElevatorTarget(netId, elevator, elevobj)
    exports.ox_target:addEntity(netId,{
        {
            name = "call_elevator",
            icon = 'fas fa-elevator',
            label = "Use Panel",
            distance = 2.0,
            canInteract = function(entity, distance, coords, name)
                return elevobj:IsPedInside();
            end,
            onSelect = function(data)
                openUi(elevator);
                return true;
            end
        },
    });
end

function deleteElevatorTarget(netId)
    exports.ox_target:removeEntity(netId, "call_elevator")
end