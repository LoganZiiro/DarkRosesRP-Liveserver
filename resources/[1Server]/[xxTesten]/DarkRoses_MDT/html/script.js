// Tablet JavaScript
let currentTransparency = 0.8;
let isDarkMode = false;
let currentPage = 'home';
let currentApp = null;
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
        module: 'login'
    },
    'register': {
        title: 'Registrieren',
        icon: '📝',
        url: 'apps/register/register.html',
        module: 'register'
    },
    'settings': {
        title: 'Einstellungen',
        icon: '⚙️',
        url: 'apps/settings/settings.html'
    },
    'profile': {
        title: 'Profil',
        icon: '👤',
        url: 'apps/profile/profile.html'
    },
    'admin': {
        title: 'Admin',
        icon: '🛡️',
        url: 'apps/admin/admin.html'
    }
};

// Event Listeners
document.addEventListener('DOMContentLoaded', function() {
    initializeTablet();
    setupEventListeners();
});

function initializeTablet() {
    updateTransparency(currentTransparency);
    updateTheme(isDarkMode);
    transparencySlider.value = currentTransparency;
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

    // App Cards
    document.querySelectorAll('.app-card').forEach(card => {
        card.addEventListener('click', function() {
            const app = this.dataset.app;
            openApp(app);
        });
    });

    // Back to Home Button
    backToHomeBtn.addEventListener('click', function() {
        navigateToHome();
    });
    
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

function updateTransparency(value) {
    const clamped = Math.max(0.1, Math.min(value, 1));
    currentTransparency = clamped;

    if (transparencySlider && Number(transparencySlider.value) !== clamped) {
        transparencySlider.value = clamped;
    }

    const percentage = Math.round(clamped * 100);
    transparencyValue.textContent = percentage + '%';

    tabletContainer.style.opacity = clamped;

    if (typeof SendNUIMessage !== 'undefined') {
        SendNUIMessage({
            type: 'updateTransparency',
            data: { transparency: currentTransparency }
        });
    }
}

function toggleTheme() {
    isDarkMode = !isDarkMode;
    updateTheme(isDarkMode);
    
    // Icon aktualisieren
    const icon = themeToggle.querySelector('.icon');
    icon.textContent = isDarkMode ? '☀️' : '🌙';
    
    // An FiveM senden
    if (typeof SendNUIMessage !== 'undefined') {
        SendNUIMessage({
            type: 'toggleDarkMode',
            data: { darkMode: isDarkMode }
        });
    }
}

function updateTheme(darkMode) {
    const root = tabletContainer;

    if (darkMode) {
        root.classList.remove('light-mode');
        root.classList.add('dark-mode');
    } else {
        root.classList.remove('dark-mode');
        root.classList.add('light-mode');
    }

    const accentColor = darkMode ? '#0d6efd' : '#0a58ca';
    document.documentElement.style.setProperty('--accent-color', accentColor);

    if (typeof SendNUIMessage !== 'undefined') {
        SendNUIMessage({
            type: 'themeChange',
            data: { darkMode }
        });
    }
}

function navigateToHome() {
    currentPage = 'home';
    showPage('home');
    
    // An FiveM senden
    if (typeof SendNUIMessage !== 'undefined') {
        SendNUIMessage({
            type: 'navigateToHome',
            data: { currentPage: currentPage }
        });
    }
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
    
    currentApp = appName;
    appTitle.textContent = app.title;
    
    // App Container anzeigen
    showPage('app-container');
    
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
    showPage('login-required');
}

function checkAuthentication() {
    // Prüfe ob Benutzer bereits angemeldet ist
    if (isUserAuthenticated) {
        showPage('home');
    } else {
        showPage('login-required');
    }
}

function setUserAuthenticated(user, authenticated) {
    isUserAuthenticated = authenticated;
    currentUser = user;
    
    if (authenticated) {
        showPage('home');
    } else {
        showPage('login-required');
    }
}


// App-spezifische Nachrichten verarbeiten
window.addEventListener('message', function(event) {
    const data = event.data;
    
    switch(data.type) {
        case 'switchApp':
            // App wechseln
            if (data.app && apps[data.app]) {
                openApp(data.app);
            }
            break;
            
        case 'redirectToMain':
            // Zur Hauptseite zurückkehren
            navigateToHome();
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
                currentTransparency = data.data.transparency || 0.8;
                isDarkMode = data.data.darkMode || false;
                updateTransparency(currentTransparency);
                updateTheme(isDarkMode);
                
                // Bestimmte Seite anzeigen wenn spezifiziert
                if (data.data.currentPage) {
                    showPage(data.data.currentPage);
                } else {
                    showPage('login-required');
                }
            } else {
                showPage('login-required');
            }
            break;
            
        case 'closeTablet':
            // Tablet schließen
            tabletContainer.style.display = 'none';
            tabletContainer.classList.remove('open');
            break;
            
        case 'updateTransparency':
            if (data.data && data.data.transparency) {
                updateTransparency(data.data.transparency);
            }
            break;
            
        case 'toggleDarkMode':
            if (data.data && data.data.darkMode !== undefined) {
                isDarkMode = data.data.darkMode;
                updateTheme(isDarkMode);
            }
            break;
            
        case 'navigateToHome':
            if (data.data && data.data.currentPage) {
                currentPage = data.data.currentPage;
                showPage(currentPage);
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
