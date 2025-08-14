let currentAccounts = [];
let selectedAccount = null;
let uiType = 'bank';
let config = {};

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
    currentAccounts = accounts;
    config = cfg;
    uiType = 'bank';
    
    document.getElementById('app').style.display = 'flex';
    document.querySelector('.banking-container').style.display = 'flex';
    document.querySelector('.atm-container').style.display = 'none';
    document.querySelector('.admin-container').style.display = 'none';
    
    updateUI();
    switchTab('overview');
}

// Open ATM UI
function openATMUI(accounts, cfg) {
    currentAccounts = accounts;
    config = cfg;
    uiType = 'atm';
    
    document.getElementById('app').style.display = 'flex';
    document.querySelector('.banking-container').style.display = 'none';
    document.querySelector('.atm-container').style.display = 'block';
    document.querySelector('.admin-container').style.display = 'none';
    
    updateATMAccounts();
}

// Open Admin UI
function openAdminUI(accounts) {
    uiType = 'admin';
    
    document.getElementById('app').style.display = 'flex';
    document.querySelector('.banking-container').style.display = 'none';
    document.querySelector('.atm-container').style.display = 'none';
    document.querySelector('.admin-container').style.display = 'block';
    
    updateAdminPanel(accounts);
}

// Close UI
function closeUI() {
    document.getElementById('app').style.display = 'none';
    fetch(`https://${GetParentResourceName()}/close`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' }
    });
}

// Switch Tabs
function switchTab(tab) {
    // Update navigation
    document.querySelectorAll('.nav-btn').forEach(btn => btn.classList.remove('active'));
    event.target.classList.add('active');
    
    // Update content
    document.querySelectorAll('.tab-content').forEach(content => content.classList.remove('active'));
    document.getElementById(`${tab}-tab`).classList.add('active');
    
    // Update specific tab data
    if (tab === 'transactions') {
        loadTransactions();
    }
}

// Update UI
function updateUI() {
    updateAccountsOverview();
    updateAccountSelects();
    updateStats();
    updateSettingsTab();
}

// Update Accounts Overview
function updateAccountsOverview() {
    const container = document.getElementById('accounts-overview');
    container.innerHTML = '';
    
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
    const activeAccounts = currentAccounts.filter(acc => !acc.is_frozen);
    
    // Deposit select
    const depositSelect = document.getElementById('deposit-account');
    depositSelect.innerHTML = '';
    activeAccounts.forEach(account => {
        depositSelect.innerHTML += `
            <option value="${account.iban}">${account.account_name} - ${account.iban} ($${formatNumber(account.balance)})</option>
        `;
    });
    
    // Withdraw select
    const withdrawSelect = document.getElementById('withdraw-account');
    withdrawSelect.innerHTML = '';
    activeAccounts.forEach(account => {
        if (account.balance > 0) {
            withdrawSelect.innerHTML += `
                <option value="${account.iban}">${account.account_name} - ${account.iban} ($${formatNumber(account.balance)})</option>
            `;
        }
    });
    
    // Transfer from select
    const transferSelect = document.getElementById('transfer-from');
    transferSelect.innerHTML = '';
    activeAccounts.forEach(account => {
        if (account.balance > 0) {
            transferSelect.innerHTML += `
                <option value="${account.iban}">${account.account_name} - ${account.iban} ($${formatNumber(account.balance)})</option>
            `;
        }
    });
    
    // Transaction history select
    const transactionSelect = document.getElementById('transaction-account');
    transactionSelect.innerHTML = '';
    currentAccounts.forEach(account => {
        transactionSelect.innerHTML += `
            <option value="${account.iban}">${account.account_name} - ${account.iban}</option>
        `;
    });
}

// Update Stats
function updateStats() {
    let totalBalance = 0;
    currentAccounts.forEach(account => {
        totalBalance += account.balance;
    });
    
    document.getElementById('total-balance').textContent = `$${formatNumber(totalBalance)}`;
    document.getElementById('account-count').textContent = currentAccounts.length;
}

// Update Settings Tab
function updateSettingsTab() {
    // Account cost info
    const costInfo = document.getElementById('account-cost-info');
    if (currentAccounts.length === 0) {
        costInfo.textContent = 'Erstes Konto ist kostenlos';
    } else {
        costInfo.textContent = `Kosten: $${config.additionalAccountCost} + $${config.weeklyFeeSecondary}/Woche`;
    }
    
    // Delete account select
    const deleteSelect = document.getElementById('delete-account');
    deleteSelect.innerHTML = '<option value="">Konto auswählen...</option>';
    currentAccounts.forEach(account => {
        if (account.account_type === 'secondary' && account.balance === 0) {
            deleteSelect.innerHTML += `
                <option value="${account.iban}">${account.account_name} - ${account.iban}</option>
            `;
        }
    });
    
    // Unfreeze account select
    const unfreezeSelect = document.getElementById('unfreeze-account');
    unfreezeSelect.innerHTML = '<option value="">Konto auswählen...</option>';
    currentAccounts.forEach(account => {
        if (account.is_frozen) {
            unfreezeSelect.innerHTML += `
                <option value="${account.iban}">${account.account_name} - ${account.iban}</option>
            `;
        }
    });
}

// Banking Operations
function performDeposit() {
    const iban = document.getElementById('deposit-account').value;
    const amount = parseInt(document.getElementById('deposit-amount').value);
    
    if (!iban || !amount || amount <= 0) {
        showNotification('Bitte gültigen Betrag eingeben', 'error');
        return;
    }
    
    fetch(`https://${GetParentResourceName()}/deposit`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ iban, amount })
    });
    
    document.getElementById('deposit-amount').value = '';
}

function performWithdraw() {
    const iban = document.getElementById('withdraw-account').value;
    const amount = parseInt(document.getElementById('withdraw-amount').value);
    
    if (!iban || !amount || amount <= 0) {
        showNotification('Bitte gültigen Betrag eingeben', 'error');
        return;
    }
    
    fetch(`https://${GetParentResourceName()}/withdraw`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ iban, amount })
    });
    
    document.getElementById('withdraw-amount').value = '';
}

function performTransfer() {
    const fromIban = document.getElementById('transfer-from').value;
    const toIban = document.getElementById('transfer-to').value;
    const amount = parseInt(document.getElementById('transfer-amount').value);
    const description = document.getElementById('transfer-description').value;
    
    if (!fromIban || !toIban || !amount || amount <= 0) {
        showNotification('Bitte alle Felder ausfüllen', 'error');
        return;
    }
    
    fetch(`https://${GetParentResourceName()}/transfer`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ fromIban, toIban, amount, description })
    });
    
    document.getElementById('transfer-to').value = '';
    document.getElementById('transfer-amount').value = '';
    document.getElementById('transfer-description').value = '';
}

// Load Transactions
function loadTransactions() {
    const iban = document.getElementById('transaction-account').value;
    if (!iban) return;
    
    fetch(`https://${GetParentResourceName()}/getTransactions`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ iban })
    }).then(resp => resp.json()).then(transactions => {
        const container = document.getElementById('transactions-list');
        container.innerHTML = '';
        
        if (transactions.length === 0) {
            container.innerHTML = '<p style="color: #aaa; text-align: center;">Keine Transaktionen gefunden</p>';
            return;
        }
        
        transactions.forEach(transaction => {
            const item = document.createElement('div');
            item.className = 'transaction-item';
            
            let icon, iconClass, amountClass, amountPrefix;
            
            if (transaction.transaction_type === 'deposit') {
                icon = 'fa-arrow-down';
                iconClass = 'deposit';
                amountClass = 'positive';
                amountPrefix = '+';
            } else if (transaction.transaction_type === 'withdraw') {
                icon = 'fa-arrow-up';
                iconClass = 'withdraw';
                amountClass = 'negative';
                amountPrefix = '-';
            } else if (transaction.transaction_type === 'transfer') {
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
            } else if (transaction.transaction_type === 'fee') {
                icon = 'fa-receipt';
                iconClass = 'fee';
                amountClass = 'negative';
                amountPrefix = '-';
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
    });
}

// Account Management
function createAccount() {
    const accountName = document.getElementById('new-account-name').value || '';
    
    fetch(`https://${GetParentResourceName()}/createAccount`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ accountName })
    });
    
    document.getElementById('new-account-name').value = '';
}

function deleteAccount() {
    const iban = document.getElementById('delete-account').value;
    if (!iban) {
        showNotification('Bitte Konto auswählen', 'error');
        return;
    }
    
    if (confirm('Möchtest du dieses Konto wirklich löschen?')) {
        fetch(`https://${GetParentResourceName()}/deleteAccount`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ iban })
        });
    }
}

function unfreezeAccount() {
    const iban = document.getElementById('unfreeze-account').value;
    if (!iban) {
        showNotification('Bitte Konto auswählen', 'error');
        return;
    }
    
    fetch(`https://${GetParentResourceName()}/unfreezeAccount`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ iban })
    });
}

// Quick Amount
function setAmount(type, amount) {
    document.getElementById(`${type}-amount`).value = amount;
}

// ATM Functions
function updateATMAccounts() {
    const container = document.getElementById('atm-accounts');
    container.innerHTML = '<h3 style="color: #fff; margin-bottom: 10px;">Konto auswählen:</h3>';
    
    currentAccounts.forEach(account => {
        if (!account.is_frozen) {
            const div = document.createElement('div');
            div.className = 'atm-account-select';
            div.innerHTML = `
                <div>${account.account_name}</div>
                <div style="font-size: 12px; opacity: 0.7;">${account.iban}</div>
                <div style="font-size: 18px; font-weight: bold;">$${formatNumber(account.balance)}</div>
            `;
            div.onclick = () => selectATMAccount(account);
            container.appendChild(div);
        }
    });
}

function selectATMAccount(account) {
    selectedAccount = account;
    document.querySelectorAll('.atm-account-select').forEach(el => el.classList.remove('selected'));
    event.target.closest('.atm-account-select').classList.add('selected');
}

function showATMWithdraw() {
    if (!selectedAccount) {
        showNotification('Bitte erst Konto auswählen', 'error');
        return;
    }
    
    const operation = document.getElementById('atm-operation');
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
            <button class="quick-btn" onclick="document.getElementById('atm-withdraw-amount').value=50">$50</button>
            <button class="quick-btn" onclick="document.getElementById('atm-withdraw-amount').value=100">$100</button>
            <button class="quick-btn" onclick="document.getElementById('atm-withdraw-amount').value=200">$200</button>
            <button class="quick-btn" onclick="document.getElementById('atm-withdraw-amount').value=500">$500</button>
        </div>
        <button class="submit-btn withdraw" onclick="performATMWithdraw()">
            <i class="fas fa-money-bill-wave"></i>
            Abheben
        </button>
    `;
}

function performATMWithdraw() {
    const amount = parseInt(document.getElementById('atm-withdraw-amount').value);
    
    if (!amount || amount <= 0) {
        showNotification('Bitte gültigen Betrag eingeben', 'error');
        return;
    }
    
    fetch(`https://${GetParentResourceName()}/withdraw`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ iban: selectedAccount.iban, amount })
    });
    
    document.getElementById('atm-operation').style.display = 'none';
}

function showATMBalance() {
    if (!selectedAccount) {
        showNotification('Bitte erst Konto auswählen', 'error');
        return;
    }
    
    const operation = document.getElementById('atm-operation');
    operation.style.display = 'block';
    operation.innerHTML = `
        <h3 style="color: #fff; margin-bottom: 15px;">Kontostand</h3>
        <div style="background: rgba(255,255,255,0.1); padding: 20px; border-radius: 10px;">
            <div style="color: #aaa; margin-bottom: 10px;">Konto: ${selectedAccount.account_name}</div>
            <div style="color: #aaa; margin-bottom: 10px;">IBAN: ${selectedAccount.iban}</div>
            <div style="font-size: 32px; font-weight: bold; color: #2ecc71;">${formatNumber(selectedAccount.balance)}</div>
        </div>
        <button class="submit-btn" onclick="document.getElementById('atm-operation').style.display='none'" style="margin-top: 20px;">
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
    const toIban = document.getElementById('atm-transfer-iban').value;
    const amount = parseInt(document.getElementById('atm-transfer-amount').value);
    
    if (!toIban || !amount || amount <= 0) {
        showNotification('Bitte alle Felder ausfüllen', 'error');
        return;
    }
    
    fetch(`https://${GetParentResourceName()}/transfer`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ 
            fromIban: selectedAccount.iban, 
            toIban, 
            amount, 
            description: 'ATM Überweisung' 
        })
    });
    
    document.getElementById('atm-operation').style.display = 'none';
}

// Admin Functions
function updateAdminPanel(accounts) {
    let totalBalance = 0;
    accounts.forEach(acc => totalBalance += acc.balance);
    
    document.getElementById('admin-total-accounts').textContent = accounts.length;
    document.getElementById('admin-total-balance').textContent = `${formatNumber(totalBalance)}`;
    
    const tbody = document.getElementById('admin-accounts-list');
    tbody.innerHTML = '';
    
    accounts.forEach(account => {
        const tr = document.createElement('tr');
        tr.innerHTML = `
            <td style="font-family: monospace;">${account.iban}</td>
            <td>${account.owner}</td>
            <td style="color: ${account.balance >= 0 ? '#2ecc71' : '#e74c3c'};">${formatNumber(account.balance)}</td>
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
    currentAccounts = accounts;
    
    if (uiType === 'bank') {
        updateUI();
    } else if (uiType === 'atm') {
        updateATMAccounts();
    }
}

// Notifications
function showNotification(message, type = 'primary', duration = 3000) {
    const container = document.getElementById('notifications');
    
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
        notification.style.animation = 'slideOutRight 0.3s ease';
        setTimeout(() => notification.remove(), 300);
    }, duration);
}

// Helper Functions
function formatNumber(num) {
    return new Intl.NumberFormat('de-DE').format(num);
}

function formatDate(dateString) {
    const date = new Date(dateString);
    return date.toLocaleDateString('de-DE') + ' ' + date.toLocaleTimeString('de-DE', { hour: '2-digit', minute: '2-digit' });
}

function GetParentResourceName() {
    return window.GetParentResourceName ? window.GetParentResourceName() : 'DarkRoses_Banking';
}