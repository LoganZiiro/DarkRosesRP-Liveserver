// DarkRoses Sirenen UI Script
// Reine Anzeige - Steuerung erfolgt über RegisterKeyMapping im Client

let lightsActive = false;
let sirenActive = false;
let hornActive = false;

// UI anzeigen/verstecken
window.addEventListener('message', function(event) {
    const data = event.data;
    
    switch(data.action) {
        case 'toggleUI':
            const ui = document.getElementById('siren-ui');
            if (data.show) {
                ui.classList.remove('hidden');
            } else {
                ui.classList.add('hidden');
            }
            break;
            
        case 'updateMode':
            document.getElementById('siren-mode').textContent = data.mode;
            // Kurze Animation beim Wechsel
            const modeEl = document.getElementById('siren-mode');
            modeEl.classList.add('mode-change');
            setTimeout(() => modeEl.classList.remove('mode-change'), 200);
            break;
            
        case 'updateLights':
            lightsActive = data.state;
            updateButtonState('lights-btn', lightsActive);
            break;
            
        case 'updateSiren':
            sirenActive = data.state;
            updateButtonState('siren-btn', sirenActive);
            break;
            
        case 'updateHorn':
            hornActive = data.state;
            updateKeyState('key-horn', hornActive);
            break;
    }
});

// Button-Status aktualisieren
function updateButtonState(buttonId, active) {
    const button = document.getElementById(buttonId);
    if (active) {
        button.classList.add('active');
    } else {
        button.classList.remove('active');
    }
}

// Key-Status aktualisieren (für Horn gedrückt halten)
function updateKeyState(keyId, active) {
    const key = document.getElementById(keyId);
    if (active) {
        key.classList.add('pressed');
    } else {
        key.classList.remove('pressed');
    }
}

