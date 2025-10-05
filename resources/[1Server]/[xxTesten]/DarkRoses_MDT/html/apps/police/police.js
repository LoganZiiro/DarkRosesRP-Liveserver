// Polizeisystem JavaScript - Simplified Version
console.log('[Polizeisystem] Script loaded');

// Global variables
let currentView = 'home';
let notes = [];
let currentNote = null;
let isDarkMode = true;

// Initialize when DOM is ready
function initPoliceSystem() {
    console.log('[Polizeisystem] Initializing...');
    
    // Setup event listeners
    setupEventListeners();
    
    // Setup theme listener
    setupThemeListener();
    
    console.log('[Polizeisystem] Initialization complete');
}

function setupEventListeners() {
    console.log('[Polizeisystem] Setting up event listeners...');
    
    // Polizei App Cards
    const appCards = document.querySelectorAll('.police-app-card');
    console.log('[Polizeisystem] Found', appCards.length, 'app cards');
    
    appCards.forEach(card => {
        card.addEventListener('click', function(e) {
            const app = this.dataset.app;
            console.log('[Polizeisystem] App clicked:', app);
            openApp(app);
        });
    });

    // Notizen App Buttons
    const createBtn = document.getElementById('create-note-btn');
    if (createBtn) {
        createBtn.addEventListener('click', showCreateNoteModal);
    }

    const refreshBtn = document.getElementById('refresh-notes-btn');
    if (refreshBtn) {
        refreshBtn.addEventListener('click', loadNotes);
    }

    const backBtn = document.getElementById('back-to-police-home');
    if (backBtn) {
        backBtn.addEventListener('click', showPoliceHome);
    }

    // Modal Controls
    const closeModal = document.getElementById('close-modal');
    if (closeModal) {
        closeModal.addEventListener('click', () => hideModal('note-modal'));
    }

    const closeViewModal = document.getElementById('close-view-modal');
    if (closeViewModal) {
        closeViewModal.addEventListener('click', () => hideModal('view-note-modal'));
    }

    const cancelNote = document.getElementById('cancel-note');
    if (cancelNote) {
        cancelNote.addEventListener('click', () => hideModal('note-modal'));
    }

    // Note Form
    const noteForm = document.getElementById('note-form');
    if (noteForm) {
        noteForm.addEventListener('submit', function(e) {
            e.preventDefault();
            saveNote();
        });
    }

    // Character Counter
    const noteContent = document.getElementById('note-content');
    if (noteContent) {
        noteContent.addEventListener('input', function(e) {
            updateCharCounter(e.target.value.length);
        });
    }

    // Note Actions
    const editBtn = document.getElementById('edit-note-btn');
    if (editBtn) {
        editBtn.addEventListener('click', editNote);
    }

    const deleteBtn = document.getElementById('delete-note-btn');
    if (deleteBtn) {
        deleteBtn.addEventListener('click', showDeleteConfirmation);
    }

    // Confirm Delete Modal
    const closeConfirmModal = document.getElementById('close-confirm-modal');
    if (closeConfirmModal) {
        closeConfirmModal.addEventListener('click', () => hideModal('confirm-delete-modal'));
    }

    const cancelDeleteBtn = document.getElementById('cancel-delete-btn');
    if (cancelDeleteBtn) {
        cancelDeleteBtn.addEventListener('click', () => hideModal('confirm-delete-modal'));
    }

    const confirmDeleteBtn = document.getElementById('confirm-delete-btn');
    if (confirmDeleteBtn) {
        confirmDeleteBtn.addEventListener('click', confirmDeleteNote);
    }

    // Modal Click Outside
    document.querySelectorAll('.modal').forEach(modal => {
        modal.addEventListener('click', function(e) {
            if (e.target === modal) {
                // Schließe Modal beim Klick außerhalb, außer Bestätigungs-Modal
                if (modal.id !== 'confirm-delete-modal') {
                    hideModal(modal.id);
                }
            }
        });
    });
}

function setupThemeListener() {
    // Listen for theme changes from parent
    window.addEventListener('message', function(event) {
        const data = event.data;
        if (data.type === 'themeChange') {
            isDarkMode = data.darkMode;
            updateTheme();
        }
    });
}

function updateTheme() {
    const body = document.body;
    if (isDarkMode) {
        body.classList.add('dark-mode');
        body.classList.remove('light-mode');
    } else {
        body.classList.add('light-mode');
        body.classList.remove('dark-mode');
    }
}

function openApp(appName) {
    console.log('[Polizeisystem] Opening app:', appName);
    switch (appName) {
        case 'notes':
            console.log('[Polizeisystem] Opening notes app...');
            showNotesApp();
            break;
        case 'dispatch':
            console.log('[Polizeisystem] Opening dispatch app...');
            window.parent.postMessage({ type: 'switchApp', app: 'dispatch' }, '*');
            break;
        case 'patrol':
            console.log('[Polizeisystem] Opening patrol app...');
            window.parent.postMessage({ type: 'switchApp', app: 'patrol' }, '*');
            break;
        case 'reports':
        case 'wanted':
        case 'vehicles':
        case 'database':
            console.log('[Polizeisystem] App coming soon:', appName);
            showComingSoon(appName);
            break;
        default:
            console.warn('[Polizeisystem] Unknown app:', appName);
    }
}

function showPoliceHome() {
    currentView = 'home';
    const homeElement = document.getElementById('police-home');
    const notesElement = document.getElementById('police-notes');
    
    if (homeElement) homeElement.style.display = 'block';
    if (notesElement) notesElement.style.display = 'none';
}

function showNotesApp() {
    console.log('[Polizeisystem] Showing notes app...');
    currentView = 'notes';
    
    const homeElement = document.getElementById('police-home');
    const notesElement = document.getElementById('police-notes');
    
    console.log('[Polizeisystem] Home element:', homeElement);
    console.log('[Polizeisystem] Notes element:', notesElement);
    
    if (homeElement) homeElement.style.display = 'none';
    if (notesElement) {
        notesElement.style.display = 'block';
        console.log('[Polizeisystem] Notes app displayed');
    } else {
        console.error('[Polizeisystem] Notes element not found!');
    }
    
    loadNotes();
}

function showComingSoon(appName) {
    const appNames = {
        'reports': 'Berichte',
        'wanted': 'Fahndung',
        'vehicles': 'Fahrzeuge',
        'calls': 'Einsätze',
        'database': 'Datenbank'
    };
    
    const appTitle = appNames[appName] || appName;
    alert(`${appTitle} ist bald verfügbar! Diese Funktion wird in einer zukünftigen Version hinzugefügt.`);
}

async function loadNotes() {
    try {
        const notesList = document.getElementById('notes-list');
        if (notesList) {
            notesList.innerHTML = '<div class="loading">Lade Notizen...</div>';
        }

        console.log('[Polizeisystem] Loading notes...');
        console.log('[Polizeisystem] Current user:', window.currentUser);
        
        // Request notes from server
        const response = await postToGame('policeNotes:load', {});
        
        console.log('[Polizeisystem] Server response:', response);
        
        if (response && response.success) {
            notes = response.data || [];
            console.log('[Polizeisystem] Loaded', notes.length, 'notes');
            console.log('[Polizeisystem] Notes data:', notes);
            renderNotes();
        } else {
            throw new Error(response?.message || 'Fehler beim Laden der Notizen');
        }
    } catch (error) {
        console.error('Fehler beim Laden der Notizen:', error);
        showError('Fehler beim Laden der Notizen: ' + error.message);
        renderNotes(); // Show empty state
    }
}

function renderNotes() {
    const notesList = document.getElementById('notes-list');
    if (!notesList) return;
    
    if (!notes || notes.length === 0) {
        notesList.innerHTML = `
            <div class="empty-state">
                <div class="empty-state-icon">📝</div>
                <h3>Keine Notizen vorhanden</h3>
                <p>Erstellen Sie Ihre erste Polizei-Notiz</p>
            </div>
        `;
        return;
    }

    // Sort notes by date (newest first)
    const sortedNotes = [...notes].sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));

    notesList.innerHTML = sortedNotes.map(note => `
        <div class="note-item" data-note-id="${note.id}">
            <div class="note-item-header">
                <h4 class="note-item-title">${escapeHtml(note.title)}</h4>
                <div class="note-item-meta">
                    <span class="note-category-badge ${note.category}">${getCategoryLabel(note.category)}</span>
                </div>
            </div>
            <div class="note-item-content">${escapeHtml(note.content)}</div>
            <div class="note-item-date">${formatDate(note.createdAt)}</div>
        </div>
    `).join('');

    // Add click listeners to note items
    document.querySelectorAll('.note-item').forEach(item => {
        item.addEventListener('click', function() {
            const noteId = this.dataset.noteId;
            viewNote(noteId);
        });
    });
}

function viewNote(noteId) {
    const note = notes.find(n => n.id === noteId);
    if (!note) return;

    currentNote = note;
    
    document.getElementById('view-note-title').textContent = note.title;
    document.getElementById('view-note-category').textContent = getCategoryLabel(note.category);
    document.getElementById('view-note-category').className = `note-category-badge ${note.category}`;
    document.getElementById('view-note-date').textContent = formatDate(note.createdAt);
    document.getElementById('view-note-content').textContent = note.content;

    showModal('view-note-modal');
}

function showCreateNoteModal() {
    currentNote = null;
    document.getElementById('modal-title').textContent = 'Neue Notiz erstellen';
    document.getElementById('note-form').reset();
    updateCharCounter(0);
    showModal('note-modal');
}

function editNote() {
    if (!currentNote) return;

    hideModal('view-note-modal');
    
    document.getElementById('modal-title').textContent = 'Notiz bearbeiten';
    document.getElementById('note-title').value = currentNote.title;
    document.getElementById('note-category').value = currentNote.category;
    document.getElementById('note-content').value = currentNote.content;
    updateCharCounter(currentNote.content.length);
    
    showModal('note-modal');
}

async function saveNote() {
    try {
        const formData = {
            title: document.getElementById('note-title').value.trim(),
            category: document.getElementById('note-category').value,
            content: document.getElementById('note-content').value.trim()
        };

        if (!formData.title || !formData.category || !formData.content) {
            showError('Bitte füllen Sie alle Pflichtfelder aus.');
            return;
        }

        const isEdit = currentNote !== null;
        const endpoint = isEdit ? 'policeNotes:update' : 'policeNotes:create';
        const payload = isEdit ? { ...formData, id: currentNote.id } : formData;

        const response = await postToGame(endpoint, payload);
        
        if (response && response.success) {
            hideModal('note-modal');
            // Notiz wird über das Server-Event aktualisiert, daher nicht doppelt laden
            // loadNotes(); // ENTFERNT - wird über handleServerEvent aktualisiert
            showSuccess(isEdit ? 'Notiz erfolgreich aktualisiert!' : 'Notiz erfolgreich erstellt!');
        } else {
            throw new Error(response?.message || 'Fehler beim Speichern der Notiz');
        }
    } catch (error) {
        console.error('Fehler beim Speichern der Notiz:', error);
        showError('Fehler beim Speichern der Notiz: ' + error.message);
    }
}

function showDeleteConfirmation() {
    if (!currentNote) return;
    
    // Zeige den Notiz-Titel im Bestätigungs-Modal
    document.getElementById('confirm-note-title').textContent = `"${currentNote.title}"`;
    
    // Zeige das Bestätigungs-Modal
    showModal('confirm-delete-modal');
}

async function confirmDeleteNote() {
    if (!currentNote) return;

    try {
        // Schließe das Bestätigungs-Modal
        hideModal('confirm-delete-modal');
        
        const response = await postToGame('policeNotes:delete', { id: currentNote.id });
        
        if (response && response.success) {
            hideModal('view-note-modal');
            // Notiz wird über das Server-Event entfernt, daher nicht doppelt laden
            // loadNotes(); // ENTFERNT - wird über handleServerEvent aktualisiert
            showSuccess('Notiz erfolgreich gelöscht!');
        } else {
            throw new Error(response?.message || 'Fehler beim Löschen der Notiz');
        }
    } catch (error) {
        console.error('Fehler beim Löschen der Notiz:', error);
        showError('Fehler beim Löschen der Notiz: ' + error.message);
    }
}

// Alte deleteNote Funktion entfernt - wird nicht mehr verwendet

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

function updateCharCounter(count) {
    const counter = document.getElementById('char-count');
    if (counter) {
        counter.textContent = count;
        counter.style.color = count > 1800 ? '#e74c3c' : count > 1500 ? '#f39c12' : '#888';
    }
}

function getCategoryLabel(category) {
    const labels = {
        'einsatz': 'Einsatz',
        'vernehmung': 'Vernehmung',
        'beobachtung': 'Beobachtung',
        'verwaltung': 'Verwaltung',
        'sonstiges': 'Sonstiges'
    };
    return labels[category] || category;
}

// Priorität-Funktion entfernt - wird nicht mehr benötigt

function formatDate(dateString) {
    const date = new Date(dateString);
    return date.toLocaleDateString('de-DE', {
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

async function postToGame(endpoint, data) {
    return new Promise((resolve, reject) => {
        // Use a simpler approach - send message to parent and wait for response
        const messageId = 'police_' + Date.now() + '_' + Math.random().toString(36).substr(2, 9);
        
        // Set up response listener
        const responseHandler = (event) => {
            if (event.data && event.data.type === 'policeResponse' && event.data.messageId === messageId) {
                window.removeEventListener('message', responseHandler);
                if (event.data.success) {
                    resolve(event.data.data);
                } else {
                    reject(new Error(event.data.message || 'Unknown error'));
                }
            }
        };
        
        window.addEventListener('message', responseHandler);
        
        // Send request to parent
        window.parent.postMessage({
            type: 'policeRequest',
            messageId: messageId,
            endpoint: endpoint,
            data: data
        }, '*');
        
        // Timeout after 5 seconds (reduced from 10)
        setTimeout(() => {
            window.removeEventListener('message', responseHandler);
            reject(new Error('Request timeout - Server nicht erreichbar'));
        }, 5000);
    });
}

function showSuccess(message) {
    console.log('[Polizeisystem] Success:', message);
    // Keine Alert-Meldung, einfach weitermachen
}

function showError(message) {
    console.error('[Polizeisystem] Error:', message);
    // Zeige nur kritische Fehler als Alert
    if (message.includes('Server nicht erreichbar') || message.includes('Berechtigung')) {
        alert('❌ ' + message);
    }
}

// Handle server events
function handleServerEvent(eventType, data) {
    console.log('[Polizeisystem] handleServerEvent called:', eventType, data);
    switch (eventType) {
        case 'policeNotes:loaded':
            console.log('[Polizeisystem] Setting notes to:', data);
            notes = data || [];
            console.log('[Polizeisystem] Notes array now has', notes.length, 'notes');
            renderNotes();
            break;
        case 'policeNotes:created':
            // Prüfe ob Notiz bereits existiert (verhindert Duplikate)
            console.log('[Polizeisystem] policeNotes:created event received:', data.id, data.title);
            console.log('[Polizeisystem] Current notes count:', notes.length);
            const existingNote = notes.find(n => n.id === data.id);
            if (existingNote) {
                console.log('[Polizeisystem] Note already exists, skipping:', data.id);
            } else {
                console.log('[Polizeisystem] Adding new note to list:', data.id);
                notes.unshift(data);
                renderNotes();
                console.log('[Polizeisystem] Notes count after adding:', notes.length);
            }
            break;
        case 'policeNotes:updated':
            const updateIndex = notes.findIndex(n => n.id === data.id);
            if (updateIndex !== -1) {
                notes[updateIndex] = data;
                renderNotes();
            }
            break;
        case 'policeNotes:deleted':
            notes = notes.filter(n => n.id !== data.id);
            renderNotes();
            break;
        case 'policeNotes:error':
            console.error('[Polizeisystem] Error event:', data.message);
            showError(data.message);
            break;
    }
}

// Initialize when DOM is ready
if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initPoliceSystem);
} else {
    initPoliceSystem();
}

// Fallback initialization
setTimeout(() => {
    if (!window.policeSystem) {
        console.log('[Polizeisystem] Fallback initialization...');
        initPoliceSystem();
    }
}, 1000);

// Handle messages from parent window
window.addEventListener('message', function(event) {
    const data = event.data;
    
    console.log('[Polizeisystem] Message received from parent:', data.type);
    
    switch(data.type) {
        case 'themeChange':
            isDarkMode = data.darkMode;
            updateTheme();
            break;
            
        case 'userData':
            if (data.data && data.data.currentUser) {
                window.currentUser = data.data.currentUser;
            }
            break;
            
        case 'policeNotes:loaded':
        case 'policeNotes:created':
        case 'policeNotes:updated':
        case 'policeNotes:deleted':
        case 'policeNotes:error':
            console.log('[Polizeisystem] Handling server event:', data.type, data.data);
            handleServerEvent(data.type, data.data);
            break;
    }
});

console.log('[Polizeisystem] Script loaded successfully');