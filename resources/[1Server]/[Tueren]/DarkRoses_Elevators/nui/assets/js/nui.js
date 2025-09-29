
window.addEventListener('message', (event) => {

    if(event.data.debug){
        console.log("[Debug] Debug enabled!");
        console.log(event);
    }

    if (event.data.action === 'openUi') {
        let d=event.data;
        updateFloor(d.floors[parseInt(d.currentFloor)-1]);
        generateFloors(d.floors,d.index);
        ALLFLOORS=d.floors;
        currentElevator=d.index;
        $("#elevator-panel").show();
    } else if(event.data.action === 'openFloorUi'){
        let d=event.data;
        updateFloor(d.floors[parseInt(d.currentFloor)-1]);
        callData.floor=d.call.floor;
        callData.elevator=d.call.elevator;
        $(".small-text").text("Current floor");
        $("#call-panel").show();
    } else if(event.data.action === "openAdmin"){
        shells=event.data.shells;
        elevators=event.data.elevators;
        renderElevators();
        renderShells();
        $("#admin-panel").show();
    } else if(event.data.action === "playDingSound"){
        playDingSound();
    }
});

function nuiCallback(url, body){

    return fetch(`https://${GetParentResourceName()}/${url}`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify(body)
    }).then(resp => resp.json());
}