// Main Banking UI Script - Korrigierte Version
let currentAccounts = [];
let selectedAccount = null;
let uiType = 'bank';
let config = {};
let standingOrders = [];
let standingOrderConfig = {};
let pendingStandingOrderData = null;

// HARDCODED Resource Name
const RESOURCE_NAME = 'DarkRoses_Banking';

console.log('🏦 DarkRoses Banking Main UI Script loaded (Banking Only)');

// NUI Message Handler - Banking Messages + ATM Integration
window.addEventListener('message', function(event) {
    const data = event.data;
    
    // ATM Messages direkt behandeln
    if (data.action && (data.action.includes('ATM') || data.action.includes('atm'))) {
        console.log('🏧 ATM message received:', data.action);
        
        // Handle closeATM direkt
        if (data.action === 'closeATM') {
            console.log('✅ ATM close triggered...');
            closeATMUI();
            return;
        }
        
        // Handle openATM - Direkte ATM-Integration
        if (data.action === 'openATM') {
            console.log('🏧 Opening ATM UI directly...');
            openATMUI(data);
        }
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
            case 'updateStandingOrders':
                console.log('🔄 Updating standing orders');
                standingOrders = data.orders || [];
                standingOrderConfig = data.config || {};
                updateStandingOrdersUI();
                break;
            case 'showStandingOrderConfirmation':
                console.log('📋 Showing standing order confirmation');
                showStandingOrderConfirmationModal(data.data, data.validation);
                break;
            case 'openStandingOrdersAdmin':
                console.log('👑 Opening standing orders admin');
                openStandingOrdersAdminPanel(data.orders);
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

// Switch Tabs - KORRIGIERT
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
    
    // Verzögerung für Tab-spezifische Updates
    setTimeout(() => {
        if (tabName === 'transactions') {
            loadTransactions();
        } else if (tabName === 'settings') {
            updateSettingsTab();
        } else if (tabName === 'standing-orders') {
            updateStandingOrdersTab();
        }
    }, 100);
}

// Update UI - KORRIGIERT
function updateUI() {
    try {
        updateAccountsOverview();
        updateAccountSelects();
        updateStats();
        updateSettingsTab();
        updateStandingOrdersTab(); // HINZUGEFÜGT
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

// Update Standing Orders Tab - KORRIGIERT
function updateStandingOrdersTab() {
    if (!currentAccounts) return;
    
    // Update Account Select für Daueraufträge
    const fromSelect = document.getElementById('standing-order-from');
    if (fromSelect) {
        fromSelect.innerHTML = '<option value="">Konto auswählen...</option>';
        
        const activeAccounts = currentAccounts.filter(acc => !acc.is_frozen);
        activeAccounts.forEach(account => {
            fromSelect.innerHTML += `
                <option value="${account.iban}">
                    ${account.account_name || 'Unbenannt'} - ${account.iban} ($${formatNumber(account.balance)})
                </option>
            `;
        });
    }
    
    // Load Standing Orders
    loadStandingOrders();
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
                    ${amountPrefix}$${formatNumber(transaction.amount)}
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
    if (totalBalanceEl) totalBalanceEl.textContent = `$${formatNumber(totalBalance)}`;
    
    const tbody = document.getElementById('admin-accounts-list');
    if (!tbody) return;
    
    tbody.innerHTML = '';
    
    accounts.forEach(account => {
        const tr = document.createElement('tr');
        tr.innerHTML = `
            <td style="font-family: monospace;">${account.iban}</td>
            <td>${account.owner}</td>
            <td style="color: ${(account.balance || 0) >= 0 ? '#2ecc71' : '#e74c3c'};">$${formatNumber(account.balance || 0)}</td>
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

// STANDING ORDERS FUNCTIONS

// Load Standing Orders
function loadStandingOrders() {
    fetch(`https://${RESOURCE_NAME}/loadStandingOrders`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' }
    })
    .then(response => response.json())
    .then(orders => {
        standingOrders = orders || [];
        updateStandingOrdersList();
    })
    .catch(err => {
        console.error('❌ Load standing orders error:', err);
        standingOrders = [];
        updateStandingOrdersList();
    });
}

// Update Standing Orders Liste - NEUES 3-SPALTEN-LAYOUT
function updateStandingOrdersList() {
    const container = document.getElementById('standing-orders-list');
    if (!container) return;
    
    // Setze Container-Layout direkt inline - NOCH KLEINER
    container.style.display = 'grid';
    container.style.gridTemplateColumns = 'repeat(3, 1fr)';
    container.style.gap = '10px';
    container.style.padding = '10px 0';
    
    container.innerHTML = '';
    
    if (!standingOrders || standingOrders.length === 0) {
        container.style.display = 'block';
        container.innerHTML = `
            <div class="no-standing-orders" style="text-align: center; padding: 40px; color: #aaa;">
                <i class="fas fa-calendar-times" style="font-size: 48px; margin-bottom: 15px; opacity: 0.5;"></i>
                <p>Noch keine Daueraufträge vorhanden</p>
                <p style="font-size: 14px; margin-top: 10px;">Erstellen Sie Ihren ersten Dauerauftrag oben</p>
            </div>
        `;
        return;
    }
    
    standingOrders.forEach(order => {
        const card = document.createElement('div');
        card.className = `standing-order-card ${order.status}`;
        
        // Setze Karten-Styles direkt inline für Banking-UI Design - NOCH KLEINER
        card.style.background = 'rgba(255, 255, 255, 0.05)';
        card.style.borderRadius = '10px';
        card.style.padding = '14px';
        card.style.border = 'none';
        card.style.transition = 'all 0.3s ease';
        card.style.position = 'relative';
        card.style.boxShadow = '0 3px 12px rgba(0, 0, 0, 0.2)';
        card.style.minHeight = '180px';
        card.style.display = 'flex';
        card.style.flexDirection = 'column';
        card.style.cursor = 'pointer';
        
        // Status-spezifische Styles
        if (order.status === 'active') {
            card.style.borderTop = '3px solid #2ecc71';
        } else if (order.status === 'paused') {
            card.style.borderTop = '3px solid #f39c12';
            card.style.opacity = '0.9';
        } else if (order.status === 'cancelled') {
            card.style.borderTop = '3px solid #e74c3c';
            card.style.opacity = '0.7';
        }
        
        // Hover-Effekt - NOCH KLEINER
        card.addEventListener('mouseenter', function() {
            this.style.background = 'rgba(255, 255, 255, 0.08)';
            this.style.transform = 'translateY(-2px)';
            this.style.boxShadow = '0 6px 20px rgba(0, 0, 0, 0.3)';
        });
        
        card.addEventListener('mouseleave', function() {
            this.style.background = 'rgba(255, 255, 255, 0.05)';
            this.style.transform = 'translateY(0)';
            this.style.boxShadow = '0 3px 12px rgba(0, 0, 0, 0.2)';
        });
        
        const intervalNames = {
            daily: 'Täglich',
            weekly: 'Wöchentlich',
            biweekly: 'Alle 2 Wochen',
            monthly: 'Monatlich'
        };
        
        const statusNames = {
            active: 'Aktiv',
            paused: 'Pausiert',
            cancelled: 'Storniert'
        };
        
        const statusIcons = {
            active: 'fa-check-circle',
            paused: 'fa-pause-circle',
            cancelled: 'fa-times-circle'
        };
        
        const nextExecution = order.next_execution ? formatDate(order.next_execution) : 'Unbekannt';
        
        card.innerHTML = `
            <div class="standing-order-header" style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 12px; padding-bottom: 10px; border-bottom: 1px solid rgba(255, 255, 255, 0.1);">
                <div class="standing-order-main-info" style="flex: 1;">
                    <div class="standing-order-amount" style="font-size: 20px; font-weight: bold; color: #2ecc71; margin-bottom: 4px; text-shadow: 0 2px 4px rgba(0, 0, 0, 0.3);">$${formatNumber(order.amount)}</div>
                    <div class="standing-order-description" style="color: #fff; font-size: 14px; font-weight: bold; margin-bottom: 4px; line-height: 1.3;">${order.description || 'Dauerauftrag'}</div>
                    <div class="standing-order-route" style="color: #aaa; font-size: 12px; font-weight: 500;">${order.from_iban} → ${order.to_iban}</div>
                </div>
                <div class="standing-order-status ${order.status}" style="display: flex; align-items: center; gap: 4px; padding: 4px 8px; border-radius: 15px; font-size: 10px; font-weight: bold; text-transform: uppercase; box-shadow: 0 2px 8px rgba(0, 0, 0, 0.2); background: rgba(46, 204, 113, 0.2); color: #2ecc71; border: 1px solid rgba(46, 204, 113, 0.3);">
                    <i class="fas ${statusIcons[order.status] || 'fa-question-circle'}"></i>
                    ${statusNames[order.status] || order.status}
                </div>
            </div>
            
            <div class="standing-order-details" style="display: grid; grid-template-columns: 1fr; gap: 6px; margin-bottom: 12px; flex: 1;">
                <div class="standing-order-detail" style="display: flex; justify-content: space-between; align-items: center; color: #fff; font-size: 12px; padding: 6px 0; border-bottom: 1px solid rgba(255, 255, 255, 0.05);">
                    <span class="label" style="color: #aaa; font-weight: 500;">Intervall:</span>
                    <span class="value" style="font-weight: bold; color: #fff;">${intervalNames[order.interval_type] || order.interval_type}</span>
                </div>
                <div class="standing-order-detail" style="display: flex; justify-content: space-between; align-items: center; color: #fff; font-size: 12px; padding: 6px 0; border-bottom: 1px solid rgba(255, 255, 255, 0.05);">
                    <span class="label" style="color: #aaa; font-weight: 500;">Nächste Ausführung:</span>
                    <span class="value" style="font-weight: bold; color: #fff;">${nextExecution}</span>
                </div>
                <div class="standing-order-detail" style="display: flex; justify-content: space-between; align-items: center; color: #fff; font-size: 12px; padding: 6px 0; border-bottom: 1px solid rgba(255, 255, 255, 0.05);">
                    <span class="label" style="color: #aaa; font-weight: 500;">Ausführungen:</span>
                    <span class="value" style="font-weight: bold; color: #fff;">${order.execution_count || 0}</span>
                </div>
                <div class="standing-order-detail" style="display: flex; justify-content: space-between; align-items: center; color: #fff; font-size: 12px; padding: 6px 0;">
                    <span class="label" style="color: #aaa; font-weight: 500;">Erstellt:</span>
                    <span class="value" style="font-weight: bold; color: #fff;">${formatDate(order.created_at)}</span>
                </div>
            </div>
            
            ${order.pause_reason ? `
                <div class="pause-reason" style="background: rgba(241, 196, 15, 0.1); border: 1px solid #f1c40f; border-radius: 6px; padding: 10px; margin: 15px 0; color: #f1c40f;">
                    <i class="fas fa-exclamation-triangle"></i>
                    <strong>Grund für Pausierung:</strong> ${order.pause_reason}
                </div>
            ` : ''}
            
            <div class="standing-order-actions" style="display: flex; gap: 6px; justify-content: flex-end; margin-top: auto; padding-top: 10px; border-top: 1px solid rgba(255, 255, 255, 0.1);">
                <button class="standing-order-action-btn details" onclick="showStandingOrderDetails(${order.id})" style="padding: 6px 10px; border: none; border-radius: 5px; color: #fff; font-size: 11px; font-weight: bold; cursor: pointer; transition: all 0.3s ease; display: flex; align-items: center; gap: 4px; min-width: 70px; justify-content: center; background: linear-gradient(135deg, #3498db 0%, #2980b9 100%);">
                    <i class="fas fa-info-circle"></i>
                    Details
                </button>
                
                ${order.status === 'active' ? `
                    <button class="standing-order-action-btn pause" onclick="pauseStandingOrder(${order.id})" style="padding: 6px 10px; border: none; border-radius: 5px; color: #fff; font-size: 11px; font-weight: bold; cursor: pointer; transition: all 0.3s ease; display: flex; align-items: center; gap: 4px; min-width: 70px; justify-content: center; background: linear-gradient(135deg, #f39c12 0%, #e67e22 100%);">
                        <i class="fas fa-pause"></i>
                        Pausieren
                    </button>
                ` : ''}
                
                ${order.status === 'paused' ? `
                    <button class="standing-order-action-btn resume" onclick="resumeStandingOrder(${order.id})" style="padding: 6px 10px; border: none; border-radius: 5px; color: #fff; font-size: 11px; font-weight: bold; cursor: pointer; transition: all 0.3s ease; display: flex; align-items: center; gap: 4px; min-width: 70px; justify-content: center; background: linear-gradient(135deg, #2ecc71 0%, #27ae60 100%);">
                        <i class="fas fa-play"></i>
                        Aktivieren
                    </button>
                ` : ''}
                
                ${order.status !== 'cancelled' ? `
                    <button class="standing-order-action-btn delete" onclick="deleteStandingOrder(${order.id})" style="padding: 6px 10px; border: none; border-radius: 5px; color: #fff; font-size: 11px; font-weight: bold; cursor: pointer; transition: all 0.3s ease; display: flex; align-items: center; gap: 4px; min-width: 70px; justify-content: center; background: linear-gradient(135deg, #e74c3c 0%, #c0392b 100%);">
                        <i class="fas fa-trash"></i>
                        Löschen
                    </button>
                ` : ''}
            </div>
        `;
        
        container.appendChild(card);
    });
    
    console.log('✅ Standing orders list updated');
}

// Update Standing Orders UI - KORRIGIERT
function updateStandingOrdersUI() {
    updateStandingOrdersList();
}

// Set Standing Order Amount
function setStandingOrderAmount(amount) {
    const input = document.getElementById('standing-order-amount');
    if (input) input.value = amount;
}

// Create Standing Order
function createStandingOrder() {
    const fromIban = document.getElementById('standing-order-from').value;
    const toIban = document.getElementById('standing-order-to').value.toUpperCase().trim();
    const amount = parseInt(document.getElementById('standing-order-amount').value);
    const interval = document.getElementById('standing-order-interval').value;
    const description = document.getElementById('standing-order-description').value.trim();
    
    if (!fromIban || !toIban || !amount || !interval) {
        showNotification('Bitte alle Felder ausfüllen', 'error');
        return;
    }
    
    if (amount <= 0) {
        showNotification('Ungültiger Betrag', 'error');
        return;
    }
    
    if (!/^LS\d{6}$/.test(toIban)) {
        showNotification('Ungültiges IBAN Format (LSXXXXXX)', 'error');
        return;
    }
    
    const data = {
        fromIban: fromIban,
        toIban: toIban,
        amount: amount,
        interval: interval,
        description: description || 'Dauerauftrag'
    };
    
    // Validiere zuerst
    fetch(`https://${RESOURCE_NAME}/validateStandingOrder`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(data)
    })
    .then(response => response.json())
    .then(result => {
        if (result.valid) {
            pendingStandingOrderData = data;
            showStandingOrderConfirmationModal(data, result);
        } else {
            showNotification(result.message, 'error');
        }
    })
    .catch(err => {
        console.error('❌ Validate standing order error:', err);
        showNotification('Fehler bei der Validierung', 'error');
    });
}

// NEUES Standing Order Confirmation Modal - Komplett neues System
function showStandingOrderConfirmationModal(data, validation) {
    pendingStandingOrderData = data;
    
    const intervalNames = {
        daily: 'Täglich um 7:00 Uhr',
        weekly: 'Wöchentlich um 7:00 Uhr',
        biweekly: 'Alle 2 Wochen um 7:00 Uhr',
        monthly: 'Monatlich um 7:00 Uhr'
    };
    
    // Update Modal Content mit neuen IDs
    const confirmFromEl = document.getElementById('confirm-from-account');
    const confirmToEl = document.getElementById('confirm-to-account');
    const confirmAmountEl = document.getElementById('confirm-amount');
    const confirmIntervalEl = document.getElementById('confirm-interval');
    const confirmDescEl = document.getElementById('confirm-description');
    
    if (confirmFromEl) confirmFromEl.textContent = validation.fromAccountName || data.fromIban;
    if (confirmToEl) confirmToEl.textContent = validation.toAccountName || data.toIban;
    if (confirmAmountEl) confirmAmountEl.textContent = '$' + formatNumber(data.amount);
    if (confirmIntervalEl) confirmIntervalEl.textContent = intervalNames[data.interval] || data.interval;
    if (confirmDescEl) confirmDescEl.textContent = data.description;
    
    // Zeige das NEUE Modal mit maximaler Priorität - ALLE STYLES INLINE
    const modal = document.getElementById('standing-order-confirmation-modal');
    if (modal) {
        // OVERLAY STYLES - Komplett inline setzen
        modal.style.display = 'flex';
        modal.style.position = 'fixed';
        modal.style.top = '0';
        modal.style.left = '0';
        modal.style.width = '100vw';
        modal.style.height = '100vh';
        modal.style.zIndex = '999999';
        modal.style.background = 'rgba(0, 0, 0, 0.8)';
        modal.style.backdropFilter = 'blur(5px)';
        modal.style.justifyContent = 'center';
        modal.style.alignItems = 'center';
        modal.style.margin = '0';
        modal.style.padding = '0';
        modal.style.opacity = '1';
        
        // CONTAINER STYLES - Komplett inline setzen
        const container = modal.querySelector('.standing-order-modal-container');
        if (container) {
            container.style.background = 'linear-gradient(135deg, #1e1e2e 0%, #2a2a3e 100%)';
            container.style.borderRadius = '20px';
            container.style.width = '600px';
            container.style.maxWidth = '90vw';
            container.style.maxHeight = '80vh';
            container.style.overflow = 'hidden';
            container.style.boxShadow = '0 20px 60px rgba(0, 0, 0, 0.5)';
            container.style.position = 'relative';
            container.style.zIndex = '999999';
            container.style.margin = '0';
            container.style.padding = '0';
            container.style.display = 'flex';
            container.style.flexDirection = 'column';
            container.style.opacity = '1';
            console.log('✅ Modal Container komplett inline gestylt');
        }
        
        // HEADER STYLES - Komplett inline setzen
        const header = modal.querySelector('.standing-order-modal-header');
        if (header) {
            header.style.display = 'flex';
            header.style.justifyContent = 'space-between';
            header.style.alignItems = 'center';
            header.style.padding = '20px 30px';
            header.style.background = 'rgba(0, 0, 0, 0.2)';
            header.style.borderRadius = '20px 20px 0 0';
            console.log('✅ Modal Header komplett inline gestylt');
        }
        
        // TITLE STYLES - Komplett inline setzen
        const title = modal.querySelector('.standing-order-modal-title');
        if (title) {
            title.style.display = 'flex';
            title.style.alignItems = 'center';
            title.style.gap = '12px';
            title.style.color = '#2ecc71';
            title.style.fontSize = '24px';
            title.style.fontWeight = 'bold';
            console.log('✅ Modal Title komplett inline gestylt');
        }
        
        // CLOSE BUTTON STYLES - Komplett inline setzen
        const closeBtn = modal.querySelector('.standing-order-modal-close');
        if (closeBtn) {
            closeBtn.style.background = 'transparent';
            closeBtn.style.border = 'none';
            closeBtn.style.color = '#fff';
            closeBtn.style.fontSize = '24px';
            closeBtn.style.cursor = 'pointer';
            closeBtn.style.transition = 'all 0.3s';
            closeBtn.style.padding = '5px';
            console.log('✅ Modal Close Button komplett inline gestylt');
        }
        
        // BODY STYLES - Komplett inline setzen
        const body = modal.querySelector('.standing-order-modal-body');
        if (body) {
            body.style.padding = '30px';
            body.style.maxHeight = '60vh';
            body.style.overflowY = 'auto';
            body.style.opacity = '1';
            console.log('✅ Modal Body komplett inline gestylt');
        }
        
        // DETAIL ITEMS STYLES - Komplett inline setzen
        const detailItems = modal.querySelectorAll('.standing-order-detail-item');
        detailItems.forEach(item => {
            item.style.display = 'flex';
            item.style.justifyContent = 'space-between';
            item.style.alignItems = 'center';
            item.style.padding = '20px';
            item.style.background = 'rgba(255, 255, 255, 0.05)';
            item.style.borderRadius = '10px';
            item.style.marginBottom = '15px';
            item.style.border = 'none';
            item.style.transition = 'all 0.3s';
        });
        console.log(`✅ ${detailItems.length} Modal Detail Items komplett inline gestylt`);
        
        // DETAIL LABELS STYLES - Komplett inline setzen
        const labels = modal.querySelectorAll('.detail-label');
        labels.forEach(label => {
            label.style.color = '#aaa';
            label.style.fontWeight = 'bold';
            label.style.fontSize = '16px';
        });
        console.log(`✅ ${labels.length} Modal Labels komplett inline gestylt`);
        
        // DETAIL VALUES STYLES - Komplett inline setzen
        const values = modal.querySelectorAll('.detail-value');
        values.forEach(value => {
            value.style.color = '#fff';
            value.style.fontWeight = 'bold';
            value.style.fontSize = '18px';
        });
        console.log(`✅ ${values.length} Modal Values komplett inline gestylt`);
        
        // WARNING BOX STYLES - Komplett inline setzen
        const warningBox = modal.querySelector('.standing-order-warning-box');
        if (warningBox) {
            warningBox.style.background = 'rgba(241, 196, 15, 0.1)';
            warningBox.style.border = '1px solid #f1c40f';
            warningBox.style.borderRadius = '10px';
            warningBox.style.padding = '20px';
            warningBox.style.display = 'flex';
            warningBox.style.alignItems = 'flex-start';
            warningBox.style.gap = '15px';
            warningBox.style.marginTop = '20px';
            console.log('✅ Modal Warning Box komplett inline gestylt');
        }
        
        // WARNING TITLE STYLES - Komplett inline setzen
        const warningTitle = modal.querySelector('.warning-title');
        if (warningTitle) {
            warningTitle.style.color = '#f1c40f';
            warningTitle.style.fontWeight = 'bold';
            warningTitle.style.fontSize = '18px';
            warningTitle.style.marginBottom = '8px';
            console.log('✅ Modal Warning Title komplett inline gestylt');
        }
        
        // WARNING TEXT STYLES - Komplett inline setzen
        const warningText = modal.querySelector('.warning-text');
        if (warningText) {
            warningText.style.color = '#fff';
            warningText.style.fontSize = '16px';
            warningText.style.lineHeight = '1.5';
            console.log('✅ Modal Warning Text komplett inline gestylt');
        }
        
        // FOOTER STYLES - Komplett inline setzen
        const footer = modal.querySelector('.standing-order-modal-footer');
        if (footer) {
            footer.style.background = 'rgba(0, 0, 0, 0.1)';
            footer.style.borderTop = '1px solid rgba(255, 255, 255, 0.1)';
            footer.style.padding = '25px 30px';
            footer.style.display = 'flex';
            footer.style.justifyContent = 'flex-end';
            footer.style.gap = '20px';
            footer.style.opacity = '1';
            console.log('✅ Modal Footer komplett inline gestylt');
        }
        
        // BUTTONS STYLES - Komplett inline setzen
        const buttons = modal.querySelectorAll('.standing-order-btn-cancel, .standing-order-btn-confirm');
        buttons.forEach(button => {
            button.style.width = 'auto';
            button.style.padding = '15px 25px';
            button.style.border = 'none';
            button.style.borderRadius = '10px';
            button.style.color = '#fff';
            button.style.fontSize = '18px';
            button.style.fontWeight = 'bold';
            button.style.cursor = 'pointer';
            button.style.transition = 'all 0.3s';
            button.style.display = 'flex';
            button.style.alignItems = 'center';
            button.style.justifyContent = 'center';
            button.style.gap = '10px';
            button.style.minWidth = '140px';
        });
        console.log(`✅ ${buttons.length} Modal Buttons komplett inline gestylt`);
        
        // CANCEL BUTTON STYLES - Komplett inline setzen
        const cancelBtn = modal.querySelector('.standing-order-btn-cancel');
        if (cancelBtn) {
            cancelBtn.style.background = 'linear-gradient(135deg, #e74c3c 0%, #c0392b 100%)';
            cancelBtn.style.color = 'white';
            console.log('✅ Modal Cancel Button komplett inline gestylt');
        }
        
        // CONFIRM BUTTON STYLES - Komplett inline setzen
        const confirmBtn = modal.querySelector('.standing-order-btn-confirm');
        if (confirmBtn) {
            confirmBtn.style.background = 'linear-gradient(135deg, #2ecc71 0%, #27ae60 100%)';
            confirmBtn.style.color = 'white';
            console.log('✅ Modal Confirm Button komplett inline gestylt');
        }
        
        console.log('✅ NEUES Standing Order Confirmation Modal komplett inline gestylt geöffnet');
    } else {
        console.error('❌ Modal Element nicht gefunden!');
    }
}

// Close Standing Order Confirmation - NEUES System
function closeStandingOrderConfirmation() {
    const modal = document.getElementById('standing-order-confirmation-modal');
    if (modal) {
        modal.style.display = 'none';
        modal.style.zIndex = '';
        modal.style.position = '';
        modal.style.top = '';
        modal.style.left = '';
        modal.style.width = '';
        modal.style.height = '';
        modal.style.background = '';
        modal.style.backdropFilter = '';
        console.log('✅ NEUES Standing Order Confirmation Modal geschlossen');
    }
    pendingStandingOrderData = null;
}

// Confirm Create Standing Order
function confirmCreateStandingOrder() {
    if (!pendingStandingOrderData) {
        showNotification('Keine Daten verfügbar', 'error');
        return;
    }
    
    fetch(`https://${RESOURCE_NAME}/createStandingOrder`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(pendingStandingOrderData)
    })
    .then(() => {
        // Reset Form
        const fromEl = document.getElementById('standing-order-from');
        const toEl = document.getElementById('standing-order-to');
        const amountEl = document.getElementById('standing-order-amount');
        const intervalEl = document.getElementById('standing-order-interval');
        const descEl = document.getElementById('standing-order-description');
        
        if (fromEl) fromEl.value = '';
        if (toEl) toEl.value = '';
        if (amountEl) amountEl.value = '';
        if (intervalEl) intervalEl.value = '';
        if (descEl) descEl.value = '';
        
        closeStandingOrderConfirmation();
        showNotification('Dauerauftrag wird erstellt...', 'success');
        
        console.log('✅ Standing order creation request sent');
    })
    .catch(err => {
        console.error('❌ Create standing order error:', err);
        showNotification('Fehler beim Erstellen des Dauerauftrags', 'error');
    });
}

// Standing Order Actions
function pauseStandingOrder(orderId) {
    if (confirm('Möchten Sie diesen Dauerauftrag pausieren?')) {
        fetch(`https://${RESOURCE_NAME}/pauseStandingOrder`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ orderId: orderId })
        })
        .then(() => {
            showNotification('Dauerauftrag wird pausiert...', 'warning');
            console.log('✅ Pause standing order request sent');
        })
        .catch(err => {
            console.error('❌ Pause standing order error:', err);
            showNotification('Fehler beim Pausieren', 'error');
        });
    }
}

function resumeStandingOrder(orderId) {
    if (confirm('Möchten Sie diesen Dauerauftrag wieder aktivieren?')) {
        fetch(`https://${RESOURCE_NAME}/resumeStandingOrder`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ orderId: orderId })
        })
        .then(() => {
            showNotification('Dauerauftrag wird aktiviert...', 'success');
            console.log('✅ Resume standing order request sent');
        })
        .catch(err => {
            console.error('❌ Resume standing order error:', err);
            showNotification('Fehler beim Aktivieren', 'error');
        });
    }
}

function deleteStandingOrder(orderId) {
    if (confirm('Möchten Sie diesen Dauerauftrag endgültig löschen? Diese Aktion kann nicht rückgängig gemacht werden.')) {
        fetch(`https://${RESOURCE_NAME}/deleteStandingOrder`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ orderId: orderId })
        })
        .then(() => {
            showNotification('Dauerauftrag wird gelöscht...', 'warning');
            console.log('✅ Delete standing order request sent');
        })
        .catch(err => {
            console.error('❌ Delete standing order error:', err);
            showNotification('Fehler beim Löschen', 'error');
        });
    }
}

function showStandingOrderDetails(orderId) {
    fetch(`https://${RESOURCE_NAME}/getStandingOrderDetails`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ orderId: orderId })
    })
    .then(response => response.json())
    .then(details => {
        if (details) {
            showStandingOrderDetailsModal(details);
        } else {
            showNotification('Details konnten nicht geladen werden', 'error');
        }
    })
    .catch(err => {
        console.error('❌ Get standing order details error:', err);
        showNotification('Fehler beim Laden der Details', 'error');
    });
}

function showStandingOrderDetailsModal(details) {
    const modal = document.getElementById('standing-order-details-modal');
    const content = document.getElementById('standing-order-details-content');
    
    if (!modal || !content) return;
    
    const intervalNames = {
        daily: 'Täglich um 7:00 Uhr',
        weekly: 'Wöchentlich um 7:00 Uhr',
        biweekly: 'Alle 2 Wochen um 7:00 Uhr',
        monthly: 'Monatlich um 7:00 Uhr'
    };
    
    const statusNames = {
        active: 'Aktiv',
        paused: 'Pausiert',
        cancelled: 'Storniert'
    };
    
    content.innerHTML = `
        <div class="standing-order-details-view">
            <div class="detail-section">
                <h4 style="color: #2ecc71; margin-bottom: 15px;">
                    <i class="fas fa-info-circle"></i> Grundinformationen
                </h4>
                <div class="detail-grid">
                    <div class="detail-row">
                        <span class="detail-label">Dauerauftrag ID:</span>
                        <span class="detail-value">#${details.id}</span>
                    </div>
                    <div class="detail-row">
                        <span class="detail-label">Status:</span>
                        <span class="detail-value">${statusNames[details.status] || details.status}</span>
                    </div>
                    <div class="detail-row">
                        <span class="detail-label">Von Konto:</span>
                        <span class="detail-value">${details.from_account_name || 'Unbekannt'} (${details.from_iban})</span>
                    </div>
                    <div class="detail-row">
                        <span class="detail-label">An Konto:</span>
                        <span class="detail-value">${details.to_account_name || 'Unbekannt'} (${details.to_iban})</span>
                    </div>
                    <div class="detail-row">
                        <span class="detail-label">Betrag:</span>
                        <span class="detail-value" style="color: #2ecc71; font-size: 18px;">${formatNumber(details.amount)}</span>
                    </div>
                    <div class="detail-row">
                        <span class="detail-label">Verwendungszweck:</span>
                        <span class="detail-value">${details.description || 'Keine Beschreibung'}</span>
                    </div>
                </div>
            </div>
            
            <div class="detail-section">
                <h4 style="color: #3498db; margin-bottom: 15px;">
                    <i class="fas fa-calendar-alt"></i> Zeitplan & Ausführung
                </h4>
                <div class="detail-grid">
                    <div class="detail-row">
                        <span class="detail-label">Intervall:</span>
                        <span class="detail-value">${intervalNames[details.interval_type] || details.interval_type}</span>
                    </div>
                    <div class="detail-row">
                        <span class="detail-label">Erstellt am:</span>
                        <span class="detail-value">${formatDate(details.created_at)}</span>
                    </div>
                    <div class="detail-row">
                        <span class="detail-label">Nächste Ausführung:</span>
                        <span class="detail-value">${details.next_execution ? formatDate(details.next_execution) : 'Unbekannt'}</span>
                    </div>
                    <div class="detail-row">
                        <span class="detail-label">Letzte Ausführung:</span>
                        <span class="detail-value">${details.last_execution ? formatDate(details.last_execution) : 'Noch nicht ausgeführt'}</span>
                    </div>
                    <div class="detail-row">
                        <span class="detail-label">Anzahl Ausführungen:</span>
                        <span class="detail-value">${details.execution_count || 0}</span>
                    </div>
                    <div class="detail-row">
                        <span class="detail-label">Gesamtbetrag überwiesen:</span>
                        <span class="detail-value" style="color: #2ecc71;">${formatNumber((details.execution_count || 0) * details.amount)}</span>
                    </div>
                </div>
            </div>
            
            ${details.pause_reason ? `
                <div class="detail-section">
                    <h4 style="color: #f39c12; margin-bottom: 15px;">
                        <i class="fas fa-exclamation-triangle"></i> Pausierung
                    </h4>
                    <div class="pause-reason-detail" style="background: rgba(241, 196, 15, 0.1); border: 1px solid #f1c40f; border-radius: 8px; padding: 15px;">
                        <strong>Grund:</strong> ${details.pause_reason}
                    </div>
                </div>
            ` : ''}
            
            ${details.recent_executions && details.recent_executions.length > 0 ? `
                <div class="detail-section">
                    <h4 style="color: #9b59b6; margin-bottom: 15px;">
                        <i class="fas fa-history"></i> Letzte Ausführungen
                    </h4>
                    <div class="executions-list">
                        ${details.recent_executions.map(exec => `
                            <div class="execution-item" style="display: flex; justify-content: space-between; align-items: center; padding: 10px; background: rgba(255, 255, 255, 0.05); border-radius: 6px; margin-bottom: 8px;">
                                <div>
                                    <i class="fas ${exec.status === 'success' ? 'fa-check-circle' : 'fa-times-circle'}" style="color: ${exec.status === 'success' ? '#2ecc71' : '#e74c3c'}; margin-right: 8px;"></i>
                                    ${formatDate(exec.execution_date)}
                                </div>
                                <div style="color: ${exec.status === 'success' ? '#2ecc71' : '#e74c3c'}; font-weight: bold;">
                                    ${exec.status === 'success' ? '$' + formatNumber(exec.amount_transferred) : exec.failure_reason}
                                </div>
                            </div>
                        `).join('')}
                    </div>
                </div>
            ` : ''}
        </div>
    `;
    
    modal.style.display = 'flex';
}

function closeStandingOrderDetails() {
    const modal = document.getElementById('standing-order-details-modal');
    if (modal) {
        modal.style.display = 'none';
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
    
    // Verhindere automatisches Anzeigen des Banking UI
    console.log('✅ Banking system ready - ATM system is separate');
    console.log('🔒 Banking UI will stay hidden until explicitly opened');
});

console.log('✅ DarkRoses Standing Orders JavaScript loaded successfully');

// ATM SYSTEM INTEGRATION - Direkt im Banking Script
let isATMClosed = false;
let currentATMData = null;
let currentATMAccounts = [];
let selectedATMAccount = null;
let currentATMId = null;

// ATM UI Funktionen
function openATMUI(data) {
    console.log('🏧 ATM System: openATMUI called with data:', data);
    
    // Reset closed state bei jeder Öffnung
    isATMClosed = false;
    
    // Zeige ATM App
    const atmApp = document.getElementById('atm-app');
    console.log('🔍 ATM Element found:', atmApp);
    
    if (atmApp) {
        console.log('🔍 ATM Element before:', {
            display: atmApp.style.display,
            visibility: atmApp.style.visibility,
            opacity: atmApp.style.opacity,
            classList: atmApp.classList.toString()
        });
        
        atmApp.style.display = 'flex';
        atmApp.style.visibility = 'visible';
        atmApp.style.opacity = '1';
        atmApp.classList.add('active');
        
        console.log('🔍 ATM Element after:', {
            display: atmApp.style.display,
            visibility: atmApp.style.visibility,
            opacity: atmApp.style.opacity,
            classList: atmApp.classList.toString()
        });
        
        // ATM Daten speichern
        currentATMData = data.atmData || {};
        currentATMAccounts = data.accounts || [];
        currentATMId = data.atmId || data.atmData?.id;
        
        // ATM Status verarbeiten
        if (data.atmData && data.atmData.status) {
            const status = data.atmData.status;
            console.log('🔧 ATM Status:', status);
            
            // Status-Badge aktualisieren
            const statusBadge = document.getElementById('atm-status-badge');
            if (statusBadge) {
                statusBadge.textContent = status.toUpperCase();
                statusBadge.className = 'status-badge ' + status;
                console.log('✅ Status-Badge aktualisiert:', status);
            }
            
            // ATM ID anzeigen
            const atmIdDisplay = document.getElementById('current-atm-id');
            if (atmIdDisplay) {
                atmIdDisplay.textContent = currentATMId || 'Unbekannt';
                console.log('✅ ATM ID angezeigt:', currentATMId);
            }
            
            // UI basierend auf Status anpassen
            if (status === 'maintenance' || status === 'disabled') {
                // Zeige Wartungsbildschirm
                showMaintenanceView(status);
            } else {
                // Normaler Betrieb - zeige Welcome-Screen
                showWelcomeView();
            }
        } else {
            // Fallback: Zeige Welcome-Screen
            showWelcomeView();
        }
        
        console.log('✅ ATM app shown');
    } else {
        console.error('❌ ATM Element not found!');
    }
    
    console.log('✅ ATM system opened');
}

function closeATMUI() {
    console.log('🏧 ATM System: closeATMUI called');
    
    // Setze closed state
    isATMClosed = true;
    
    try {
        const atmApp = document.getElementById('atm-app');
        if (atmApp) {
            // Sofort und vollständig verstecken - KEINE Animation
            atmApp.style.display = 'none !important';
            atmApp.style.visibility = 'hidden !important';
            atmApp.style.opacity = '0 !important';
            atmApp.classList.remove('active');
            
            console.log('✅ ATM app hidden immediately');
        }
        
        // Server benachrichtigen
        fetch(`https://DarkRoses_Banking/closeATM`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({})
        }).then(response => response.json()).then(data => {
            console.log('✅ ATM close request sent to server:', data);
        }).catch(err => {
            console.error('❌ ATM close error:', err);
        });
        
        console.log('✅ ATM system closed completely');
        
    } catch (error) {
        console.error('❌ Error in closeATMUI:', error);
    }
}

// ATM View Navigation
function showWelcomeView() {
    console.log('🏧 showWelcomeView');
    hideAllATMViews();
    showATMView('atm-welcome-screen');
    loadAccountSelection();
}

function showMainMenu() {
    console.log('🏧 showMainMenu');
    if (!selectedATMAccount) {
        showATMNotification('Bitte wählen Sie zuerst ein Konto', 'error');
        return;
    }
    hideAllATMViews();
    showATMView('atm-main-menu');
    updateSelectedAccountInfo();
}

function showBalanceView() {
    console.log('🏧 showBalanceView');
    if (!selectedATMAccount) {
        showATMNotification('Bitte wählen Sie zuerst ein Konto', 'error');
        return;
    }
    hideAllATMViews();
    showATMView('atm-balance-view');
    updateBalanceDisplay();
}

function showWithdrawView() {
    console.log('🏧 showWithdrawView');
    if (!selectedATMAccount) {
        showATMNotification('Bitte wählen Sie zuerst ein Konto', 'error');
        return;
    }
    hideAllATMViews();
    showATMView('atm-withdraw-view');
    // Reset amount input
    const amountInput = document.getElementById('withdraw-amount');
    if (amountInput) amountInput.value = '';
}

function showDepositView() {
    console.log('🏧 showDepositView');
    if (!selectedATMAccount) {
        showATMNotification('Bitte wählen Sie zuerst ein Konto', 'error');
        return;
    }
    hideAllATMViews();
    showATMView('atm-deposit-view');
    // Reset amount input
    const amountInput = document.getElementById('deposit-amount');
    if (amountInput) amountInput.value = '';
}

function showTransferView() {
    console.log('🏧 showTransferView');
    if (!selectedATMAccount) {
        showATMNotification('Bitte wählen Sie zuerst ein Konto', 'error');
        return;
    }
    hideAllATMViews();
    showATMView('atm-transfer-view');
    // Reset form inputs
    const ibanInput = document.getElementById('transfer-iban');
    const amountInput = document.getElementById('transfer-amount');
    const descInput = document.getElementById('transfer-description');
    if (ibanInput) ibanInput.value = '';
    if (amountInput) amountInput.value = '';
    if (descInput) descInput.value = '';
}

// ATM Helper Functions
function hideAllATMViews() {
    const views = document.querySelectorAll('.atm-view');
    views.forEach(view => view.classList.remove('active'));
}

function showATMView(viewId) {
    const view = document.getElementById(viewId);
    if (view) {
        view.classList.add('active');
    }
}

function loadAccountSelection() {
    const accountsList = document.getElementById('atm-accounts-selection');
    if (!accountsList) return;
    
    accountsList.innerHTML = '';
    
    if (!currentATMAccounts || currentATMAccounts.length === 0) {
        accountsList.innerHTML = `
            <div style="text-align: center; color: #e74c3c; padding: 20px;">
                <i class="fas fa-exclamation-triangle" style="font-size: 48px; margin-bottom: 15px;"></i>
                <p>Keine Konten gefunden</p>
                <p style="font-size: 14px; margin-top: 10px;">Erstellen Sie zuerst ein Konto in der Bank</p>
            </div>
        `;
        return;
    }
    
    currentATMAccounts.forEach(account => {
        if (account.is_frozen) return; // Skip frozen accounts
        
        const accountItem = document.createElement('div');
        accountItem.className = 'atm-account-item';
        accountItem.onclick = () => selectAccount(account);
        
        accountItem.innerHTML = `
            <div class="account-info">
                <div class="name">${account.account_name || 'Unbenannt'}</div>
                <div class="iban">${account.iban}</div>
            </div>
            <div class="account-balance">$${formatNumber(account.balance)}</div>
        `;
        
        accountsList.appendChild(accountItem);
    });
}

function selectAccount(account) {
    selectedATMAccount = account;
    console.log('🏧 Account selected:', account);
    showMainMenu();
}

function updateSelectedAccountInfo() {
    if (!selectedATMAccount) return;
    
    const nameEl = document.getElementById('selected-account-name');
    const ibanEl = document.getElementById('selected-account-iban');
    const balanceEl = document.getElementById('selected-account-balance');
    
    if (nameEl) nameEl.textContent = selectedATMAccount.account_name || 'Unbenannt';
    if (ibanEl) ibanEl.textContent = selectedATMAccount.iban;
    if (balanceEl) balanceEl.textContent = `$${formatNumber(selectedATMAccount.balance)}`;
}

function updateBalanceDisplay() {
    if (!selectedATMAccount) return;
    
    const amountEl = document.getElementById('balance-display-amount');
    const nameEl = document.getElementById('balance-account-name');
    const ibanEl = document.getElementById('balance-account-iban');
    const atmIdEl = document.getElementById('balance-atm-id');
    
    if (amountEl) amountEl.textContent = `$${formatNumber(selectedATMAccount.balance)}`;
    if (nameEl) nameEl.textContent = selectedATMAccount.account_name || 'Unbenannt';
    if (ibanEl) ibanEl.textContent = selectedATMAccount.iban;
    if (atmIdEl) atmIdEl.textContent = currentATMId || 'Unbekannt';
}

function showMaintenanceView(status) {
    console.log('🏧 showMaintenanceView called with status:', status);
    
    // Alle Views verstecken
    hideAllATMViews();
    
    // Welcome-Screen als Wartungsbildschirm verwenden
    const welcomeScreen = document.getElementById('atm-welcome-screen');
    if (welcomeScreen) {
        welcomeScreen.classList.add('active');
        
        // Wartungsinhalt anzeigen
        const welcomeContent = welcomeScreen.querySelector('.welcome-content');
        if (welcomeContent) {
            const icon = welcomeContent.querySelector('.atm-icon i');
            const title = welcomeContent.querySelector('h2');
            const subtitle = welcomeContent.querySelector('p');
            const accountsList = welcomeContent.querySelector('.atm-accounts-list');
            
            if (icon) {
                icon.className = 'fas fa-tools';
            }
            
            if (title) {
                if (status === 'maintenance') {
                    title.textContent = 'Wartung';
                    title.style.color = '#f39c12';
                } else if (status === 'disabled') {
                    title.textContent = 'Außer Betrieb';
                    title.style.color = '#e74c3c';
                }
            }
            
            if (subtitle) {
                if (status === 'maintenance') {
                    subtitle.textContent = 'Dieser ATM befindet sich in Wartung. Bitte versuchen Sie es später erneut.';
                } else if (status === 'disabled') {
                    subtitle.textContent = 'Dieser ATM ist außer Betrieb. Wenden Sie sich an einen Administrator.';
                }
                subtitle.style.color = '#bdc3c7';
            }
            
            if (accountsList) {
                accountsList.style.display = 'none';
            }
        }
        
        console.log('✅ Wartungsansicht angezeigt für Status:', status);
    }
}

function showATMNotification(message, type = 'info') {
    const container = document.getElementById('atm-notifications');
    if (!container) return;
    
    const notification = document.createElement('div');
    notification.className = `atm-notification ${type}`;
    
    let icon;
    switch(type) {
        case 'success': icon = 'fa-check-circle'; break;
        case 'error': icon = 'fa-times-circle'; break;
        case 'warning': icon = 'fa-exclamation-triangle'; break;
        default: icon = 'fa-info-circle';
    }
    
    notification.innerHTML = `
        <div class="atm-notification-icon">
            <i class="fas ${icon}"></i>
        </div>
        <div class="atm-notification-content">
            <div class="atm-notification-title">ATM</div>
            <div class="atm-notification-message">${message}</div>
        </div>
    `;
    
    container.appendChild(notification);
    
    setTimeout(() => {
        if (notification.parentNode) {
            notification.style.animation = 'notificationSlideOut 0.3s ease';
            setTimeout(() => {
                if (notification.parentNode) {
                    notification.remove();
                }
            }, 300);
        }
    }, 3000);
}

// ATM Transaction Functions
function performWithdraw() {
    console.log('🏧 performWithdraw');
    if (!selectedATMAccount) {
        showATMNotification('Bitte wählen Sie zuerst ein Konto', 'error');
        return;
    }
    
    const amountInput = document.getElementById('withdraw-amount');
    const amount = parseInt(amountInput?.value);
    
    if (!amount || amount <= 0) {
        showATMNotification('Bitte geben Sie einen gültigen Betrag ein', 'error');
        return;
    }
    
    if (amount < 1 || amount > 5000) {
        showATMNotification('Betrag muss zwischen $1 und $5,000 liegen', 'error');
        return;
    }
    
    showProcessingView();
    
    // Use ESX callback instead of fetch
    $.post(`https://DarkRoses_Banking/atmWithdraw`, JSON.stringify({
        iban: selectedATMAccount.iban,
        amount: amount,
        atmId: currentATMId
    }), function(data) {
        if (data.success) {
            showSuccessView(`$${formatNumber(amount)} erfolgreich abgehoben`);
            // Update account balance
            selectedATMAccount.balance = data.newBalance;
            updateSelectedAccountInfo();
        } else {
            showErrorView(data.message || 'Fehler beim Abheben');
        }
    }).fail(function() {
        console.error('❌ ATM Withdraw error');
        showErrorView('Verbindungsfehler beim Abheben');
    });
}

function performDeposit() {
    console.log('🏧 performDeposit');
    if (!selectedATMAccount) {
        showATMNotification('Bitte wählen Sie zuerst ein Konto', 'error');
        return;
    }
    
    const amountInput = document.getElementById('deposit-amount');
    const amount = parseInt(amountInput?.value);
    
    if (!amount || amount <= 0) {
        showATMNotification('Bitte geben Sie einen gültigen Betrag ein', 'error');
        return;
    }
    
    if (amount < 1 || amount > 25000) {
        showATMNotification('Betrag muss zwischen $1 und $25,000 liegen', 'error');
        return;
    }
    
    showProcessingView();
    
    // Use ESX callback instead of fetch
    $.post(`https://DarkRoses_Banking/atmDeposit`, JSON.stringify({
        iban: selectedATMAccount.iban,
        amount: amount,
        atmId: currentATMId
    }), function(data) {
        if (data.success) {
            showSuccessView(`$${formatNumber(amount)} erfolgreich eingezahlt`);
            // Update account balance
            selectedATMAccount.balance = data.newBalance;
            updateSelectedAccountInfo();
        } else {
            showErrorView(data.message || 'Fehler beim Einzahlen');
        }
    }).fail(function() {
        console.error('❌ ATM Deposit error');
        showErrorView('Verbindungsfehler beim Einzahlen');
    });
}

function performTransfer() {
    console.log('🏧 performTransfer');
    if (!selectedATMAccount) {
        showATMNotification('Bitte wählen Sie zuerst ein Konto', 'error');
        return;
    }
    
    const ibanInput = document.getElementById('transfer-iban');
    const amountInput = document.getElementById('transfer-amount');
    const descInput = document.getElementById('transfer-description');
    
    const toIban = ibanInput?.value?.toUpperCase().trim();
    const amount = parseInt(amountInput?.value);
    const description = descInput?.value?.trim() || 'ATM Überweisung';
    
    if (!toIban || !amount || amount <= 0) {
        showATMNotification('Bitte füllen Sie alle Felder aus', 'error');
        return;
    }
    
    if (!/^LS\d{6}$/.test(toIban)) {
        showATMNotification('Ungültiges IBAN Format (LSXXXXXX)', 'error');
        return;
    }
    
    if (amount < 1 || amount > 10000) {
        showATMNotification('Betrag muss zwischen $1 und $10,000 liegen', 'error');
        return;
    }
    
    if (toIban === selectedATMAccount.iban) {
        showATMNotification('Kann nicht an dasselbe Konto überweisen', 'error');
        return;
    }
    
    showProcessingView();
    
    // Use ESX callback instead of fetch
    $.post(`https://DarkRoses_Banking/atmTransfer`, JSON.stringify({
        fromIban: selectedATMAccount.iban,
        toIban: toIban,
        amount: amount,
        description: description,
        atmId: currentATMId
    }), function(data) {
        if (data.success) {
            showSuccessView(`$${formatNumber(amount)} erfolgreich überwiesen an ${toIban}`);
            // Update account balance
            selectedATMAccount.balance = data.newBalance;
            updateSelectedAccountInfo();
        } else {
            showErrorView(data.message || 'Fehler bei der Überweisung');
        }
    }).fail(function() {
        console.error('❌ ATM Transfer error');
        showErrorView('Verbindungsfehler bei der Überweisung');
    });
}

// Quick Amount Functions
function setWithdrawAmount(amount) {
    const input = document.getElementById('withdraw-amount');
    if (input) input.value = amount;
}

function setDepositAmount(amount) {
    const input = document.getElementById('deposit-amount');
    if (input) input.value = amount;
}

function showProcessingView() {
    hideAllATMViews();
    showATMView('atm-processing-view');
}

function showSuccessView(message) {
    hideAllATMViews();
    showATMView('atm-success-view');
    
    const messageEl = document.getElementById('atm-success-message');
    if (messageEl) messageEl.textContent = message;
    
    // Auto-return to main menu after 3 seconds
    setTimeout(() => {
        showMainMenu();
    }, 3000);
}

function showErrorView(message) {
    hideAllATMViews();
    showATMView('atm-error-view');
    
    const messageEl = document.getElementById('atm-error-message');
    if (messageEl) messageEl.textContent = message;
}

// Globale ATM-Funktionen für HTML
window.openATMSystem = openATMUI;
window.closeATM = closeATMUI;
window.showMainMenu = showMainMenu;
window.showBalanceView = showBalanceView;
window.showWithdrawView = showWithdrawView;
window.showDepositView = showDepositView;
window.showTransferView = showTransferView;
window.showWelcomeView = showWelcomeView;
window.performWithdraw = performWithdraw;
window.performDeposit = performDeposit;
window.performTransfer = performTransfer;
window.setWithdrawAmount = setWithdrawAmount;
window.setDepositAmount = setDepositAmount;
window.showMaintenanceView = showMaintenanceView;

console.log('✅ ATM System: All functions defined and ready!');