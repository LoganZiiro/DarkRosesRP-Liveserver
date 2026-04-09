/* ══════════════════════════════════════════════════════════════════════════
   HOMELANDS PHONE — App: Telefon
══════════════════════════════════════════════════════════════════════════ */

window.registerApp({
    id:   'phone',
    name: 'Telefon',

    background: 'linear-gradient(145deg, #0D2B14, #0A1A0A)',

    icon: `<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#4CAF7D"
                stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
        <path d="M22 16.92v3a2 2 0 0 1-2.18 2A19.8 19.8 0 0 1 2.1 5.18 2 2 0 0 1 4.11 3h3a2 2 0 0 1 2 1.72
                 c.13 1 .37 1.97.72 2.9a2 2 0 0 1-.45 2.11L8.09 10.91a16 16 0 0 0 6 6l1.27-1.27
                 a2 2 0 0 1 2.11-.45c.93.35 1.9.6 2.9.72A2 2 0 0 1 22 16.92z"/>
    </svg>`,

    // ── HTML-Vorlage ──────────────────────────────────────────────────────

    render() {
        const dialKeys = [
            { main: '1',  sub: ''    },
            { main: '2',  sub: 'ABC' },
            { main: '3',  sub: 'DEF' },
            { main: '4',  sub: 'GHI' },
            { main: '5',  sub: 'JKL' },
            { main: '6',  sub: 'MNO' },
            { main: '7',  sub: 'PQRS'},
            { main: '8',  sub: 'TUV' },
            { main: '9',  sub: 'WXYZ'},
            { main: '*',  sub: ''    },
            { main: '0',  sub: '+'   },
            { main: '#',  sub: ''    },
        ];

        const keysHtml = dialKeys.map(k => `
            <button class="dialpad-key" data-key="${k.main}">
                <span class="key-main">${k.main}</span>
                <span class="key-sub">${k.sub}</span>
            </button>
        `).join('');

        return `
            <div class="phone-app">

                <div class="phone-display">
                    <span class="phone-display-number empty" id="phone-number-display">Nummer eingeben…</span>
                    <button class="phone-delete-btn" id="phone-delete-btn">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                             stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M21 4H8l-7 8 7 8h13a2 2 0 0 0 2-2V6a2 2 0 0 0-2-2z"/>
                            <line x1="18" y1="9" x2="12" y2="15"/>
                            <line x1="12" y1="9" x2="18" y2="15"/>
                        </svg>
                    </button>
                </div>

                <div class="phone-divider"></div>

                <div class="dialpad">${keysHtml}</div>

                <div class="phone-actions">
                    <button class="call-btn disabled" id="phone-call-btn">
                        <svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="#fff"
                             stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M22 16.92v3a2 2 0 0 1-2.18 2A19.8 19.8 0 0 1 2.1 5.18
                                     A2 2 0 0 1 4.11 3h3a2 2 0 0 1 2 1.72c.13 1 .37 1.97.72 2.9
                                     a2 2 0 0 1-.45 2.11L8.09 10.91a16 16 0 0 0 6 6l1.27-1.27
                                     a2 2 0 0 1 2.11-.45c.93.35 1.9.6 2.9.72A2 2 0 0 1 22 16.92z"/>
                        </svg>
                    </button>
                </div>

                <div class="recent-section">
                    <div class="recent-header">Letzte Anrufe</div>
                    <div id="phone-recent-list">
                        <p class="recent-empty">Keine Anrufe vorhanden</p>
                    </div>
                </div>

            </div>
        `;
    },

    // ── Logik ─────────────────────────────────────────────────────────────

    onOpen(container) {
        let number = '';

        const display  = container.querySelector('#phone-number-display');
        const callBtn  = container.querySelector('#phone-call-btn');
        const deleteBtn = container.querySelector('#phone-delete-btn');

        function setNumber(n) {
            number = n;
            if (number) {
                display.textContent = number;
                display.classList.remove('empty');
                callBtn.classList.remove('disabled');
            } else {
                display.textContent = 'Nummer eingeben…';
                display.classList.add('empty');
                callBtn.classList.add('disabled');
            }
        }

        // Tastenfeld
        container.querySelectorAll('.dialpad-key').forEach(btn => {
            btn.addEventListener('click', () => {
                if (number.length >= 15) return;
                setNumber(number + btn.dataset.key);
            });
        });

        // Löschen
        deleteBtn.addEventListener('click', () => setNumber(number.slice(0, -1)));

        // Lang-drücken → alles löschen
        let deleteTimer;
        deleteBtn.addEventListener('mousedown', () => {
            deleteTimer = setTimeout(() => setNumber(''), 600);
        });
        deleteBtn.addEventListener('mouseup',   () => clearTimeout(deleteTimer));
        deleteBtn.addEventListener('mouseleave', () => clearTimeout(deleteTimer));

        // Anruf (Platzhalter — Anruf-System kommt separat)
        callBtn.addEventListener('click', () => {
            if (!number || callBtn.classList.contains('disabled')) return;
            console.log('[Phone] Anruf:', number);
            // TODO: TriggerServerEvent('homelands_phone:call', number)
        });
    },

    onClose() {},
});
