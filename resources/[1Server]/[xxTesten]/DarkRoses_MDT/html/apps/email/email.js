class EmailApp {
    constructor() {
        this.accounts = [];
        this.selectedAccountId = null;
        this.messages = {
            inbox: {},
            sent: {}
        };
        this.maxAccounts = 3;
        this.modalOpen = false;
        this.themeDark = true;

        this.elements = {};
        this.init();
    }

    init() {
        this.cacheElements();
        this.bindEvents();
        this.requestInitialData();
    }

    cacheElements() {
        this.elements.accountList = document.getElementById('email-account-list');
        this.elements.selectedAddress = document.getElementById('email-selected-address');
        this.elements.selectedMeta = document.getElementById('email-selected-meta');
        this.elements.composeBtn = document.getElementById('email-compose-btn');
        this.elements.inboxBtn = document.getElementById('email-inbox-btn');
        this.elements.sentBtn = document.getElementById('email-sent-btn');
        this.elements.content = document.getElementById('email-content');
        this.elements.emptyCreate = document.getElementById('email-empty-create');
        this.elements.newAccountBtn = document.getElementById('email-new-account-btn');
        this.elements.refreshBtn = document.getElementById('email-refresh-btn');
        this.elements.modal = document.getElementById('email-account-modal');
        this.elements.accountForm = document.getElementById('email-account-form');
        this.elements.localPartInput = document.getElementById('email-local-part');
        this.elements.labelInput = document.getElementById('email-label');
        this.elements.passwordInput = document.getElementById('email-password');
        this.elements.composeDrawer = document.getElementById('email-compose-drawer');
        this.elements.composeForm = document.getElementById('email-compose-form');
        this.elements.composeFrom = document.getElementById('email-compose-from');
        this.elements.composeTo = document.getElementById('email-compose-to');
        this.elements.composeSubject = document.getElementById('email-compose-subject');
        this.elements.composeBody = document.getElementById('email-compose-body');
        this.elements.composePasswordRow = document.querySelector('.email-form__row--password');
        this.elements.composePasswordInput = document.getElementById('email-compose-password');
        this.elements.toast = document.getElementById('email-toast');
        this.elements.toastIcon = document.getElementById('email-toast-icon');
        this.elements.toastMessage = document.getElementById('email-toast-message');
    }

    bindEvents() {
        this.elements.newAccountBtn?.addEventListener('click', () => this.openAccountModal());
        this.elements.emptyCreate?.addEventListener('click', () => this.openAccountModal());
        this.elements.refreshBtn?.addEventListener('click', () => this.refreshData());

        this.elements.accountForm?.addEventListener('submit', (event) => {
            event.preventDefault();
            this.handleCreateAccount();
        });

        document.querySelectorAll('[data-email-modal-close]')
            .forEach(btn => btn.addEventListener('click', () => this.closeAccountModal()));

        this.elements.composeBtn?.addEventListener('click', () => this.openCompose());
        document.getElementById('email-compose-close')?.addEventListener('click', () => this.closeCompose());
        document.getElementById('email-compose-cancel')?.addEventListener('click', () => this.closeCompose());

        this.elements.composeForm?.addEventListener('submit', (event) => {
            event.preventDefault();
            this.handleSendEmail();
        });

        this.elements.inboxBtn?.addEventListener('click', () => {
            this.renderMessageList('inbox');
            this.updateFolderButtons('inbox');
        });
        this.elements.sentBtn?.addEventListener('click', () => {
            this.renderMessageList('sent');
            this.updateFolderButtons('sent');
        });

        window.addEventListener('message', (event) => this.handleMessage(event.data));
        window.addEventListener('beforeunload', () => this.cleanup());
    }

    requestInitialData() {
        this.postToParent('email:init');
    }

    handleMessage(data) {
        if (!data || !data.type) return;

        switch (data.type) {
            case 'themeChange':
                this.applyTheme(data.darkMode);
                break;
            case 'email:initData':
                this.handleInitialPayload(data.data);
                break;
            case 'email:accountCreated':
                this.handleAccountCreated(data.data);
                break;
            case 'email:accountError':
                this.showToast((data.data && data.data.message) || 'Unbekannter Fehler', 'error');
                break;
            case 'email:accountRemoved':
                this.handleAccountRemoved(data.data && data.data.accountId);
                break;
            case 'email:messages':
                this.handleMessages(data.data);
                break;
            case 'email:sendResult':
                this.handleSendResult(data.data);
                break;
        }
    }

    handleInitialPayload(payload = {}) {
        console.log('[EmailApp] DEBUG: Received initial payload:', payload);
        
        if (Array.isArray(payload.accounts)) {
            this.accounts = payload.accounts;
            console.log('[EmailApp] DEBUG: Accounts loaded:', this.accounts);
        } else {
            console.log('[EmailApp] DEBUG: No accounts array found in payload');
        }
        
        this.messages.inbox = payload.inbox || {};
        this.messages.sent = payload.sent || {};
        this.selectedAccountId = payload.selectedAccountId || (this.accounts[0]?.id ?? null);

        console.log('[EmailApp] DEBUG: Selected account ID:', this.selectedAccountId);
        
        this.renderAccounts();
        if (this.selectedAccountId) {
            this.selectAccount(this.selectedAccountId);
        }
    }

    handleAccountCreated(payload) {
        if (!payload || !payload.account) return;

        this.accounts.push(payload.account);
        this.renderAccounts();
        this.selectAccount(payload.account.id);
        this.showToast('E-Mail-Adresse erstellt', 'success');
        this.closeAccountModal();
    }

    handleAccountRemoved(accountId) {
        this.accounts = this.accounts.filter(acc => acc.id !== accountId);
        this.renderAccounts();
        if (this.selectedAccountId === accountId) {
            this.selectedAccountId = this.accounts[0]?.id ?? null;
            if (this.selectedAccountId) {
                this.selectAccount(this.selectedAccountId);
            } else {
                this.resetMainView();
            }
        }
    }

    handleMessages(payload = {}) {
        const { accountId, folder, messages } = payload;
        if (!accountId || !folder) return;

        if (!this.messages[folder]) {
            this.messages[folder] = {};
        }

        this.messages[folder][accountId] = messages;

        if (this.selectedAccountId === accountId) {
            this.renderMessageList(folder);
        }
    }

    handleSendResult(payload = {}) {
        if (payload.success) {
            this.showToast('E-Mail gesendet', 'success');
            this.closeCompose();
            this.refreshData();
        } else {
            this.showToast(payload.message || 'Senden fehlgeschlagen', 'error');
        }
    }

    renderAccounts() {
        const list = this.elements.accountList;
        if (!list) return;

        list.innerHTML = '';

        if (this.accounts.length === 0) {
            const empty = document.createElement('div');
            empty.className = 'email-account-limit';
            empty.textContent = 'Noch keine Adresse angelegt. Lege eine neue Adresse an, um loszulegen.';
            list.appendChild(empty);
            return;
        }

        if (this.accounts.length >= this.maxAccounts) {
            const limit = document.createElement('div');
            limit.className = 'email-account-limit';
            limit.textContent = 'Maximale Anzahl von drei E-Mail-Adressen erreicht.';
            list.appendChild(limit);
        }

        this.accounts.forEach(account => {
            const card = this.renderAccountCard(account);
            list.appendChild(card);
        });

        this.updateAccountButtons();
    }

    renderAccountCard(account) {
        const card = document.createElement('div');
        card.className = 'email-account-card';
        if (account.id === this.selectedAccountId) {
            card.classList.add('email-account-card--active');
        }

        card.innerHTML = `
            <div class="email-account-card__primary">
                <span>📨</span>
                <div>
                    <strong>${account.email}</strong>
                    ${account.label ? `<div class="email-account-card__meta">${account.label}</div>` : ''}
                </div>
            </div>
            <div class="email-account-card__manage">
                <span class="email-account-card__badge">${account.isPrimary ? 'Standard' : 'Zusätzlich'}</span>
                ${account.isPrimary ? '' : '<button data-email-remove>Entfernen</button>'}
            </div>
        `;

        card.addEventListener('click', (event) => {
            if (event.target && event.target.matches('[data-email-remove]')) {
                event.stopPropagation();
                this.removeAccount(account);
                return;
            }
            this.selectAccount(account.id);
        });

        return card;
    }

    selectAccount(accountId) {
        this.selectedAccountId = accountId;
        this.renderAccounts();

        const account = this.accounts.find(acc => acc.id === accountId);
        if (!account) {
            this.resetMainView();
            return;
        }

        this.elements.selectedAddress.textContent = account.email;
        const metaParts = [];
        if (account.label) metaParts.push(account.label);
        metaParts.push(account.isPrimary ? 'Standardadresse' : 'Zusätzliche Adresse');
        this.elements.selectedMeta.textContent = metaParts.join(' • ');

        this.elements.composeFrom.value = account.email;
        this.elements.composeBtn.disabled = false;
        this.elements.inboxBtn.disabled = false;
        this.elements.sentBtn.disabled = false;

        if (!this.messages.inbox[accountId]) {
            this.postToParent('email:fetchMessages', { accountId, folder: 'inbox' });
            this.updateFolderButtons('inbox');
        } else {
            this.renderMessageList('inbox');
            this.updateFolderButtons('inbox');
        }
    }

    resetMainView() {
        this.elements.selectedAddress.textContent = 'Keine Adresse ausgewählt';
        this.elements.selectedMeta.textContent = 'Wähle oder erstelle ein Konto, um zu starten.';
        this.elements.composeBtn.disabled = true;
        this.elements.inboxBtn.disabled = true;
        this.elements.sentBtn.disabled = true;
        this.elements.composeFrom.value = '';
        this.renderEmptyState();
    }

    renderEmptyState() {
        if (!this.elements.content) return;

        this.elements.content.innerHTML = `
            <div class="email-empty-state">
                <div class="email-empty-state__icon">📭</div>
                <h2>Keine Nachrichten</h2>
                <p>Keine Nachrichten für dieses Konto vorhanden. Schreib die erste E-Mail!</p>
                <button class="email-btn email-btn--accent" ${this.selectedAccountId ? '' : 'disabled'}>Neue Nachricht</button>
            </div>
        `;

        this.elements.content.querySelector('button')?.addEventListener('click', () => {
            if (!this.selectedAccountId) return;
            this.openCompose();
        });
    }

    renderMessageList(folder) {
        const accountId = this.selectedAccountId;
        if (!accountId) return;

        const messages = this.messages[folder]?.[accountId];
        if (!messages || messages.length === 0) {
            this.renderEmptyState();
            return;
        }

        const container = document.createElement('div');
        container.className = 'email-message-list';

        messages.forEach(message => {
            container.appendChild(this.renderMessageCard(message));
        });

        this.elements.content.innerHTML = '';
        this.elements.content.appendChild(container);
    }

    updateFolderButtons(active) {
        if (!this.elements.inboxBtn || !this.elements.sentBtn) return;
        this.elements.inboxBtn.classList.toggle('email-btn--active', active === 'inbox');
        this.elements.sentBtn.classList.toggle('email-btn--active', active === 'sent');
    }

    renderMessageCard(message) {
        const card = document.createElement('article');
        card.className = 'email-message-card';
        card.innerHTML = `
            <div class="email-message-card__header">
                <span class="email-message-card__subject">${message.subject || '(kein Betreff)'}</span>
                <span class="email-message-card__timestamp">${message.timestamp || ''}</span>
            </div>
            <div class="email-message-card__excerpt">${message.preview || message.body?.slice(0, 140) || ''}</div>
            <div class="email-message-card__footer">
                <span>${message.from || message.to || ''}</span>
                <span>${message.folder === 'sent' ? 'Gesendet' : 'Eingang'}</span>
            </div>
        `;
        return card;
    }

    updateAccountButtons() {
        const limitReached = this.accounts.length >= this.maxAccounts;
        this.elements.newAccountBtn.disabled = limitReached;
        if (this.elements.emptyCreate) {
            this.elements.emptyCreate.disabled = limitReached;
        }
    }

    openAccountModal() {
        if (this.accounts.length >= this.maxAccounts) {
            this.showToast('Du kannst maximal drei Adressen erstellen.', 'error');
            return;
        }

        this.modalOpen = true;
        this.elements.modal.hidden = false;
        this.elements.localPartInput.value = '';
        this.elements.labelInput.value = '';
        this.elements.passwordInput.value = '';
        this.elements.localPartInput.focus();
    }

    closeAccountModal() {
        this.modalOpen = false;
        this.elements.modal.hidden = true;
    }

    handleCreateAccount() {
        const localPart = this.elements.localPartInput.value.trim().toLowerCase();
        const label = this.elements.labelInput.value.trim();
        const password = this.elements.passwordInput.value;

        if (!/^[a-z0-9._]+$/.test(localPart)) {
            this.showToast('Adresse darf nur Buchstaben, Zahlen, Punkt und Unterstrich enthalten.', 'error');
            return;
        }

        if (password.length < 6) {
            this.showToast('Passwort muss mindestens 6 Zeichen lang sein.', 'error');
            return;
        }

        this.postToParent('email:createAccount', {
            localPart,
            label: label || null,
            password
        });
    }

    removeAccount(account) {
        if (!confirm(`Adresse ${account.email} wirklich entfernen?`)) {
            return;
        }

        this.postToParent('email:removeAccount', {
            accountId: account.id
        });
    }

    openCompose() {
        const account = this.accounts.find(acc => acc.id === this.selectedAccountId);
        if (!account) return;

        this.elements.composeDrawer.hidden = false;
        this.elements.composeFrom.value = account.email;
        this.elements.composeTo.value = '';
        this.elements.composeSubject.value = '';
        this.elements.composeBody.value = '';
        this.elements.composePasswordRow.hidden = account.isPrimary;
        this.elements.composePasswordInput.value = '';
        this.elements.composeTo.focus();
    }

    closeCompose() {
        this.elements.composeDrawer.hidden = true;
    }

    handleSendEmail() {
        const accountId = this.selectedAccountId;
        if (!accountId) return;

        const payload = {
            accountId,
            to: this.elements.composeTo.value.trim(),
            subject: this.elements.composeSubject.value.trim(),
            body: this.elements.composeBody.value.trim(),
            accountPassword: this.elements.composePasswordInput.value,
        };

        if (!payload.to.includes('@')) {
            this.showToast('Bitte eine gültige Empfängeradresse eingeben.', 'error');
            return;
        }

        if (payload.subject.length === 0) {
            this.showToast('Betreff darf nicht leer sein.', 'error');
            return;
        }

        this.postToParent('email:send', payload);
    }

    refreshData() {
        this.postToParent('email:refresh');
    }

    applyTheme(darkMode) {
        this.themeDark = !!darkMode;
        document.querySelector('.email-app')
            ?.classList.toggle('light-mode', !this.themeDark);
    }

    showToast(message, type = 'info') {
        if (!this.elements.toast) return;

        this.elements.toastMessage.textContent = message;

        this.elements.toast.classList.remove('email-toast--success', 'email-toast--error');
        if (type === 'success') {
            this.elements.toastIcon.textContent = '✅';
            this.elements.toast.classList.add('email-toast--success');
        } else if (type === 'error') {
            this.elements.toastIcon.textContent = '⚠️';
            this.elements.toast.classList.add('email-toast--error');
        } else {
            this.elements.toastIcon.textContent = 'ℹ️';
        }

        this.elements.toast.hidden = false;

        clearTimeout(this.toastTimeout);
        this.toastTimeout = setTimeout(() => {
            this.elements.toast.hidden = true;
        }, 3500);
    }

    postToParent(type, data) {
        if (window.parent && window.parent.postMessage) {
            window.parent.postMessage({ type, data }, '*');
        }
    }

    cleanup() {
        clearTimeout(this.toastTimeout);
    }
}

document.addEventListener('DOMContentLoaded', () => {
    console.log('[EmailApp] DOM loaded, initializing EmailApp');
    window.DarkRosesEmailApp = new EmailApp();
    
    // Sende Initialisierungsanfrage an den Server
    console.log('[EmailApp] Sending init request to server');
    window.parent.postMessage({ type: 'email:init' }, '*');
});

