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
                    }
                });
            });
        }

        document.querySelectorAll('[data-admin-back]').forEach(btn => {
            btn.addEventListener('click', () => {
                this.showView('home');
            });
        });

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
                }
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
