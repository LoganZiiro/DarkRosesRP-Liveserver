class AdminApp {
    constructor() {
        this.codes = [];
        this.codesBody = document.getElementById('codes-body');
        this.codesCount = document.getElementById('codes-count');
        this.lastCreated = document.getElementById('last-created');
        this.emptyState = document.getElementById('codes-empty');
        this.generateBtn = document.getElementById('generate-code');
        this.appGrid = document.getElementById('admin-app-grid');
        this.views = document.querySelectorAll('[data-admin-view]');
        this.appsBody = document.getElementById('apps-status-body');
        this.appsEmptyState = document.getElementById('apps-status-empty');
        this.refreshAppsBtn = document.getElementById('refresh-app-status');
        this.appStatuses = [];
        this.isUpdatingStatus = false;

        this.init();
    }

    init() {
        this.bindEvents();
        this.showView('home');
    }

    bindEvents() {
        if (this.generateBtn) {
            this.generateBtn.addEventListener('click', () => this.handleGenerate());
        }

        if (this.appGrid) {
            this.appGrid.querySelectorAll('[data-admin-app]').forEach(card => {
                card.addEventListener('click', () => {
                    const app = card.dataset.adminApp;
                    if (app === 'codes') {
                        this.showView('codes');
                        this.requestCodes();
                    } else if (app === 'apps') {
                        this.showView('apps');
                        this.requestAppStatuses();
                    }
                });
            });
        }

        document.querySelectorAll('[data-admin-back]').forEach(btn => {
            btn.addEventListener('click', () => {
                this.showView('home');
                this.setLoading(false);
                this.setAppsLoading(false);
            });
        });

        if (this.refreshAppsBtn) {
            this.refreshAppsBtn.addEventListener('click', () => {
                this.requestAppStatuses();
            });
        }

        window.addEventListener('message', (event) => {
            const payload = event.data || {};
            const type = payload.type;
            const data = payload.data || {};

            if (type === 'themeChange') {
                this.applyTheme(data.darkMode ? true : false);
                return;
            }

            if (type === 'adminCodes:listResponse') {
                this.updateCodes(data.codes || []);
                return;
            }

            if (type === 'adminCodes:newResponse') {
                this.handleNewCode(data.code);
                return;
            }

            if (type === 'adminCodes:deletedResponse') {
                this.removeCode(data.code);
                return;
            }

            if (type === 'adminCodes:errorResponse') {
                this.showToast(data.message || 'Fehler beim Verarbeiten');
                this.setLoading(false);
                return;
            }

            if (type === 'adminNavigate') {
                if (data && data.view) {
                    this.showView(data.view);
                    if (data.view === 'codes') {
                        this.requestCodes();
                    }
                    if (data.view === 'apps') {
                        this.requestAppStatuses();
                    }
                }
                return;
            }

            if (type === 'adminApps:statusList') {
                this.updateAppStatuses(data || []);
                return;
            }

            if (type === 'adminApps:statusUpdated') {
                this.applyAppStatusUpdate(data);
                return;
            }

            if (type === 'adminApps:statusBroadcast') {
                this.applyAppStatusUpdate(data, { silent: true });
                return;
            }

            if (type === 'adminApps:statusError') {
                this.showToast((data && data.message) || 'App-Status konnte nicht aktualisiert werden');
                this.setAppsLoading(false);
                this.isUpdatingStatus = false;
                this.renderAppStatuses();
                return;
            }
        });
    }

    applyTheme(darkMode) {
        const root = document.querySelector('.admin-app');
        if (!root) return;
        root.classList.toggle('dark-mode', darkMode);
    }

    showView(view) {
        if (!this.views) return;
        this.views.forEach(section => {
            if (section.dataset.adminView === view) {
                section.removeAttribute('hidden');
            } else {
                section.setAttribute('hidden', '');
            }
        });
    }

    requestCodes() {
        this.setLoading(true);
        window.parent.postMessage({ type: 'adminCodes:listRequest' }, '*');
    }

    requestAppStatuses() {
        this.setAppsLoading(true);
        window.parent.postMessage({ type: 'adminApps:statusListRequest' }, '*');
    }

    handleGenerate() {
        this.setLoading(true);
        window.parent.postMessage({ type: 'adminCodes:generateRequest' }, '*');
    }

    handleNewCode(codeData) {
        if (!codeData) return;
        this.codes = [codeData, ...this.codes];
        this.render();
        this.showToast(`Neuer Code erstellt: ${codeData.code}`);
        this.setLoading(false);
    }

    removeCode(code) {
        if (!code) return;
        this.codes = this.codes.filter(item => item.code !== code);
        this.render();
        this.showToast(`Code ${code} wurde gelöscht`);
        this.setLoading(false);
    }

    updateCodes(codes) {
        this.codes = codes;
        this.render();
        this.setLoading(false);
    }

    updateAppStatuses(list) {
        const previousState = this.appStatuses.reduce((acc, entry) => {
            acc[entry.app] = entry.pendingStatus || entry.status;
            return acc;
        }, {});

        this.appStatuses = Array.isArray(list) ? list.map(item => ({
            app: item.app,
            status: item.status || 'available',
            updatedAt: item.updatedAt,
            updatedBy: item.updatedBy,
            pendingStatus: previousState[item.app] || null
        })) : [];
        this.appStatuses.sort((a, b) => (a.app || '').localeCompare(b.app || ''));
        this.renderAppStatuses();
        this.setAppsLoading(false);
    }

    applyAppStatusUpdate(entry, options = {}) {
        if (!entry || !entry.app) return;
        const normalized = {
            app: entry.app,
            status: entry.status || 'available',
            updatedAt: entry.updatedAt,
            updatedBy: entry.updatedBy
        };

        const index = this.appStatuses.findIndex(item => item.app === entry.app);
        if (index >= 0) {
            normalized.buttonRef = this.appStatuses[index].buttonRef;
            normalized.pendingStatus = null;
            this.appStatuses[index] = normalized;
        } else {
            normalized.buttonRef = null;
            normalized.pendingStatus = null;
            this.appStatuses.push(normalized);
        }

        this.appStatuses.sort((a, b) => (a.app || '').localeCompare(b.app || ''));
        this.renderAppStatuses();

        if (!options.silent) {
            this.showToast(`Status für ${this.formatAppName(entry.app)} aktualisiert: ${this.translateStatus(entry.status)}`);
        }

        this.setAppsLoading(false);
        this.isUpdatingStatus = false;

        const entryState = this.appStatuses.find(item => item.app === entry.app);
        if (entryState) {
            entryState.pendingStatus = entry.status;
            if (entryState.buttonRef) {
                this.resetUpdateButton(entryState.buttonRef);
                entryState.buttonRef = null;
            }
        }
    }

    render() {
        if (!this.codesBody) return;

        this.codesBody.innerHTML = '';

        if (this.codes.length === 0) {
            this.codesCount.textContent = '0';
            this.lastCreated.textContent = '–';
            this.emptyState.style.display = 'block';
            return;
        }

        this.emptyState.style.display = 'none';
        this.codesCount.textContent = String(this.codes.length);

        const latest = this.codes[0];
        if (latest?.createdAt) {
            this.lastCreated.textContent = this.formatTimestamp(latest.createdAt);
        }

        this.codes.forEach(code => {
            const row = document.createElement('div');
            row.className = 'table-row';
            row.innerHTML = `
                <span class="code-pill">${code.code}</span>
                <span class="role-pill">${code.role || 'user'}</span>
                <span>${this.formatTimestamp(code.createdAt)}</span>
                <span class="action-group">
                    <button class="icon-btn" data-copy="${code.code}">📋</button>
                    <button class="icon-btn delete" data-delete="${code.code}">🗑️</button>
                </span>
            `;

            row.querySelector('[data-copy]').addEventListener('click', () => {
                this.copyToClipboard(code.code);
            });

            row.querySelector('[data-delete]').addEventListener('click', () => {
                this.deleteCode(code.code);
            });

            this.codesBody.appendChild(row);
        });
    }

    renderAppStatuses() {
        if (!this.appsBody) return;

        this.appsBody.innerHTML = '';

        if (!this.appStatuses || this.appStatuses.length === 0) {
            if (this.appsEmptyState) {
                this.appsEmptyState.style.display = 'block';
            }
            return;
        }

        if (this.appsEmptyState) {
            this.appsEmptyState.style.display = 'none';
        }

        const statusOptions = [
            { key: 'available', label: this.translateStatus('available') },
            { key: 'maintenance', label: this.translateStatus('maintenance') },
            { key: 'soon', label: this.translateStatus('soon') }
        ];

        this.appStatuses.forEach(item => {
            const row = document.createElement('div');
            row.className = 'table-row';

            const optionsMarkup = statusOptions.map(option => {
                const selected = item.status === option.key ? 'selected' : '';
                return `<option value="${option.key}" ${selected}>${option.label}</option>`;
            }).join('');

            row.innerHTML = `
                <span class="app-name">${this.formatAppName(item.app)}</span>
                <span>
                    <span class="status-badge ${this.getStatusClass(item.status)}">
                        ${this.translateStatus(item.status)}
                    </span>
                </span>
                <span>${this.formatTimestamp(item.updatedAt)}</span>
                <span>${this.formatIdentifier(item.updatedBy)}</span>
                <span class="action-group">
                    <select data-status-select="${item.app}">
                        ${optionsMarkup}
                    </select>
                    <button type="button" class="update-btn" data-update-app="${item.app}">Speichern</button>
                </span>
            `;

            const select = row.querySelector('[data-status-select]');
            const button = row.querySelector('[data-update-app]');

        if (select) {
            select.addEventListener('change', () => {
                const changed = select.value !== item.status;
                this.toggleUpdateButton(button, changed);
                this.updateBadge(row, select.value);
                item.pendingStatus = changed ? select.value : null;
            });
        }

        if (button) {
            button.disabled = true;
            button.dataset.app = item.app;
            item.buttonRef = button;
            button.addEventListener('click', () => {
                if (this.isUpdatingStatus) return;
                item.buttonRef = button;
                const newStatus = item.pendingStatus || item.status;
                this.submitAppStatus(item.app, newStatus, button);
            });
        }

            this.appsBody.appendChild(row);
        });
    }

    updateBadge(row, statusKey) {
        const badge = row.querySelector('.status-badge');
        if (!badge) return;
        badge.className = `status-badge ${this.getStatusClass(statusKey)}`;
        badge.textContent = this.translateStatus(statusKey);
    }

    toggleUpdateButton(button, enabled) {
        if (!button) return;
        button.disabled = !enabled;
    }

    submitAppStatus(app, status, button) {
        this.isUpdatingStatus = true;
        if (button) {
            button.disabled = true;
            button.dataset.originalText = button.dataset.originalText || button.textContent;
            button.textContent = 'Speichern...';
        }

        window.parent.postMessage({
            type: 'adminApps:updateStatusRequest',
            data: { app, status }
        }, '*');
    }

    resetUpdateButton(button) {
        if (!button) return;
        button.textContent = button.dataset.originalText || 'Speichern';
        button.disabled = true;
    }

    deleteCode(code) {
        window.parent.postMessage({ type: 'adminCodes:deleteRequest', data: { code } }, '*');
        this.setLoading(true);
    }

    copyToClipboard(value) {
        if (navigator.clipboard) {
            navigator.clipboard.writeText(value).then(() => {
                this.showToast(`Code ${value} kopiert`);
            });
        }
    }

    generateLocalCode() {
        return Math.floor(100000 + Math.random() * 900000);
    }

    formatTimestamp(timestamp) {
        if (!timestamp) return '–';
        const date = new Date(timestamp);
        return date.toLocaleString('de-DE');
    }

    formatAppName(name) {
        if (!name) return 'Unbekannt';
        const translations = {
            login: 'Anmelden',
            register: 'Registrieren',
            settings: 'Einstellungen',
            profile: 'Profil',
            email: 'E-Mail',
            admin: 'Admin',
            police: 'Polizei',
            twitter: 'Weazel News'
        };
        return translations[name] || (name.charAt(0).toUpperCase() + name.slice(1));
    }

    formatIdentifier(identifier) {
        if (!identifier) return 'System';
        if (identifier.startsWith('steam:')) {
            return `Steam ${identifier.slice(6)}`;
        }
        return identifier;
    }

    translateStatus(statusKey) {
        const map = {
            available: 'Verfügbar',
            maintenance: 'In Wartung',
            soon: 'Bald'
        };
        return map[statusKey] || 'Unbekannt';
    }

    getStatusClass(statusKey) {
        const map = {
            available: 'status-available',
            maintenance: 'status-maintenance',
            soon: 'status-soon'
        };
        return map[statusKey] || 'status-available';
    }

    setAppsLoading(isLoading) {
        if (this.refreshAppsBtn) {
            this.refreshAppsBtn.disabled = isLoading;
            this.refreshAppsBtn.textContent = isLoading ? 'Aktualisiere...' : 'Aktualisieren';
        }
        if (!isLoading) {
            this.isUpdatingStatus = false;
        }
    }

    showToast(message) {
        console.log('[AdminApp]', message);
    }

    setLoading(isLoading) {
        if (this.generateBtn) {
            this.generateBtn.disabled = isLoading;
        }
    }
}

document.addEventListener('DOMContentLoaded', () => {
    new AdminApp();
});

