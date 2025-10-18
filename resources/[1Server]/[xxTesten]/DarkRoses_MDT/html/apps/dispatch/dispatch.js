// Leitstelle/Dispatch JavaScript
console.log('[Leitstelle] Script loaded');

// Global variables
let currentView = 'dispatch';
let dispatchCalls = [];
let vehiclePositions = [];
let patrolUnits = [];
let currentCall = null;
let mapCenter = { x: 50, y: 50 }; // Center of the map
let showVehicles = true;

// GTA 5 Koordinaten-Grenzen für Los Santos
const MAP_BOUNDS = {
    minX: -4000,
    maxX: 4000,
    minY: -4000,
    maxY: 8000
};

// Funktion zum Konvertieren von GTA 5 Koordinaten zu Kartenprozenten
function gtaCoordsToMapPercent(gtaX, gtaY) {
    // GTA 5 Y-Achse ist invertiert für die Kartenansicht
    const percentX = ((gtaX - MAP_BOUNDS.minX) / (MAP_BOUNDS.maxX - MAP_BOUNDS.minX)) * 100;
    const percentY = ((MAP_BOUNDS.maxY - gtaY) / (MAP_BOUNDS.maxY - MAP_BOUNDS.minY)) * 100;
    
    return {
        x: Math.max(0, Math.min(100, percentX)),
        y: Math.max(0, Math.min(100, percentY))
    };
}

// Map locations mit echten GTA 5 Koordinaten
const mapLocations = {
    'downtown': { gta: { x: 0, y: 0 }, name: 'Downtown', display: null },
    'vinewood': { gta: { x: 500, y: 500 }, name: 'Vinewood', display: null },
    'sandy-shores': { gta: { x: 1900, y: 3700 }, name: 'Sandy Shores', display: null },
    'paleto-bay': { gta: { x: -100, y: 6500 }, name: 'Paleto Bay', display: null },
    'airport': { gta: { x: -1100, y: -2800 }, name: 'Flughafen', display: null },
    'port': { gta: { x: 1200, y: -3000 }, name: 'Hafen', display: null },
    'groove-street': { gta: { x: 100, y: -1850 }, name: 'Grove Street', display: null },
    'ballas': { gta: { x: 350, y: -2000 }, name: 'Ballas Territory', display: null },
    'mrpd': { gta: { x: 425, y: -980 }, name: 'Mission Row PD', display: null },
    'vespucci': { gta: { x: -1100, y: -1500 }, name: 'Vespucci', display: null },
    'pillbox': { gta: { x: 300, y: -600 }, name: 'Pillbox Hill', display: null },
    'del-perro': { gta: { x: -1500, y: -900 }, name: 'Del Perro', display: null }
};

// Berechne Display-Koordinaten beim Laden
function initializeMapLocations() {
    for (const key in mapLocations) {
        const location = mapLocations[key];
        location.display = gtaCoordsToMapPercent(location.gta.x, location.gta.y);
    }
}

// Initialize beim Start
initializeMapLocations();

// Initialize when DOM is ready
function initDispatchSystem() {
    console.log('[Leitstelle] Initializing...');
    
    // Setup event listeners
    setupEventListeners();
    
    // Initialize map
    initializeMap();
    
    // Load initial data
    loadDispatchData();
    
    // Start position updates
    startPositionUpdates();
    
    console.log('[Leitstelle] Initialization complete');
}

function setupEventListeners() {
    console.log('[Leitstelle] Setting up event listeners...');
    
    // Navigation
    const backBtn = document.getElementById('back-to-police-home');
    if (backBtn) {
        backBtn.addEventListener('click', () => {
            window.parent.postMessage({ type: 'switchApp', app: 'police' }, '*');
        });
    }

    // Map controls
    const centerMapBtn = document.getElementById('center-map');
    if (centerMapBtn) {
        centerMapBtn.addEventListener('click', centerMap);
    }

    const toggleVehiclesBtn = document.getElementById('toggle-vehicles');
    if (toggleVehiclesBtn) {
        toggleVehiclesBtn.addEventListener('click', toggleVehicleDisplay);
    }

    // Call actions
    const createCallBtn = document.getElementById('create-call');
    if (createCallBtn) {
        createCallBtn.addEventListener('click', showCreateCallModal);
    }

    const refreshCallsBtn = document.getElementById('refresh-calls');
    if (refreshCallsBtn) {
        refreshCallsBtn.addEventListener('click', loadDispatchCalls);
    }

    // Modal controls
    const closeCreateCallModal = document.getElementById('close-create-call-modal');
    if (closeCreateCallModal) {
        closeCreateCallModal.addEventListener('click', () => hideModal('create-call-modal'));
    }

    const closeCallDetailsModal = document.getElementById('close-call-details-modal');
    if (closeCallDetailsModal) {
        closeCallDetailsModal.addEventListener('click', () => hideModal('call-details-modal'));
    }

    const closeExportModal = document.getElementById('close-export-modal');
    if (closeExportModal) {
        closeExportModal.addEventListener('click', () => hideModal('export-modal'));
    }

    // Forms
    const createCallForm = document.getElementById('create-call-form');
    if (createCallForm) {
        createCallForm.addEventListener('submit', function(e) {
            e.preventDefault();
            createDispatchCall();
        });
    }

    const cancelCreateCall = document.getElementById('cancel-create-call');
    if (cancelCreateCall) {
        cancelCreateCall.addEventListener('click', () => hideModal('create-call-modal'));
    }

    // Export buttons
    const exportActiveCalls = document.getElementById('export-active-calls');
    if (exportActiveCalls) {
        exportActiveCalls.addEventListener('click', () => exportData('active-calls'));
    }

    const exportVehicleStatus = document.getElementById('export-vehicle-status');
    if (exportVehicleStatus) {
        exportVehicleStatus.addEventListener('click', () => exportData('vehicle-status'));
    }

    const exportFullReport = document.getElementById('export-full-report');
    if (exportFullReport) {
        exportFullReport.addEventListener('click', () => exportData('full-report'));
    }

    // Export actions
    const copyExport = document.getElementById('copy-export');
    if (copyExport) {
        copyExport.addEventListener('click', copyExportData);
    }

    const downloadExport = document.getElementById('download-export');
    if (downloadExport) {
        downloadExport.addEventListener('click', downloadExportData);
    }

    // Call actions
    const assignUnitBtn = document.getElementById('assign-unit-btn');
    if (assignUnitBtn) {
        assignUnitBtn.addEventListener('click', assignUnitToCall);
    }

    const closeCallBtn = document.getElementById('close-call-btn');
    if (closeCallBtn) {
        closeCallBtn.addEventListener('click', closeDispatchCall);
    }

    const updateCallBtn = document.getElementById('update-call-btn');
    if (updateCallBtn) {
        updateCallBtn.addEventListener('click', updateDispatchCall);
    }

    // Modal click outside
    document.querySelectorAll('.modal').forEach(modal => {
        modal.addEventListener('click', function(e) {
            if (e.target === modal) {
                hideModal(modal.id);
            }
        });
    });
}

function initializeMap() {
    console.log('[Leitstelle] Initializing map...');
    
    const map = document.getElementById('los-santos-map');
    if (!map) return;

    // Create grid overlay
    const grid = map.querySelector('.map-grid');
    if (grid) {
        // Grid is handled by CSS background-image
    }

    console.log('[Leitstelle] Map initialized');
}

function loadDispatchData() {
    console.log('[Leitstelle] Loading dispatch data...');
    
    // Load calls
    loadDispatchCalls();
    
    // Load vehicle positions
    loadVehiclePositions();
    
    // Load patrol units
    loadPatrolUnits();
    
    // Update statistics
    updateStatistics();
}

async function loadDispatchCalls() {
    try {
        console.log('[Leitstelle] Loading dispatch calls...');
        
        const response = await postToGame('dispatchCalls:load', {});
        
        if (response && response.success) {
            dispatchCalls = response.data || [];
            console.log('[Leitstelle] Loaded', dispatchCalls.length, 'dispatch calls');
            renderDispatchCalls();
            renderCallMarkers();
            updateStatistics();
        } else {
            throw new Error(response?.message || 'Fehler beim Laden der Einsätze');
        }
    } catch (error) {
        console.error('[Leitstelle] Error loading dispatch calls:', error);
        showError('Fehler beim Laden der Einsätze: ' + error.message);
        renderDispatchCalls(); // Show empty state
    }
}

async function loadVehiclePositions() {
    try {
        console.log('[Leitstelle] Loading vehicle positions...');
        
        const response = await postToGame('vehiclePositions:load', {});
        
        if (response && response.success) {
            vehiclePositions = response.data || [];
            console.log('[Leitstelle] Loaded', vehiclePositions.length, 'vehicle positions');
            renderVehicleMarkers();
        } else {
            throw new Error(response?.message || 'Fehler beim Laden der Fahrzeugpositionen');
        }
    } catch (error) {
        console.error('[Leitstelle] Error loading vehicle positions:', error);
        // Don't show error for vehicle positions as they might not be available
    }
}

async function loadPatrolUnits() {
    try {
        console.log('[Leitstelle] Loading patrol units...');
        
        const response = await postToGame('patrolUnits:load', {});
        
        if (response && response.success) {
            patrolUnits = response.data || [];
            console.log('[Leitstelle] Loaded', patrolUnits.length, 'patrol units');
            renderPatrolUnits();
            updateStatistics();
        } else {
            throw new Error(response?.message || 'Fehler beim Laden der Streifeneinheiten');
        }
    } catch (error) {
        console.error('[Leitstelle] Error loading patrol units:', error);
        showError('Fehler beim Laden der Streifeneinheiten: ' + error.message);
        renderPatrolUnits(); // Show empty state
    }
}

function renderDispatchCalls() {
    const callsList = document.getElementById('calls-list');
    if (!callsList) return;
    
    if (!dispatchCalls || dispatchCalls.length === 0) {
        callsList.innerHTML = `
            <div class="empty-state">
                <div class="empty-state-icon">📞</div>
                <h3>Keine aktiven Einsätze</h3>
                <p>Alle Einsätze wurden bearbeitet</p>
            </div>
        `;
        return;
    }

    // Sort calls by priority and time
    const sortedCalls = [...dispatchCalls].sort((a, b) => {
        const priorityOrder = { 'emergency': 4, 'high': 3, 'normal': 2, 'low': 1 };
        const priorityDiff = (priorityOrder[b.priority] || 0) - (priorityOrder[a.priority] || 0);
        if (priorityDiff !== 0) return priorityDiff;
        return new Date(b.createdAt) - new Date(a.createdAt);
    });

    callsList.innerHTML = sortedCalls.map(call => `
        <div class="call-item" data-call-id="${call.id}">
            <div class="call-item-header">
                <h4 class="call-item-title">${escapeHtml(call.title)}</h4>
                <span class="call-priority-badge ${call.priority}">${getPriorityLabel(call.priority)}</span>
            </div>
            <div class="call-item-content">${escapeHtml(call.description)}</div>
            <div class="call-item-meta">
                <span class="call-location">${getLocationName(call.location)}</span>
                <span class="call-time">${formatTime(call.createdAt)}</span>
            </div>
        </div>
    `).join('');

    // Add click listeners to call items
    document.querySelectorAll('.call-item').forEach(item => {
        item.addEventListener('click', function() {
            const callId = this.dataset.callId;
            viewCallDetails(callId);
        });
    });
}

function renderCallMarkers() {
    const callMarkers = document.getElementById('call-markers');
    if (!callMarkers) return;
    
    // Clear existing markers
    callMarkers.innerHTML = '';
    
    if (!dispatchCalls || dispatchCalls.length === 0) return;
    
    dispatchCalls.forEach(call => {
        if (call.status !== 'closed') {
            let position = null;
            
            // Wenn Call GTA Koordinaten hat, verwende diese
            if (call.coords && call.coords.x !== undefined && call.coords.y !== undefined) {
                position = gtaCoordsToMapPercent(call.coords.x, call.coords.y);
            } 
            // Ansonsten verwende vordefinierte Location
            else if (call.location && mapLocations[call.location]) {
                position = mapLocations[call.location].display;
            }
            
            if (position) {
                const marker = document.createElement('div');
                marker.className = `call-marker ${call.priority}`;
                marker.style.left = position.x + '%';
                marker.style.top = position.y + '%';
                marker.style.transform = 'translate(-50%, -50%)';
                marker.title = `${call.title} - ${getPriorityLabel(call.priority)}`;
                
                marker.addEventListener('click', (e) => {
                    e.stopPropagation();
                    viewCallDetails(call.id);
                });
                
                callMarkers.appendChild(marker);
            }
        }
    });
}

function renderVehicleMarkers() {
    const vehicleMarkers = document.getElementById('vehicle-markers');
    if (!vehicleMarkers) return;
    
    // Clear existing markers
    vehicleMarkers.innerHTML = '';
    
    if (!showVehicles || !vehiclePositions || vehiclePositions.length === 0) return;
    
    vehiclePositions.forEach(vehicle => {
        if (vehicle.status !== 'offline' && vehicle.position) {
            let position = null;
            let heading = 0;
            
            // Wenn Fahrzeug echte GTA Koordinaten hat
            if (vehicle.position.gta && vehicle.position.gta.x !== undefined && vehicle.position.gta.y !== undefined) {
                position = gtaCoordsToMapPercent(vehicle.position.gta.x, vehicle.position.gta.y);
                heading = vehicle.position.heading || 0;
            }
            // Fallback: Wenn alte Prozent-Koordinaten verwendet werden
            else if (vehicle.position.x !== undefined && vehicle.position.y !== undefined) {
                position = { x: vehicle.position.x, y: vehicle.position.y };
            }
            
            if (position) {
                const marker = document.createElement('div');
                marker.className = `vehicle-marker ${vehicle.status}`;
                marker.style.left = position.x + '%';
                marker.style.top = position.y + '%';
                
                // Rotation basierend auf Heading (GTA heading ist 0-360, wobei 0 = Nord)
                // Für die Karte müssen wir das anpassen: Karten-Norden ist nach oben (0°)
                marker.style.transform = `translate(-50%, -50%) rotate(${heading}deg)`;
                marker.dataset.heading = heading; // Speichere Heading für Hover-Effekt
                
                // Hover-Effekt mit erhaltener Rotation
                marker.addEventListener('mouseenter', function() {
                    this.style.transform = `translate(-50%, -50%) rotate(${this.dataset.heading}deg) scale(1.3)`;
                    
                    // Passe Box-Shadow basierend auf Status an
                    if (vehicle.status === 'busy') {
                        this.style.boxShadow = '0 0 20px rgba(231, 76, 60, 0.8)';
                    } else {
                        this.style.boxShadow = '0 0 20px rgba(46, 204, 113, 0.8)';
                    }
                });
                
                marker.addEventListener('mouseleave', function() {
                    this.style.transform = `translate(-50%, -50%) rotate(${this.dataset.heading}deg)`;
                    
                    // Setze Box-Shadow zurück
                    if (vehicle.status === 'busy') {
                        this.style.boxShadow = '0 0 10px rgba(231, 76, 60, 0.6)';
                    } else {
                        this.style.boxShadow = '0 0 10px rgba(46, 204, 113, 0.6)';
                    }
                });
                
                marker.title = `${vehicle.name} - ${vehicle.officer || 'Unbesetzt'}`;
                
                vehicleMarkers.appendChild(marker);
            }
        }
    });
}

function renderPatrolUnits() {
    const vehicleList = document.getElementById('vehicle-list');
    if (!vehicleList) return;
    
    if (!patrolUnits || patrolUnits.length === 0) {
        vehicleList.innerHTML = `
            <div class="empty-state">
                <div class="empty-state-icon">🚗</div>
                <h3>Keine Streifeneinheiten</h3>
                <p>Keine Fahrzeuge verfügbar</p>
            </div>
        `;
        return;
    }

    vehicleList.innerHTML = patrolUnits.map(unit => `
        <div class="vehicle-item">
            <div class="vehicle-status-indicator ${unit.status}"></div>
            <div class="vehicle-info">
                <h4 class="vehicle-name">${escapeHtml(unit.name)}</h4>
                <p class="vehicle-officer">${unit.officer ? escapeHtml(unit.officer) : 'Unbesetzt'}</p>
            </div>
        </div>
    `).join('');
}

function updateStatistics() {
    const totalCalls = dispatchCalls.length;
    const activeCalls = dispatchCalls.filter(call => call.status !== 'closed').length;
    const availableUnits = patrolUnits.filter(unit => unit.status === 'available').length;
    
    // Calculate average response time (placeholder)
    const avgResponseTime = '3.2m';
    
    const totalCallsEl = document.getElementById('total-calls');
    const activeCallsEl = document.getElementById('active-calls');
    const availableUnitsEl = document.getElementById('available-units');
    const responseTimeEl = document.getElementById('response-time');
    
    if (totalCallsEl) totalCallsEl.textContent = totalCalls;
    if (activeCallsEl) activeCallsEl.textContent = activeCalls;
    if (availableUnitsEl) availableUnitsEl.textContent = availableUnits;
    if (responseTimeEl) responseTimeEl.textContent = avgResponseTime;
}

function showCreateCallModal() {
    // Load patrol units for assignment dropdown
    loadPatrolUnitsForAssignment();
    
    document.getElementById('create-call-form').reset();
    document.getElementById('call-priority').value = 'normal';
    showModal('create-call-modal');
}

function loadPatrolUnitsForAssignment() {
    const assignedUnitSelect = document.getElementById('call-assigned-unit');
    if (!assignedUnitSelect) return;
    
    // Clear existing options except first one
    while (assignedUnitSelect.children.length > 1) {
        assignedUnitSelect.removeChild(assignedUnitSelect.lastChild);
    }
    
    // Add available units
    patrolUnits.forEach(unit => {
        if (unit.status === 'available') {
            const option = document.createElement('option');
            option.value = unit.id;
            option.textContent = `${unit.name} - ${unit.officer || 'Unbesetzt'}`;
            assignedUnitSelect.appendChild(option);
        }
    });
}

async function createDispatchCall() {
    try {
        const formData = {
            title: document.getElementById('call-title').value.trim(),
            description: document.getElementById('call-description').value.trim(),
            location: document.getElementById('call-location').value,
            priority: document.getElementById('call-priority').value,
            assignedUnit: document.getElementById('call-assigned-unit').value || null
        };

        if (!formData.title || !formData.description || !formData.location || !formData.priority) {
            showError('Bitte füllen Sie alle Pflichtfelder aus.');
            return;
        }

        const response = await postToGame('dispatchCalls:create', formData);
        
        if (response && response.success) {
            hideModal('create-call-modal');
            showSuccess('Einsatz erfolgreich erstellt!');
            // Calls will be updated via server event
        } else {
            throw new Error(response?.message || 'Fehler beim Erstellen des Einsatzes');
        }
    } catch (error) {
        console.error('[Leitstelle] Error creating dispatch call:', error);
        showError('Fehler beim Erstellen des Einsatzes: ' + error.message);
    }
}

function viewCallDetails(callId) {
    const call = dispatchCalls.find(c => c.id === callId);
    if (!call) return;

    currentCall = call;
    
    document.getElementById('call-details-title').textContent = call.title;
    
    const callDetails = document.getElementById('call-details');
    callDetails.innerHTML = `
        <div class="call-detail-item">
            <span class="call-detail-label">Status:</span>
            <span class="call-detail-value">${getStatusLabel(call.status)}</span>
        </div>
        <div class="call-detail-item">
            <span class="call-detail-label">Priorität:</span>
            <span class="call-detail-value">${getPriorityLabel(call.priority)}</span>
        </div>
        <div class="call-detail-item">
            <span class="call-detail-label">Standort:</span>
            <span class="call-detail-value">${getLocationName(call.location)}</span>
        </div>
        <div class="call-detail-item">
            <span class="call-detail-label">Zugewiesene Einheit:</span>
            <span class="call-detail-value">${call.assignedUnit || 'Nicht zugewiesen'}</span>
        </div>
        <div class="call-detail-item">
            <span class="call-detail-label">Erstellt:</span>
            <span class="call-detail-value">${formatDateTime(call.createdAt)}</span>
        </div>
        <div class="call-detail-item">
            <span class="call-detail-label">Beschreibung:</span>
            <span class="call-detail-value">${escapeHtml(call.description)}</span>
        </div>
    `;

    showModal('call-details-modal');
}

async function assignUnitToCall() {
    if (!currentCall) return;
    
    // Simple implementation - in a real system you'd show a selection dialog
    showSuccess('Einheit wird zugewiesen...');
    hideModal('call-details-modal');
}

async function closeDispatchCall() {
    if (!currentCall) return;
    
    try {
        const response = await postToGame('dispatchCalls:close', { id: currentCall.id });
        
        if (response && response.success) {
            showSuccess('Einsatz erfolgreich beendet!');
            hideModal('call-details-modal');
            // Call will be updated via server event
        } else {
            throw new Error(response?.message || 'Fehler beim Beenden des Einsatzes');
        }
    } catch (error) {
        console.error('[Leitstelle] Error closing dispatch call:', error);
        showError('Fehler beim Beenden des Einsatzes: ' + error.message);
    }
}

async function updateDispatchCall() {
    if (!currentCall) return;
    
    // Refresh call data
    await loadDispatchCalls();
    showSuccess('Einsatz aktualisiert!');
}

function centerMap() {
    console.log('[Leitstelle] Centering map...');
    // In a real implementation, you'd animate the map view
    showSuccess('Karte zentriert');
}

function toggleVehicleDisplay() {
    showVehicles = !showVehicles;
    renderVehicleMarkers();
    
    const toggleBtn = document.getElementById('toggle-vehicles');
    if (toggleBtn) {
        toggleBtn.style.opacity = showVehicles ? '1' : '0.5';
    }
    
    showSuccess(showVehicles ? 'Fahrzeuge angezeigt' : 'Fahrzeuge versteckt');
}

function startPositionUpdates() {
    // Update vehicle positions every 5 seconds
    setInterval(() => {
        loadVehiclePositions();
    }, 5000);
    
    // Also listen for real-time position updates
    window.addEventListener('message', function(event) {
        if (event.data && event.data.type === 'vehiclePositions:updated') {
            vehiclePositions = event.data.data || [];
            renderVehicleMarkers();
        }
    });
}

async function exportData(type) {
    try {
        let exportContent = '';
        let exportTitle = '';
        
        switch (type) {
            case 'active-calls':
                exportTitle = 'Aktive Einsätze Export';
                exportContent = generateActiveCallsExport();
                break;
            case 'vehicle-status':
                exportTitle = 'Fahrzeug-Status Export';
                exportContent = generateVehicleStatusExport();
                break;
            case 'full-report':
                exportTitle = 'Vollständiger Leitstellen-Bericht';
                exportContent = generateFullReportExport();
                break;
        }
        
        document.getElementById('export-modal-title').textContent = exportTitle;
        document.getElementById('export-content').textContent = exportContent;
        showModal('export-modal');
        
    } catch (error) {
        console.error('[Leitstelle] Error exporting data:', error);
        showError('Fehler beim Exportieren der Daten: ' + error.message);
    }
}

function generateActiveCallsExport() {
    const activeCalls = dispatchCalls.filter(call => call.status !== 'closed');
    
    let export = `LEITSTELLE EXPORT - AKTIVE EINSÄTZE\n`;
    export += `Erstellt: ${formatDateTime(new Date())}\n`;
    export += `Anzahl aktiver Einsätze: ${activeCalls.length}\n\n`;
    
    activeCalls.forEach((call, index) => {
        export += `${index + 1}. ${call.title}\n`;
        export += `   Status: ${getStatusLabel(call.status)}\n`;
        export += `   Priorität: ${getPriorityLabel(call.priority)}\n`;
        export += `   Standort: ${getLocationName(call.location)}\n`;
        export += `   Zugewiesen: ${call.assignedUnit || 'Nicht zugewiesen'}\n`;
        export += `   Erstellt: ${formatDateTime(call.createdAt)}\n`;
        export += `   Beschreibung: ${call.description}\n\n`;
    });
    
    return export;
}

function generateVehicleStatusExport() {
    let export = `LEITSTELLE EXPORT - FAHRZEUG-STATUS\n`;
    export += `Erstellt: ${formatDateTime(new Date())}\n`;
    export += `Anzahl Streifeneinheiten: ${patrolUnits.length}\n\n`;
    
    patrolUnits.forEach((unit, index) => {
        export += `${index + 1}. ${unit.name}\n`;
        export += `   Status: ${getUnitStatusLabel(unit.status)}\n`;
        export += `   Beamter: ${unit.officer || 'Unbesetzt'}\n`;
        export += `   Position: ${unit.position ? `${unit.position.x}%, ${unit.position.y}%` : 'Unbekannt'}\n\n`;
    });
    
    return export;
}

function generateFullReportExport() {
    const activeCalls = dispatchCalls.filter(call => call.status !== 'closed');
    const availableUnits = patrolUnits.filter(unit => unit.status === 'available');
    
    let export = `LEITSTELLE VOLLSTÄNDIGER BERICHT\n`;
    export += `Erstellt: ${formatDateTime(new Date())}\n\n`;
    
    export += `STATISTIKEN:\n`;
    export += `- Gesamt Einsätze: ${dispatchCalls.length}\n`;
    export += `- Aktive Einsätze: ${activeCalls.length}\n`;
    export += `- Verfügbare Einheiten: ${availableUnits.length}\n`;
    export += `- Gesamt Einheiten: ${patrolUnits.length}\n\n`;
    
    export += `AKTIVE EINSÄTZE:\n`;
    if (activeCalls.length === 0) {
        export += `Keine aktiven Einsätze.\n\n`;
    } else {
        activeCalls.forEach((call, index) => {
            export += `${index + 1}. ${call.title} (${getPriorityLabel(call.priority)})\n`;
        });
        export += `\n`;
    }
    
    export += `FAHRZEUG-STATUS:\n`;
    patrolUnits.forEach((unit, index) => {
        export += `${index + 1}. ${unit.name} - ${getUnitStatusLabel(unit.status)}\n`;
    });
    
    return export;
}

function copyExportData() {
    const exportContent = document.getElementById('export-content');
    if (exportContent) {
        navigator.clipboard.writeText(exportContent.textContent).then(() => {
            showSuccess('Export in Zwischenablage kopiert!');
        }).catch(err => {
            console.error('[Leitstelle] Error copying to clipboard:', err);
            showError('Fehler beim Kopieren in die Zwischenablage');
        });
    }
}

function downloadExportData() {
    const exportContent = document.getElementById('export-content');
    const exportTitle = document.getElementById('export-modal-title').textContent;
    
    if (exportContent) {
        const blob = new Blob([exportContent.textContent], { type: 'text/plain' });
        const url = URL.createObjectURL(blob);
        const a = document.createElement('a');
        a.href = url;
        a.download = `${exportTitle.replace(/\s+/g, '_')}_${formatDateForFile(new Date())}.txt`;
        document.body.appendChild(a);
        a.click();
        document.body.removeChild(a);
        URL.revokeObjectURL(url);
        
        showSuccess('Export heruntergeladen!');
    }
}

// Utility functions
function getPriorityLabel(priority) {
    const labels = {
        'low': 'Niedrig',
        'normal': 'Normal',
        'high': 'Hoch',
        'emergency': 'Notfall'
    };
    return labels[priority] || priority;
}

function getStatusLabel(status) {
    const labels = {
        'open': 'Offen',
        'assigned': 'Zugewiesen',
        'in-progress': 'In Bearbeitung',
        'closed': 'Geschlossen'
    };
    return labels[status] || status;
}

function getUnitStatusLabel(status) {
    const labels = {
        'available': 'Verfügbar',
        'busy': 'Beschäftigt',
        'offline': 'Offline'
    };
    return labels[status] || status;
}

function getLocationName(location) {
    return mapLocations[location]?.name || location;
}

function formatDateTime(dateString) {
    const date = new Date(dateString);
    return date.toLocaleString('de-DE', {
        year: 'numeric',
        month: '2-digit',
        day: '2-digit',
        hour: '2-digit',
        minute: '2-digit'
    });
}

function formatTime(dateString) {
    const date = new Date(dateString);
    const now = new Date();
    const diff = now - date;
    const minutes = Math.floor(diff / 60000);
    
    if (minutes < 1) return 'Gerade eben';
    if (minutes < 60) return `${minutes}m`;
    
    const hours = Math.floor(minutes / 60);
    if (hours < 24) return `${hours}h`;
    
    return date.toLocaleDateString('de-DE');
}

function formatDateForFile(date) {
    return date.toISOString().slice(0, 19).replace(/:/g, '-');
}

function escapeHtml(text) {
    const div = document.createElement('div');
    div.textContent = text;
    return div.innerHTML;
}

function showModal(modalId) {
    const modal = document.getElementById(modalId);
    if (modal) {
        modal.style.display = 'flex';
        document.body.style.overflow = 'hidden';
    }
}

function hideModal(modalId) {
    const modal = document.getElementById(modalId);
    if (modal) {
        modal.style.display = 'none';
        document.body.style.overflow = 'auto';
    }
}

// NUI Callback Funktion
async function postToGame(endpoint, data) {
    try {
        const response = await fetch(`https://${GetParentResourceName()}/${endpoint}`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify(data)
        });
        
        if (!response.ok) {
            throw new Error('Server request failed');
        }
        
        const result = await response.json();
        return { success: result.success !== false, data: result };
    } catch (error) {
        console.error('[Leitstelle] postToGame error:', error);
        return { success: false, message: error.message };
    }
}

// Get the parent resource name
function GetParentResourceName() {
    if (window.GetParentResourceName) {
        return window.GetParentResourceName();
    }
    
    // Fallback für Entwicklung/Testing
    return 'DarkRoses_MDT';
}

function showSuccess(message) {
    console.log('[Leitstelle] Success:', message);
    // You could implement a toast notification here
}

function showError(message) {
    console.error('[Leitstelle] Error:', message);
    if (message.includes('Server nicht erreichbar') || message.includes('Berechtigung')) {
        alert('❌ ' + message);
    }
}

// Legacy function - kept for compatibility (now handled by window.addEventListener)
// Handle server events via message listener above

// Initialize when DOM is ready
if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initDispatchSystem);
} else {
    initDispatchSystem();
}

// Handle messages from parent window
window.addEventListener('message', function(event) {
    const data = event.data;
    
    if (!data || !data.type) return;
    
    console.log('[Leitstelle] Received event:', data.type);
    
    switch(data.type) {
        case 'dispatchCalls:loaded':
            console.log('[Leitstelle] Processing dispatchCalls:loaded');
            dispatchCalls = data.data || [];
            renderDispatchCalls();
            renderCallMarkers();
            updateStatistics();
            break;
            
        case 'dispatchCalls:created':
            console.log('[Leitstelle] Processing dispatchCalls:created');
            if (data.data) {
                const existingIndex = dispatchCalls.findIndex(c => c.id === data.data.id);
                if (existingIndex === -1) {
                    dispatchCalls.unshift(data.data);
                    renderDispatchCalls();
                    renderCallMarkers();
                    updateStatistics();
                    showSuccess('Neuer Einsatz erstellt!');
                }
            }
            break;
            
        case 'dispatchCalls:updated':
            console.log('[Leitstelle] Processing dispatchCalls:updated');
            if (data.data) {
                const updateIndex = dispatchCalls.findIndex(c => c.id === data.data.id);
                if (updateIndex !== -1) {
                    dispatchCalls[updateIndex] = data.data;
                    renderDispatchCalls();
                    renderCallMarkers();
                    updateStatistics();
                }
            }
            break;
            
        case 'dispatchCalls:closed':
            console.log('[Leitstelle] Processing dispatchCalls:closed');
            if (data.data && data.data.id) {
                dispatchCalls = dispatchCalls.filter(c => c.id !== data.data.id);
                renderDispatchCalls();
                renderCallMarkers();
                updateStatistics();
                showSuccess('Einsatz beendet');
            }
            break;
        
        case 'patrolUnits:loaded':
            console.log('[Leitstelle] Processing patrolUnits:loaded');
            patrolUnits = data.data || [];
            renderPatrolUnits();
            updateStatistics();
            break;
            
        case 'patrolUnits:created':
            console.log('[Leitstelle] Processing patrolUnits:created');
            if (data.data) {
                patrolUnits.push(data.data);
                renderPatrolUnits();
                updateStatistics();
                showSuccess('Streife erstellt!');
            }
            break;
            
        case 'patrolUnits:updated':
            console.log('[Leitstelle] Processing patrolUnits:updated');
            if (data.data) {
                // data.data ist ein Objekt mit allen Units
                const unitsArray = [];
                for (const id in data.data) {
                    if (data.data[id]) {
                        unitsArray.push(data.data[id]);
                    }
                }
                patrolUnits = unitsArray;
                renderPatrolUnits();
                updateStatistics();
            }
            break;
            
        case 'patrolUnits:deleted':
            console.log('[Leitstelle] Processing patrolUnits:deleted');
            if (data.data && data.data.id) {
                patrolUnits = patrolUnits.filter(u => u.id !== data.data.id);
                renderPatrolUnits();
                updateStatistics();
                showSuccess('Streife gelöscht');
            }
            break;
            
        case 'patrolUnits:joined':
            console.log('[Leitstelle] Processing patrolUnits:joined');
            if (data.data) {
                if (data.data.success) {
                    showSuccess('Streife beigetreten!');
                } else {
                    showError(data.data.message || 'Fehler beim Beitreten');
                }
            }
            break;
            
        case 'patrolUnits:left':
            console.log('[Leitstelle] Processing patrolUnits:left');
            if (data.data && data.data.success) {
                showSuccess('Streife verlassen');
            }
            break;
        
        case 'vehiclePositions:loaded':
            console.log('[Leitstelle] Processing vehiclePositions:loaded');
            vehiclePositions = data.data || [];
            renderVehicleMarkers();
            break;
            
        case 'vehiclePositions:updated':
            console.log('[Leitstelle] Processing vehiclePositions:updated');
            vehiclePositions = data.data || [];
            renderVehicleMarkers();
            break;
    }
});

console.log('[Leitstelle] Script loaded successfully');
