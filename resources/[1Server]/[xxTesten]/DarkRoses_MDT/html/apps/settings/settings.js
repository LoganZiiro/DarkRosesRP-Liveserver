// Settings App JavaScript
class SettingsApp {
    constructor() {
        this.init();
    }
    
    init() {
        this.setupEventListeners();
    }
    
    setupEventListeners() {
        // Settings changes
        document.querySelectorAll('select, input[type="checkbox"]').forEach(element => {
            element.addEventListener('change', () => {
                this.saveSettings();
            });
        });
    }
    
    saveSettings() {
        console.log('Settings saved');
        // Hier würde die Settings-Speicherung implementiert werden
    }
}

// Initialize when DOM is loaded
document.addEventListener('DOMContentLoaded', () => {
    const transparencySlider = document.getElementById('setting-transparency');
    const darkModeCheckbox = document.getElementById('setting-darkmode');
    const startAppSelect = document.getElementById('setting-start-app');
    const adminLockCheckbox = document.getElementById('setting-admin-lock');

    const settings = {
        transparency: Number(localStorage.getItem('tablet_transparency') || 80),
        darkMode: localStorage.getItem('tablet_darkmode') === 'true',
        startApp: localStorage.getItem('tablet_startapp') || 'home',
        adminLock: localStorage.getItem('tablet_adminlock') === 'true'
    };

    transparencySlider.value = settings.transparency;
    darkModeCheckbox.checked = settings.darkMode;
    startAppSelect.value = settings.startApp;
    adminLockCheckbox.checked = settings.adminLock;

    transparencySlider.addEventListener('input', () => {
        settings.transparency = Number(transparencySlider.value);
        localStorage.setItem('tablet_transparency', settings.transparency);
        postSettingUpdate('transparency', settings.transparency);
    });

    darkModeCheckbox.addEventListener('change', () => {
        settings.darkMode = darkModeCheckbox.checked;
        localStorage.setItem('tablet_darkmode', settings.darkMode);
        postSettingUpdate('darkmode', settings.darkMode);
    });

    startAppSelect.addEventListener('change', () => {
        settings.startApp = startAppSelect.value;
        localStorage.setItem('tablet_startapp', settings.startApp);
        postSettingUpdate('startApp', settings.startApp);
    });

    adminLockCheckbox.addEventListener('change', () => {
        settings.adminLock = adminLockCheckbox.checked;
        localStorage.setItem('tablet_adminlock', settings.adminLock);
        postSettingUpdate('adminLock', settings.adminLock);
    });

    window.addEventListener('message', (event) => {
        if (event.data.type === 'themeChange') {
            document.querySelector('.settings-app').classList.toggle('dark-mode', event.data.darkMode);
        }
    });
});

function postSettingUpdate(key, value) {
    window.parent.postMessage({
        type: 'settingsUpdate',
        key,
        value
    }, '*');
}
