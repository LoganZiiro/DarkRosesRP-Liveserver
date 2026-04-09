/* ══════════════════════════════════════════════════════════════════════════
   HOMELANDS PHONE — App: Einstellungen
   YaCA wird hier nicht verwendet — nur für Telefonate (phone app)
══════════════════════════════════════════════════════════════════════════ */

window.registerApp({
    id:   'settings',
    name: 'Einstellungen',

    background: 'linear-gradient(145deg, #1A1A0D, #111108)',

    icon: `<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#C9A84C"
                stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
        <circle cx="12" cy="12" r="3"/>
        <path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1-2.83 2.83l-.06-.06
                 a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09
                 A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83-2.83
                 l.06-.06A1.65 1.65 0 0 0 4.68 15a1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09
                 A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 2.83-2.83
                 l.06.06A1.65 1.65 0 0 0 9 4.68a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09
                 a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 2.83
                 l-.06.06A1.65 1.65 0 0 0 19.4 9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09
                 a1.65 1.65 0 0 0-1.51 1z"/>
    </svg>`,

    render() {
        return `
            <div class="settings-app">

                <!-- Profil-Karte -->
                <div class="settings-profile">
                    <div class="settings-profile-avatar" id="settings-avatar">?</div>
                    <div class="settings-profile-info">
                        <div class="settings-profile-name" id="settings-name">Lädt…</div>
                        <div class="settings-profile-id"   id="settings-id">Server-ID: –</div>
                    </div>
                </div>

                <!-- Allgemein -->
                <div class="settings-section">
                    <div class="settings-section-title">Allgemein</div>
                    <div class="settings-card">

                        <div class="settings-row">
                            <div class="settings-row-left">
                                <div class="settings-row-icon" style="background:rgba(90,159,224,0.12)">
                                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none"
                                         stroke="#5A9FE0" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                        <rect x="5" y="2" width="14" height="20" rx="2" ry="2"/>
                                        <line x1="12" y1="18" x2="12.01" y2="18"/>
                                    </svg>
                                </div>
                                <div class="settings-row-text">
                                    <div class="settings-row-label">Im Fahrzeug nutzbar</div>
                                    <div class="settings-row-desc">Handy auch während der Fahrt öffnen</div>
                                </div>
                            </div>
                            <div class="toggle on" id="toggle-vehicle"></div>
                        </div>

                        <div class="settings-row">
                            <div class="settings-row-left">
                                <div class="settings-row-icon" style="background:rgba(76,175,125,0.12)">
                                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none"
                                         stroke="#4CAF7D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                        <path d="M18 8h1a4 4 0 0 1 0 8h-1"/>
                                        <path d="M2 8h16v9a4 4 0 0 1-4 4H6a4 4 0 0 1-4-4V8z"/>
                                        <line x1="6"  y1="1" x2="6"  y2="4"/>
                                        <line x1="10" y1="1" x2="10" y2="4"/>
                                        <line x1="14" y1="1" x2="14" y2="4"/>
                                    </svg>
                                </div>
                                <div class="settings-row-text">
                                    <div class="settings-row-label">Benachrichtigungen</div>
                                    <div class="settings-row-desc">Ton bei eingehendem Anruf</div>
                                </div>
                            </div>
                            <div class="toggle on" id="toggle-notif"></div>
                        </div>

                    </div>
                </div>

                <!-- Footer -->
                <div class="settings-footer">
                    <strong>HOMELANDS</strong> Phone · v1.0.0<br>
                    by LoganZiiro
                </div>

            </div>`;
    },

    onOpen(container) {
        nuiPost('getPlayerData').then(d => {
            if (!d) return;
            const av = container.querySelector('#settings-avatar');
            const nm = container.querySelector('#settings-name');
            const id = container.querySelector('#settings-id');
            if (av) av.textContent = (d.name || '?')[0].toUpperCase();
            if (nm) nm.textContent = d.name || 'Spieler';
            if (id) id.textContent = `Server-ID: ${d.serverId || '–'}`;
        });

        const makeToggle = (id, key) => {
            const el = container.querySelector(id);
            if (!el) return;
            el.addEventListener('click', () => {
                el.classList.toggle('on');
                window.nuiPost('settings:save', { [key]: el.classList.contains('on') });
            });
        };

        makeToggle('#toggle-vehicle', 'inVehicle');
        makeToggle('#toggle-notif',   'notifications');
    },

    onClose() {},
});
