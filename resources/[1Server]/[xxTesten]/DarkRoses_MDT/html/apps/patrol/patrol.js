// Streifeneinteilung JavaScript
console.log('[Streifeneinteilung] Script loaded');

// Global variables
let currentView = 'patrol';
let patrolUnits = [];
let availableOfficers = [];
let currentUser = null;
let currentPatrol = null;
let isAdmin = false;

// Initialize when DOM is ready
function initPatrolSystem() {
    console.log('[Streifeneinteilung] Initializing...');
    
    // Setup event listeners
    setupEventListeners();
    
    // Load initial data
    loadPatrolData();
    
    console.log('[Streifeneinteilung] Initialization complete');
}

function setupEventListeners() {
    console.log('[Streifeneinteilung] Setting up event listeners...');
    
    // Navigation
    const backBtn = document.getElementById('back-to-police-home');
    if (backBtn) {
        backBtn.addEventListener('click', () => {
            window.parent.postMessage({ type: 'switchApp', app: 'police' }, '*');
        });
    }

    // Patrol actions
    const createPatrolBtn = document.getElementById('create-patrol');
    if (createPatrolBtn) {
        createPatrolBtn.addEventListener('click', showCreatePatrolModal);
    }

    const refreshPatrolsBtn = document.getElementById('refresh-patrols');
    if (refreshPatrolsBtn) {
        refreshPatrolsBtn.addEventListener('click', loadPatrolUnits);
    }

    // Modal controls
    const closeCreatePatrolModal = document.getElementById('close-create-patrol-modal');
    if (closeCreatePatrolModal) {
        closeCreatePatrolModal.addEventListener('click', () => hideModal('create-patrol-modal'));
    }

    const closeJoinPatrolModal = document.getElementById('close-join-patrol-modal');
    if (closeJoinPatrolModal) {
        closeJoinPatrolModal.addEventListener('click', () => hideModal('join-patrol-modal'));
    }

    const closePatrolDetailsModal = document.getElementById('close-patrol-details-modal');
    if (closePatrolDetailsModal) {
        closePatrolDetailsModal.addEventListener('click', () => hideModal('patrol-details-modal'));
    }

    const closeConfirmModal = document.getElementById('close-confirm-modal');
    if (closeConfirmModal) {
        closeConfirmModal.addEventListener('click', () => hideModal('confirm-modal'));
    }

    // Forms
    const createPatrolForm = document.getElementById('create-patrol-form');
    if (createPatrolForm) {
        createPatrolForm.addEventListener('submit', function(e) {
            e.preventDefault();
            createPatrolUnit();
        });
    }

    const joinPatrolForm = document.getElementById('join-patrol-form');
    if (joinPatrolForm) {
        joinPatrolForm.addEventListener('submit', function(e) {
            e.preventDefault();
            joinPatrolUnit();
        });
    }

    const cancelCreatePatrol = document.getElementById('cancel-create-patrol');
    if (cancelCreatePatrol) {
        cancelCreatePatrol.addEventListener('click', () => hideModal('create-patrol-modal'));
    }

    const cancelJoinPatrol = document.getElementById('cancel-join-patrol');
    if (cancelJoinPatrol) {
        cancelJoinPatrol.addEventListener('click', () => hideModal('join-patrol-modal'));
    }

    // Confirm actions
    const cancelConfirm = document.getElementById('cancel-confirm');
    if (cancelConfirm) {
        cancelConfirm.addEventListener('click', () => hideModal('confirm-modal'));
    }

    const confirmAction = document.getElementById('confirm-action');
    if (confirmAction) {
        confirmAction.addEventListener('click', executeConfirmedAction);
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

function loadPatrolData() {
    console.log('[Streifeneinteilung] Loading patrol data...');
    
    // Load patrol units
    loadPatrolUnits();
    
    // Load available officers
    loadAvailableOfficers();
    
    // Load current user data
    loadCurrentUser();
    
    // Update statistics
    updateStatistics();
}

async function loadPatrolUnits() {
    try {
        console.log('[Streifeneinteilung] Loading patrol units...');
        
        const response = await postToGame('patrolUnits:load', {});
        
        if (response && response.success) {
            patrolUnits = response.data || [];
            console.log('[Streifeneinteilung] Loaded', patrolUnits.length, 'patrol units');
            renderPatrolUnits();
            updateStatistics();
        } else {
            throw new Error(response?.message || 'Fehler beim Laden der Streifeneinheiten');
        }
    } catch (error) {
        console.error('[Streifeneinteilung] Error loading patrol units:', error);
        showError('Fehler beim Laden der Streifeneinheiten: ' + error.message);
        renderPatrolUnits(); // Show empty state
    }
}

async function loadAvailableOfficers() {
    try {
        console.log('[Streifeneinteilung] Loading available officers...');
        
        const response = await postToGame('patrolOfficers:load', {});
        
        if (response && response.success) {
            availableOfficers = response.data || [];
            console.log('[Streifeneinteilung] Loaded', availableOfficers.length, 'available officers');
            renderAvailableOfficers();
        } else {
            throw new Error(response?.message || 'Fehler beim Laden der verfügbaren Beamten');
        }
    } catch (error) {
        console.error('[Streifeneinteilung] Error loading available officers:', error);
        showError('Fehler beim Laden der verfügbaren Beamten: ' + error.message);
        renderAvailableOfficers(); // Show empty state
    }
}

async function loadCurrentUser() {
    try {
        console.log('[Streifeneinteilung] Loading current user...');
        
        const response = await postToGame('patrolUser:load', {});
        
        if (response && response.success) {
            currentUser = response.data;
            isAdmin = currentUser?.role === 'admin';
            console.log('[Streifeneinteilung] Current user:', currentUser?.username, 'Admin:', isAdmin);
            
            // Show/hide admin controls
            updateAdminControls();
            
            // Update user status
            updateUserStatus();
        }
    } catch (error) {
        console.error('[Streifeneinteilung] Error loading current user:', error);
    }
}

function renderPatrolUnits() {
    const patrolsGrid = document.getElementById('patrols-grid');
    if (!patrolsGrid) return;
    
    if (!patrolUnits || patrolUnits.length === 0) {
        patrolsGrid.innerHTML = `
            <div class="empty-state">
                <div class="empty-state-icon">🚔</div>
                <h3>Keine aktiven Streifen</h3>
                <p>Erstellen Sie eine neue Streife oder warten Sie auf Einteilungen</p>
            </div>
        `;
        return;
    }

    patrolsGrid.innerHTML = patrolUnits.map(patrol => `
        <div class="patrol-card" data-patrol-id="${patrol.id}">
            <div class="patrol-card-header">
                <h4 class="patrol-card-name">${escapeHtml(patrol.name)}</h4>
                <span class="patrol-status-badge ${patrol.status}">${getStatusLabel(patrol.status)}</span>
            </div>
            
            <div class="patrol-card-info">
                <div class="patrol-info-item">
                    <span class="patrol-info-label">Fahrzeug:</span>
                    <span class="patrol-info-value">${getVehicleName(patrol.vehicle)}</span>
                </div>
                <div class="patrol-info-item">
                    <span class="patrol-info-label">Bereich:</span>
                    <span class="patrol-info-value">${getAreaName(patrol.area)}</span>
                </div>
                <div class="patrol-info-item">
                    <span class="patrol-info-label">Schicht:</span>
                    <span class="patrol-info-value">${getShiftName(patrol.shift)}</span>
                </div>
                <div class="patrol-info-item">
                    <span class="patrol-info-label">Mitglieder:</span>
                    <span class="patrol-info-value">${patrol.members.length}/${patrol.maxMembers}</span>
                </div>
            </div>
            
            <div class="patrol-card-members">
                <h5 class="patrol-members-title">Streifenmitglieder:</h5>
                <div class="patrol-members-list">
                    ${patrol.members.length > 0 ? patrol.members.map(member => `
                        <div class="patrol-member">
                            <span class="patrol-member-role ${member.role}">${getRoleLabel(member.role)}</span>
                            <span class="patrol-member-name">${escapeHtml(member.name)}</span>
                            <span class="patrol-member-status ${member.status}"></span>
                        </div>
                    `).join('') : '<div class="patrol-member"><span class="patrol-member-name" style="color: #888;">Keine Mitglieder</span></div>'}
                </div>
            </div>
            
            <div class="patrol-card-actions">
                ${getPatrolActionButtons(patrol)}
            </div>
        </div>
    `).join('');

    // Add click listeners to patrol cards
    document.querySelectorAll('.patrol-card').forEach(card => {
        card.addEventListener('click', function(e) {
            // Don't trigger if clicking on action buttons
            if (e.target.closest('.patrol-card-actions')) return;
            
            const patrolId = this.dataset.patrolId;
            viewPatrolDetails(patrolId);
        });
    });

    // Add click listeners to action buttons
    document.querySelectorAll('.patrol-action-btn').forEach(btn => {
        btn.addEventListener('click', function(e) {
            e.stopPropagation();
            const action = this.dataset.action;
            const patrolId = this.dataset.patrolId;
            
            if (action === 'join') {
                showJoinPatrolModal(patrolId);
            } else if (action === 'leave') {
                showConfirmModal(
                    'Streife verlassen',
                    'Sind Sie sicher, dass Sie diese Streife verlassen möchten?',
                    () => leavePatrolUnit(patrolId)
                );
            } else if (action === 'manage') {
                viewPatrolDetails(patrolId);
            }
        });
    });
}

function renderAvailableOfficers() {
    const officersList = document.getElementById('officers-list');
    if (!officersList) return;
    
    if (!availableOfficers || availableOfficers.length === 0) {
        officersList.innerHTML = `
            <div class="empty-state">
                <div class="empty-state-icon">👥</div>
                <h3>Keine verfügbaren Beamten</h3>
                <p>Alle Beamten sind bereits eingeteilt</p>
            </div>
        `;
        return;
    }

    officersList.innerHTML = availableOfficers.map(officer => `
        <div class="officer-item">
            <div class="officer-status-indicator ${officer.status}"></div>
            <div class="officer-info">
                <h4 class="officer-name">${escapeHtml(officer.name)}</h4>
                <p class="officer-rank">${escapeHtml(officer.rank || 'Beamter')}</p>
            </div>
        </div>
    `).join('');
}

function renderMyPatrol() {
    const myPatrolContent = document.getElementById('my-patrol-content');
    if (!myPatrolContent) return;
    
    // Find current user's patrol
    const userPatrol = patrolUnits.find(patrol => 
        patrol.members.some(member => member.id === currentUser?.id)
    );
    
    if (!userPatrol) {
        myPatrolContent.innerHTML = `
            <div class="no-patrol">
                <div class="no-patrol-icon">🚔</div>
                <h4>Keine aktive Streife</h4>
                <p>Sie sind keiner Streife zugeteilt</p>
            </div>
        `;
        return;
    }
    
    const userMember = userPatrol.members.find(member => member.id === currentUser?.id);
    
    myPatrolContent.innerHTML = `
        <div class="patrol-info">
            <div class="patrol-info-item">
                <span class="patrol-info-label">Streife:</span>
                <span class="patrol-info-value">${escapeHtml(userPatrol.name)}</span>
            </div>
            <div class="patrol-info-item">
                <span class="patrol-info-label">Rolle:</span>
                <span class="patrol-info-value">${getRoleLabel(userMember.role)}</span>
            </div>
            <div class="patrol-info-item">
                <span class="patrol-info-label">Status:</span>
                <span class="patrol-info-value">${getStatusLabel(userMember.status)}</span>
            </div>
            <div class="patrol-info-item">
                <span class="patrol-info-label">Bereich:</span>
                <span class="patrol-info-value">${getAreaName(userPatrol.area)}</span>
            </div>
        </div>
        
        <div class="patrol-actions">
            <button class="patrol-action-btn leave" data-patrol-id="${userPatrol.id}" data-action="leave">
                Streife verlassen
            </button>
        </div>
    `;
}

function updateAdminControls() {
    const createPatrolBtn = document.getElementById('create-patrol');
    if (createPatrolBtn) {
        createPatrolBtn.style.display = isAdmin ? 'flex' : 'none';
    }
}

function updateUserStatus() {
    const statusElement = document.getElementById('current-user-status');
    if (!statusElement || !currentUser) return;
    
    // Find current user's patrol
    const userPatrol = patrolUnits.find(patrol => 
        patrol.members.some(member => member.id === currentUser.id)
    );
    
    if (userPatrol) {
        const userMember = userPatrol.members.find(member => member.id === currentUser.id);
        statusElement.textContent = `${userPatrol.name} - ${getStatusLabel(userMember.status)}`;
    } else {
        statusElement.textContent = 'Verfügbar';
    }
}

function updateStatistics() {
    const totalPatrols = patrolUnits.length;
    const availableOfficers = patrolUnits.reduce((count, patrol) => 
        count + patrol.members.filter(member => member.status === 'available').length, 0
    );
    const busyOfficers = patrolUnits.reduce((count, patrol) => 
        count + patrol.members.filter(member => member.status === 'busy').length, 0
    );
    
    // Calculate patrol efficiency (percentage of available officers)
    const totalOfficers = availableOfficers + busyOfficers;
    const patrolEfficiency = totalOfficers > 0 ? Math.round((availableOfficers / totalOfficers) * 100) : 0;
    
    const totalPatrolsEl = document.getElementById('total-patrols');
    const availableOfficersEl = document.getElementById('available-officers');
    const busyOfficersEl = document.getElementById('busy-officers');
    const patrolEfficiencyEl = document.getElementById('patrol-efficiency');
    
    if (totalPatrolsEl) totalPatrolsEl.textContent = totalPatrols;
    if (availableOfficersEl) availableOfficersEl.textContent = availableOfficers;
    if (busyOfficersEl) busyOfficersEl.textContent = busyOfficers;
    if (patrolEfficiencyEl) patrolEfficiencyEl.textContent = patrolEfficiency + '%';
}

function showCreatePatrolModal() {
    document.getElementById('create-patrol-form').reset();
    showModal('create-patrol-modal');
}

async function createPatrolUnit() {
    try {
        const formData = {
            name: document.getElementById('patrol-name').value.trim(),
            vehicle: document.getElementById('patrol-vehicle').value,
            area: document.getElementById('patrol-area').value,
            shift: document.getElementById('patrol-shift').value,
            description: document.getElementById('patrol-description').value.trim()
        };

        if (!formData.name || !formData.vehicle || !formData.area || !formData.shift) {
            showError('Bitte füllen Sie alle Pflichtfelder aus.');
            return;
        }

        const response = await postToGame('patrolUnits:create', formData);
        
        if (response && response.success) {
            hideModal('create-patrol-modal');
            showSuccess('Streife erfolgreich erstellt!');
            // Patrol will be updated via server event
        } else {
            throw new Error(response?.message || 'Fehler beim Erstellen der Streife');
        }
    } catch (error) {
        console.error('[Streifeneinteilung] Error creating patrol unit:', error);
        showError('Fehler beim Erstellen der Streife: ' + error.message);
    }
}

function showJoinPatrolModal(patrolId) {
    const patrol = patrolUnits.find(p => p.id === patrolId);
    if (!patrol) return;

    currentPatrol = patrol;
    
    document.getElementById('join-patrol-title').textContent = `Streife "${patrol.name}" beitreten`;
    
    const patrolInfo = document.getElementById('join-patrol-info');
    patrolInfo.innerHTML = `
        <div class="patrol-info-item">
            <span class="patrol-info-label">Fahrzeug:</span>
            <span class="patrol-info-value">${getVehicleName(patrol.vehicle)}</span>
        </div>
        <div class="patrol-info-item">
            <span class="patrol-info-label">Bereich:</span>
            <span class="patrol-info-value">${getAreaName(patrol.area)}</span>
        </div>
        <div class="patrol-info-item">
            <span class="patrol-info-label">Schicht:</span>
            <span class="patrol-info-value">${getShiftName(patrol.shift)}</span>
        </div>
        <div class="patrol-info-item">
            <span class="patrol-info-label">Verfügbare Plätze:</span>
            <span class="patrol-info-value">${patrol.maxMembers - patrol.members.length}</span>
        </div>
    `;

    // Reset form
    document.getElementById('join-patrol-form').reset();
    document.getElementById('join-status').value = 'available';
    
    showModal('join-patrol-modal');
}

async function joinPatrolUnit() {
    if (!currentPatrol || !currentUser) return;
    
    try {
        const formData = {
            patrolId: currentPatrol.id,
            role: document.getElementById('join-role').value,
            status: document.getElementById('join-status').value
        };

        if (!formData.role || !formData.status) {
            showError('Bitte füllen Sie alle Felder aus.');
            return;
        }

        const response = await postToGame('patrolUnits:join', formData);
        
        if (response && response.success) {
            hideModal('join-patrol-modal');
            showSuccess('Erfolgreich der Streife beigetreten!');
            // Patrol will be updated via server event
        } else {
            throw new Error(response?.message || 'Fehler beim Beitreten zur Streife');
        }
    } catch (error) {
        console.error('[Streifeneinteilung] Error joining patrol unit:', error);
        showError('Fehler beim Beitreten zur Streife: ' + error.message);
    }
}

async function leavePatrolUnit(patrolId) {
    try {
        const response = await postToGame('patrolUnits:leave', { patrolId });
        
        if (response && response.success) {
            showSuccess('Streife erfolgreich verlassen!');
            // Patrol will be updated via server event
        } else {
            throw new Error(response?.message || 'Fehler beim Verlassen der Streife');
        }
    } catch (error) {
        console.error('[Streifeneinteilung] Error leaving patrol unit:', error);
        showError('Fehler beim Verlassen der Streife: ' + error.message);
    }
}

function viewPatrolDetails(patrolId) {
    const patrol = patrolUnits.find(p => p.id === patrolId);
    if (!patrol) return;

    currentPatrol = patrol;
    
    document.getElementById('patrol-details-title').textContent = `Streife "${patrol.name}"`;
    
    const patrolDetails = document.getElementById('patrol-details');
    patrolDetails.innerHTML = `
        <div class="patrol-detail-item">
            <span class="patrol-detail-label">Status:</span>
            <span class="patrol-detail-value">${getStatusLabel(patrol.status)}</span>
        </div>
        <div class="patrol-detail-item">
            <span class="patrol-detail-label">Fahrzeug:</span>
            <span class="patrol-detail-value">${getVehicleName(patrol.vehicle)}</span>
        </div>
        <div class="patrol-detail-item">
            <span class="patrol-detail-label">Bereich:</span>
            <span class="patrol-detail-value">${getAreaName(patrol.area)}</span>
        </div>
        <div class="patrol-detail-item">
            <span class="patrol-detail-label">Schicht:</span>
            <span class="patrol-detail-value">${getShiftName(patrol.shift)}</span>
        </div>
        <div class="patrol-detail-item">
            <span class="patrol-detail-label">Mitglieder:</span>
            <span class="patrol-detail-value">${patrol.members.length}/${patrol.maxMembers}</span>
        </div>
        <div class="patrol-detail-item">
            <span class="patrol-detail-label">Erstellt:</span>
            <span class="patrol-detail-value">${formatDateTime(patrol.createdAt)}</span>
        </div>
        ${patrol.description ? `
        <div class="patrol-detail-item">
            <span class="patrol-detail-label">Beschreibung:</span>
            <span class="patrol-detail-value">${escapeHtml(patrol.description)}</span>
        </div>
        ` : ''}
    `;

    // Show appropriate actions
    const patrolActions = document.getElementById('patrol-actions');
    if (isAdmin) {
        patrolActions.innerHTML = `
            <button class="btn danger" onclick="deletePatrolUnit('${patrol.id}')">Streife löschen</button>
            <button class="btn secondary" onclick="editPatrolUnit('${patrol.id}')">Bearbeiten</button>
        `;
    } else {
        const isMember = patrol.members.some(member => member.id === currentUser?.id);
        if (isMember) {
            patrolActions.innerHTML = `
                <button class="btn danger" onclick="leavePatrolUnit('${patrol.id}')">Streife verlassen</button>
            `;
        } else {
            patrolActions.innerHTML = `
                <button class="btn primary" onclick="showJoinPatrolModal('${patrol.id}')">Beitreten</button>
            `;
        }
    }

    showModal('patrol-details-modal');
}

function showConfirmModal(title, text, action) {
    document.getElementById('confirm-title').textContent = title;
    document.getElementById('confirm-text').textContent = text;
    
    // Store the action to execute
    window.confirmAction = action;
    
    showModal('confirm-modal');
}

function executeConfirmedAction() {
    if (window.confirmAction) {
        window.confirmAction();
        window.confirmAction = null;
    }
    hideModal('confirm-modal');
}

// Utility functions
function getPatrolActionButtons(patrol) {
    const isMember = patrol.members.some(member => member.id === currentUser?.id);
    const hasSpace = patrol.members.length < patrol.maxMembers;
    const canJoin = !isMember && hasSpace && patrol.status === 'active';
    
    if (isMember) {
        return `<button class="patrol-action-btn leave" data-patrol-id="${patrol.id}" data-action="leave">Verlassen</button>`;
    } else if (canJoin) {
        return `<button class="patrol-action-btn join" data-patrol-id="${patrol.id}" data-action="join">Beitreten</button>`;
    } else if (isAdmin) {
        return `<button class="patrol-action-btn manage" data-patrol-id="${patrol.id}" data-action="manage">Verwalten</button>`;
    } else {
        return `<button class="patrol-action-btn" disabled>Voll</button>`;
    }
}

function getStatusLabel(status) {
    const labels = {
        'active': 'Aktiv',
        'full': 'Voll',
        'inactive': 'Inaktiv'
    };
    return labels[status] || status;
}

function getRoleLabel(role) {
    const labels = {
        'driver': 'Fahrer',
        'passenger': 'Beifahrer',
        'leader': 'Führer'
    };
    return labels[role] || role;
}

function getVehicleName(vehicle) {
    const vehicles = {
        'police': 'Polizeiwagen',
        'police2': 'Polizeiwagen 2',
        'police3': 'Polizeiwagen 3',
        'police4': 'Polizeiwagen 4',
        'polmav': 'Polizei-Hubschrauber',
        'policeb': 'Polizei-Motorrad'
    };
    return vehicles[vehicle] || vehicle;
}

function getAreaName(area) {
    const areas = {
        'downtown': 'Downtown',
        'vinewood': 'Vinewood',
        'sandy-shores': 'Sandy Shores',
        'paleto-bay': 'Paleto Bay',
        'airport': 'Flughafen',
        'citywide': 'Stadtweit'
    };
    return areas[area] || area;
}

function getShiftName(shift) {
    const shifts = {
        'morning': 'Frühschicht',
        'afternoon': 'Spätschicht',
        'night': 'Nachtschicht',
        'flexible': 'Flexibel'
    };
    return shifts[shift] || shift;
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

async function postToGame(endpoint, data) {
    return new Promise((resolve, reject) => {
        const messageId = 'patrol_' + Date.now() + '_' + Math.random().toString(36).substr(2, 9);
        
        const responseHandler = (event) => {
            if (event.data && event.data.type === 'patrolResponse' && event.data.messageId === messageId) {
                window.removeEventListener('message', responseHandler);
                if (event.data.success) {
                    resolve(event.data.data);
                } else {
                    reject(new Error(event.data.message || 'Unknown error'));
                }
            }
        };
        
        window.addEventListener('message', responseHandler);
        
        window.parent.postMessage({
            type: 'patrolRequest',
            messageId: messageId,
            endpoint: endpoint,
            data: data
        }, '*');
        
        setTimeout(() => {
            window.removeEventListener('message', responseHandler);
            reject(new Error('Request timeout - Server nicht erreichbar'));
        }, 5000);
    });
}

function showSuccess(message) {
    console.log('[Streifeneinteilung] Success:', message);
    // You could implement a toast notification here
}

function showError(message) {
    console.error('[Streifeneinteilung] Error:', message);
    if (message.includes('Server nicht erreichbar') || message.includes('Berechtigung')) {
        alert('❌ ' + message);
    }
}

// Handle server events
function handleServerEvent(eventType, data) {
    console.log('[Streifeneinteilung] handleServerEvent called:', eventType, data);
    switch (eventType) {
        case 'patrolUnits:loaded':
            patrolUnits = data || [];
            renderPatrolUnits();
            renderMyPatrol();
            updateStatistics();
            break;
        case 'patrolUnits:created':
            const existingPatrol = patrolUnits.find(p => p.id === data.id);
            if (!existingPatrol) {
                patrolUnits.unshift(data);
                renderPatrolUnits();
                updateStatistics();
            }
            break;
        case 'patrolUnits:updated':
            const updateIndex = patrolUnits.findIndex(p => p.id === data.id);
            if (updateIndex !== -1) {
                patrolUnits[updateIndex] = data;
                renderPatrolUnits();
                renderMyPatrol();
                updateStatistics();
            }
            break;
        case 'patrolUnits:deleted':
            patrolUnits = patrolUnits.filter(p => p.id !== data.id);
            renderPatrolUnits();
            renderMyPatrol();
            updateStatistics();
            break;
        case 'patrolUnits:joined':
        case 'patrolUnits:left':
            // Refresh all data when someone joins/leaves
            loadPatrolData();
            break;
        case 'patrolOfficers:updated':
            availableOfficers = data || [];
            renderAvailableOfficers();
            break;
        case 'patrolUnits:error':
            console.error('[Streifeneinteilung] Error:', data.message);
            showError(data.message);
            break;
    }
}

// Initialize when DOM is ready
if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initPatrolSystem);
} else {
    initPatrolSystem();
}

// Handle messages from parent window
window.addEventListener('message', function(event) {
    const data = event.data;
    
    switch(data.type) {
        case 'patrolUnits:loaded':
        case 'patrolUnits:created':
        case 'patrolUnits:updated':
        case 'patrolUnits:deleted':
        case 'patrolUnits:joined':
        case 'patrolUnits:left':
        case 'patrolOfficers:updated':
            handleServerEvent(data.type, data.data);
            break;
            
        case 'patrolResponse':
            // Handle responses from parent
            break;
    }
});

console.log('[Streifeneinteilung] Script loaded successfully');
