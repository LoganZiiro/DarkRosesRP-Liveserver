let currentAccounts = [];
let selectedAccount = null;
let uiType = 'bank';
let config = {};

// HARDCODED Resource Name - Das behebt das Problem
const RESOURCE_NAME = 'DarkRoses_Bank';

// Fallback GetParentResourceName
function GetParentResourceName() {
    // Verwende den hardcodierten Namen
    return RESOURCE_NAME;
}

// NUI Message Handler
window.addEventListener('message', function(event) {
    const data = event.data;
    
    switch(data.action) {
        case 'openBank':
            openBankUI(data.accounts, data.config);
            break;
        case 'openATM':
            openATMUI(data.accounts, data.config);
            break;
        case 'openAdmin':
            openAdminUI(data.accounts);
            break;
        case 'updateAccounts':
            updateAccountsData(data.accounts);
            break;
        case 'closeUI':
            closeUI();
            break;
        case 'notification':
            showNotification(data.message, data.type, data.duration);
            break;
    }
});

// ESC Key Handler
document.addEventListener('keyup', function(event) {
    if (event.key === 'Escape') {
        closeUI();
    }
});

// Open Bank UI
function openBankUI(accounts, cfg) {
    currentAccounts = accounts || [];
    config = cfg || {};
    uiType = 'bank';
    
    const app = document.getElementById('app');
    const bankContainer = document.querySelector('.banking-container');
    const atmContainer = document.querySelector('.atm-container');
    const adminContainer = document.querySelector('.admin-container');
    
    if (app) app.style.display = 'flex';
    if (bankContainer) bankContainer.style.display = 'flex';
    if (atmContainer) atmContainer.style.display = 'none';
    if (adminContainer) adminContainer.style.display = 'none';
    
    updateUI();
    switchTab('overview');
}

// Open ATM UI
function openATMUI(accounts, cfg) {
    currentAccounts = accounts || [];
    config = cfg || {};
    uiType = 'atm';
    
    const app = document.getElementById('app');
    const bankContainer = document.querySelector('.banking-container');
    const atmContainer = document.querySelector('.atm-container');
    const adminContainer = document.querySelector('.admin-container');
    
    if (app) app.style.display = 'flex';
    if (bankContainer) bankContainer.style.display = 'none';
    if (atmContainer) atmContainer.style.display = 'block';
    if (adminContainer) adminContainer.style.display = 'none';
    
    updateATMAccounts();
}

// Open Admin UI
function openAdminUI(accounts) {
    uiType = 'admin';
    
    const app = document.getElementById('app');
    const bankContainer = document.querySelector('.banking-container');
    const atmContainer = document.querySelector('.atm-container');
    const adminContainer = document.querySelector('.admin-container');
    
    if (app) app.style.display = 'flex';
    if (bankContainer) bankContainer.style.display = 'none';
    if (atmContainer) atmContainer.style.display = 'none';
    if (adminContainer) adminContainer.style.display = 'block';
    
    updateAdminPanel(accounts || []);
}

// Close UI
function closeUI() {
    const app = document.getElementById('app');
    if (app) app.style.display = 'none';
    
    fetch(`https://${RESOURCE_NAME}/close`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' }
    }).catch(() => {});
}

// Switch Tabs
function switchTab(tabName) {
    console.log('Switching to tab:', tabName);
    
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
        console.error('Error updating UI:', err);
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
}

// Banking Operations - Mit hardcodiertem Resource-Namen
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
    }).catch(err => {
        console.error('Deposit error:', err);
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
    }).catch(err => {
        console.error('Withdraw error:', err);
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
    }).catch(err => {
        console.error('Transfer error:', err);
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
    })
    .catch(err => {
        console.error('Load transactions error:', err);
        const container = document.getElementById('transactions-list');
        if (container) {
            container.innerHTML = '<p style="color: #e74c3c; text-align: center; padding: 20px;">Fehler beim Laden der Transaktionen</p>';
        }
    });
}

// Account Management - Mit hardcodiertem Resource-Namen
function createAccount() {
    const nameEl = document.getElementById('new-account-name');
    const accountName = nameEl ? nameEl.value || '' : '';
    
    console.log('Creating account with name:', accountName);
    console.log('Using hardcoded resource name:', RESOURCE_NAME);
    
    const requestData = { accountName: accountName };
    
    fetch(`https://${RESOURCE_NAME}/createAccount`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(requestData)
    })
    .then(response => {
        console.log('Account creation response:', response.status);
        if (nameEl) nameEl.value = '';
        showNotification('Konto wird erstellt...', 'primary');
        return response;
    })
    .catch(err => {
        console.error('Create account error:', err);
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
        }).catch(err => {
            console.error('Delete account error:', err);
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
    }).catch(err => {
        console.error('Unfreeze account error:', err);
        showNotification('Fehler beim Entsperren des Kontos', 'error');
    });
}

// Quick Amount
function setAmount(type, amount) {
    const input = document.getElementById(`${type}-amount`);
    if (input) input.value = amount;
}

// ATM Functions
function updateATMAccounts() {
    const container = document.getElementById('atm-accounts');
    if (!container) return;
    
    container.innerHTML = '<h3 style="color: #fff; margin-bottom: 10px;">Konto auswählen:</h3>';
    
    if (!currentAccounts || currentAccounts.length === 0) {
        container.innerHTML += '<p style="color: #aaa; text-align: center; padding: 20px;">Keine Konten verfügbar</p>';
        return;
    }
    
    const activeAccounts = currentAccounts.filter(acc => !acc.is_frozen);
    
    activeAccounts.forEach(account => {
        const div = document.createElement('div');
        div.className = 'atm-account-select';
        div.innerHTML = `
            <div>${account.account_name || 'Unbenannt'}</div>
            <div style="font-size: 12px; opacity: 0.7;">${account.iban}</div>
            <div style="font-size: 18px; font-weight: bold;">$${formatNumber(account.balance)}</div>
        `;
        div.onclick = () => selectATMAccount(account);
        container.appendChild(div);
    });
}

function selectATMAccount(account) {
    selectedAccount = account;
    const selects = document.querySelectorAll('.atm-account-select');
    selects.forEach(el => el.classList.remove('selected'));
    
    selects.forEach(el => {
        if (el.innerHTML.includes(account.iban)) {
            el.classList.add('selected');
        }
    });
}

function showATMWithdraw() {
    if (!selectedAccount) {
        showNotification('Bitte erst Konto auswählen', 'error');
        return;
    }
    
    const operation = document.getElementById('atm-operation');
    if (!operation) return;
    
    operation.style.display = 'block';
    operation.innerHTML = `
        <h3 style="color: #fff; margin-bottom: 15px;">Geld abheben</h3>
        <div class="form-group">
            <div class="input-group">
                <span class="input-prefix">$</span>
                <input type="number" id="atm-withdraw-amount" class="form-input" placeholder="Betrag" min="1" max="${selectedAccount.balance}">
            </div>
        </div>
        <div class="quick-amounts">
            <button class="quick-btn" onclick="setATMAmount(50)">$50</button>
            <button class="quick-btn" onclick="setATMAmount(100)">$100</button>
            <button class="quick-btn" onclick="setATMAmount(200)">$200</button>
            <button class="quick-btn" onclick="setATMAmount(500)">$500</button>
        </div>
        <button class="submit-btn withdraw" onclick="performATMWithdraw()">
            <i class="fas fa-money-bill-wave"></i>
            Abheben
        </button>
    `;
}

function setATMAmount(amount) {
    const input = document.getElementById('atm-withdraw-amount');
    if (input) input.value = amount;
}

function performATMWithdraw() {
    const amountEl = document.getElementById('atm-withdraw-amount');
    if (!amountEl) {
        showNotification('Input-Element nicht gefunden', 'error');
        return;
    }
    
    const amount = parseInt(amountEl.value);
    
    if (!selectedAccount || !amount || amount <= 0) {
        showNotification('Bitte gültigen Betrag eingeben', 'error');
        return;
    }
    
    const maxATMWithdraw = config.maxATMWithdraw || 5000;
    if (amount > maxATMWithdraw) {
        showNotification(`Maximaler ATM-Betrag: $${formatNumber(maxATMWithdraw)}`, 'error');
        return;
    }
    
    fetch(`https://${RESOURCE_NAME}/withdraw`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ iban: selectedAccount.iban, amount })
    }).then(() => {
        hideATMOperation();
    }).catch(err => {
        console.error('ATM withdraw error:', err);
        showNotification('Fehler bei der Auszahlung', 'error');
    });
}

function showATMBalance() {
    if (!selectedAccount) {
        showNotification('Bitte erst Konto auswählen', 'error');
        return;
    }
    
    const operation = document.getElementById('atm-operation');
    if (!operation) return;
    
    operation.style.display = 'block';
    operation.innerHTML = `
        <h3 style="color: #fff; margin-bottom: 15px;">Kontostand</h3>
        <div style="background: rgba(255,255,255,0.1); padding: 20px; border-radius: 10px;">
            <div style="color: #aaa; margin-bottom: 10px;">Konto: ${selectedAccount.account_name || 'Unbenannt'}</div>
            <div style="color: #aaa; margin-bottom: 10px;">IBAN: ${selectedAccount.iban}</div>
            <div style="font-size: 32px; font-weight: bold; color: #2ecc71;">$${formatNumber(selectedAccount.balance)}</div>
        </div>
        <button class="submit-btn" onclick="hideATMOperation()" style="margin-top: 20px;">
            <i class="fas fa-check"></i>
            OK
        </button>
    `;
}

function showATMTransfer() {
    if (!selectedAccount) {
        showNotification('Bitte erst Konto auswählen', 'error');
        return;
    }
    
    const operation = document.getElementById('atm-operation');
    if (!operation) return;
    
    operation.style.display = 'block';
    operation.innerHTML = `
        <h3 style="color: #fff; margin-bottom: 15px;">Überweisung</h3>
        <div class="form-group">
            <label style="color: #aaa;">Empfänger IBAN</label>
            <input type="text" id="atm-transfer-iban" class="form-input" placeholder="LSXXXXXX" maxlength="8">
        </div>
        <div class="form-group">
            <label style="color: #aaa;">Betrag</label>
            <div class="input-group">
                <span class="input-prefix">$</span>
                <input type="number" id="atm-transfer-amount" class="form-input" placeholder="0" min="1" max="${selectedAccount.balance}">
            </div>
        </div>
        <button class="submit-btn transfer" onclick="performATMTransfer()">
            <i class="fas fa-exchange-alt"></i>
            Überweisen
        </button>
    `;
}

function performATMTransfer() {
    const ibanEl = document.getElementById('atm-transfer-iban');
    const amountEl = document.getElementById('atm-transfer-amount');
    
    if (!ibanEl || !amountEl) {
        showNotification('UI-Elemente nicht gefunden', 'error');
        return;
    }
    
    const toIban = ibanEl.value;
    const amount = parseInt(amountEl.value);
    
    if (!selectedAccount || !toIban || !amount || amount <= 0) {
        showNotification('Bitte alle Felder ausfüllen', 'error');
        return;
    }
    
    if (selectedAccount.iban === toIban) {
        showNotification('Kann nicht an dasselbe Konto überweisen', 'error');
        return;
    }
    
    fetch(`https://${RESOURCE_NAME}/transfer`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ 
            fromIban: selectedAccount.iban, 
            toIban, 
            amount, 
            description: 'ATM Überweisung' 
        })
    }).then(() => {
        hideATMOperation();
    }).catch(err => {
        console.error('ATM transfer error:', err);
        showNotification('Fehler bei der Überweisung', 'error');
    });
}

function hideATMOperation() {
    const operation = document.getElementById('atm-operation');
    if (operation) operation.style.display = 'none';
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
}

// Update Accounts Data
function updateAccountsData(accounts) {
    currentAccounts = accounts || [];
    
    if (uiType === 'bank') {
        updateUI();
    } else if (uiType === 'atm') {
        updateATMAccounts();
        if (selectedAccount && !currentAccounts.find(acc => acc.iban === selectedAccount.iban)) {
            selectedAccount = null;
            hideATMOperation();
        }
    }
}

// Notifications
function showNotification(message, type = 'primary', duration = 3000) {
    const container = document.getElementById('notifications');
    if (!container) {
        console.warn('Notification container not found:', message);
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
        console.error('Date formatting error:', err);
        return 'Formatierungsfehler';
    }
}

// Initialize when DOM is ready
document.addEventListener('DOMContentLoaded', function() {
    console.log('DarkRoses Banking UI initialized - Resource Name:', RESOURCE_NAME);
});