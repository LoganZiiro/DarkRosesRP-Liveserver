// Function to update blood type UI elements
function updateBloodTypeUI(bloodTypeName, bloodTypeColor) {
    // Aktualisiere den Blutgruppen-Text im HUD
    const bloodTypeElement = document.getElementById('blood-type-text');
    if (bloodTypeElement) {
        bloodTypeElement.textContent = bloodTypeName || 'A+';
        
        // Setze die Textfarbe, falls eine Farbe vorhanden ist
        if (bloodTypeColor) {
            bloodTypeElement.style.color = bloodTypeColor;
        }
    }
}

$(document).ready(function() {
    // Initialize default values
    let drunkVisible = false;
    let carVisible = false;
    let rangeVisible = false;
    
    // Set initial state - hide everything by default
    $('#hud').hide();
    $('#car').hide();
    $('#drunk').hide();
    $('#range').hide();
});

// Main message event listener
window.addEventListener('message', function(event) {
    var item = event.data;
    
    // Spezifisches Update für die Blutgruppe
    if (item.updateBloodType === true) {
        updateBloodTypeUI(item.bloodTypeName, item.bloodTypeColor);
        return;
    }
    
    if (item.show) {
        $('#hud').fadeIn(300);
        
        // Mikrofon-Reichweite aktualisieren
        if (item.range !== undefined) {
            $('#filler_range').css('width', item.range + '%');
        }
        
        // Mikrofon-Symbol entsprechend Status aktualisieren
        if (item.isMuted) {
            $('.fa-microphone-lines').css('color', '#cf1111'); // rot für stumm
        } else if (item.isTalking) {
            $('.fa-microphone-lines').css('color', '#2ecc71'); // grün für sprechend
        } else {
            $('.fa-microphone-lines').css('color', '#fff'); // weiß für aktiv aber nicht sprechend
        }
        
        // Geld aktualisieren
        if (item.money !== undefined) {
            $('#money').text(item.money);
        }
        
        // Hunger aktualisieren
        if (item.hunger !== undefined) {
            $('#filler_food').css('width', item.hunger + '%');
            if (item.hunger < 25) {
                $('#filler_food_low').css('opacity', '1');
            } else {
                $('#filler_food_low').css('opacity', '0');
            }
        }
        
        // Durst aktualisieren
        if (item.thirst !== undefined) {
            $('#filler_thirst').css('width', item.thirst + '%');
            if (item.thirst < 25) {
                $('#filler_thirst_low').css('opacity', '1');
            } else {
                $('#filler_thirst_low').css('opacity', '0');
            }
        }
        
        // Alkohol aktualisieren
        if (item.drunk !== undefined && item.drunk > 0) {
            $('#drunk').css('display', 'flex');
            $('#filler_drunk').css('width', item.drunk + '%');
            if (item.drunk > 50) {
                $('#filler_drunk_low').css('opacity', '1');
            } else {
                $('#filler_drunk_low').css('opacity', '0');
            }
        } else {
            $('#drunk').css('display', 'none');
        }
        
        // Gesundheitsanzeige aktualisieren
        if (item.useheartbar) {
            $('#health').css('display', 'flex');
            if (item.heart !== undefined) {
                $('#filler_health').css('width', item.heart + '%');
                if (item.heart < 25) {
                    $('#filler_health_low').css('opacity', '1');
                } else {
                    $('#filler_health_low').css('opacity', '0');
                }
            }
        } else {
            $('#health').css('display', 'none');
        }
        
        // Blutgruppe aktualisieren
        if (item.bloodTypeName) {
            updateBloodTypeUI(item.bloodTypeName, item.bloodTypeColor);
        }
        
        // Fahrzeug-Informationen aktualisieren
        if (item.car) {
            $('#car').css('display', 'block');
            
            // Kraftstoff aktualisieren
            if (item.fuel !== undefined) {
                $('#filler_fuel').css('width', item.fuel + '%');
                if (item.fuel < 25) {
                    $('#filler_fuel_low').css('opacity', '1');
                } else {
                    $('#filler_fuel_low').css('opacity', '0');
                }
            }
            
            // Geschwindigkeit aktualisieren
            if (item.speed !== undefined) {
                $('#speed').text(item.speed);
            }
            
            // Kilometerstand aktualisieren
            if (item.usemilage && item.milage !== undefined) {
                $('#range').css('display', 'flex');
                $('#rangekm').text(item.milage);
            } else {
                $('#range').css('display', 'none');
            }
            
            // Seatbelt-Status aktualisieren
            if (item.seatbeltAvailable !== false) {
                // Anschnallen nur anzeigen, wenn im entsprechenden Fahrzeug
                $('#seatbelt').css('display', 'flex');
                
                if (item.seatbeltOn) {
                    // Angeschnallt
                    $('#seatbelt-icon').removeClass('fa-user-slash').addClass('fa-user-check');
                    $('#seatbelt-icon').css('color', '#27ae60'); // Grün
                    $('#seatbelt-text').text('Angeschnallt');
                } else {
                    // Nicht angeschnallt
                    $('#seatbelt-icon').removeClass('fa-user-check').addClass('fa-user-slash');
                    $('#seatbelt-icon').css('color', '#cf1111'); // Rot
                    $('#seatbelt-text').text('Nicht angeschnallt');
                }
            } else {
                // Anschnallen nicht verfügbar bei Motorrädern/Fahrrädern
                $('#seatbelt').css('display', 'none');
            }
        } else {
            $('#car').css('display', 'none');
        }
    } else {
        $('#hud').fadeOut(300);
    }
});

// Function to handle KeyUp events (optional, if needed)
$(document).keyup(function(e) {
    if (e.key === "Escape") {
        $.post('https://Lux_hudv2/close', JSON.stringify({}));
    }
});