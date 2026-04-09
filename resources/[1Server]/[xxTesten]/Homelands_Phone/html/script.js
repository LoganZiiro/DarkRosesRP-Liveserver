/* ══════════════════════════════════════════════════════════════════════════
   HOMELANDS PHONE — Kern-Controller
══════════════════════════════════════════════════════════════════════════ */

'use strict';

// ─── NUI Basis-URL (berechnet aus window.location, vermeidet ../ Probleme) ──
// Bsp: https://cfx-nui-homelands_phone/html/index.html
//   →  https://cfx-nui-homelands_phone/
const NUI_BASE = window.location.href.replace(/html\/[^/?#]*.*$/, '');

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
    const apps = new Map();

    let isOpen     = false;
    let currentApp = null;

    const el = {};

    // ── Anruf-State ────────────────────────────────────────────────────

    let callTimer     = null;
    let callStartTime = null;
    let currentCall   = null; // { name, number } des Gesprächspartners

    function getInitials(name) {
        return (name || '?').split(' ').map(w => w[0] || '').join('').slice(0, 2).toUpperCase() || '?';
    }

    function startCallTimer() {
        callStartTime = Date.now();
        callTimer = setInterval(() => {
            const elapsed = Math.floor((Date.now() - callStartTime) / 1000);
            const m = String(Math.floor(elapsed / 60)).padStart(2, '0');
            const s = String(elapsed % 60).padStart(2, '0');
            if (el.activeStatus) el.activeStatus.textContent = `${m}:${s}`;
        }, 1000);
    }

    function stopCallTimer() {
        if (callTimer) { clearInterval(callTimer); callTimer = null; }
        callStartTime = null;
    }

    // Eingehender Anruf anzeigen
    function showIncomingCall(data) {
        currentCall = data;
        el.incomingName.textContent   = data.name   || data.number || 'Unbekannt';
        el.incomingAvatar.textContent = getInitials(data.name || data.number || '?');
        el.incomingOverlay.classList.remove('hidden');
    }

    // Ausgehender Anruf (klingelt beim Ziel)
    function showCallingState(data) {
        currentCall = { name: data.number, number: data.number };
        el.activeName.textContent   = data.number || 'Unbekannt';
        el.activeAvatar.textContent = getInitials(data.number);
        el.activeStatus.textContent = 'Rufe an…';
        el.activeOverlay.classList.remove('hidden');
        el.activeOverlay.classList.add('calling');
    }

    // Anruf wurde verbunden → Timer starten
    function showActiveCall() {
        // Für den Empfänger: incoming-Overlay ersetzen durch active-Overlay
        el.incomingOverlay.classList.add('hidden');
        if (currentCall) {
            el.activeName.textContent   = currentCall.name   || currentCall.number || 'Unbekannt';
            el.activeAvatar.textContent = getInitials(currentCall.name || currentCall.number || '?');
        }
        el.activeOverlay.classList.remove('hidden', 'calling');
        el.activeStatus.textContent = '00:00';
        startCallTimer();
    }

    // Anruf beendet
    function endCallUI() {
        stopCallTimer();
        el.incomingOverlay.classList.add('hidden');
        el.activeOverlay.classList.remove('calling');
        el.activeOverlay.classList.add('hidden');
        currentCall = null;
    }

    // Anruf fehlgeschlagen (kein Anschluss / besetzt)
    function callFailed(reason) {
        const msgs = { unavailable: 'Kein Anschluss', busy: 'Besetzt' };
        el.activeName.textContent   = msgs[reason] || 'Kein Anschluss';
        el.activeAvatar.textContent = '!';
        el.activeStatus.textContent = '';
        el.activeOverlay.classList.remove('hidden', 'calling');
        setTimeout(() => el.activeOverlay.classList.add('hidden'), 2500);
        currentCall = null;
    }

    // ── Initialisierung ────────────────────────────────────────────────

    function init() {
        el.wrapper    = document.getElementById('phone-wrapper');
        el.appGrid    = document.getElementById('app-grid');
        el.appContent = document.getElementById('app-content');
        el.appTitle   = document.getElementById('app-title');
        el.statusTime = document.getElementById('status-time');
        el.voiceInd   = document.getElementById('voice-indicator');
        el.greeting   = document.getElementById('homescreen-greeting');
        el.playerName = document.getElementById('homescreen-name');

        // Anruf-Overlay-Elemente
        el.incomingOverlay = document.getElementById('incoming-call-overlay');
        el.incomingName    = document.getElementById('incoming-name');
        el.incomingAvatar  = document.getElementById('incoming-avatar');
        el.activeOverlay   = document.getElementById('active-call-overlay');
        el.activeName      = document.getElementById('active-name');
        el.activeAvatar    = document.getElementById('active-avatar');
        el.activeStatus    = document.getElementById('active-status');

        document.getElementById('back-btn').addEventListener('click', goHome);
        document.getElementById('home-btn').addEventListener('click', goHome);

        // Anruf-Buttons
        document.getElementById('btn-accept').addEventListener('click',  () => nuiPost('phone:accept'));
        document.getElementById('btn-decline').addEventListener('click', () => nuiPost('phone:decline'));
        document.getElementById('btn-hangup').addEventListener('click',  () => nuiPost('phone:hangup'));

        // Bug-Fix: ESC muss im Browser abgefangen werden,
        // da SetNuiFocus(true,true) alle Tasten-Events vom Lua-Thread fernhält.
        document.addEventListener('keydown', e => {
            if (e.key === 'Escape' && isOpen) {
                nuiPost('close');
                close();
            }
        });

        // NUI-Nachrichten empfangen
        window.addEventListener('message', e => handleNUIMessage(e.data));

        updateTime(getCurrentTimeString());
    }

    // ── App-Registry ───────────────────────────────────────────────────

    function registerApp(app) {
        if (!app.id || !app.name) {
            console.warn('[Phone] App-Registrierung fehlerhaft:', app);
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
        if (Array.isArray(data.modules) && data.modules.length) {
            loadModules(data.modules);
        }

        nuiPost('getPlayerData').then(d => {
            if (!d) return;
            el.playerName.textContent = d.name || 'Spieler';
            el.greeting.textContent   = getGreeting();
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
        const t = document.getElementById(id);
        if (t) t.classList.add('active');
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
    // Nutzt NUI_BASE statt ../ — zuverlässiger in FiveM NUI

    function loadModules(modules) {
        modules.forEach(name => {
            const link = document.createElement('link');
            link.rel   = 'stylesheet';
            link.href  = `${NUI_BASE}modules/${name}/style.css`;
            document.head.appendChild(link);

            const script = document.createElement('script');
            script.src   = `${NUI_BASE}modules/${name}/script.js`;
            document.head.appendChild(script);
        });
    }

    // ── NUI-Nachrichten ────────────────────────────────────────────────

    function handleNUIMessage(msg) {
        const d = msg.data || {};
        switch (msg.action) {
            case 'open':               open(d);                          break;
            case 'close':              close();                          break;
            case 'updateTime':         updateTime(d.time || '');        break;
            case 'voiceState':         updateVoice(d.talking);          break;
            case 'phone:incoming':     showIncomingCall(d);             break;
            case 'phone:calling':      showCallingState(d);             break;
            case 'phone:callConnected':showActiveCall();                 break;
            case 'phone:callEnded':    endCallUI();                      break;
            case 'phone:callFailed':   callFailed(d.reason);            break;
        }
    }

    return { init, registerApp };
})();

// ─── Globale Helfer für App-Skripte ───────────────────────────────────────

// registerApp: Arrow-Function auf die IIFE-interne Funktion — kein Konflikt
window.registerApp = app => PhoneManager.registerApp(app);

// nuiPost: function-Declaration im globalen Scope setzt window.nuiPost bereits.
// KEINE Neuzuweisung — das würde window.nuiPost auf sich selbst zeigen lassen (→ Stack-Overflow).

// ─── App-Scripts dynamisch laden ──────────────────────────────────────────
// Verwendet NUI_BASE statt relativer ../apps/ Pfade.
// Alle 4 Apps werden geladen bevor der Spieler das Handy öffnen kann.

function loadAppScripts(names) {
    names.forEach(name => {
        // CSS
        const link = document.createElement('link');
        link.rel   = 'stylesheet';
        link.href  = `${NUI_BASE}apps/${name}/${name}.css`;
        document.head.appendChild(link);

        // JS
        const script = document.createElement('script');
        script.src   = `${NUI_BASE}apps/${name}/${name}.js`;
        script.onerror = () => console.warn(`[Phone] App '${name}' konnte nicht geladen werden`);
        document.head.appendChild(script);
    });
}

// ─── Start ────────────────────────────────────────────────────────────────

document.addEventListener('DOMContentLoaded', () => {
    PhoneManager.init();
    loadAppScripts(['phone', 'contacts', 'messages', 'settings']);
});
