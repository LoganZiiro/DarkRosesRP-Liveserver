// ===========================
// BANK SYSTEM - MAIN SCRIPT
// ===========================

let isUIOpen = false;
let currentPlayerName = "";
let currentBankName = "";
let currentAccounts = [];
let currentSavings = [];

// ===========================
// UI MANAGEMENT
// ===========================

// UI öffnen
function openBankUI(playerName, bankName) {
    console.log('[BANK UI] UI wird geöffnet...');
    
    currentPlayerName = playerName || "Spieler";
    currentBankName = bankName || "Bank";
    isUIOpen = true;
    
    // UI Container anzeigen
    const bankContainer = document.getElementById('bank-container');
    if (bankContainer) {
        bankContainer.style.display = 'block';
        bankContainer.classList.add('fade-in');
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
    const targetContent = document.getElementById(tabName);
    const targetButton = document.querySelector(`[onclick="showTab('${tabName}')"]`);
    
    if (targetContent) {
        targetContent.classList.add('active');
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
}

function refreshAccountsList() {
    const accountsList = document.getElementById('accounts-list');
    if (!accountsList) return;
    
    if (currentAccounts.length === 0) {
        accountsList.innerHTML = `
            <div class="no-data">
                <p>Keine Konten vorhanden</p>
                <button onclick="showCreateAccountModal()" class="btn btn-primary">
                    Konto erstellen
                </button>
            </div>
        `;
        return;
    }
    
    let html = '<div class="accounts-grid">';
    
    currentAccounts.forEach(account => {
        html += `
            <div class="account-card" data-account-id="${account.id}">
                <div class="account-header">
                    <h3>${account.account_name}</h3>
                    <span class="account-number">#${account.account_number}</span>
                </div>
                <div class="account-balance">
                    <span class="balance-amount">$${formatMoney(account.balance)}</span>
                </div>
                <div class="account-actions">
                    <button onclick="showDepositModal(${account.id})" class="btn btn-success btn-sm">
                        Einzahlen
                    </button>
                    <button onclick="showWithdrawModal(${account.id})" class="btn btn-warning btn-sm">
                        Abheben
                    </button>
                    <button onclick="deleteAccount(${account.id})" class="btn btn-danger btn-sm">
                        Löschen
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
                Neues Konto erstellen
            </button>
        </div>
    `;
    
    accountsList.innerHTML = html;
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
    if (!savingsList) return;
    
    if (currentSavings.length === 0) {
        savingsList.innerHTML = `
            <div class="no-data">
                <p>Keine Sparbücher vorhanden</p>
                <button onclick="showCreateSavingsModal()" class="btn btn-primary">
                    Sparbuch erstellen
                </button>
            </div>
        `;
        return;
    }
    
    let html = '<div class="savings-grid">';
    
    currentSavings.forEach(savings => {
        const interestRate = (savings.interest_rate * 100).toFixed(2);
        html += `
            <div class="savings-card" data-savings-id="${savings.id}">
                <div class="savings-header">
                    <h3>${savings.savings_name}</h3>
                    <span class="savings-rate">${interestRate}% p.a.</span>
                </div>
                <div class="savings-balance">
                    <span class="balance-amount">$${formatMoney(savings.balance)}</span>
                </div>
                <div class="savings-info">
                    <p>Erstellt: ${formatDate(savings.created_at)}</p>
                    <p>Letzte Zinsen: ${formatDate(savings.last_interest)}</p>
                </div>
                <div class="savings-actions">
                    <button onclick="showSavingsDepositModal(${savings.id})" class="btn btn-success btn-sm">
                        Einzahlen
                    </button>
                    <button onclick="showSavingsWithdrawModal(${savings.id})" class="btn btn-warning btn-sm">
                        Abheben
                    </button>
                    <button onclick="deleteSavings(${savings.id})" class="btn btn-danger btn-sm">
                        Löschen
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
                Neues Sparbuch erstellen
            </button>
        </div>
    `;
    
    savingsList.innerHTML = html;
}

// ===========================
// MODAL FUNKTIONEN
// ===========================

function showCreateAccountModal() {
    const modal = document.getElementById('create-account-modal');
    if (modal) {
        modal.style.display = 'block';
        document.getElementById('account-name-input').value = '';
        document.getElementById('account-name-input').focus();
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
    const accountName = accountNameInput.value.trim();
    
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

// Einzahlungsmodal
function showDepositModal(accountId) {
    const account = currentAccounts.find(acc => acc.id === accountId);
    if (!account) return;
    
    const modal = document.getElementById('deposit-modal');
    if (modal) {
        modal.style.display = 'block';
        document.getElementById('deposit-account-name').textContent = account.account_name;
        document.getElementById('deposit-amount-input').value = '';
        document.getElementById('deposit-amount-input').focus();
        
        // Account ID speichern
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
    const amount = parseFloat(amountInput.value);
    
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
        option.textContent = `${account.account_name} (Balance: $${formatMoney(account.balance)})`;
        fromAccountSelect.appendChild(option);
    });
    
    // Felder zurücksetzen
    if (toAccountInput) toAccountInput.value = '';
    if (amountInput) amountInput.value = '';
}

function processTransfer() {
    const fromAccountId = parseInt(document.getElementById('transfer-from-account').value);
    const toAccountNumber = document.getElementById('transfer-to-account').value.trim();
    const amount = parseFloat(document.getElementById('transfer-amount').value);
    
    if (!fromAccountId) {
        showNotification('Bitte wählen Sie ein Ausgangskonto', 'error');
        return;
    }
    
    if (!toAccountNumber) {
        showNotification('Bitte geben Sie die Zielkontonummer ein', 'error');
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
// UTILITY FUNKTIONEN
// ===========================

function formatMoney(amount) {
    return new Intl.NumberFormat('de-DE', {
        minimumFractionDigits: 2,
        maximumFractionDigits: 2
    }).format(amount);
}

function formatDate(dateString) {
    const date = new Date(dateString);
    return date.toLocaleDateString('de-DE', {
        year: 'numeric',
        month: '2-digit',
        day: '2-digit',
        hour: '2-digit',
        minute: '2-digit'
    });
}

function showNotification(message, type = 'info') {
    console.log(`[BANK UI] Notification: ${message} (${type})`);
    
    // Einfache Notification erstellen
    const notification = document.createElement('div');
    notification.className = `notification notification-${type}`;
    notification.textContent = message;
    
    // Notification Container
    let notificationContainer = document.getElementById('notification-container');
    if (!notificationContainer) {
        notificationContainer = document.createElement('div');
        notificationContainer.id = 'notification-container';
        notificationContainer.style.cssText = `
            position: fixed;
            top: 20px;
            right: 20px;
            z-index: 10000;
        `;
        document.body.appendChild(notificationContainer);
    }
    
    notificationContainer.appendChild(notification);
    
    // Nach 3 Sekunden entfernen
    setTimeout(() => {
        if (notification.parentNode) {
            notification.parentNode.removeChild(notification);
        }
    }, 3000);
}

// ===========================
// EVENT LISTENERS
// ===========================

document.addEventListener('DOMContentLoaded', function() {
    console.log('[BANK UI] DOM vollständig geladen');
    
    // ESC-Taste zum Schließen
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
                // Server-Events triggern um Daten zu aktualisieren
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

// ===========================
// HELPER FUNCTIONS - GetParentResourceName
// ===========================

function GetParentResourceName() {
    return 'DarkRoses_Bank'; // Hardcoded für Konsistenz
}