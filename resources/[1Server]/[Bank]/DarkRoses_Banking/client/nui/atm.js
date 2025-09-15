// ATM Complete JavaScript - Fixed for combined UI
let atmData = {
    id: null,
    status: 'active',
    coordinates: null
};

let atmAccounts = [];
let selectedAccount = null;
let atmConfig = {
    maxWithdraw: 5000,
    maxDeposit: 25000,
    maxTransfer: 10000,
    minWithdraw: 1,
    minDeposit: 1
};

// Resource Name
const ATM_RESOURCE_NAME = 'DarkRoses_Banking';

console.log('🏧 DarkRoses ATM System initialized (Combined UI)');

// Message Handler für ATM - Nur ATM Messages verarbeiten
window.addEventListener('message', function(event) {
    const data = event.data;
    
    if (!data.action) return;
    
    // NUR ATM-spezifische Actions verarbeiten
    if (!data.action.includes('ATM') && !data.action.includes('atm')) {
        return; // Lass Banking Messages für script.js
    }
    
    console.log('🏧 ATM Message received:', data.action);
    
    try {
        switch(data.action) {
            case 'openATM':
                console.log('🏧 Opening ATM with data:', data);
                openATMSystem(data);
                break;
            case 'updateATMAccounts':
                console.log('🔄 Updating ATM accounts');
                updateATMAccounts(data.accounts);
                break;
            case 'closeATM':
                console.log('❌ Closing ATM');
                closeATM();
                break;
            case 'showATMError':
                console.log('⚠️ Showing ATM error:', data.message);
                showATMError(data.message);
                break;
            case 'showATMSuccess':
                console.log('✅ Showing ATM success:', data.message);
                showATMSuccess(data.message);
                break;
            case 'atmNotification':
                console.log('🔔 ATM notification:', data.message);
                showATMNotification(data.message, data.type, data.duration);
                break;
            default:
                console.log('📝 Unknown ATM message:', data.action);
        }
    } catch (error) {
        console.error('❌ Error handling ATM message:', error);
    }
});

// ATM System öffnen
function openATMSystem(data) {
    console.log('🏧 Setting up ATM system with:', data);
    
    try {
        // Verstecke Banking UI falls geöffnet
        const bankingApp = document.getElementById('app');
        if (bankingApp && bankingApp.classList.contains('visible')) {
            bankingApp.style.display = 'none';
            bankingApp.classList.remove('visible');
        }
        
        // ATM Daten setzen
        atmData.id = data.atmId;
        atmData.status = data.atmData ? data.atmData.status : 'active';
        atmData.coordinates = data.atmData ? {
            x: data.atmData.coords_x,
            y: data.atmData.coords_y,
            z: data.atmData.coords_z
        } : null;
        
        // Accounts setzen
        atmAccounts = data.accounts || [];
        
        // Config setzen
        if (data.config) {
            atmConfig = { ...atmConfig, ...data.config };
        }
        
        // ATM App anzeigen
        const atmApp = document.getElementById('atm-app');
        if (atmApp) {
            atmApp.style.display = 'flex';
            atmApp.classList.add('active');
            console.log('✅ ATM app shown');
        }
        
        // ATM Daten in UI aktualisieren
        updateATMInterface();
        
        // Welcome Screen anzeigen
        showWelcomeView();
        
        console.log('✅ ATM system opened successfully');
        
    } catch (error) {
        console.error('❌ Error opening ATM system:', error);
        showATMError('Fehler beim Öffnen des ATM Systems');
    }
}

// ATM Interface aktualisieren
function updateATMInterface() {
    // ATM ID anzeigen
    const atmIdDisplay = document.getElementById('current-atm-id');
    if (atmIdDisplay && atmData.id) {
        atmIdDisplay.textContent = atmData.id;
    }
    
    // Status Badge aktualisieren
    const statusBadge = document.getElementById('atm-status-badge');
    if (statusBadge) {
        statusBadge.className = `status-badge ${atmData.status}`;
        statusBadge.textContent = atmData.status.toUpperCase();
    }
    
    // Accounts in Welcome Screen laden
    updateWelcomeAccounts();
    
    console.log('✅ ATM interface updated');
}

// Welcome Screen Accounts aktualisieren
function updateWelcomeAccounts() {
    const container = document.getElementById('atm-accounts-selection');
    if (!container) return;
    
    container.innerHTML = '';
    
    if (!atmAccounts || atmAccounts.length === 0) {
        container.innerHTML = `
            <div style="text-align: center; padding: 40px; color: #bdc3c7;">
                <i class="fas fa-exclamation-circle" style="font-size: 48px; margin-bottom: 15px; opacity: 0.5;"></i>
                <p>Keine Konten verfügbar</p>
                <p style="font-size: 14px; margin-top: 10px;">Erstellen Sie zuerst ein Konto in der Bank</p>
            </div>
        `;
        return;
    }
    
    // Nur aktive (nicht eingefrorene) Konten anzeigen
    const activeAccounts = atmAccounts.filter(acc => !acc.is_frozen);
    
    if (activeAccounts.length === 0) {
        container.innerHTML = `
            <div style="text-align: center; padding: 40px; color: #e74c3c;">
                <i class="fas fa-lock" style="font-size: 48px; margin-bottom: 15px;"></i>
                <p>Alle Konten sind eingefroren</p>
                <p style="font-size: 14px; margin-top: 10px;">Kontaktieren Sie die Bank für weitere Informationen</p>
            </div>
        `;
        return;
    }
    
    activeAccounts.forEach((account, index) => {
        const accountItem = document.createElement('div');
        accountItem.className = 'atm-account-item';
        accountItem.onclick = () => selectATMAccount(account);
        
        accountItem.innerHTML = `
            <div class="account-info">
                <div class="name">${account.account_name || 'Unbenannt'}</div>
                <div class="iban">${account.iban}</div>
            </div>
            <div class="account-balance">${formatATMNumber(account.balance)}</div>
        `;
        
        container.appendChild(accountItem);
        console.log(`✅ Added ATM account ${index + 1}:`, account.iban);
    });
    
    console.log('✅ Welcome accounts updated');
}

// ATM Konto auswählen
function selectATMAccount(account) {
    console.log('🎯 Selecting ATM account:', account.iban);
    
    selectedAccount = account;
    
    // Visual feedback in Welcome Screen
    const accountItems = document.querySelectorAll('.atm-account-item');
    accountItems.forEach(item => item.classList.remove('selected'));
    
    const selectedItem = Array.from(accountItems).find(item => 
        item.innerHTML.includes(account.iban)
    );
    if (selectedItem) {
        selectedItem.classList.add('selected');
    }
    
    // Nach kurzer Verzögerung zum Main Menu
    setTimeout(() => {
        showMainMenu();
    }, 500);
    
    console.log('✅ ATM account selected:', account.iban);
}

// View Management
function showView(viewId) {
    console.log('🔄 Switching to ATM view:', viewId);
    
    // Alle ATM Views verstecken
    const views = document.querySelectorAll('.atm-view');
    views.forEach(view => view.classList.remove('active'));
    
    // Gewünschte View anzeigen
    const targetView = document.getElementById(viewId);
    if (targetView) {
        targetView.classList.add('active');
        console.log('✅ ATM view switched to:', viewId);
    } else {
        console.error('❌ ATM view not found:', viewId);
    }
}

// Spezifische Views
function showWelcomeView() {
    showView('atm-welcome-screen');
    selectedAccount = null;
    updateWelcomeAccounts();
}

function showMainMenu() {
    if (!selectedAccount) {
        console.error('❌ No account selected');
        showWelcomeView();
        return;
    }
    
    // Account Info im Main Menu aktualisieren
    const nameEl = document.getElementById('selected-account-name');
    const ibanEl = document.getElementById('selected-account-iban');
    const balanceEl = document.getElementById('selected-account-balance');
    
    if (nameEl) nameEl.textContent = selectedAccount.account_name || 'Unbenannt';
    if (ibanEl) ibanEl.textContent = selectedAccount.iban;
    if (balanceEl) balanceEl.textContent = `${formatATMNumber(selectedAccount.balance)}`;
    
    showView('atm-main-menu');
}

function showBalanceView() {
    if (!selectedAccount) {
        showWelcomeView();
        return;
    }
    
    // Balance View aktualisieren - WICHTIG: Verwende ATM-spezifische IDs
    const amountEl = document.getElementById('balance-display-amount');
    const nameEl = document.getElementById('balance-account-name');
    const ibanEl = document.getElementById('balance-account-iban');
    const atmIdEl = document.getElementById('balance-atm-id');
    
    if (amountEl) amountEl.textContent = `${formatATMNumber(selectedAccount.balance)}`;
    if (nameEl) nameEl.textContent = selectedAccount.account_name || 'Unbenannt';
    if (ibanEl) ibanEl.textContent = selectedAccount.iban;
    if (atmIdEl) atmIdEl.textContent = atmData.id || 'Unbekannt';
    
    // Balance Check loggen
    logATMBalanceCheck();
    
    showView('atm-balance-view');
}

function showWithdrawView() {
    if (!selectedAccount) {
        showWelcomeView();
        return;
    }
    
    if (selectedAccount.balance <= 0) {
        showATMError('Kein Guthaben auf diesem Konto verfügbar');
        return;
    }
    
    // Input zurücksetzen - WICHTIG: ATM-spezifische Input ID verwenden
    const amountInput = document.querySelector('#atm-withdraw-view input[type="number"]');
    if (amountInput) {
        amountInput.value = '';
        amountInput.max = Math.min(selectedAccount.balance, atmConfig.maxWithdraw);
    }
    
    showView('atm-withdraw-view');
}

function showDepositView() {
    if (!selectedAccount) {
        showWelcomeView();
        return;
    }
    
    // Input zurücksetzen - WICHTIG: ATM-spezifische Input ID verwenden
    const amountInput = document.querySelector('#atm-deposit-view input[type="number"]');
    if (amountInput) {
        amountInput.value = '';
        amountInput.max = atmConfig.maxDeposit;
    }
    
    showView('atm-deposit-view');
}

function showTransferView() {
    if (!selectedAccount) {
        showWelcomeView();
        return;
    }
    
    if (selectedAccount.balance <= 0) {
        showATMError('Kein Guthaben für Überweisungen verfügbar');
        return;
    }
    
    // Inputs zurücksetzen - WICHTIG: ATM-spezifische Input IDs verwenden
    const ibanInput = document.getElementById('transfer-iban');
    const amountInput = document.querySelector('#atm-transfer-view input[type="number"]');
    const descInput = document.getElementById('transfer-description');
    
    if (ibanInput) ibanInput.value = '';
    if (amountInput) {
        amountInput.value = '';
        amountInput.max = Math.min(selectedAccount.balance, atmConfig.maxTransfer);
    }
    if (descInput) descInput.value = 'ATM Überweisung';
    
    showView('atm-transfer-view');
}

function showProcessingView() {
    showView('atm-processing-view');
}

function showATMError(message) {
    const messageEl = document.getElementById('atm-error-message');
    if (messageEl) messageEl.textContent = message;
    showView('atm-error-view');
}

function showATMSuccess(message) {
    const messageEl = document.getElementById('atm-success-message');
    if (messageEl) messageEl.textContent = message;
    showView('atm-success-view');
}

// Quick Amount Funktionen
function setWithdrawAmount(amount) {
    const input = document.querySelector('#atm-withdraw-view input[type="number"]');
    if (input) {
        const maxAmount = Math.min(selectedAccount.balance, atmConfig.maxWithdraw, amount);
        input.value = maxAmount;
    }
}

function setDepositAmount(amount) {
    const input = document.querySelector('#atm-deposit-view input[type="number"]');
    if (input) {
        const maxAmount = Math.min(atmConfig.maxDeposit, amount);
        input.value = maxAmount;
    }
}

// Transaktionen durchführen
function performWithdraw() {
    const amountInput = document.querySelector('#atm-withdraw-view input[type="number"]');
    if (!amountInput) {
        showATMError('Input-Element nicht gefunden');
        return;
    }
    
    const amount = parseInt(amountInput.value);
    
    if (!amount || amount <= 0) {
        showATMError('Bitte gültigen Betrag eingeben');
        return;
    }
    
    if (amount < atmConfig.minWithdraw || amount > atmConfig.maxWithdraw) {
        showATMError(`Betrag muss zwischen ${atmConfig.minWithdraw} und ${formatATMNumber(atmConfig.maxWithdraw)} liegen`);
        return;
    }
    
    if (amount > selectedAccount.balance) {
        showATMError('Nicht genug Guthaben verfügbar');
        return;
    }
    
    // Processing anzeigen
    showProcessingView();
    
    // Server Request
    fetch(`https://${ATM_RESOURCE_NAME}/atmWithdraw`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
            iban: selectedAccount.iban,
            amount: amount,
            atmId: atmData.id
        })
    }).then(() => {
        console.log('✅ ATM withdraw request sent');
        showATMSuccess(`${formatATMNumber(amount)} erfolgreich abgehoben`);
        
        // Account Balance aktualisieren
        selectedAccount.balance -= amount;
        
    }).catch(err => {
        console.error('❌ ATM withdraw error:', err);
        showATMError('Fehler bei der Auszahlung');
    });
}

function performDeposit() {
    const amountInput = document.querySelector('#atm-deposit-view input[type="number"]');
    if (!amountInput) {
        showATMError('Input-Element nicht gefunden');
        return;
    }
    
    const amount = parseInt(amountInput.value);
    
    if (!amount || amount <= 0) {
        showATMError('Bitte gültigen Betrag eingeben');
        return;
    }
    
    if (amount < atmConfig.minDeposit || amount > atmConfig.maxDeposit) {
        showATMError(`Betrag muss zwischen ${atmConfig.minDeposit} und ${formatATMNumber(atmConfig.maxDeposit)} liegen`);
        return;
    }
    
    // Processing anzeigen
    showProcessingView();
    
    // Server Request
    fetch(`https://${ATM_RESOURCE_NAME}/atmDeposit`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
            iban: selectedAccount.iban,
            amount: amount,
            atmId: atmData.id
        })
    }).then(() => {
        console.log('✅ ATM deposit request sent');
        showATMSuccess(`${formatATMNumber(amount)} erfolgreich eingezahlt`);
        
        // Account Balance aktualisieren
        selectedAccount.balance += amount;
        
    }).catch(err => {
        console.error('❌ ATM deposit error:', err);
        showATMError('Fehler bei der Einzahlung');
    });
}

function performTransfer() {
    const ibanInput = document.getElementById('transfer-iban');
    const amountInput = document.querySelector('#atm-transfer-view input[type="number"]');
    const descInput = document.getElementById('transfer-description');
    
    if (!ibanInput || !amountInput) {
        showATMError('UI-Elemente nicht gefunden');
        return;
    }
    
    const toIban = ibanInput.value.toUpperCase().trim();
    const amount = parseInt(amountInput.value);
    const description = descInput ? descInput.value.trim() || 'ATM Überweisung' : 'ATM Überweisung';
    
    if (!toIban || !amount || amount <= 0) {
        showATMError('Bitte alle Felder korrekt ausfüllen');
        return;
    }
    
    if (toIban === selectedAccount.iban) {
        showATMError('Kann nicht an dasselbe Konto überweisen');
        return;
    }
    
    if (amount > Math.min(selectedAccount.balance, atmConfig.maxTransfer)) {
        showATMError(`Maximaler Überweisungsbetrag: ${formatATMNumber(Math.min(selectedAccount.balance, atmConfig.maxTransfer))}`);
        return;
    }
    
    // IBAN Format validieren
    if (!/^LS\d{6}$/.test(toIban)) {
        showATMError('Ungültiges IBAN Format (LSXXXXXX)');
        return;
    }
    
    // Processing anzeigen
    showProcessingView();
    
    // Server Request
    fetch(`https://${ATM_RESOURCE_NAME}/atmTransfer`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
            fromIban: selectedAccount.iban,
            toIban: toIban,
            amount: amount,
            description: description,
            atmId: atmData.id
        })
    }).then(() => {
        console.log('✅ ATM transfer request sent');
        showATMSuccess(`${formatATMNumber(amount)} erfolgreich an ${toIban} überwiesen`);
        
        // Account Balance aktualisieren
        selectedAccount.balance -= amount;
        
    }).catch(err => {
        console.error('❌ ATM transfer error:', err);
        showATMError('Fehler bei der Überweisung');
    });
}

// Balance Check loggen
function logATMBalanceCheck() {
    if (!selectedAccount || !atmData.id) return;
    
    fetch(`https://${ATM_RESOURCE_NAME}/atmBalanceCheck`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
            iban: selectedAccount.iban,
            atmId: atmData.id
        })
    }).catch(err => {
        console.warn('⚠️ ATM balance check log failed:', err);
    });
}

// ATM Accounts aktualisieren
function updateATMAccounts(accounts) {
    if (accounts) {
        atmAccounts = accounts;
        
        // Wenn ein Account ausgewählt war, aktualisiere ihn
        if (selectedAccount) {
            const updatedAccount = atmAccounts.find(acc => acc.iban === selectedAccount.iban);
            if (updatedAccount) {
                selectedAccount = updatedAccount;
                
                // UI aktualisieren falls im Main Menu
                const currentView = document.querySelector('.atm-view.active');
                if (currentView && currentView.id === 'atm-main-menu') {
                    showMainMenu();
                }
            }
        }
        
        updateWelcomeAccounts();
        console.log('✅ ATM accounts updated');
    }
}

// ATM schließen
function closeATM() {
    console.log('❌ Closing ATM system');
    
    const atmApp = document.getElementById('atm-app');
    if (atmApp) {
        atmApp.classList.remove('active');
        
        // Nach Animation verstecken
        setTimeout(() => {
            atmApp.style.display = 'none';
        }, 400);
    }
    
    // Reset Variablen
    selectedAccount = null;
    atmAccounts = [];
    atmData = {
        id: null,
        status: 'active',
        coordinates: null
    };
    
    // Server benachrichtigen
    fetch(`https://${ATM_RESOURCE_NAME}/closeATM`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' }
    }).then(() => {
        console.log('✅ ATM close request sent');
    }).catch(err => {
        console.error('❌ ATM close error:', err);
    });
    
    console.log('✅ ATM system closed');
}

// ATM Notifications
function showATMNotification(message, type = 'info', duration = 4000) {
    console.log('🔔 ATM Notification:', message, type);
    
    const container = document.getElementById('atm-notifications');
    if (!container) {
        console.warn('❌ ATM notification container not found');
        return;
    }
    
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
    
    // Auto-remove nach Duration
    setTimeout(() => {
        if (notification.parentNode) {
            notification.style.animation = 'notificationSlideOut 0.4s ease-in';
            setTimeout(() => {
                if (notification.parentNode) {
                    notification.remove();
                }
            }, 400);
        }
    }, duration);
}

// Helper Functions
function formatATMNumber(num) {
    if (typeof num !== 'number') {
        num = parseFloat(num) || 0;
    }
    return new Intl.NumberFormat('en-US', {
        minimumFractionDigits: 0,
        maximumFractionDigits: 0
    }).format(num);
}

// Initialize when DOM is ready
document.addEventListener('DOMContentLoaded', function() {
    console.log('✅ DarkRoses ATM System ready (Combined UI)');
    console.log('🔧 Resource Name:', ATM_RESOURCE_NAME);
    
    // ATM App verstecken beim Laden
    const atmApp = document.getElementById('atm-app');
    if (atmApp) {
        atmApp.style.display = 'none';
        atmApp.classList.remove('active');
    }
});

console.log('✅ DarkRoses ATM JavaScript loaded successfully (Combined UI)');