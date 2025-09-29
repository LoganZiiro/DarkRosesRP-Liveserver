let currentFloor = 1;
let targetFloor = null;
let isMoving = false;
let doorState = 'closed'; // 'open', 'closed', 'opening', 'closing'
let elevatorQueue = [];
let ALLFLOORS={};

callData={};
currentElevator=null;

let alreadyClicked=false;

var audio = new Audio('assets/sounds/ding_sound_effect.mp3');
audio.volume=1;

function generateFloorButtons() {
    const floorCount =10;
    const container = document.getElementById('floorButtons');
    container.innerHTML = '';

    // Create buttons from top floor to ground floor
    for (let i = 1; i <= floorCount; i++) {
        const button = document.createElement('button');
        button.className = 'floor-btn';
        button.textContent = i;
        button.onclick = () => selectFloor(i);

        if (i === currentFloor) {
            button.classList.add('current');
        }

        container.appendChild(button);
    }
}

function generateFloors(floors){
    const floorCount = floors.length;
    const container = document.getElementById('floorButtons');
    container.innerHTML = '';

    for (let i = 0; i < floorCount; i++) {
        const button = document.createElement('button');
        button.className = 'floor-btn';
        button.textContent = floors[i].name;
        button.onclick = selectFloor;
        button.setAttribute("data-floor",i+1);

        if (i+1 === currentFloor) {
            button.classList.add('current');
        }

        container.appendChild(button);
    }
}

function selectFloor() {
    let floor=$(this).data('floor');
    console.log(floor);
    if (floor === currentFloor) {
        console.log("Already at this floor!");
        updateStatus('Already at this floor');
        return;
    }

    targetFloor = floor;
    updateButtonStates();
    nuiCallback("goToFloor",{ floor:floor, elevator:currentElevator });
}

function updateFloor(floor){
    console.log("Update floor");
    console.log(floor);
    currentFloor=floor.floor;
    targetFloor = null;
    isMoving = false;
    console.log(floor.name);
    $('.display').text(floor.name);
    updateButtonStates();
}

function startMoving(floor, duration, floors) {
    const direction = floor > currentFloor ? 'up' : 'down';
    updateStatus(`Going ${direction}...`);

    const moveInterval = setInterval(() => {
        if (direction === 'up') {
            currentFloor++;
        } else {
            currentFloor--;
        }

        document.querySelector('.display').textContent = currentFloor;
        updateButtonStates();

        if (currentFloor === floor) {
            clearInterval(moveInterval);
            arriveAtFloor();
        }
    }, duration/floors); // 1 second per floor
}

function arriveAtFloor() {
    isMoving = false;
    targetFloor = null;
    updateStatus('Arrived');
    updateButtonStates();
}

function updateButtonStates() {
    const buttons = document.querySelectorAll('.floor-btn');
    buttons.forEach(btn => {
        const floor = $(btn).data("floor");
        btn.classList.remove('current', 'selected');

        if (floor === currentFloor) {
            btn.classList.add('current');
        } else if (floor === targetFloor || elevatorQueue.includes(floor)) {
            btn.classList.add('selected');
        }
    });
}

function updateStatus(message) {
    //document.getElementById('status').textContent = message;
}

let calledDoor=false;

function changeDoorStatus(status){
    if(calledDoor) return false;
    calledDoor=true;

    nuiCallback("doorsControl",{ status:status, elevator:currentElevator });

    setTimeout(() => {
        calledDoor=false;
    }, 30000);
}

function openDoors() {
    changeDoorStatus("open");
}

function closeDoors() {
    changeDoorStatus("close");
}


$(document).ready(function(){
    // Initialize
    //document.getElementById('floorCount').addEventListener('change', generateFloorButtons);
    generateFloorButtons();
    updateStatus('Ready');
});

$(document).ready(function () {
    document.body.addEventListener('keyup', function (e) {
        if (e.key == "Escape" && ( $(".elevator-panel").is(':visible') || $("#admin-panel").is(":visible") ) ) {
            $(".elevator-panel").hide();
            $("#admin-panel").hide();
            nuiCallback("closeUI");
        }
    });
});

function callElevator(){
    if(alreadyClicked) return false;
    alreadyClicked=true;
    $(".small-text").text("Elevator called!");
    nuiCallback("callElevator", {call:callData}).then((response) => {
        if(response == true){
            $(".small-text").text("Elevator is on the way!");
        }
        setTimeout(()=>{ alreadyClicked=false; console.log("PASSOUUU A FALSE"); }, 5000);
    });
}

function playDingSound(){
    audio.play();

    setTimeout(()=>{
        audio.pause();
        audio.load();
    }, 3000);
}