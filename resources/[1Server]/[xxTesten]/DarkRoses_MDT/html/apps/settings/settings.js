// Settings App JavaScript
const SETTINGS_STORAGE_KEY = 'tablet_settings';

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

    if (!transparencySlider || !transparencyValue || !themeSelect) {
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
        postSettingUpdate('transparency', value / 100);
    });

    themeSelect.addEventListener('change', () => {
        const value = themeSelect.value === 'light' ? 'light' : 'dark';
        settings.theme = value;
        applyTheme(value);
        persistSettings(settings);
        postSettingUpdate('darkmode', value === 'dark');
    });

    // Beim Laden aktuelle Werte an Parent melden
    postSettingUpdate('transparency', settings.transparency / 100);
    postSettingUpdate('darkmode', settings.theme === 'dark');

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
    });
});
