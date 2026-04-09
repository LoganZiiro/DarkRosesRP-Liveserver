/* ══════════════════════════════════════════════════════════════════════════
   HOMELANDS PHONE — App: Kontakte
══════════════════════════════════════════════════════════════════════════ */

window.registerApp({
    id:   'contacts',
    name: 'Kontakte',

    background: 'linear-gradient(145deg, #0D1A2B, #070F1A)',

    icon: `<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#5A9FE0"
                stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
        <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/>
        <circle cx="12" cy="7" r="4"/>
    </svg>`,

    // ── Interner State ────────────────────────────────────────────────────

    _contacts:   [],
    _search:     '',
    _container:  null,
    _msgHandler: null,

    // ── Avatar-Farben ─────────────────────────────────────────────────────

    _avatarColors: [
        '#C9A84C','#4CAF7D','#5A9FE0','#E05594','#A05AE0',
        '#E08A5A','#5AE0D4','#E05555',
    ],

    _getColor(name) {
        let hash = 0;
        for (const c of name) hash = (hash * 31 + c.charCodeAt(0)) & 0xFFFFFF;
        return this._avatarColors[Math.abs(hash) % this._avatarColors.length];
    },

    _initials(name) {
        return name.split(' ').map(w => w[0]).join('').slice(0, 2).toUpperCase();
    },

    // ── HTML-Vorlage ──────────────────────────────────────────────────────

    render() {
        return `
            <div class="contacts-app">
                <div class="search-bar">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="11" cy="11" r="8"/>
                        <line x1="21" y1="21" x2="16.65" y2="16.65"/>
                    </svg>
                    <input id="contacts-search" type="text" placeholder="Kontakt suchen…">
                </div>
                <div class="contacts-list scroll-list" id="contacts-list">
                    <div class="empty-state">
                        <svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                             stroke-width="1.2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/>
                            <circle cx="12" cy="7" r="4"/>
                        </svg>
                        <p>Kontakte werden geladen…</p>
                    </div>
                </div>
                <button class="fab-btn" id="contacts-add-btn">
                    <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="2.5" stroke-linecap="round">
                        <line x1="12" y1="5" x2="12" y2="19"/>
                        <line x1="5" y1="12" x2="19" y2="12"/>
                    </svg>
                </button>
            </div>`;
    },

    // ── App-Logik ─────────────────────────────────────────────────────────

    onOpen(container) {
        this._container = container;
        this._contacts  = [];
        this._search    = '';

        // NUI-Message Listener:
        // Kontakte kommen als separate Message (nicht als nuiPost-Antwort),
        // weil die DB-Abfrage server-seitig asynchron läuft.
        this._msgHandler = (e) => {
            const msg = e.data;
            if (msg.action === 'receiveContacts') {
                this._contacts = (msg.data && msg.data.contacts) ? msg.data.contacts : [];
                this._render(container);
            }
        };
        window.addEventListener('message', this._msgHandler);

        // Kontakte beim Server anfordern
        window.nuiPost('getContacts');

        // Suche
        container.querySelector('#contacts-search').addEventListener('input', (e) => {
            this._search = e.target.value.toLowerCase();
            this._render(container);
        });

        // Neuer Kontakt
        container.querySelector('#contacts-add-btn').addEventListener('click', () => {
            this._openAddSheet(container);
        });
    },

    // ── Liste rendern ─────────────────────────────────────────────────────

    _render(container) {
        const list = container.querySelector('#contacts-list');
        if (!list) return;

        const filtered = this._contacts.filter(c =>
            c.name.toLowerCase().includes(this._search) ||
            (c.number || '').includes(this._search)
        );

        if (!filtered.length) {
            list.innerHTML = `
                <div class="empty-state">
                    <svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="1.2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/>
                        <circle cx="12" cy="7" r="4"/>
                    </svg>
                    <p>${this._search ? 'Kein Kontakt gefunden' : 'Noch keine Kontakte.<br>Tippe + um einen hinzuzufügen.'}</p>
                </div>`;
            return;
        }

        list.innerHTML = filtered.map(c => {
            const color    = this._getColor(c.name);
            const initials = this._initials(c.name);
            return `
                <div class="contact-item" data-id="${c.id}">
                    <div class="avatar" style="background:${color}">${initials}</div>
                    <div class="contact-item-info">
                        <div class="contact-item-name">${c.name}</div>
                        <div class="contact-item-number">${c.number || '–'}</div>
                    </div>
                    <div class="contact-item-actions">
                        <button class="contact-action-btn call" title="Anrufen">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                 stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <path d="M22 16.92v3a2 2 0 0 1-2.18 2A19.8 19.8 0 0 1 2.1 5.18
                                         A2 2 0 0 1 4.11 3h3a2 2 0 0 1 2 1.72c.13 1 .37 1.97.72 2.9
                                         a2 2 0 0 1-.45 2.11L8.09 10.91a16 16 0 0 0 6 6l1.27-1.27
                                         a2 2 0 0 1 2.11-.45c.93.35 1.9.6 2.9.72A2 2 0 0 1 22 16.92z"/>
                            </svg>
                        </button>
                        <button class="contact-action-btn msg" title="Nachricht">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                 stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/>
                            </svg>
                        </button>
                    </div>
                </div>`;
        }).join('');

        list.querySelectorAll('.contact-item').forEach(item => {
            const id = parseInt(item.dataset.id);
            const c  = this._contacts.find(x => x.id === id);
            if (!c) return;

            item.querySelector('.call').addEventListener('click', e => {
                e.stopPropagation();
                // TODO: Anruf starten
            });
            item.querySelector('.msg').addEventListener('click', e => {
                e.stopPropagation();
                // TODO: Nachricht öffnen
            });
        });
    },

    // ── Kontakt hinzufügen ────────────────────────────────────────────────

    _openAddSheet(container) {
        const overlay = document.createElement('div');
        overlay.className = 'sheet-overlay';
        overlay.innerHTML = `
            <div class="sheet">
                <div class="sheet-handle"></div>
                <div class="sheet-title">Kontakt hinzufügen</div>
                <div class="form-group">
                    <label class="form-label">Name</label>
                    <input class="form-input" id="new-contact-name" placeholder="Max Mustermann" maxlength="40">
                </div>
                <div class="form-group">
                    <label class="form-label">Nummer</label>
                    <input class="form-input" id="new-contact-number" placeholder="12345"
                           maxlength="15" inputmode="numeric">
                </div>
                <button class="btn-primary" id="save-contact-btn">Speichern</button>
            </div>`;

        container.querySelector('.contacts-app').appendChild(overlay);
        overlay.querySelector('#new-contact-name').focus();

        overlay.querySelector('#save-contact-btn').addEventListener('click', () => {
            const name   = overlay.querySelector('#new-contact-name').value.trim();
            const number = overlay.querySelector('#new-contact-number').value.trim();
            if (!name) return;

            overlay.remove();

            // Server speichert in DB → sendet receiveContacts zurück
            // → wird vom _msgHandler verarbeitet → Liste aktualisiert sich automatisch
            window.nuiPost('saveContact', { name, number });
        });

        overlay.addEventListener('click', e => {
            if (e.target === overlay) overlay.remove();
        });
    },

    // ── Aufräumen ─────────────────────────────────────────────────────────

    onClose() {
        if (this._msgHandler) {
            window.removeEventListener('message', this._msgHandler);
            this._msgHandler = null;
        }
        this._contacts  = [];
        this._search    = '';
        this._container = null;
    },
});
