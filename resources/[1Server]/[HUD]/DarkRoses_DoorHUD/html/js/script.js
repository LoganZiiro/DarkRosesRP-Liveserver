var seats_table;
var vehicle;
$(function(){
    function ShowSeatchoice(bool) {
        if (bool) { //onload
            $('body').css('display', "block");
        } else {
            $('body').css('display', "none"); // none
        }
    }

    ShowSeatchoice(false)
    window.addEventListener('message', function(event) {
        var item = event.data;
        seats_table = item.seatstable;
        vehicle = item.vehicle;
        try{
            fill_seats();
        }
        catch {
            
        }
        if (item.status == true) {
            ShowSeatchoice(true);
        } else {
            ShowSeatchoice(false)
        }
        
    })
});

window.addEventListener("keydown", function (event) {
    if (event.defaultPrevented) {
        return;
    }
    switch (event.key) {
        case "Escape":
            close_ui();
        break;                                      
        default:
            return;
    }
}, true);

function close_ui() {
    $.post('https://DarkRoses_DoorHUD/exit', JSON.stringify({}));
}

function fill_seats() {
    if(seats_table.length == 4) {
        document.getElementById("back").style.height = "40px";
        document.getElementById("seats").style.marginTop = "20px";
    }
    else if(seats_table.length == 5 || seats_table.length == 6) {
        document.getElementById("back").style.height = "20px";
        document.getElementById("seats").style.marginTop = "13px";
    }
    else if(seats_table.length == 7 || seats_table.length == 8) {
        document.getElementById("back").style.height = "90px";
        document.getElementById("seats").style.marginTop = "13px";
    }
    else if(seats_table.length == 9 || seats_table.length == 10) {
        document.getElementById("back").style.height = "190px";
        document.getElementById("seats").style.marginTop = "13px";
    }
    else if(seats_table.length == 11 || seats_table.length == 12) {
        document.getElementById("back").style.height = "290px";
        document.getElementById("seats").style.marginTop = "13px";
    }
    else if(seats_table.length == 13 || seats_table.length == 14) {
        document.getElementById("back").style.height = "390px";
        document.getElementById("seats").style.marginTop = "13px";
    }
    else if(seats_table.length == 15 || seats_table.length == 16) {
        document.getElementById("back").style.height = "490px";
        document.getElementById("seats").style.marginTop = "13px";
    }
    document.getElementById("seats").innerHTML = '';
    for(let i = 0; i < seats_table.length; i++) {
        var currentSeat = seats_table[i];
        var seat = currentSeat.seat;
        var free = currentSeat.free;
        if(free != false) {
            document.getElementById("seats").innerHTML +=
            `<div onclick="enter_vehicle(`+ seat +`)" style="height: 62px; width: 62px; display: inline-block; text-align: right; justify-content: center; align-items: center; border-radius: 10px; cursor: pointer; margin-left: 15px; margin-right: 15px; margin-top: 30px;" class="seat">
                <div style="height: 100%; width: 100%; display: flex; justify-content: center; align-items: center;" class="center">
                    
                </div>
            </div>`
        }
        else {
            document.getElementById("seats").innerHTML +=
            `<div style="height: 62px; width: 62px; background: red; display: inline-block; text-align: right; justify-content: center; align-items: center; border-radius: 10px; opacity: 0.3; margin-left: 15px; margin-right: 15px; margin-top: 30px;" class="seat_used">
                <div style="height: 100%; width: 100%; display: flex; justify-content: center; align-items: center;" class="center">
                    
                </div>
            </div>`
        }
        
    }
}

function enter_vehicle(seat) {
    $.post('https://DarkRoses_DoorHUD/enter_vehicle', JSON.stringify({seat: seat, vehicle: vehicle}));
}