// DarkRoses Sirenen UI Script
// Unterstützt horizontales und vertikales Layout
// Reine Anzeige - Steuerung erfolgt über RegisterKeyMapping im Client

let lightsActive = false;
let sirenActive = false;
let hornActive = false;
let currentLayout = 'horizontal'; // Standard: horizontal

// UI Elemente Cache
const elements = {
    // Vertikales Layout
    vertical: {
        ui: null,
        sirenMode: null,
        lightsBtn: null,
        sirenBtn: null,
        keyMode: null,
        keyToggle: null,
        keyHorn: null
    },
    // Horizontales Layout
    horizontal: {
        ui: null,
        sirenMode: null,
        lightsBtn: null,
        sirenBtn: null,
        keyMode: null,
        keyToggle: null,
        keyHorn: null
    }
};

// Initialisiere Elemente
function initElements() {
    // Vertikale Elemente
    elements.vertical.ui = document.getElementById('siren-ui');
    elements.vertical.sirenMode = document.getElementById('siren-mode');
    elements.vertical.lightsBtn = document.getElementById('lights-btn');
    elements.vertical.sirenBtn = document.getElementById('siren-btn');
    elements.vertical.keyMode = document.getElementById('key-mode');
    elements.vertical.keyToggle = document.getElementById('key-toggle');
    elements.vertical.keyHorn = document.getElementById('key-horn');
    
    // Horizontale Elemente
    elements.horizontal.ui = document.getElementById('siren-ui-horizontal');
    elements.horizontal.sirenMode = document.getElementById('h-siren-mode');
    elements.horizontal.lightsBtn = document.getElementById('h-lights-btn');
    elements.horizontal.sirenBtn = document.getElementById('h-siren-btn');
    elements.horizontal.keyMode = document.getElementById('h-key-mode');
    elements.horizontal.keyToggle = document.getElementById('h-key-toggle');
    elements.horizontal.keyHorn = document.getElementById('h-key-horn');
}

// Layout wechseln
function setLayout(layout) {
    currentLayout = layout;
    
    // Beide verstecken
    if (elements.vertical.ui) elements.vertical.ui.classList.add('hidden');
    if (elements.horizontal.ui) elements.horizontal.ui.classList.add('hidden');
}

// UI anzeigen/verstecken
function toggleUI(show) {
    const verticalUI = elements.vertical.ui;
    const horizontalUI = elements.horizontal.ui;
    
    if (currentLayout === 'horizontal') {
        if (horizontalUI) {
            if (show) {
                horizontalUI.classList.remove('hidden');
            } else {
                horizontalUI.classList.add('hidden');
            }
        }
        // Vertikales immer verstecken
        if (verticalUI) verticalUI.classList.add('hidden');
    } else {
        if (verticalUI) {
            if (show) {
                verticalUI.classList.remove('hidden');
            } else {
                verticalUI.classList.add('hidden');
            }
        }
        // Horizontales immer verstecken
        if (horizontalUI) horizontalUI.classList.add('hidden');
    }
}

// Modus aktualisieren - beide Layouts
function updateMode(modeName) {
    // Vertikales Layout
    const vModeEl = elements.vertical.sirenMode;
    if (vModeEl) {
        vModeEl.textContent = modeName;
        vModeEl.classList.add('mode-change');
        setTimeout(() => vModeEl.classList.remove('mode-change'), 200);
    }
    
    // Horizontales Layout
    const hModeEl = elements.horizontal.sirenMode;
    if (hModeEl) {
        hModeEl.textContent = modeName;
        hModeEl.classList.add('mode-change');
        setTimeout(() => hModeEl.classList.remove('mode-change'), 200);
    }
}

// Button-Status aktualisieren (beide Layouts)
function updateButtonState(type, active) {
    if (type === 'lights') {
        lightsActive = active;
        
        // Vertikales Layout
        const vBtn = elements.vertical.lightsBtn;
        if (vBtn) {
            if (active) {
                vBtn.classList.add('active');
            } else {
                vBtn.classList.remove('active');
            }
        }
        
        // Horizontales Layout
        const hBtn = elements.horizontal.lightsBtn;
        if (hBtn) {
            if (active) {
                hBtn.classList.add('active');
            } else {
                hBtn.classList.remove('active');
            }
        }
        
    } else if (type === 'siren') {
        sirenActive = active;
        
        // Vertikales Layout
        const vBtn = elements.vertical.sirenBtn;
        if (vBtn) {
            if (active) {
                vBtn.classList.add('active');
            } else {
                vBtn.classList.remove('active');
            }
        }
        
        // Horizontales Layout
        const hBtn = elements.horizontal.sirenBtn;
        if (hBtn) {
            if (active) {
                hBtn.classList.add('active');
            } else {
                hBtn.classList.remove('active');
            }
        }
    }
}

// Key-Status aktualisieren (für Horn gedrückt halten)
function updateKeyState(active) {
    hornActive = active;
    
    // Vertikales Layout
    const vKey = elements.vertical.keyHorn;
    if (vKey) {
        if (active) {
            vKey.classList.add('pressed');
        } else {
            vKey.classList.remove('pressed');
        }
    }
    
    // Horizontales Layout
    const hKey = elements.horizontal.keyHorn;
    if (hKey) {
        if (active) {
            hKey.classList.add('pressed');
        } else {
            hKey.classList.remove('pressed');
        }
    }
}

// Initialisierung
document.addEventListener('DOMContentLoaded', function() {
    initElements();
});

// NUI Message Handler
window.addEventListener('message', function(event) {
    const data = event.data;
    
    switch(data.action) {
        case 'setLayout':
            // Layout vom Server/Client setzen
            setLayout(data.layout || 'horizontal');
            break;
            
        case 'toggleUI':
            if (data.layout) {
                setLayout(data.layout);
            }
            toggleUI(data.show);
            break;
            
        case 'updateMode':
            updateMode(data.mode);
            break;
            
        case 'updateLights':
            updateButtonState('lights', data.state);
            break;
            
        case 'updateSiren':
            updateButtonState('siren', data.state);
            break;
            
        case 'updateHorn':
            updateKeyState(data.state);
            break;
    }
});
