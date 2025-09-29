// Tablet JavaScript
let currentTransparency = 1.0;
let isDarkMode = true;
let currentPage = 'home';
let currentApp = null;
let navigationStack = [];
let isUserAuthenticated = false;
let currentUser = null;

// DOM Elements
const tabletContainer = document.getElementById('tablet-container');
const transparencySlider = document.getElementById('transparency-slider');
const transparencyValue = document.getElementById('transparency-value');
const themeToggle = document.getElementById('theme-toggle');
const pages = document.querySelectorAll('.page');
const appContainer = document.getElementById('app-container');
const appContent = document.getElementById('app-content');
const appTitle = document.getElementById('app-title');
const backToHomeBtn = document.getElementById('back-to-home');

// App Konfiguration
const apps = {
    'login': {
        title: 'Anmelden',
        icon: '🔐',
        url: 'apps/login/login.html',
        module: 'login',
        status: 'available'
    },
    'register': {
        title: 'Registrieren',
        icon: '📝',
        url: 'apps/register/register.html',
        module: 'register',
        status: 'available'
    },
    'settings': {
        title: 'Einstellungen',
        icon: '⚙️',
        url: 'apps/settings/settings.html',
        status: 'available'
    },
    'profile': {
        title: 'Profil',
        icon: '👤',
        url: 'apps/profile/profile.html',
        status: 'available'
    },
    'email': {
        title: 'E-Mail',
        icon: '📧',
        url: 'apps/email/email.html',
        status: 'available'
    },
    'admin': {
        title: 'Admin',
        icon: '🛡️',
        url: 'apps/admin/admin.html',
        status: 'available'
    }
};

const APP_STATUS_CONFIG = {
    available: {
        label: 'Verfügbar',
        className: 'status-available'
    },
    maintenance: {
        label: 'In Wartung',
        className: 'status-maintenance'
    },
    soon: {
        label: 'Bald',
        className: 'status-soon'
    }
};

function requestGlobalAppStatuses() {
    postToGame('adminApps:statusListRequest', {});
}

// Event Listeners
document.addEventListener('DOMContentLoaded', function() {
    initializeTablet();
    setupEventListeners();
});

function loadLocalSettings() {
    try {
        const raw = localStorage.getItem('tablet_settings');
        if (!raw) return null;
        const parsed = JSON.parse(raw);
        if (typeof parsed !== 'object' || parsed === null) return null;
        return {
            transparency: Math.max(0.1, Math.min(1, (parsed.transparency ?? 100) / 100)),
            darkmode: parsed.theme ? parsed.theme === 'dark' : !!parsed.darkMode
        };
    } catch (err) {
        console.warn('Lokale Tablet-Einstellungen konnten nicht gelesen werden:', err);
        return null;
    }
}

function persistLocalSettings() {
    try {
        const data = {
            transparency: Math.round(currentTransparency * 100),
            theme: isDarkMode ? 'dark' : 'light'
        };
        localStorage.setItem('tablet_settings', JSON.stringify(data));
    } catch (err) {
        console.warn('Lokale Tablet-Einstellungen konnten nicht gespeichert werden:', err);
    }
}

function postToGame(endpoint, payload = {}) {
    if (typeof fetch !== 'function' || typeof GetParentResourceName !== 'function') {
        return;
    }

    fetch(`https://${GetParentResourceName()}/${endpoint}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(payload)
    }).catch(err => console.error(`${endpoint} request failed:`, err));
}

function initializeTablet() {
    const stored = loadLocalSettings();
    if (stored) {
        currentTransparency = stored.transparency;
        isDarkMode = stored.darkmode;
    }

    updateTransparency(currentTransparency, { notifyServer: false, notifyGame: false });
    updateTheme(isDarkMode, { notifyServer: false, notifyGame: false });
    transparencySlider.value = currentTransparency;
    transparencyValue.textContent = `${Math.round(currentTransparency * 100)}%`;
    updateThemeToggleIcon();

    document.querySelectorAll('.app-card').forEach(card => {
        updateAppCardStatus(card.dataset.app, card);
    });

    requestGlobalAppStatuses();
}

function navigateTo(pageId, options = {}) {
    if (!pageId) {
        return;
    }

    const { reset = false } = options;

    if (reset) {
        navigationStack = [];
    } else if (currentPage && currentPage !== pageId) {
        navigationStack.push(currentPage);
    }

    currentPage = pageId;
    showPage(pageId);
}

function navigateBack() {
    if (navigationStack.length === 0) {
        if (currentPage !== 'home') {
            navigateToHome();
        }
        return;
    }

    const previousPage = navigationStack.pop();

    if (previousPage === 'home') {
        navigateToHome();
        return;
    }

    currentPage = previousPage;
    currentApp = null;
    showPage(previousPage);
}

function setupEventListeners() {
    // Transparenz Slider
    transparencySlider.addEventListener('input', function() {
        const value = parseFloat(this.value);
        updateTransparency(value);
    });

    // Theme Toggle
    themeToggle.addEventListener('click', function() {
        toggleTheme();
    });

    const closeBtn = document.getElementById('close-tablet-btn');
    if (closeBtn) {
        closeBtn.addEventListener('click', function() {
            if (typeof SendNUIMessage !== 'undefined') {
                SendNUIMessage({ type: 'closeTablet' });
            }
            if (typeof fetch === 'function' && typeof GetParentResourceName === 'function') {
                fetch(`https://${GetParentResourceName()}/closeTablet`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json; charset=UTF-8' },
                    body: JSON.stringify({})
                }).catch(err => console.error('closeTablet request failed:', err));
            }
        });
    }

    // App Cards
    document.querySelectorAll('.app-card').forEach(card => {
        card.addEventListener('click', function() {
            const app = this.dataset.app;
            openApp(app);
        });
    });

    // Back to Home Button
    if (backToHomeBtn) {
        backToHomeBtn.addEventListener('click', function() {
            navigateBack();
        });
    }
    
    // Login Required Buttons
    const showLoginBtn = document.getElementById('show-login-btn');
    const showRegisterBtn = document.getElementById('show-register-btn');
    if (showLoginBtn) {
        showLoginBtn.addEventListener('click', function() {
            console.log('Login button clicked - opening login app');
            // Login-App öffnen
            openApp('login');
        });
    }
    
    if (showRegisterBtn) {
        showRegisterBtn.addEventListener('click', function() {
            openApp('register');
        });
    }
    
}

function updateTransparency(value, options) {
    options = options || {};
    const notifyServer = options.notifyServer !== false;
    const notifyGame = options.notifyGame !== false;
    const persist = options.persist !== false;

    const clamped = Math.max(0.1, Math.min(value, 1));
    currentTransparency = clamped;

    if (transparencySlider && Number(transparencySlider.value) !== clamped) {
        transparencySlider.value = clamped;
    }

    const percentage = Math.round(clamped * 100);
    transparencyValue.textContent = percentage + '%';

    tabletContainer.style.opacity = clamped;
    if (persist) {
        persistLocalSettings();
    }

    if (notifyServer) {
        postToGame('tabletSettingsUpdate', {
            transparency: currentTransparency,
            darkMode: isDarkMode
        });
    }

    if (notifyGame && typeof SendNUIMessage !== 'undefined') {
        SendNUIMessage({
            type: 'updateTransparency',
            data: { transparency: currentTransparency }
        });
    }
}

function toggleTheme() {
    updateTheme(!isDarkMode);
}

function updateTheme(darkMode, options) {
    options = options || {};
    const notifyServer = options.notifyServer !== false;
    const notifyGame = options.notifyGame !== false;
    const persist = options.persist !== false;

    const root = tabletContainer;
    isDarkMode = !!darkMode;

    if (isDarkMode) {
        root.classList.remove('light-mode');
        root.classList.add('dark-mode');
    } else {
        root.classList.remove('dark-mode');
        root.classList.add('light-mode');
    }

    const accentColor = isDarkMode ? '#0d6efd' : '#0a58ca';
    document.documentElement.style.setProperty('--accent-color', accentColor);

    updateThemeToggleIcon();
    if (persist) {
        persistLocalSettings();
    }

    if (notifyServer) {
        postToGame('tabletSettingsUpdate', {
            transparency: currentTransparency,
            darkMode: isDarkMode
        });
    }

    if (notifyGame && typeof SendNUIMessage !== 'undefined') {
        SendNUIMessage({
            type: 'themeChange',
            data: { darkMode: isDarkMode }
        });
    }
}

function updateThemeToggleIcon() {
    const icon = themeToggle.querySelector('.icon');
    if (!icon) return;
    icon.textContent = isDarkMode ? '☀️' : '🌙';
}

function navigateToHome() {
    navigationStack = [];
    currentPage = 'home';
    currentApp = null;
    showPage('home');
}

function showPage(pageId) {
    pages.forEach(page => {
        page.classList.remove('active');
    });

    let targetPage = document.getElementById(pageId);
    if (!targetPage) {
        targetPage = document.getElementById(`${pageId}-page`);
    }

    if (targetPage) {
        targetPage.classList.add('active');
    } else {
        console.warn('Seite nicht gefunden:', pageId);
    }
}

function openApp(appName) {
    console.log('Opening app:', appName);
    
    const app = apps[appName];
    if (!app) {
        console.error('App nicht gefunden:', appName);
        return;
    }

    if (!isAppAvailable(appName)) {
        showAppUnavailableToast(appName);
        return;
    }
    
    currentApp = appName;
    appTitle.textContent = app.title;

    // App Container anzeigen
    navigateTo('app-container');
    
    // App in iframe laden
    loadAppInIframe(app.url);
    
    // An FiveM senden
    if (typeof SendNUIMessage !== 'undefined') {
        SendNUIMessage({
            type: 'openApp',
            data: {
                app: appName,
                title: app.title,
                module: app.module
            }
        });
    }
}

function loadAppInIframe(url) {
    // Bestehenden Inhalt löschen
    appContent.innerHTML = '';

    // Container konfigurieren
    appContent.style.display = 'block';
    appContent.style.visibility = 'visible';
    appContent.style.opacity = '1';
    appContent.style.position = 'relative';
    appContent.style.zIndex = '10';

    // Iframe erstellen
    const iframe = document.createElement('iframe');
    iframe.src = url;
    iframe.className = 'app-iframe';
    iframe.id = 'app-iframe';
    iframe.setAttribute('scrolling', 'no');
    iframe.style.width = '100%';
    iframe.style.height = '100%';
    iframe.style.minHeight = '100%';
    iframe.style.border = 'none';
    iframe.style.overflow = 'hidden';

    // Iframe hinzufügen
    appContent.appendChild(iframe);

    // Wenn das iframe geladen wurde, Style der eingebetteten Seite setzen
    iframe.addEventListener('load', () => {
        try {
            const doc = iframe.contentDocument || iframe.contentWindow.document;
            if (doc) {
                // Body/Basis-Styles setzen
                doc.documentElement.style.overflow = 'hidden';
                doc.body.style.overflow = 'hidden';
                doc.documentElement.style.height = '100%';
                doc.body.style.height = '100%';

                // Root-Container finden und auf 100% Höhe setzen
                const selectors = ['.login-app', '.register-app'];
                selectors.forEach(selector => {
                    const root = doc.querySelector(selector);
                    if (root) {
                        root.style.height = '100%';
                        root.style.minHeight = '100%';
                        root.style.margin = '0';
                    }
                });

                // Theme synchronisieren
                iframe.contentWindow.postMessage({
                    type: 'themeChange',
                    darkMode: isDarkMode
                }, '*');
            }
        } catch (err) {
            console.warn('Konnte iframe Styles nicht setzen:', err);
        }
    });

    // Fehlerbehandlung für iframe
    iframe.onerror = function(error) {
        appContent.innerHTML = `
            <div style="display: flex; align-items: center; justify-content: center; height: 100%; color: white; font-size: 1.2rem;">
                <div style="text-align: center;">
                    <div style="font-size: 3rem; margin-bottom: 20px;">❌</div>
                    <h2>App konnte nicht geladen werden</h2>
                    <p>URL: ${url}</p>
                    <p>Fehler: Iframe konnte nicht geladen werden</p>
                    <button onclick="navigateToHome()" style="margin-top: 20px; padding: 10px 20px; background: #007bff; color: white; border: none; border-radius: 5px; cursor: pointer;">
                        Zurück zur Startseite
                    </button>
                </div>
            </div>
        `;
    };
}



function showLoginRequired() {
    navigateTo('login-required', { reset: true });
}

function checkAuthentication() {
    // Prüfe ob Benutzer bereits angemeldet ist
    if (isUserAuthenticated) {
        navigateToHome();
    } else {
        navigateTo('login-required', { reset: true });
    }
}

function setUserAuthenticated(user, authenticated) {
    isUserAuthenticated = authenticated;
    currentUser = user;
    
    if (authenticated) {
        navigateToHome();
    } else {
        navigateTo('login-required', { reset: true });
    }
}


// App-spezifische Nachrichten verarbeiten
window.addEventListener('message', function(event) {
    const data = event.data;
    
    switch(data.type) {
        case 'registerUser':
            fetch(`https://${GetParentResourceName()}/registerUser`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json; charset=UTF-8' },
                body: JSON.stringify(data.data)
            }).catch(err => console.error('Register request failed:', err));
            break;

        case 'registerUserResponse':
            postMessageToIframe(data);
            break;

        case 'adminCodes:listRequest':
        case 'adminCodes:generateRequest':
        case 'adminCodes:deleteRequest':
            fetch(`https://${GetParentResourceName()}/${data.type}`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json; charset=UTF-8' },
                body: JSON.stringify(data.data || {})
            }).catch(err => console.error('Admin code request failed:', err));
            break;
        case 'switchApp':
            // App wechseln
            if (data.app && apps[data.app]) {
                openApp(data.app);
                if (data.app === 'admin' && data.view) {
                    const iframe = document.getElementById('app-iframe');
                    if (iframe && iframe.contentWindow) {
                        iframe.contentWindow.postMessage({
                            type: 'adminNavigate',
                            data: { view: data.view }
                        }, '*');
                    }
                }
            }
            break;
            
        case 'redirectToMain':
            // Zur Hauptseite zurückkehren
            navigateToHome();
            break;

        case 'settingsUpdate':
            if (!data.key) break;
            switch (data.key) {
                case 'transparency':
                    if (typeof data.value === 'number') {
                        updateTransparency(data.value, {
                            notifyServer: false,
                            notifyGame: false,
                            persist: true
                        });
                    }
                    break;
                case 'darkmode':
                    if (typeof data.value === 'boolean') {
                        isDarkMode = data.value;
                        updateTheme(isDarkMode, {
                            notifyServer: false,
                            notifyGame: false,
                            persist: true
                        });
                    }
                    break;
            }
            break;

        case 'settingsSave':
            console.debug('[Settings] Save request from app:', data);
            postToGame('tabletSettingsUpdate', {
                transparency: data.transparency,
                darkMode: data.darkMode,
                sessionId: currentUser?.username || null
            });
            break;
    }
});

// FiveM NUI Callbacks
window.addEventListener('message', function(event) {
    const data = event.data;
    
    switch(data.type) {
        case 'openTablet':
            // Tablet öffnen
            tabletContainer.style.display = 'flex';
            tabletContainer.classList.add('open');
            if (data.data) {
                currentTransparency = data.data.transparency ?? 1.0;
                isDarkMode = data.data.darkMode ?? true;
                updateTransparency(currentTransparency, {
                    notifyServer: false,
                    notifyGame: false,
                    persist: true
                });
                updateTheme(isDarkMode, {
                    notifyServer: false,
                    notifyGame: false,
                    persist: true
                });
                
                // Bestimmte Seite anzeigen wenn spezifiziert
                if (data.data.currentPage) {
                    navigateTo(data.data.currentPage, { reset: true });
                } else {
                    navigateTo('login-required', { reset: true });
                }
            } else {
                navigateTo('login-required', { reset: true });
            }
            break;
            
        case 'closeTablet':
            // Tablet schließen
            tabletContainer.style.display = 'none';
            tabletContainer.classList.remove('open');
            break;
            
        case 'updateTransparency':
            if (data.data && data.data.transparency) {
                updateTransparency(data.data.transparency, {
                    notifyServer: false,
                    notifyGame: false,
                    persist: true
                });
            }
            break;
            
        case 'toggleDarkMode':
            if (data.data && data.data.darkMode !== undefined) {
                isDarkMode = data.data.darkMode;
                updateTheme(isDarkMode, {
                    notifyServer: false,
                    notifyGame: false,
                    persist: true
                });
            }
            break;
            
        case 'navigateToHome':
            if (data.data && data.data.currentPage) {
                currentPage = data.data.currentPage;
                navigateTo(currentPage, { reset: data.data.currentPage === 'home' });
            }
            break;
            
        case 'showLoginRequired':
            showLoginRequired();
            break;
            
        case 'loginSuccess':
            // Nach erfolgreichem Login zur Hauptseite
            console.log('Login success received, setting user as authenticated');
            setUserAuthenticated({ username: 'user', loginTime: Date.now() }, true);
            break;

        case 'loadSettings':
            if (data.data) {
                if (typeof data.data.transparency === 'number') {
                    updateTransparency(data.data.transparency, {
                        notifyServer: false,
                        notifyGame: false,
                        persist: true
                    });
                }
                if (typeof data.data.darkMode === 'boolean') {
                    updateTheme(data.data.darkMode, {
                        notifyServer: false,
                        notifyGame: false,
                        persist: true
                    });
                }
            }
            break;
            
        case 'switchApp':
            // App wechseln
            if (data.app && apps[data.app]) {
                console.log('Switching to app:', data.app);
                openApp(data.app);
            }
            break;

        case 'appHeightChanged':
            adjustIframeHeight(data);
            break;

        case 'adminCodes:listResponse':
        case 'adminCodes:newResponse':
        case 'adminCodes:deletedResponse':
        case 'adminCodes:errorResponse':
            postMessageToIframe(data);
            break;

        case 'adminNavigate':
            postMessageToIframe(data);
            break;

        case 'adminApps:statusList':
        case 'adminApps:statusUpdated':
        case 'adminApps:statusBroadcast':
        case 'adminApps:statusError':
            handleAppStatusEvent(data);
            break;

        case 'adminApps:statusListRequest':
        case 'adminApps:updateStatusRequest':
            postToGame(data.type, data.data || {});
            break;
    }
});

function adjustIframeHeight(data) {
    if (!appContent) return;
    const iframe = document.getElementById('app-iframe');
    if (!iframe) return;

    const minHeight = 500;
    const newHeight = Math.max(data.height || minHeight, minHeight);
    iframe.style.height = `${newHeight}px`;
    iframe.style.minHeight = `${newHeight}px`;
    appContent.style.height = `${newHeight}px`;
    appContent.style.minHeight = `${newHeight}px`;
}

function postMessageToIframe(payload) {
    const iframe = document.getElementById('app-iframe');
    if (iframe && iframe.contentWindow) {
        iframe.contentWindow.postMessage(payload, '*');
    }
}

function handleAppStatusEvent(payload) {
    const type = payload.type;
    const data = payload.data;

    switch (type) {
        case 'adminApps:statusList':
            if (Array.isArray(data)) {
                data.forEach(item => {
                    if (apps[item.app]) {
                        apps[item.app].status = item.status;
                        updateHomeCardStatus(item.app);
                    }
                });
            }
            postMessageToIframe(payload);
            break;

        case 'adminApps:statusUpdated':
        case 'adminApps:statusBroadcast':
            if (data && data.app && apps[data.app]) {
                apps[data.app].status = data.status;
                updateHomeCardStatus(data.app);
            }
            postMessageToIframe(payload);
            break;

        case 'adminApps:statusError':
            postMessageToIframe(payload);
            break;
    }
}

function updateHomeCardStatus(appName) {
    const card = document.querySelector(`.app-card[data-app="${appName}"]`);
    if (card) {
        updateAppCardStatus(appName, card);
    }
}

function isAppAvailable(appName) {
    const app = apps[appName];
    if (!app) return false;
    const status = (app.status || 'available').toLowerCase();
    return status === 'available';
}

function showAppUnavailableToast(appName) {
    const app = apps[appName];
    if (!app) return;
    const statusConfig = APP_STATUS_CONFIG[app.status] || APP_STATUS_CONFIG.available;
    console.warn(`App ${app.title} ist derzeit ${statusConfig.label}`);
    const message = `Die App "${app.title}" ist aktuell ${statusConfig.label.toLowerCase()}.`; // Placeholder
    if (typeof window.alert === 'function') {
        window.alert(message);
    }
}

function updateAppCardStatus(appName, cardElement) {
    if (!cardElement) return;
    const statusElement = cardElement.querySelector('.app-status');
    const app = apps[appName];
    if (!statusElement || !app) return;

    const statusKey = (app.status || 'available').toLowerCase();
    const config = APP_STATUS_CONFIG[statusKey] || APP_STATUS_CONFIG.available;

    statusElement.textContent = config.label;
    statusElement.classList.remove('status-available', 'status-maintenance', 'status-soon');
    statusElement.classList.add(config.className);

    cardElement.toggleAttribute('data-disabled', statusKey !== 'available');
    cardElement.classList.toggle('app-disabled', statusKey !== 'available');
}

// Tablet schließen mit ESC
document.addEventListener('keydown', function(e) {
    if (e.key === 'Escape') {
        if (typeof SendNUIMessage !== 'undefined') {
            SendNUIMessage({
                type: 'closeTablet'
            });
        }
    }
});
