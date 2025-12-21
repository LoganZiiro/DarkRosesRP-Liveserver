// DarkRoses Sirenen UI Script
// Unterstützt horizontales und vertikales Layout + Position System
// Reine Anzeige - Steuerung erfolgt über RegisterKeyMapping im Client

let lightsActive = false;
let sirenActive = false;
let hornActive = false;
let currentLayout = 'horizontal'; // Standard: horizontal

// Move-Modus Variablen
let isMoveMode = false;
let isDragging = false;
let dragStartX = 0;
let dragStartY = 0;
let elementStartX = 0;
let elementStartY = 0;

// Skalierungs-Variablen
let currentScale = 1.0;
const MIN_SCALE = 0.5;
const MAX_SCALE = 2.0;
const SCALE_STEP = 0.1;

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

// Position und Skalierung setzen
function setPosition(posX, posY, scale) {
    const verticalUI = elements.vertical.ui;
    const horizontalUI = elements.horizontal.ui;
    
    // Skalierung anwenden wenn angegeben
    if (scale !== undefined) {
        currentScale = scale;
    }
    
    if (currentLayout === 'horizontal' && horizontalUI) {
        // Horizontales Layout - Position anpassen
        horizontalUI.style.left = posX + '%';
        horizontalUI.style.bottom = 'auto';
        horizontalUI.style.top = posY + '%';
        horizontalUI.style.transform = `translate(-50%, -50%) scale(${currentScale})`;
    } else if (verticalUI) {
        // Vertikales Layout - Position anpassen
        verticalUI.style.right = 'auto';
        verticalUI.style.left = posX + '%';
        verticalUI.style.top = posY + '%';
        verticalUI.style.transform = `translate(-50%, -50%) scale(${currentScale})`;
    }
}

// Nur Skalierung anwenden (für Move-Modus)
function applyScale(scale) {
    currentScale = Math.max(MIN_SCALE, Math.min(MAX_SCALE, scale));
    
    const currentUI = currentLayout === 'horizontal' ? elements.horizontal.ui : elements.vertical.ui;
    if (currentUI) {
        // Aktuelle Position beibehalten, nur Skalierung ändern
        const currentLeft = currentUI.style.left;
        const currentTop = currentUI.style.top;
        currentUI.style.transform = `translate(-50%, -50%) scale(${currentScale})`;
    }
    
    // Skalierungs-Anzeige aktualisieren
    updateScaleDisplay();
}

// Skalierungs-Anzeige aktualisieren
function updateScaleDisplay() {
    const scaleDisplay = document.getElementById('scale-value');
    if (scaleDisplay) {
        scaleDisplay.textContent = Math.round(currentScale * 100) + '%';
    }
}

// Skalierung erhöhen
function increaseScale() {
    applyScale(currentScale + SCALE_STEP);
}

// Skalierung verringern
function decreaseScale() {
    applyScale(currentScale - SCALE_STEP);
}

// Move-Modus starten
function startMoveMode(initialScale) {
    isMoveMode = true;
    
    // Initiale Skalierung setzen
    if (initialScale !== undefined) {
        currentScale = initialScale;
    }
    
    const currentUI = currentLayout === 'horizontal' ? elements.horizontal.ui : elements.vertical.ui;
    if (currentUI) {
        currentUI.classList.add('move-mode');
    }
    
    // Move-Buttons anzeigen
    const moveControls = document.getElementById('move-controls');
    if (moveControls) {
        moveControls.classList.remove('hidden');
    }
    
    // Skalierungs-Anzeige aktualisieren
    updateScaleDisplay();
}

// Move-Modus beenden
function endMoveMode(save) {
    isMoveMode = false;
    isDragging = false;
    
    const currentUI = currentLayout === 'horizontal' ? elements.horizontal.ui : elements.vertical.ui;
    if (currentUI) {
        currentUI.classList.remove('move-mode');
    }
    
    // Move-Buttons verstecken
    const moveControls = document.getElementById('move-controls');
    if (moveControls) {
        moveControls.classList.add('hidden');
    }
    
    if (save && currentUI) {
        // Position berechnen (in Prozent)
        // Bei skaliertem Element müssen wir die tatsächliche Mitte berechnen
        const rect = currentUI.getBoundingClientRect();
        const centerX = rect.left + rect.width / 2;
        const centerY = rect.top + rect.height / 2;
        
        const posX = (centerX / window.innerWidth) * 100;
        const posY = (centerY / window.innerHeight) * 100;
        
        // An Client senden (mit Skalierung)
        fetch('https://DarkRoses_Sirene/savePosition', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ x: posX, y: posY, scale: currentScale })
        });
    } else {
        // Abbrechen - Position und Skalierung zurücksetzen
        fetch('https://DarkRoses_Sirene/cancelMove', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({})
        });
    }
}

// Drag-Handler
function handleMouseDown(e) {
    if (!isMoveMode) return;
    
    const currentUI = currentLayout === 'horizontal' ? elements.horizontal.ui : elements.vertical.ui;
    if (!currentUI) return;
    
    isDragging = true;
    dragStartX = e.clientX;
    dragStartY = e.clientY;
    
    const rect = currentUI.getBoundingClientRect();
    elementStartX = rect.left + rect.width / 2;
    elementStartY = rect.top + rect.height / 2;
    
    currentUI.classList.add('dragging');
    e.preventDefault();
}

function handleMouseMove(e) {
    if (!isDragging || !isMoveMode) return;
    
    const currentUI = currentLayout === 'horizontal' ? elements.horizontal.ui : elements.vertical.ui;
    if (!currentUI) return;
    
    const deltaX = e.clientX - dragStartX;
    const deltaY = e.clientY - dragStartY;
    
    const newCenterX = elementStartX + deltaX;
    const newCenterY = elementStartY + deltaY;
    
    // In Prozent umrechnen
    const posX = (newCenterX / window.innerWidth) * 100;
    const posY = (newCenterY / window.innerHeight) * 100;
    
    // Begrenzen auf Bildschirm (5% bis 95%)
    const clampedX = Math.max(5, Math.min(95, posX));
    const clampedY = Math.max(5, Math.min(95, posY));
    
    currentUI.style.left = clampedX + '%';
    currentUI.style.top = clampedY + '%';
    currentUI.style.right = 'auto';
    currentUI.style.bottom = 'auto';
    // Skalierung beibehalten beim Verschieben!
    currentUI.style.transform = `translate(-50%, -50%) scale(${currentScale})`;
}

function handleMouseUp(e) {
    if (!isDragging) return;
    
    isDragging = false;
    
    const currentUI = currentLayout === 'horizontal' ? elements.horizontal.ui : elements.vertical.ui;
    if (currentUI) {
        currentUI.classList.remove('dragging');
    }
}

// Tastatursteuerung im Move-Modus
function handleKeyDown(e) {
    if (!isMoveMode) return;
    
    switch(e.key) {
        case 'Escape':
            endMoveMode(false);
            break;
        case '+':
        case '=': // Für Tastatur ohne Numpad
            increaseScale();
            e.preventDefault();
            break;
        case '-':
        case '_':
            decreaseScale();
            e.preventDefault();
            break;
        case 'ArrowUp':
            if (e.ctrlKey) {
                increaseScale();
                e.preventDefault();
            }
            break;
        case 'ArrowDown':
            if (e.ctrlKey) {
                decreaseScale();
                e.preventDefault();
            }
            break;
    }
}

// Mausrad für Skalierung im Move-Modus
function handleWheel(e) {
    if (!isMoveMode) return;
    
    if (e.deltaY < 0) {
        increaseScale();
    } else {
        decreaseScale();
    }
    e.preventDefault();
}

// Initialisierung
document.addEventListener('DOMContentLoaded', function() {
    initElements();
    
    // Drag-Events registrieren
    document.addEventListener('mousedown', handleMouseDown);
    document.addEventListener('mousemove', handleMouseMove);
    document.addEventListener('mouseup', handleMouseUp);
    document.addEventListener('keydown', handleKeyDown);
    document.addEventListener('wheel', handleWheel, { passive: false });
});

// NUI Message Handler
window.addEventListener('message', function(event) {
    const data = event.data;
    
    switch(data.action) {
        case 'setLayout':
            // Layout vom Server/Client setzen
            setLayout(data.layout || 'horizontal');
            // Position und Skalierung anwenden wenn vorhanden
            if (data.posX !== undefined && data.posY !== undefined) {
                setPosition(data.posX, data.posY, data.scale);
            }
            break;
            
        case 'setPosition':
            // Position und Skalierung direkt setzen
            if (data.posX !== undefined && data.posY !== undefined) {
                setPosition(data.posX, data.posY, data.scale);
            }
            break;
            
        case 'toggleUI':
            if (data.layout) {
                setLayout(data.layout);
            }
            // Skalierung setzen wenn vorhanden
            if (data.scale !== undefined) {
                currentScale = data.scale;
            }
            // Position setzen bevor UI angezeigt wird
            if (data.posX !== undefined && data.posY !== undefined) {
                setPosition(data.posX, data.posY, data.scale);
            }
            toggleUI(data.show);
            break;
            
        case 'startMoveMode':
            startMoveMode(data.currentScale);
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
