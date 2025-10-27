// Leitstelle/Dispatch JavaScript - Ohne Karte
console.log('[Leitstelle] Script loaded');

// Global variables
let dispatchCalls = [];
let patrolUnits = [];
let currentCall = null;

// Initialize when DOM is ready
function initDispatchSystem() {
    console.log('[Leitstelle] Initializing...');
    
    // Setup event listeners
    setupEventListeners();
    
    // Load initial data
    loadDispatchData();
    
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

    const closeAssignModal = document.getElementById('close-assign-modal');
    if (closeAssignModal) {
        closeAssignModal.addEventListener('click', () => hideModal('assign-unit-modal'));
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

    // Call actions
    const assignUnitBtn = document.getElementById('assign-unit-btn');
    if (assignUnitBtn) {
        assignUnitBtn.addEventListener('click', showAssignUnitModal);
    }

    const closeCallBtn = document.getElementById('close-call-btn');
    if (closeCallBtn) {
        closeCallBtn.addEventListener('click', closeDispatchCall);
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

function loadDispatchData() {
    console.log('[Leitstelle] Loading dispatch data...');
    
    // Load calls
    loadDispatchCalls();
    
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
            throw new Error(response?.message || 'Fehler beim Laden der Streifen');
        }
    } catch (error) {
        console.error('[Leitstelle] Error loading patrol units:', error);
        showError('Fehler beim Laden der Streifen: ' + error.message);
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
                <span class="call-location">📍 ${escapeHtml(call.location)}</span>
                <span class="call-time">${formatTime(call.createdAt)}</span>
            </div>
            ${call.assignedUnit ? `<div class="call-assigned">👮 Zugewiesen: ${escapeHtml(call.assignedUnit)}</div>` : ''}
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

function renderPatrolUnits() {
    const patrolUnitsList = document.getElementById('patrol-units-list');
    if (!patrolUnitsList) return;
    
    // Filter nur verfügbare Streifen
    const availableUnits = patrolUnits.filter(unit => 
        unit.status === 'available' && 
        (!unit.members || unit.members.length < (unit.maxMembers || 2))
    );
    
    if (!availableUnits || availableUnits.length === 0) {
        patrolUnitsList.innerHTML = `
            <div class="empty-state">
                <div class="empty-state-icon">👮</div>
                <h3>Keine verfügbaren Streifen</h3>
                <p>Alle Streifen sind momentan beschäftigt</p>
            </div>
        `;
        return;
    }

    patrolUnitsList.innerHTML = availableUnits.map(unit => `
        <div class="patrol-unit-item" data-unit-id="${unit.id}">
            <div class="patrol-unit-header">
                <h4 class="patrol-unit-name">${escapeHtml(unit.name)}</h4>
                <span class="patrol-unit-members">${unit.members ? unit.members.length : 0}/${unit.maxMembers || 2}</span>
            </div>
            <div class="patrol-unit-info">
                <div class="patrol-unit-detail">🚗 ${escapeHtml(unit.vehicle || 'N/A')}</div>
                <div class="patrol-unit-detail">📍 ${escapeHtml(unit.area || 'N/A')}</div>
                <div class="patrol-unit-detail">🕐 ${escapeHtml(unit.shift || 'N/A')}</div>
            </div>
            ${unit.members && unit.members.length > 0 ? `
                <div class="patrol-unit-members-list">
                    👥 Mitglieder: ${unit.members.map(m => m.name).join(', ')}
                </div>
            ` : ''}
        </div>
    `).join('');
}

function updateStatistics() {
    const totalCalls = dispatchCalls.length;
    const activeCalls = dispatchCalls.filter(call => call.status !== 'closed').length;
    const availableUnits = patrolUnits.filter(unit => 
        unit.status === 'available' && 
        (!unit.members || unit.members.length < (unit.maxMembers || 2))
    ).length;
    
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
    document.getElementById('create-call-form').reset();
    document.getElementById('call-priority').value = 'normal';
    showModal('create-call-modal');
}

async function createDispatchCall() {
    try {
        const formData = {
            title: document.getElementById('call-title').value.trim(),
            description: document.getElementById('call-description').value.trim(),
            location: document.getElementById('call-location').value.trim(),
            priority: document.getElementById('call-priority').value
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
            <span class="call-detail-value">${escapeHtml(call.location)}</span>
        </div>
        <div class="call-detail-item">
            <span class="call-detail-label">Zugewiesene Streife:</span>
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

function showAssignUnitModal() {
    if (!currentCall) return;
    
    const availableUnits = patrolUnits.filter(unit => 
        unit.status === 'available' && 
        (!unit.members || unit.members.length < (unit.maxMembers || 2))
    );
    
    if (availableUnits.length === 0) {
        showError('Keine verfügbaren Streifen!');
        return;
    }
    
    const availableUnitsEl = document.getElementById('available-units');
    if (availableUnitsEl) {
        availableUnitsEl.innerHTML = availableUnits.map(unit => `
            <div class="unit-option" data-unit-id="${unit.id}">
                <div class="unit-option-header">
                    <h4>${escapeHtml(unit.name)}</h4>
                    <span class="unit-option-members">${unit.members ? unit.members.length : 0}/${unit.maxMembers || 2}</span>
                </div>
                <div class="unit-option-info">
                    <span>🚗 ${escapeHtml(unit.vehicle || 'N/A')}</span>
                    <span>📍 ${escapeHtml(unit.area || 'N/A')}</span>
                </div>
            </div>
        `).join('');
        
        // Add click listeners
        document.querySelectorAll('.unit-option').forEach(item => {
            item.addEventListener('click', function() {
                const unitId = this.dataset.unitId;
                assignUnitToCall(unitId);
            });
        });
    }
    
    showModal('assign-unit-modal');
}

async function assignUnitToCall(unitId) {
    if (!currentCall) return;
    
    try {
        const unit = patrolUnits.find(u => u.id === unitId);
        if (!unit) {
            showError('Streife nicht gefunden');
            return;
        }
        
        // Update call with assigned unit
        const response = await postToGame('dispatchCalls:update', {
            id: currentCall.id,
            assignedUnit: unit.name
        });
        
        if (response && response.success) {
            hideModal('assign-unit-modal');
            hideModal('call-details-modal');
            showSuccess('Streife erfolgreich zugewiesen! Streifen werden benachrichtigt.');
            
            // Trigger server event to notify the patrol unit
            TriggerServerEvent('dispatch:notifyUnit', {
                unitId: unitId,
                callId: currentCall.id,
                title: currentCall.title,
                description: currentCall.description,
                location: currentCall.location,
                priority: currentCall.priority
            });
        } else {
            throw new Error(response?.message || 'Fehler beim Zuweisen');
        }
    } catch (error) {
        console.error('[Leitstelle] Error assigning unit:', error);
        showError('Fehler beim Zuweisen der Streife: ' + error.message);
    }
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
    return new Promise((resolve, reject) => {
        fetch(`https://${GetParentResourceName()}/${endpoint}`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify(data)
        })
        .then(response => response.json())
        .then(data => {
            resolve({ success: true, data });
        })
        .catch(error => {
            console.error('[Leitstelle] postToGame error:', error);
            reject(error);
        });
    });
}

function GetParentResourceName() {
    if (window.GetParentResourceName) {
        return window.GetParentResourceName();
    }
    return 'DarkRoses_MDT';
}

function showSuccess(message) {
    console.log('[Leitstelle] Success:', message);
    alert('✅ ' + message);
}

function showError(message) {
    console.error('[Leitstelle] Error:', message);
    alert('❌ ' + message);
}

function TriggerServerEvent(eventName, data) {
    fetch(`https://${GetParentResourceName()}/triggerEvent`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({ event: eventName, data: data })
    });
}

// Handle messages from parent window
window.addEventListener('message', function(event) {
    const data = event.data;
    
    if (!data || !data.type) return;
    
    console.log('[Leitstelle] Received event:', data.type);
    
    switch(data.type) {
        case 'dispatchCalls:loaded':
            dispatchCalls = data.data || [];
            renderDispatchCalls();
            updateStatistics();
            break;
            
        case 'dispatchCalls:created':
            if (data.data) {
                const existingIndex = dispatchCalls.findIndex(c => c.id === data.data.id);
                if (existingIndex === -1) {
                    dispatchCalls.unshift(data.data);
                    renderDispatchCalls();
                    updateStatistics();
                    showSuccess('Neuer Einsatz erstellt!');
                }
            }
            break;
            
        case 'dispatchCalls:updated':
            if (data.data) {
                const updateIndex = dispatchCalls.findIndex(c => c.id === data.data.id);
                if (updateIndex !== -1) {
                    dispatchCalls[updateIndex] = data.data;
                    renderDispatchCalls();
                    updateStatistics();
                }
            }
            break;
            
        case 'dispatchCalls:closed':
            if (data.data && data.data.id) {
                dispatchCalls = dispatchCalls.filter(c => c.id !== data.data.id);
                renderDispatchCalls();
                updateStatistics();
                showSuccess('Einsatz beendet');
            }
            break;
        
        case 'patrolUnits:loaded':
            patrolUnits = data.data || [];
            renderPatrolUnits();
            updateStatistics();
            break;
            
        case 'patrolUnits:updated':
            if (data.data) {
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
    }
});

// Initialize when DOM is ready
if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initDispatchSystem);
} else {
    initDispatchSystem();
}

console.log('[Leitstelle] Script loaded successfully');

