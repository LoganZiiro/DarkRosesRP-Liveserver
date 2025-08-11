// ===========================
// BANK SYSTEM - COMPLETE SCRIPT
// ===========================

let isUIOpen = false;
let currentPlayerName = "";
let currentBankName = "";
let currentAccounts = [];
let currentSavings = [];

// ===========================
// UI MANAGEMENT
// ===========================

// UI öffnen - KRITISCHE FUNKTION
function openBankUI(playerName, bankName) {
    console.log('[BANK UI] UI wird geöffnet...');
    
    currentPlayerName = playerName || "Spieler";
    currentBankName = bankName || "Bank";
    isUIOpen = true;
    
    // UI Container finden und anzeigen
    const bankContainer = document.getElementById('bank-container');
    if (bankContainer) {
        bankContainer.style.display = 'block';
        bankContainer.classList.remove('hidden');
        bankContainer.classList.add('fade-in');
        console.log('[BANK UI] Bank Container angezeigt');
    } else {
        console.error('[BANK UI] Bank Container nicht gefunden!');
        return;
    }
    
    // Spieler-Informationen aktualisieren
    updatePlayerInfo();
    
    // Standard-Tab aktivieren
    showTab('accounts');
    
    console.log('[BANK UI] UI erfolgreich geöffnet');
}

// UI schließen
function closeBankUI() {
    console.log('[BANK UI] UI wird geschlossen...');
    
    isUIOpen = false;
    
    // UI Container ausblenden
    const bankContainer = document.getElementById('bank-container');
    if (bankContainer) {
        bankContainer.classList.remove('fade-in');
        bankContainer.classList.add('fade-out');
        
        setTimeout(() => {
            bankContainer.style.display = 'none';
            bankContainer.classList.add('hidden');
            bankContainer.classList.remove('fade-out');
        }, 300);
    }
    
    // Lua-Script informieren
    fetch(`https://${GetParentResourceName()}/closeBank`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({})
    });
}

// Spieler-Informationen aktualisieren
function updatePlayerInfo() {
    const playerNameEl = document.getElementById('player-name');
    const bankNameEl = document.getElementById('bank-name');
    
    if (playerNameEl) playerNameEl.textContent = currentPlayerName;
    if (bankNameEl) bankNameEl.textContent = currentBankName;
    
    console.log('[BANK UI] Player Info aktualisiert:', currentPlayerName);
}

// ===========================
// TAB MANAGEMENT
// ===========================

function showTab(tabName) {
    console.log(`[BANK UI] Wechsle zu Tab: ${tabName}`);
    
    // Alle Tab-Inhalte ausblenden
    const tabContents = document.querySelectorAll('.tab-content');
    tabContents.forEach(content => {
        content.classList.remove('active');
    });
    
    // Alle Tab-Buttons deaktivieren
    const tabButtons = document.querySelectorAll('.tab-btn');
    tabButtons.forEach(btn => {
        btn.classList.remove('active');
    });
    
    // Gewünschten Tab-Inhalt anzeigen
    const targetContent = document.getElementById(tabName + '-tab');
    const targetButton = document.querySelector(`[onclick="showTab('${tabName}')"]`);
    
    if (targetContent) {
        targetContent.classList.add('active');
        console.log(`[BANK UI] Tab ${tabName} aktiviert`);
    } else {
        console.error(`[BANK UI] Tab-Content für ${tabName} nicht gefunden`);
    }
    
    if (targetButton) {
        targetButton.classList.add('active');
    }
    
    // Tab-spezifische Daten laden
    switch(tabName) {
        case 'accounts':
            refreshAccountsList();
            break;
        case 'transfer':
            refreshTransferForm();
            break;
        case 'savings':
            refreshSavingsList();
            break;
        case 'history':
            refreshTransactionHistory();
            break;
    }
}

// ===========================
// KONTEN VERWALTUNG
// ===========================

function updateAccountsList(accounts) {
    console.log('[BANK UI] Aktualisiere Konten-Liste:', accounts);
    
    currentAccounts = accounts || [];
    refreshAccountsList();
    updateTotalBalance();
}

function refreshAccountsList() {
    const accountsList = document.getElementById('accounts-list');
    if (!accountsList) {
        console.error('[BANK UI] accounts-list Element nicht gefunden');
        return;
    }
    
    if (currentAccounts.length === 0) {
        accountsList.innerHTML = `
            <div class="no-data">
                <div class="no-data-content">
                    <i class="fas fa-university"></i>
                    <h3>Keine Konten vorhanden</h3>
                    <p>Erstellen Sie Ihr erstes Bankkonto</p>
                    <button onclick="showCreateAccountModal()" class="btn btn-primary">
                        <i class="fas fa-plus"></i> Konto erstellen
                    </button>
                </div>
            </div>
        `;
        return;
    }
    
    let html = '<div class="accounts-grid">';
    
    currentAccounts.forEach(account => {
        html += `
            <div class="account-card" data-account-id="${account.id}">
                <div class="account-header">
                    <h3>${account.account_name || account.accountName}</h3>
                    <span class="account-number">${account.iban || account.account_number}</span>
                </div>
                <div class="account-balance">
                    <span class="balance-label">Kontostand</span>
                    <span class="balance-amount">$${formatMoney(account.balance)}</span>
                </div>
                <div class="account-actions">
                    <button onclick="showDepositModal(${account.id})" class="btn btn-success btn-sm">
                        <i class="fas fa-arrow-down"></i> Einzahlen
                    </button>
                    <button onclick="showWithdrawModal(${account.id})" class="btn btn-warning btn-sm">
                        <i class="fas fa-arrow-up"></i> Abheben
                    </button>
                    <button onclick="deleteAccount(${account.id})" class="btn btn-danger btn-sm">
                        <i class="fas fa-trash"></i> Löschen
                    </button>
                </div>
            </div>
        `;
    });
    
    html += '</div>';
    
    // Konto erstellen Button hinzufügen
    html += `
        <div class="create-account-section">
            <button onclick="showCreateAccountModal()" class="btn btn-primary">
                <i class="fas fa-plus"></i> Neues Konto erstellen
            </button>
        </div>
    `;
    
    accountsList.innerHTML = html;
    console.log('[BANK UI] Konten-Liste aktualisiert:', currentAccounts.length, 'Konten');
}

function updateTotalBalance() {
    const totalBalanceEl = document.getElementById('total-balance');
    if (totalBalanceEl && currentAccounts.length > 0) {
        const total = currentAccounts.reduce((sum, account) => sum + (account.balance || 0), 0);
        totalBalanceEl.textContent = '$' + formatMoney(total);
    }
}

// ===========================
// SPARBÜCHER VERWALTUNG
// ===========================

function updateSavingsList(savings) {
    console.log('[BANK UI] Aktualisiere Sparbücher-Liste:', savings);
    
    currentSavings = savings || [];
    refreshSavingsList();
}

function refreshSavingsList() {
    const savingsList = document.getElementById('savings-list');
    if (!savingsList) {
        console.error('[BANK UI] savings-list Element nicht gefunden');
        return;
    }
    
    if (currentSavings.length === 0) {
        savingsList.innerHTML = `
            <div class="no-data">
                <div class="no-data-content">
                    <i class="fas fa-piggy-bank"></i>
                    <h3>Keine Sparbücher vorhanden</h3>
                    <p>Erstellen Sie Ihr erstes Sparbuch und profitieren Sie von Zinsen</p>
                    <button onclick="showCreateSavingsModal()" class="btn btn-primary">
                        <i class="fas fa-plus"></i> Sparbuch erstellen
                    </button>
                </div>
            </div>
        `;
        return;
    }
    
    let html = '<div class="savings-grid">';
    
    currentSavings.forEach(savings => {
        const interestRate = ((savings.interest_rate || 0.02) * 100).toFixed(2);
        html += `
            <div class="savings-card" data-savings-id="${savings.id}">
                <div class="savings-header">
                    <h3>${savings.savings_name || savings.savingsName}</h3>
                    <span class="savings-rate">${interestRate}% p.a.</span>
                </div>
                <div class="savings-balance">
                    <span class="balance-label">Sparguthaben</span>
                    <span class="balance-amount">$${formatMoney(savings.balance)}</span>
                </div>
                <div class="savings-info">
                    <p><i class="fas fa-calendar"></i> Erstellt: ${formatDate(savings.created_at)}</p>
                    <p><i class="fas fa-percent"></i> Letzte Zinsen: ${formatDate(savings.last_interest_update)}</p>
                </div>
                <div class="savings-actions">
                    <button onclick="showSavingsDepositModal(${savings.id})" class="btn btn-success btn-sm">
                        <i class="fas fa-arrow-down"></i> Einzahlen
                    </button>
                    <button onclick="showSavingsWithdrawModal(${savings.id})" class="btn btn-warning btn-sm">
                        <i class="fas fa-arrow-up"></i> Abheben
                    </button>
                    <button onclick="deleteSavings(${savings.id})" class="btn btn-danger btn-sm">
                        <i class="fas fa-trash"></i> Löschen
                    </button>
                </div>
            </div>
        `;
    });
    
    html += '</div>';
    
    // Sparbuch erstellen Button hinzufügen
    html += `
        <div class="create-savings-section">
            <button onclick="showCreateSavingsModal()" class="btn btn-primary">
                <i class="fas fa-plus"></i> Neues Sparbuch erstellen
            </button>
        </div>
    `;
    
    savingsList.innerHTML = html;
    console.log('[BANK UI] Sparbücher-Liste aktualisiert:', currentSavings.length, 'Sparbücher');
}

// ===========================
// MODAL FUNKTIONEN
// ===========================

function showCreateAccountModal() {
    const modal = document.getElementById('create-account-modal');
    if (modal) {
        modal.style.display = 'block';
        const input = document.getElementById('account-name-input');
        if (input) {
            input.value = '';
            input.focus();
        }
    }
}

function hideCreateAccountModal() {
    const modal = document.getElementById('create-account-modal');
    if (modal) {
        modal.style.display = 'none';
    }
}

function createAccount() {
    const accountNameInput = document.getElementById('account-name-input');
    const accountName = accountNameInput ? accountNameInput.value.trim() : '';
    
    if (!accountName) {
        showNotification('Bitte geben Sie einen Kontonamen ein', 'error');
        return;
    }
    
    // An Server senden
    fetch(`https://${GetParentResourceName()}/createAccount`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            accountName: accountName
        })
    });
    
    hideCreateAccountModal();
}

function showDepositModal(accountId) {
    const account = currentAccounts.find(acc => acc.id === accountId);
    if (!account) return;
    
    const modal = document.getElementById('deposit-modal');
    if (modal) {
        modal.style.display = 'block';
        const accountNameEl = document.getElementById('deposit-account-name');
        const amountInput = document.getElementById('deposit-amount-input');
        
        if (accountNameEl) accountNameEl.textContent = account.account_name || account.accountName;
        if (amountInput) {
            amountInput.value = '';
            amountInput.focus();
        }
        
        modal.setAttribute('data-account-id', accountId);
    }
}

function hideDepositModal() {
    const modal = document.getElementById('deposit-modal');
    if (modal) {
        modal.style.display = 'none';
    }
}

function processDeposit() {
    const modal = document.getElementById('deposit-modal');
    const accountId = parseInt(modal.getAttribute('data-account-id'));
    const amountInput = document.getElementById('deposit-amount-input');
    const amount = parseFloat(amountInput ? amountInput.value : 0);
    
    if (!amount || amount <= 0) {
        showNotification('Bitte geben Sie einen gültigen Betrag ein', 'error');
        return;
    }
    
    // An Server senden
    fetch(`https://${GetParentResourceName()}/depositMoney`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            accountId: accountId,
            amount: amount
        })
    });
    
    hideDepositModal();
}

// Weitere Modal-Funktionen für Abhebungen, Transfers etc...
function showWithdrawModal(accountId) {
    const account = currentAccounts.find(acc => acc.id === accountId);
    if (!account) return;
    
    const modal = document.getElementById('withdraw-modal');
    if (modal) {
        modal.style.display = 'block';
        const accountNameEl = document.getElementById('withdraw-account-name');
        const amountInput = document.getElementById('withdraw-amount-input');
        
        if (accountNameEl) accountNameEl.textContent = account.account_name || account.accountName;
        if (amountInput) {
            amountInput.value = '';
            amountInput.focus();
        }
        
        modal.setAttribute('data-account-id', accountId);
    }
}

function hideWithdrawModal() {
    const modal = document.getElementById('withdraw-modal');
    if (modal) {
        modal.style.display = 'none';
    }
}

function processWithdraw() {
    const modal = document.getElementById('withdraw-modal');
    const accountId = parseInt(modal.getAttribute('data-account-id'));
    const amountInput = document.getElementById('withdraw-amount-input');
    const amount = parseFloat(amountInput ? amountInput.value : 0);
    
    if (!amount || amount <= 0) {
        showNotification('Bitte geben Sie einen gültigen Betrag ein', 'error');
        return;
    }
    
    // An Server senden
    fetch(`https://${GetParentResourceName()}/withdrawMoney`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            accountId: accountId,
            amount: amount
        })
    });
    
    hideWithdrawModal();
}

// ===========================
// TRANSFER FUNKTIONEN
// ===========================

function refreshTransferForm() {
    const fromAccountSelect = document.getElementById('transfer-from-account');
    const toAccountInput = document.getElementById('transfer-to-account');
    const amountInput = document.getElementById('transfer-amount');
    
    if (!fromAccountSelect) return;
    
    // From-Account Dropdown füllen
    fromAccountSelect.innerHTML = '<option value="">Konto wählen...</option>';
    
    currentAccounts.forEach(account => {
        const option = document.createElement('option');
        option.value = account.id;
        option.textContent = `${account.account_name || account.accountName} (Balance: $${formatMoney(account.balance)})`;
        fromAccountSelect.appendChild(option);
    });
    
    // Felder zurücksetzen
    if (toAccountInput) toAccountInput.value = '';
    if (amountInput) amountInput.value = '';
}

function processTransfer() {
    const fromAccountId = parseInt(document.getElementById('transfer-from-account')?.value || 0);
    const toAccountNumber = document.getElementById('transfer-to-account')?.value.trim();
    const amount = parseFloat(document.getElementById('transfer-amount')?.value || 0);
    
    if (!fromAccountId) {
        showNotification('Bitte wählen Sie ein Ausgangskonto', 'error');
        return;
    }
    
    if (!toAccountNumber) {
        showNotification('Bitte geben Sie eine Ziel-IBAN ein', 'error');
        return;
    }
    
    if (!amount || amount <= 0) {
        showNotification('Bitte geben Sie einen gültigen Betrag ein', 'error');
        return;
    }
    
    // An Server senden
    fetch(`https://${GetParentResourceName()}/transferMoney`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            fromAccountId: fromAccountId,
            toAccountNumber: toAccountNumber,
            amount: amount
        })
    });
}

// ===========================
// TRANSACTION HISTORY
// ===========================

function refreshTransactionHistory() {
    const accountSelect = document.getElementById('account-select');
    const transactionsList = document.getElementById('transactions-list');
    
    if (!accountSelect) return;
    
    // Account-Select füllen
    accountSelect.innerHTML = '<option value="">Konto wählen...</option>';
    
    currentAccounts.forEach(account => {
        const option = document.createElement('option');
        option.value = account.iban || account.account_number;
        option.textContent = account.account_name || account.accountName;
        accountSelect.appendChild(option);
    });
    
    // Transaktionen zurücksetzen
    if (transactionsList) {
        transactionsList.innerHTML = `
            <div class="no-transactions">
                <i class="fas fa-receipt"></i>
                <p>Wählen Sie ein Konto aus, um Transaktionen anzuzeigen</p>
            </div>
        `;
    }
}

function loadTransactionHistory() {
    const accountSelect = document.getElementById('account-select');
    const selectedIban = accountSelect ? accountSelect.value : '';
    
    if (!selectedIban) {
        showNotification('Bitte wählen Sie ein Konto aus', 'error');
        return;
    }
    
    // Server um Transaktionen bitten
    fetch(`https://${GetParentResourceName()}/requestTransactionHistory`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            accountIban: selectedIban
        })
    });
}

// ===========================
// NOTIFICATION SYSTEM
// ===========================

function showNotification(message, type = 'info') {
    console.log(`[BANK UI] Notification: ${message} (${type})`);
    
    const container = document.getElementById('notification-container') || document.body;
    const notification = document.createElement('div');
    notification.className = `notification ${type}`;
    
    const iconMap = {
        success: 'fa-check-circle',
        error: 'fa-exclamation-circle',
        warning: 'fa-exclamation-triangle',
        info: 'fa-info-circle'
    };
    
    notification.innerHTML = `
        <div class="notification-content">
            <i class="fas ${iconMap[type] || iconMap.info}"></i>
            <span>${message}</span>
        </div>
    `;
    
    container.appendChild(notification);
    
    // Show animation
    setTimeout(() => {
        notification.classList.add('show');
    }, 100);
    
    // Remove after 5 seconds
    setTimeout(() => {
        notification.classList.remove('show');
        setTimeout(() => {
            if (notification.parentNode) {
                container.removeChild(notification);
            }
        }, 400);
    }, 5000);
}

// ===========================
// HELPER FUNCTIONS
// ===========================

function formatMoney(amount) {
    const num = parseFloat(amount) || 0;
    return num.toLocaleString('de-DE', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
}

function formatDate(dateString) {
    if (!dateString) return 'Unbekannt';
    
    try {
        const date = new Date(dateString);
        return date.toLocaleDateString('de-DE') + ' ' + date.toLocaleTimeString('de-DE', { hour: '2-digit', minute: '2-digit' });
    } catch (e) {
        return dateString;
    }
}

function GetParentResourceName() {
    return 'darkroses_bank'; // Muss mit eurem Ressourcennamen übereinstimmen
}

// ===========================
// EVENT LISTENERS
// ===========================

document.addEventListener('DOMContentLoaded', function() {
    console.log('[BANK UI] DOM geladen, Event Listeners registriert');
    
    // ESC zum Schließen
    document.addEventListener('keydown', function(event) {
        if (event.key === 'Escape' && isUIOpen) {
            closeBankUI();
        }
    });
    
    // Modal-Schließen bei Klick außerhalb
    document.addEventListener('click', function(event) {
        const modals = document.querySelectorAll('.modal');
        modals.forEach(modal => {
            if (event.target === modal) {
                modal.style.display = 'none';
            }
        });
    });
});

// ===========================
// NUI MESSAGE HANDLER
// ===========================

window.addEventListener('message', function(event) {
    const data = event.data;
    
    console.log('[BANK UI] NUI Message erhalten:', data);
    
    switch(data.type) {
        case 'openBank':
            openBankUI(data.playerName, data.bankName);
            break;
            
        case 'closeBank':
            closeBankUI();
            break;
            
        case 'updateAccounts':
            updateAccountsList(data.accounts);
            break;
            
        case 'updateSavings':
            updateSavingsList(data.savings);
            break;
            
        case 'showNotification':
            showNotification(data.message, data.notificationType || 'info');
            break;
            
        case 'refreshData':
            // Alle Daten neu laden
            if (isUIOpen) {
                fetch(`https://${GetParentResourceName()}/requestAccountsData`, {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json'
                    },
                    body: JSON.stringify({})
                });
                
                fetch(`https://${GetParentResourceName()}/requestSavingsData`, {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json'
                    },
                    body: JSON.stringify({})
                });
            }
            break;
            
        default:
            console.warn('[BANK UI] Unbekannter Message-Type:', data.type);
    }
});