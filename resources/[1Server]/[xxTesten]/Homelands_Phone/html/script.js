/* ══════════════════════════════════════════════════════════════════════════
   HOMELANDS PHONE — Kern-Controller
   Verwaltet: Phone-State, App-Registry, Modul-Loader, NUI-Kommunikation
══════════════════════════════════════════════════════════════════════════ */

'use strict';

// ─── FiveM Helper ─────────────────────────────────────────────────────────

const resourceName = (() => {
    try { return window.GetParentResourceName(); }
    catch { return 'homelands_phone'; }
})();

function nuiPost(endpoint, data = {}) {
    return fetch(`https://${resourceName}/${endpoint}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(data),
    }).then(r => r.json()).catch(() => null);
}

// ─── PhoneManager ─────────────────────────────────────────────────────────

const PhoneManager = (() => {
    // Registrierte Apps { id -> app }
    const apps = new Map();

    let isOpen       = false;
    let currentApp   = null;

    // DOM-Referenzen (nach DOMContentLoaded befüllt)
    const el = {};

    // ── Initialisierung ────────────────────────────────────────────────

    function init() {
        el.wrapper     = document.getElementById('phone-wrapper');
        el.homescreen  = document.getElementById('homescreen');
        el.appView     = document.getElementById('app-view');
        el.appGrid     = document.getElementById('app-grid');
        el.appContent  = document.getElementById('app-content');
        el.appTitle    = document.getElementById('app-title');
        el.statusTime  = document.getElementById('status-time');
        el.voiceInd    = document.getElementById('voice-indicator');
        el.greeting    = document.getElementById('homescreen-greeting');
        el.playerName  = document.getElementById('homescreen-name');
        el.backBtn     = document.getElementById('back-btn');
        el.homeBtn     = document.getElementById('home-btn');

        el.backBtn.addEventListener('click', goHome);
        el.homeBtn.addEventListener('click', goHome);

        // NUI-Nachrichten empfangen
        window.addEventListener('message', e => handleNUIMessage(e.data));

        updateTime(getCurrentTimeString());
    }

    // ── App-Registry ───────────────────────────────────────────────────

    function registerApp(app) {
        if (!app.id || !app.name) {
            console.warn('[Phone] App registrierung fehlerhaft:', app);
            return;
        }
        apps.set(app.id, app);
        if (isOpen) renderGrid();
    }

    // ── Öffnen / Schließen ─────────────────────────────────────────────

    function open(data) {
        isOpen = true;
        el.wrapper.classList.remove('hidden');

        if (data.time) updateTime(data.time);
        if (data.modules && data.modules.length) loadModules(data.modules);

        // Spielerdaten laden
        nuiPost('getPlayerData').then(d => {
            if (!d) return;
            el.playerName.textContent  = d.name  || 'Spieler';
            el.greeting.textContent    = getGreeting();
        });

        showHomescreen();
    }

    function close() {
        isOpen = false;
        if (currentApp) {
            const app = apps.get(currentApp);
            if (app && app.onClose) app.onClose();
            currentApp = null;
        }
        el.wrapper.classList.add('hidden');
        // Screens zurücksetzen
        setActiveScreen('homescreen');
    }

    // ── Navigation ─────────────────────────────────────────────────────

    function showHomescreen() {
        renderGrid();
        setActiveScreen('homescreen');
    }

    function openApp(id) {
        const app = apps.get(id);
        if (!app) return;

        if (currentApp) {
            const prev = apps.get(currentApp);
            if (prev && prev.onClose) prev.onClose();
        }

        currentApp = id;
        el.appTitle.textContent = app.name;
        el.appContent.innerHTML = app.render ? app.render() : '';

        setActiveScreen('app-view');

        if (app.onOpen) app.onOpen(el.appContent);
    }

    function goHome() {
        if (currentApp) {
            const app = apps.get(currentApp);
            if (app && app.onClose) app.onClose();
            currentApp = null;
        }
        showHomescreen();
    }

    function setActiveScreen(id) {
        document.querySelectorAll('.screen').forEach(s => s.classList.remove('active'));
        const target = document.getElementById(id);
        if (target) target.classList.add('active');
    }

    // ── App-Grid rendern ───────────────────────────────────────────────

    function renderGrid() {
        el.appGrid.innerHTML = '';
        for (const [id, app] of apps) {
            const item = document.createElement('div');
            item.className = 'app-icon';
            item.innerHTML = `
                <div class="app-icon-bg" style="background:${app.background || 'var(--bg-3)'}">
                    ${app.icon || ''}
                </div>
                <span class="app-icon-label">${app.name}</span>
            `;
            item.addEventListener('click', () => openApp(id));
            el.appGrid.appendChild(item);
        }
    }

    // ── Zeit & Begrüßung ───────────────────────────────────────────────

    function updateTime(timeStr) {
        if (el.statusTime) el.statusTime.textContent = timeStr;
    }

    function getCurrentTimeString() {
        const now = new Date();
        return `${String(now.getHours()).padStart(2,'0')}:${String(now.getMinutes()).padStart(2,'0')}`;
    }

    function getGreeting() {
        const h = new Date().getHours();
        if (h <  5) return 'Gute Nacht';
        if (h < 12) return 'Guten Morgen';
        if (h < 18) return 'Guten Tag';
        return 'Guten Abend';
    }

    // ── Voice-Indikator ────────────────────────────────────────────────

    function updateVoice(talking) {
        if (!el.voiceInd) return;
        el.voiceInd.classList.toggle('active', talking);
    }

    // ── Modul-Loader ───────────────────────────────────────────────────

    function loadModules(modules) {
        modules.forEach(name => {
            const link   = document.createElement('link');
            link.rel     = 'stylesheet';
            link.href    = `../modules/${name}/style.css`;
            document.head.appendChild(link);

            const script = document.createElement('script');
            script.src   = `../modules/${name}/script.js`;
            document.head.appendChild(script);
        });
    }

    // ── NUI-Nachrichten ────────────────────────────────────────────────

    function handleNUIMessage(msg) {
        switch (msg.action) {
            case 'open':       open(msg.data || {});                    break;
            case 'close':      close();                                  break;
            case 'updateTime': updateTime((msg.data || {}).time || ''); break;
            case 'voiceState': updateVoice((msg.data || {}).talking);   break;
        }
    }

    // ── Öffentliche API ────────────────────────────────────────────────

    return { init, registerApp, openApp, goHome, nuiPost };
})();

// ─── Globale Helfer für App-Skripte ───────────────────────────────────────

/** App registrieren — wird von jedem App-Script aufgerufen */
window.registerApp = app => PhoneManager.registerApp(app);

/** NUI-Request aus einer App heraus */
window.nuiPost = (endpoint, data) => nuiPost(endpoint, data);

// ─── Start ────────────────────────────────────────────────────────────────

document.addEventListener('DOMContentLoaded', () => PhoneManager.init());
