// Main Banking UI Script - Separiert ohne ATM
let currentAccounts = [];
let selectedAccount = null;
let uiType = 'bank';
let config = {};

// HARDCODED Resource Name
const RESOURCE_NAME = 'DarkRoses_Banking';

console.log('🏦 DarkRoses Banking Main UI Script loaded (Banking Only)');

// NUI Message Handler - Nur Banking Messages
window.addEventListener('message', function(event) {
    const data = event.data;
    
    // Ignoriere ATM Messages komplett
    if (data.action && (data.action.includes('ATM') || data.action.includes('atm'))) {
        console.log('🏧 ATM message ignored by Banking UI:', data.action);
        return;
    }
    
    console.log('🏦 Banking Message received:', data.action);
    
    try {
        switch(data.action) {
            case 'openBank':
                console.log('🏦 Opening Bank UI');
                openBankUI(data.accounts, data.config);
                break;
            case 'openAdmin':
                console.log('👑 Opening Admin UI');
                openAdminUI(data.accounts);
                break;
            case 'updateAccounts':
                console.log('🔄 Updating banking accounts');
                updateAccountsData(data.accounts);
                break;
            case 'closeUI':
                console.log('❌ Closing Banking UI');
                closeUI();
                break;
            case 'notification':
                console.log('🔔 Showing banking notification');
                showNotification(data.message, data.type, data.duration);
                break;
            default:
                console.warn('❓ Unknown action in banking script:', data.action);
        }
    } catch (error) {
        console.error('❌ Error handling banking UI message:', error);
    }
});

// ESC Key Handler
document.addEventListener('keyup', function(event) {
    if (event.key === 'Escape') {
        const app = document.getElementById('app');
        if (app && app.style.display !== 'none') {
            console.log('⌨️ ESC pressed, closing Banking UI');
            closeUI();
        }
    }
});

// Verstecke UI beim Laden der Seite
function hideUIOnLoad() {
    const app = document.getElementById('app');
    if (app) {
        app.style.display = 'none';
        app.style.visibility = 'hidden';
        app.style.opacity = '0';
        app.classList.remove('visible');
        console.log('✅ Banking UI versteckt beim Laden');
    }
}

// Zeige UI sicher
function showUI() {
    const app = document.getElementById('app');
    if (app) {
        app.style.display = 'flex';
        app.style.visibility = 'visible';
        app.style.opacity = '1';
        app.classList.add('visible');
        console.log('✅ Banking UI angezeigt');
    }
}

// Verstecke UI sicher
function hideUI() {
    const app = document.getElementById('app');
    if (app) {
        app.style.display = 'none';
        app.style.visibility = 'hidden';
        app.style.opacity = '0';
        app.classList.remove('visible');
        console.log('✅ Banking UI versteckt');
    }
}

// Open Bank UI
function openBankUI(accounts, cfg) {
    console.log('🏦 Setting up Banking UI');
    currentAccounts = accounts || [];
    config = cfg || {};
    uiType = 'bank';
    
    const bankContainer = document.querySelector('.banking-container');
    const adminContainer = document.querySelector('.admin-container');
    
    // Verstecke Admin Container
    if (adminContainer) adminContainer.style.display = 'none';
    
    // Zeige Bank Container
    if (bankContainer) {
        bankContainer.style.display = 'flex';
        console.log('✅ Banking container shown');
    }
    
    // Zeige App Container
    showUI();
    
    updateUI();
    switchTab('overview');
    
    console.log('✅ Banking UI opened successfully');
}

// Open Admin UI
function openAdminUI(accounts) {
    console.log('👑 Setting up Admin UI');
    uiType = 'admin';
    
    const bankContainer = document.querySelector('.banking-container');
    const adminContainer = document.querySelector('.admin-container');
    
    // Verstecke Bank Container
    if (bankContainer) bankContainer.style.display = 'none';
    
    // Zeige Admin Container
    if (adminContainer) {
        adminContainer.style.display = 'flex';
        console.log('✅ Admin container shown');
    }
    
    // Zeige App Container
    showUI();
    
    updateAdminPanel(accounts || []);
    
    console.log('✅ Admin UI opened successfully');
}

// Close UI - Nur Banking
function closeUI() {
    console.log('❌ Closing Banking UI, type:', uiType);
    
    // Verstecke App Container komplett
    hideUI();
    
    // Reset variables
    selectedAccount = null;
    
    fetch(`https://${RESOURCE_NAME}/close`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' }
    }).then(() => {
        console.log('✅ Banking close request sent');
    }).catch((error) => {
        console.error('❌ Error sending banking close request:', error);
    });
}

// Switch Tabs
function switchTab(tabName) {
    console.log('🔄 Switching to tab:', tabName);
    
    const navButtons = document.querySelectorAll('.nav-btn');
    navButtons.forEach(btn => btn.classList.remove('active'));
    
    navButtons.forEach(btn => {
        const onclickAttr = btn.getAttribute('onclick');
        if (onclickAttr && onclickAttr.includes(`switchTab('${tabName}')`)) {
            btn.classList.add('active');
        }
    });
    
    const tabContents = document.querySelectorAll('.tab-content');
    tabContents.forEach(content => content.classList.remove('active'));
    
    const targetTab = document.getElementById(`${tabName}-tab`);
    if (targetTab) {
        targetTab.classList.add('active');
    }
    
    if (tabName === 'transactions') {
        setTimeout(loadTransactions, 100);
    } else if (tabName === 'settings') {
        setTimeout(updateSettingsTab, 100);
    }
}

// Update UI
function updateUI() {
    try {
        updateAccountsOverview();
        updateAccountSelects();
        updateStats();
        updateSettingsTab();
    } catch (err) {
        console.error('❌ Error updating Banking UI:', err);
    }
}

// Update Accounts Overview
function updateAccountsOverview() {
    const container = document.getElementById('accounts-overview');
    if (!container) return;
    
    container.innerHTML = '';
    
    if (!currentAccounts || currentAccounts.length === 0) {
        container.innerHTML = '<p style="color: #aaa; text-align: center; padding: 40px;">Keine Konten gefunden. Erstelle dein erstes Konto!</p>';
        return;
    }
    
    currentAccounts.forEach(account => {
        const card = document.createElement('div');
        card.className = `account-card ${account.account_type} ${account.is_frozen ? 'frozen' : ''}`;
        
        card.innerHTML = `
            <div class="account-type">${account.account_type === 'primary' ? 'Hauptkonto' : 'Zweitkonto'}</div>
            <div class="account-name">${account.account_name || 'Unbenannt'}</div>
            <div class="account-iban">${account.iban}</div>
            <div class="account-balance">$${formatNumber(account.balance)}</div>
            ${account.is_frozen ? '<span class="frozen-badge">Eingefroren</span>' : ''}
        `;
        
        container.appendChild(card);
    });
    
    console.log('✅ Banking accounts overview updated');
}

// Update Account Selects
function updateAccountSelects() {
    if (!currentAccounts) return;
    
    const activeAccounts = currentAccounts.filter(acc => !acc.is_frozen);
    
    const depositSelect = document.getElementById('deposit-account');
    if (depositSelect) {
        depositSelect.innerHTML = '';
        if (activeAccounts.length === 0) {
            depositSelect.innerHTML = '<option value="">Keine aktiven Konten</option>';
        } else {
            activeAccounts.forEach(account => {
                depositSelect.innerHTML += `
                    <option value="${account.iban}">${account.account_name || 'Unbenannt'} - ${account.iban} ($${formatNumber(account.balance)})</option>
                `;
            });
        }
    }
    
    const withdrawSelect = document.getElementById('withdraw-account');
    if (withdrawSelect) {
        withdrawSelect.innerHTML = '';
        const accountsWithBalance = activeAccounts.filter(acc => acc.balance > 0);
        if (accountsWithBalance.length === 0) {
            withdrawSelect.innerHTML = '<option value="">Keine Konten mit Guthaben</option>';
        } else {
            accountsWithBalance.forEach(account => {
                withdrawSelect.innerHTML += `
                    <option value="${account.iban}">${account.account_name || 'Unbenannt'} - ${account.iban} ($${formatNumber(account.balance)})</option>
                `;
            });
        }
    }
    
    const transferSelect = document.getElementById('transfer-from');
    if (transferSelect) {
        transferSelect.innerHTML = '';
        const accountsWithBalance = activeAccounts.filter(acc => acc.balance > 0);
        if (accountsWithBalance.length === 0) {
            transferSelect.innerHTML = '<option value="">Keine Konten mit Guthaben</option>';
        } else {
            accountsWithBalance.forEach(account => {
                transferSelect.innerHTML += `
                    <option value="${account.iban}">${account.account_name || 'Unbenannt'} - ${account.iban} ($${formatNumber(account.balance)})</option>
                `;
            });
        }
    }
    
    const transactionSelect = document.getElementById('transaction-account');
    if (transactionSelect) {
        transactionSelect.innerHTML = '';
        if (currentAccounts.length === 0) {
            transactionSelect.innerHTML = '<option value="">Keine Konten verfügbar</option>';
        } else {
            currentAccounts.forEach(account => {
                transactionSelect.innerHTML += `
                    <option value="${account.iban}">${account.account_name || 'Unbenannt'} - ${account.iban}</option>
                `;
            });
        }
    }
    
    console.log('✅ Banking account selects updated');
}

// Update Stats
function updateStats() {
    let totalBalance = 0;
    if (currentAccounts && currentAccounts.length > 0) {
        currentAccounts.forEach(account => {
            totalBalance += account.balance || 0;
        });
    }
    
    const totalBalanceEl = document.getElementById('total-balance');
    const accountCountEl = document.getElementById('account-count');
    
    if (totalBalanceEl) totalBalanceEl.textContent = `$${formatNumber(totalBalance)}`;
    if (accountCountEl) accountCountEl.textContent = currentAccounts ? currentAccounts.length : 0;
    
    console.log('✅ Banking stats updated');
}

// Update Settings Tab
function updateSettingsTab() {
    if (!config || !currentAccounts) return;
    
    const costInfo = document.getElementById('account-cost-info');
    if (costInfo) {
        if (currentAccounts.length === 0) {
            costInfo.textContent = 'Erstes Konto ist kostenlos';
        } else {
            costInfo.textContent = `Kosten: $${config.additionalAccountCost || 500} + $${config.weeklyFeeSecondary || 15}/Woche`;
        }
    }
    
    const deleteSelect = document.getElementById('delete-account');
    if (deleteSelect) {
        deleteSelect.innerHTML = '<option value="">Konto auswählen...</option>';
        const deletableAccounts = currentAccounts.filter(acc => 
            acc.account_type === 'secondary' && acc.balance === 0
        );
        
        if (deletableAccounts.length > 0) {
            deletableAccounts.forEach(account => {
                deleteSelect.innerHTML += `
                    <option value="${account.iban}">${account.account_name || 'Unbenannt'} - ${account.iban}</option>
                `;
            });
        }
    }
    
    const unfreezeSelect = document.getElementById('unfreeze-account');
    if (unfreezeSelect) {
        unfreezeSelect.innerHTML = '<option value="">Konto auswählen...</option>';
        const frozenAccounts = currentAccounts.filter(acc => acc.is_frozen);
        
        if (frozenAccounts.length > 0) {
            frozenAccounts.forEach(account => {
                unfreezeSelect.innerHTML += `
                    <option value="${account.iban}">${account.account_name || 'Unbenannt'} - ${account.iban}</option>
                `;
            });
        }
    }
    
    console.log('✅ Banking settings tab updated');
}

// Banking Operations
function performDeposit() {
    const ibanEl = document.getElementById('deposit-account');
    const amountEl = document.getElementById('deposit-amount');
    
    if (!ibanEl || !amountEl) {
        showNotification('UI-Elemente nicht gefunden', 'error');
        return;
    }
    
    const iban = ibanEl.value;
    const amount = parseInt(amountEl.value);
    
    if (!iban || !amount || amount <= 0) {
        showNotification('Bitte gültigen Betrag eingeben', 'error');
        return;
    }
    
    fetch(`https://${RESOURCE_NAME}/deposit`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ iban, amount })
    }).then(() => {
        amountEl.value = '';
        console.log('✅ Banking deposit request sent');
    }).catch(err => {
        console.error('❌ Banking deposit error:', err);
        showNotification('Fehler bei der Einzahlung', 'error');
    });
}

function performWithdraw() {
    const ibanEl = document.getElementById('withdraw-account');
    const amountEl = document.getElementById('withdraw-amount');
    
    if (!ibanEl || !amountEl) {
        showNotification('UI-Elemente nicht gefunden', 'error');
        return;
    }
    
    const iban = ibanEl.value;
    const amount = parseInt(amountEl.value);
    
    if (!iban || !amount || amount <= 0) {
        showNotification('Bitte gültigen Betrag eingeben', 'error');
        return;
    }
    
    fetch(`https://${RESOURCE_NAME}/withdraw`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ iban, amount })
    }).then(() => {
        amountEl.value = '';
        console.log('✅ Banking withdraw request sent');
    }).catch(err => {
        console.error('❌ Banking withdraw error:', err);
        showNotification('Fehler bei der Auszahlung', 'error');
    });
}

function performTransfer() {
    const fromIbanEl = document.getElementById('transfer-from');
    const toIbanEl = document.getElementById('transfer-to');
    const amountEl = document.getElementById('transfer-amount');
    const descEl = document.getElementById('transfer-description');
    
    if (!fromIbanEl || !toIbanEl || !amountEl) {
        showNotification('UI-Elemente nicht gefunden', 'error');
        return;
    }
    
    const fromIban = fromIbanEl.value;
    const toIban = toIbanEl.value;
    const amount = parseInt(amountEl.value);
    const description = descEl ? descEl.value : '';
    
    if (!fromIban || !toIban || !amount || amount <= 0) {
        showNotification('Bitte alle Felder ausfüllen', 'error');
        return;
    }
    
    if (fromIban === toIban) {
        showNotification('Kann nicht an dasselbe Konto überweisen', 'error');
        return;
    }
    
    fetch(`https://${RESOURCE_NAME}/transfer`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ fromIban, toIban, amount, description })
    }).then(() => {
        if (toIbanEl) toIbanEl.value = '';
        if (amountEl) amountEl.value = '';
        if (descEl) descEl.value = '';
        console.log('✅ Banking transfer request sent');
    }).catch(err => {
        console.error('❌ Banking transfer error:', err);
        showNotification('Fehler bei der Überweisung', 'error');
    });
}

// Load Transactions
function loadTransactions() {
    const accountEl = document.getElementById('transaction-account');
    if (!accountEl) return;
    
    const iban = accountEl.value;
    if (!iban) return;
    
    fetch(`https://${RESOURCE_NAME}/getTransactions`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ iban })
    })
    .then(resp => resp.json())
    .then(transactions => {
        const container = document.getElementById('transactions-list');
        if (!container) return;
        
        container.innerHTML = '';
        
        if (!transactions || transactions.length === 0) {
            container.innerHTML = '<p style="color: #aaa; text-align: center; padding: 20px;">Keine Transaktionen gefunden</p>';
            return;
        }
        
        transactions.forEach(transaction => {
            const item = document.createElement('div');
            item.className = 'transaction-item';
            
            let icon, iconClass, amountClass, amountPrefix;
            
            switch(transaction.transaction_type) {
                case 'deposit':
                    icon = 'fa-arrow-down';
                    iconClass = 'deposit';
                    amountClass = 'positive';
                    amountPrefix = '+';
                    break;
                case 'withdraw':
                    icon = 'fa-arrow-up';
                    iconClass = 'withdraw';
                    amountClass = 'negative';
                    amountPrefix = '-';
                    break;
                case 'transfer':
                    if (transaction.from_iban === iban) {
                        icon = 'fa-paper-plane';
                        iconClass = 'transfer';
                        amountClass = 'negative';
                        amountPrefix = '-';
                    } else {
                        icon = 'fa-inbox';
                        iconClass = 'transfer';
                        amountClass = 'positive';
                        amountPrefix = '+';
                    }
                    break;
                case 'fee':
                    icon = 'fa-receipt';
                    iconClass = 'fee';
                    amountClass = 'negative';
                    amountPrefix = '-';
                    break;
                default:
                    icon = 'fa-question';
                    iconClass = 'unknown';
                    amountClass = 'neutral';
                    amountPrefix = '';
            }
            
            item.innerHTML = `
                <div class="transaction-info">
                    <div class="transaction-icon ${iconClass}">
                        <i class="fas ${icon}"></i>
                    </div>
                    <div class="transaction-details">
                        <div class="transaction-description">${transaction.description || 'Keine Beschreibung'}</div>
                        <div class="transaction-date">${formatDate(transaction.created_at)}</div>
                    </div>
                </div>
                <div class="transaction-amount ${amountClass}">
                    ${amountPrefix}${formatNumber(transaction.amount)}
                </div>
            `;
            
            container.appendChild(item);
        });
        
        console.log('✅ Banking transactions loaded');
    })
    .catch(err => {
        console.error('❌ Load banking transactions error:', err);
        const container = document.getElementById('transactions-list');
        if (container) {
            container.innerHTML = '<p style="color: #e74c3c; text-align: center; padding: 20px;">Fehler beim Laden der Transaktionen</p>';
        }
    });
}

// Account Management
function createAccount() {
    const nameEl = document.getElementById('new-account-name');
    const accountName = nameEl ? nameEl.value || '' : '';
    
    console.log('🏦 Creating banking account with name:', accountName);
    
    const requestData = { accountName: accountName };
    
    fetch(`https://${RESOURCE_NAME}/createAccount`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(requestData)
    })
    .then(response => {
        console.log('✅ Banking account creation response:', response.status);
        if (nameEl) nameEl.value = '';
        showNotification('Konto wird erstellt...', 'primary');
        return response;
    })
    .catch(err => {
        console.error('❌ Create banking account error:', err);
        showNotification('Fehler beim Erstellen des Kontos', 'error');
    });
}

function deleteAccount() {
    const selectEl = document.getElementById('delete-account');
    if (!selectEl) {
        showNotification('UI-Element nicht gefunden', 'error');
        return;
    }
    
    const iban = selectEl.value;
    if (!iban) {
        showNotification('Bitte Konto auswählen', 'error');
        return;
    }
    
    if (confirm('Möchtest du dieses Konto wirklich löschen?')) {
        fetch(`https://${RESOURCE_NAME}/deleteAccount`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ iban })
        }).then(() => {
            console.log('✅ Banking delete account request sent');
        }).catch(err => {
            console.error('❌ Delete banking account error:', err);
            showNotification('Fehler beim Löschen des Kontos', 'error');
        });
    }
}

function unfreezeAccount() {
    const selectEl = document.getElementById('unfreeze-account');
    if (!selectEl) {
        showNotification('UI-Element nicht gefunden', 'error');
        return;
    }
    
    const iban = selectEl.value;
    if (!iban) {
        showNotification('Bitte Konto auswählen', 'error');
        return;
    }
    
    fetch(`https://${RESOURCE_NAME}/unfreezeAccount`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ iban })
    }).then(() => {
        console.log('✅ Banking unfreeze account request sent');
    }).catch(err => {
        console.error('❌ Unfreeze banking account error:', err);
        showNotification('Fehler beim Entsperren des Kontos', 'error');
    });
}

// Quick Amount
function setAmount(type, amount) {
    const input = document.getElementById(`${type}-amount`);
    if (input) input.value = amount;
}

// Admin Functions
function updateAdminPanel(accounts) {
    if (!accounts || accounts.length === 0) {
        const totalAccountsEl = document.getElementById('admin-total-accounts');
        const totalBalanceEl = document.getElementById('admin-total-balance');
        const tbody = document.getElementById('admin-accounts-list');
        
        if (totalAccountsEl) totalAccountsEl.textContent = '0';
        if (totalBalanceEl) totalBalanceEl.textContent = '$0';
        if (tbody) tbody.innerHTML = '<tr><td colspan="7" style="text-align: center; color: #aaa; padding: 20px;">Keine Konten gefunden</td></tr>';
        return;
    }
    
    let totalBalance = 0;
    accounts.forEach(acc => totalBalance += acc.balance || 0);
    
    const totalAccountsEl = document.getElementById('admin-total-accounts');
    const totalBalanceEl = document.getElementById('admin-total-balance');
    
    if (totalAccountsEl) totalAccountsEl.textContent = accounts.length;
    if (totalBalanceEl) totalBalanceEl.textContent = `${formatNumber(totalBalance)}`;
    
    const tbody = document.getElementById('admin-accounts-list');
    if (!tbody) return;
    
    tbody.innerHTML = '';
    
    accounts.forEach(account => {
        const tr = document.createElement('tr');
        tr.innerHTML = `
            <td style="font-family: monospace;">${account.iban}</td>
            <td>${account.owner}</td>
            <td style="color: ${(account.balance || 0) >= 0 ? '#2ecc71' : '#e74c3c'};">${formatNumber(account.balance || 0)}</td>
            <td><span style="padding: 3px 8px; background: ${account.account_type === 'primary' ? '#3498db' : '#9b59b6'}; border-radius: 3px; font-size: 11px;">${account.account_type}</span></td>
            <td>${account.is_frozen ? '<span style="color: #e74c3c;">Eingefroren</span>' : '<span style="color: #2ecc71;">Aktiv</span>'}</td>
            <td>${account.transaction_count || 0}</td>
            <td>${formatDate(account.created_at)}</td>
        `;
        tbody.appendChild(tr);
    });
    
    console.log('✅ Admin panel updated');
}

// Update Accounts Data
function updateAccountsData(accounts) {
    currentAccounts = accounts || [];
    
    if (uiType === 'bank') {
        updateUI();
        console.log('✅ Banking accounts data updated');
    }
}

// Helper Functions
function formatNumber(num) {
    if (typeof num !== 'number') {
        num = parseFloat(num) || 0;
    }
    return new Intl.NumberFormat('de-DE').format(num);
}

function formatDate(dateString) {
    if (!dateString) return 'Unbekannt';
    
    try {
        const date = new Date(dateString);
        if (isNaN(date.getTime())) return 'Ungültiges Datum';
        
        return date.toLocaleDateString('de-DE') + ' ' + 
               date.toLocaleTimeString('de-DE', { hour: '2-digit', minute: '2-digit' });
    } catch (err) {
        console.error('❌ Date formatting error:', err);
        return 'Formatierungsfehler';
    }
}

// Banking Notifications
function showNotification(message, type = 'primary', duration = 3000) {
    console.log('🔔 Banking Notification:', message, type);
    
    const container = document.getElementById('notifications');
    if (!container) {
        console.warn('❌ Banking notification container not found');
        return;
    }
    
    const notification = document.createElement('div');
    notification.className = `notification ${type}`;
    
    let icon;
    switch(type) {
        case 'success': icon = 'fa-check-circle'; break;
        case 'error': icon = 'fa-times-circle'; break;
        case 'warning': icon = 'fa-exclamation-triangle'; break;
        default: icon = 'fa-info-circle';
    }
    
    notification.innerHTML = `
        <div class="notification-icon">
            <i class="fas ${icon}"></i>
        </div>
        <div class="notification-content">
            <div class="notification-title">Bank</div>
            <div class="notification-message">${message}</div>
        </div>
    `;
    
    container.appendChild(notification);
    
    setTimeout(() => {
        if (notification.parentNode) {
            notification.style.animation = 'slideOutRight 0.3s ease';
            setTimeout(() => {
                if (notification.parentNode) {
                    notification.remove();
                }
            }, 300);
        }
    }, duration);
}

// Initialize when DOM is ready
document.addEventListener('DOMContentLoaded', function() {
    console.log('✅ DarkRoses Banking Main UI initialized (Banking Only)');
    console.log('🔧 Resource Name:', RESOURCE_NAME);
    
    // WICHTIG: Verstecke UI beim Laden
    hideUIOnLoad();
    
    console.log('✅ Banking system ready - ATM system is separate');
});