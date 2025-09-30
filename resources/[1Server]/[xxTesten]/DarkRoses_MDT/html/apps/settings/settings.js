// Settings App JavaScript
const SETTINGS_STORAGE_KEY = 'tablet_settings';
let currentUser = null;
let isUserAuthenticated = false;

function loadStoredSettings() {
    try {
        const raw = localStorage.getItem(SETTINGS_STORAGE_KEY);
        if (!raw) return null;
        return JSON.parse(raw);
    } catch (err) {
        console.warn('Einstellungen konnten nicht geladen werden:', err);
        return null;
    }
}

function persistSettings(settings) {
    try {
        localStorage.setItem(SETTINGS_STORAGE_KEY, JSON.stringify(settings));
    } catch (err) {
        console.warn('Einstellungen konnten nicht gespeichert werden:', err);
    }
}

function postSettingUpdate(key, value) {
    if (!window.parent) return;
    window.parent.postMessage({
        type: 'settingsUpdate',
        key,
        value
    }, '*');
}

function applyTheme(theme) {
    const isDark = theme === 'dark';
    const root = document.querySelector('.settings-app');
    if (!root) return;
    root.classList.toggle('dark-mode', isDark);
}

document.addEventListener('DOMContentLoaded', () => {
    const transparencySlider = document.getElementById('setting-transparency');
    const transparencyValue = document.getElementById('setting-transparency-value');
    const themeSelect = document.getElementById('setting-theme');
    const saveButton = document.getElementById('setting-save');
    const statusSpan = document.getElementById('setting-status');

    if (!transparencySlider || !transparencyValue || !themeSelect || !saveButton || !statusSpan) {
        console.error('Settings Elemente nicht gefunden');
        return;
    }

    const stored = loadStoredSettings();
    const settings = {
        transparency: stored?.transparency ?? 100,
        theme: stored?.theme ?? 'dark'
    };

    transparencySlider.value = settings.transparency;
    transparencyValue.textContent = `${settings.transparency}%`;
    themeSelect.value = settings.theme;
    applyTheme(settings.theme);

    transparencySlider.addEventListener('input', () => {
        const value = Number(transparencySlider.value);
        settings.transparency = value;
        transparencyValue.textContent = `${value}%`;
        persistSettings(settings);
    });

    themeSelect.addEventListener('change', () => {
        const value = themeSelect.value === 'light' ? 'light' : 'dark';
        settings.theme = value;
        applyTheme(value);
        persistSettings(settings);
    });

    function showStatus(message, tone = 'info') {
        statusSpan.textContent = message;
        statusSpan.dataset.tone = tone;
        setTimeout(() => {
            if (statusSpan.dataset.tone === tone) {
                statusSpan.textContent = '';
            }
        }, 3000);
    }

    function sendSaveRequest(payload) {
        if (!window.parent) {
            console.warn('Parent window fehlt, kann nicht speichern');
            showStatus('Speichern nicht möglich (Parent fehlt)', 'error');
            return;
        }

        // Füge Benutzerdaten zum Payload hinzu
        payload.currentUser = currentUser;
        payload.isUserAuthenticated = isUserAuthenticated;
        
        console.debug('settingsSave payload gesendet:', payload);
        console.debug('Current user for save:', currentUser);

        try {
            window.parent.postMessage(payload, '*');
            showStatus('Einstellungen gespeichert', 'success');
        } catch (err) {
            console.error('settingsSave fehlgeschlagen:', err);
            showStatus('Speichern fehlgeschlagen', 'error');
        }
    }

    saveButton.addEventListener('click', (event) => {
        event.preventDefault();

        const payload = {
            type: 'settingsSave',
            transparency: settings.transparency,
            darkMode: settings.theme === 'dark'
        };

        saveButton.disabled = true;
        saveButton.setAttribute('aria-busy', 'true');
        showStatus('Speichern...', 'info');

        sendSaveRequest(payload);

        saveButton.disabled = false;
        saveButton.removeAttribute('aria-busy');
    });

    window.addEventListener('message', (event) => {
        if (event.data.type === 'themeChange' && typeof event.data.darkMode === 'boolean') {
            const newTheme = event.data.darkMode ? 'dark' : 'light';
            settings.theme = newTheme;
            themeSelect.value = newTheme;
            applyTheme(newTheme);
            persistSettings(settings);
        }
        if (event.data.type === 'settings:init' && event.data.payload) {
            const payload = event.data.payload;
            if (payload.transparency !== undefined) {
                const value = Math.round(Math.max(10, Math.min(100, payload.transparency * 100)));
                settings.transparency = value;
                transparencySlider.value = value;
                transparencyValue.textContent = `${value}%`;
            }
            if (typeof payload.darkMode === 'boolean') {
                const theme = payload.darkMode ? 'dark' : 'light';
                settings.theme = theme;
                themeSelect.value = theme;
                applyTheme(theme);
            }
            persistSettings(settings);
        }
        if (event.data.type === 'userData' && event.data.data) {
            currentUser = event.data.data.currentUser;
            isUserAuthenticated = event.data.data.isUserAuthenticated;
            console.log('[Settings] User data received:', currentUser);
        }
    });
});
