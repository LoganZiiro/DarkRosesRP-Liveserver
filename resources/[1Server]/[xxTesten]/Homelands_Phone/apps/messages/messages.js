/* ══════════════════════════════════════════════════════════════════════════
   HOMELANDS PHONE — App: Nachrichten
══════════════════════════════════════════════════════════════════════════ */

window.registerApp({
    id:   'messages',
    name: 'Nachrichten',

    background: 'linear-gradient(145deg, #1A0D2B, #0F0719)',

    icon: `<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#A05AE0"
                stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
        <path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/>
    </svg>`,

    _conversations: [],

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
        return name.split(' ').map(w => w[0]).join('').slice(0,2).toUpperCase();
    },

    // ── HTML-Vorlage ──────────────────────────────────────────────────────

    render() {
        return `
            <div class="messages-app">
                <div class="search-bar">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="11" cy="11" r="8"/>
                        <line x1="21" y1="21" x2="16.65" y2="16.65"/>
                    </svg>
                    <input id="msg-search" type="text" placeholder="Konversation suchen…">
                </div>
                <div class="conv-list scroll-list" id="conv-list"></div>
            </div>`;
    },

    // ── Logik ─────────────────────────────────────────────────────────────

    onOpen(container) {
        this._container = container;

        window.nuiPost('getMessages').then(data => {
            if (data && data.messages) {
                this._buildConversations(data.messages);
                this._renderList(container);
            }
        });

        // Neue Nachrichten empfangen (NUI event)
        this._msgHandler = e => {
            if (e.data.action === 'receiveMessage') {
                this._conversations = [];
                this._buildConversations([...(this._rawMessages || []), e.data.data]);
                this._renderList(container);
            }
        };
        window.addEventListener('message', this._msgHandler);

        this._renderList(container);
    },

    _buildConversations(messages) {
        this._rawMessages = messages;
        const map = new Map();
        messages.forEach(m => {
            const key = m.from;
            if (!map.has(key)) {
                map.set(key, { id: key, name: m.name, messages: [], unread: false });
            }
            map.get(key).messages.push(m);
        });
        this._conversations = [...map.values()];
    },

    _renderList(container) {
        const list = container.querySelector('#conv-list');
        if (!list) return;

        if (!this._conversations.length) {
            list.innerHTML = `
                <div class="empty-state">
                    <svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="1.2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/>
                    </svg>
                    <p>Keine Nachrichten vorhanden</p>
                </div>`;
            return;
        }

        list.innerHTML = this._conversations.map(conv => {
            const last    = conv.messages[conv.messages.length - 1];
            const color   = this._getColor(conv.name);
            const time    = last ? this._formatTime(last.time) : '';
            return `
                <div class="conv-item" data-id="${conv.id}">
                    <div class="avatar" style="background:${color}">${this._initials(conv.name)}</div>
                    <div class="conv-item-info">
                        <div class="conv-item-top">
                            <span class="conv-item-name">${conv.name}</span>
                            <span class="conv-item-time">${time}</span>
                        </div>
                        <div class="conv-item-preview">${last ? last.text : ''}</div>
                    </div>
                    ${conv.unread ? '<div class="conv-unread"></div>' : ''}
                </div>`;
        }).join('');

        list.querySelectorAll('.conv-item').forEach(item => {
            const id   = item.dataset.id;
            const conv = this._conversations.find(c => String(c.id) === id);
            if (conv) item.addEventListener('click', () => this._openChat(container, conv));
        });
    },

    _openChat(container, conv) {
        const color   = this._getColor(conv.name);
        const initials = this._initials(conv.name);

        const app = container.querySelector('.messages-app');
        app.innerHTML = `
            <div class="chat-view">
                <div class="chat-header">
                    <button class="chat-header-back" id="chat-back">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                             stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="15 18 9 12 15 6"/>
                        </svg>
                    </button>
                    <div class="avatar" style="background:${color}">${initials}</div>
                    <span class="chat-header-name">${conv.name}</span>
                </div>
                <div class="chat-messages" id="chat-messages">
                    ${conv.messages.map(m => this._bubbleHtml(m)).join('')}
                </div>
                <div class="chat-input-row">
                    <textarea class="chat-input" id="chat-input" placeholder="Nachricht…" rows="1"></textarea>
                    <button class="chat-send-btn" id="chat-send">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                             stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                            <line x1="22" y1="2" x2="11" y2="13"/>
                            <polygon points="22 2 15 22 11 13 2 9 22 2"/>
                        </svg>
                    </button>
                </div>
            </div>`;

        // Scroll to bottom
        const msgs = app.querySelector('#chat-messages');
        msgs.scrollTop = msgs.scrollHeight;

        // Zurück
        app.querySelector('#chat-back').addEventListener('click', () => {
            app.innerHTML = this.render().replace(/<div class="messages-app">/, '').replace(/<\/div>$/, '');
            // einfacher: neu aufbauen
            container.innerHTML = this.render();
            this._renderList(container);
            container.querySelector('#msg-search').addEventListener('input', e => {
                const q = e.target.value.toLowerCase();
                const filtered = this._conversations.filter(c =>
                    c.name.toLowerCase().includes(q)
                );
                // einfache Re-render mit Filter
            });
        });

        // Input-Größe anpassen
        const input = app.querySelector('#chat-input');
        const send  = app.querySelector('#chat-send');

        input.addEventListener('input', () => {
            input.style.height = 'auto';
            input.style.height = Math.min(input.scrollHeight, 100) + 'px';
            send.classList.toggle('active', input.value.trim().length > 0);
        });

        // Senden
        send.addEventListener('click', () => this._sendMessage(conv, input, msgs));
        input.addEventListener('keydown', e => {
            if (e.key === 'Enter' && !e.shiftKey) {
                e.preventDefault();
                this._sendMessage(conv, input, msgs);
            }
        });
    },

    _sendMessage(conv, input, msgsEl) {
        const text = input.value.trim();
        if (!text) return;

        window.nuiPost('sendMessage', { targetId: conv.id, text });

        const bubble = document.createElement('div');
        bubble.className = 'bubble outgoing';
        bubble.innerHTML = `${text}<div class="bubble-time">Jetzt</div>`;
        msgsEl.appendChild(bubble);
        msgsEl.scrollTop = msgsEl.scrollHeight;

        input.value = '';
        input.style.height = 'auto';
        input.nextElementSibling.classList.remove('active');
    },

    _bubbleHtml(msg) {
        return `
            <div class="bubble incoming">
                ${msg.text}
                <div class="bubble-time">${this._formatTime(msg.time)}</div>
            </div>`;
    },

    _formatTime(ts) {
        if (!ts) return '';
        const d = new Date(ts * 1000);
        return `${String(d.getHours()).padStart(2,'0')}:${String(d.getMinutes()).padStart(2,'0')}`;
    },

    onClose() {
        if (this._msgHandler) window.removeEventListener('message', this._msgHandler);
        this._conversations = [];
    },
});
