// Bank System JavaScript

// Sparbuch System JavaScript Erweiterung
class SavingsManager {
    constructor(bankUI) {
        this.bankUI = bankUI;
        this.savings = [];
        this.selectedSavings = null;
        this.init();
    }
    
    init() {
        this.bindSavingsEvents();
    }
    
    bindSavingsEvents() {
        // Sparbuch erstellen Button
        document.getElementById('create-savings-btn').addEventListener('click', () => {
            this.showCreateSavingsForm();
        });
        
        // Sparbuch Formular schließen
        document.getElementById('close-savings-form').addEventListener('click', () => {
            this.hideCreateSavingsForm();
        });
        
        // Sparbuch erstellen Form
        document.getElementById('savings-creation-form').addEventListener('submit', (e) => {
            e.preventDefault();
            this.createSavings();
        });
        
        // Betrag eingabe für Kalkulation
        document.getElementById('savings-amount').addEventListener('input', (e) => {
            this.updateSavingsCalculation();
        });
        
        // Konto Auswahl für Kalkulation
        document.getElementById('savings-account-select').addEventListener('change', () => {
            this.updateSavingsCalculation();
        });
        
        // Modal schließen
        document.getElementById('close-savings-modal').addEventListener('click', () => {
            this.hideSavingsModal();
        });
        
        // Sparbuch auflösen
        document.getElementById('withdraw-savings-btn').addEventListener('click', () => {
            this.withdrawSavings();
        });
        
        // Modal außerhalb klicken
        document.getElementById('savings-detail-modal').addEventListener('click', (e) => {
            if (e.target.id === 'savings-detail-modal') {
                this.hideSavingsModal();
            }
        });
    }
    
    // Sparbuch Erstellungsformular anzeigen
    showCreateSavingsForm() {
        this.populateAccountSelect();
        const form = document.getElementById('create-savings-form');
        form.classList.remove('hidden');
        form.classList.add('fade-in');
        
        // Form zurücksetzen
        document.getElementById('savings-creation-form').reset();
        this.updateSavingsCalculation();
    }
    
    // Sparbuch Erstellungsformular verstecken
    hideCreateSavingsForm() {
        const form = document.getElementById('create-savings-form');
        form.classList.add('hidden');
        form.classList.remove('fade-in');
    }
    
    // Konto-Auswahl füllen
    populateAccountSelect() {
        const select = document.getElementById('savings-account-select');
        select.innerHTML = '<option value="">Konto auswählen...</option>';
        
        this.bankUI.accounts.forEach(account => {
            const option = document.createElement('option');
            option.value = account.iban;
            option.textContent = `${account.account_name} (${this.bankUI.formatNumber(account.balance)}) - ${account.iban}`;
            select.appendChild(option);
        });
    }
    
    // Sparbuch Kalkulation aktualisieren
    updateSavingsCalculation() {
        const amount = parseFloat(document.getElementById('savings-amount').value) || 0;
        const interestRate = 0.01; // 1.00%
        
        const interestAmount = amount * interestRate;
        const totalAmount = amount + interestAmount;
        
        // Fälligkeitsdatum berechnen (30 Tage)
        const maturityDate = new Date();
        maturityDate.setDate(maturityDate.getDate() + 30);
        
        document.getElementById('calc-initial').textContent = this.bankUI.formatNumber(amount);
        document.getElementById('calc-interest').textContent = this.bankUI.formatNumber(interestAmount);
        document.getElementById('calc-total').textContent = this.bankUI.formatNumber(totalAmount);
        document.getElementById('calc-maturity').textContent = maturityDate.toLocaleDateString('de-DE');
    }
    
    // Sparbuch erstellen
    createSavings() {
        const accountIban = document.getElementById('savings-account-select').value;
        const savingsName = document.getElementById('savings-name').value.trim();
        const amount = parseInt(document.getElementById('savings-amount').value);
        
        if (!accountIban) {
            this.bankUI.showNotification('Bitte wählen Sie ein Konto aus', 'error');
            return;
        }
        
        if (!savingsName) {
            this.bankUI.showNotification('Bitte geben Sie einen Namen ein', 'error');
            return;
        }
        
        if (!amount || amount < 100) {
            this.bankUI.showNotification('Mindestbetrag: $100', 'error');
            return;
        }
        
        if (amount > 50000) {
            this.bankUI.showNotification('Maximalbetrag: $50.000', 'error');
            return;
        }
        
        this.bankUI.showLoading(true);
        
        fetch(`https://DarkRoses_Bank/createSavings`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                accountIban: accountIban,
                savingsName: savingsName,
                amount: amount
            })
        }).catch(error => {
            console.error('[BANK SAVINGS] Fetch Error:', error);
            this.bankUI.showLoading(false);
            this.bankUI.showNotification('Verbindungsfehler', 'error');
        });
    }
    
    // Sparbücher rendern
    renderSavings() {
        const savingsList = document.getElementById('savings-list');
        savingsList.innerHTML = '';
        
        if (this.savings.length === 0) {
            savingsList.innerHTML = `
                <div class="no-savings">
                    <i class="fas fa-piggy-bank"></i>
                    <p>Noch keine Sparbücher vorhanden</p>
                    <p>Erstellen Sie Ihr erstes Sparbuch und profitieren Sie von Zinsen!</p>
                </div>
            `;
            return;
        }
        
        this.savings.forEach(saving => {
            const savingsCard = this.createSavingsCard(saving);
            savingsList.appendChild(savingsCard);
        });
        
        this.updateTotalSavings();
    }
    
    // Sparbuch Karte erstellen
    createSavingsCard(saving) {
        const card = document.createElement('div');
        card.className = `savings-card ${saving.is_ready_for_withdrawal ? 'matured' : ''}`;
        card.addEventListener('click', () => this.showSavingsDetails(saving));
        
        const daysRemaining = Math.max(0, saving.days_remaining || 0);
        const progressPercent = Math.min(100, ((30 - daysRemaining) / 30) * 100);
        
        const statusText = saving.is_ready_for_withdrawal ? 'FÄLLIG' : 'GESPERRT';
        const statusClass = saving.is_ready_for_withdrawal ? 'ready' : 'locked';
        
        const potentialEarnings = saving.is_ready_for_withdrawal ? 
            (saving.total_amount_with_interest || saving.current_amount) : 
            saving.current_amount;
        
        card.innerHTML = `
            <div class="savings-info-header">
                <div>
                    <h3>${saving.savings_name}</h3>
                    <div class="savings-status ${statusClass}">${statusText}</div>
                </div>
            </div>
            
            <div class="savings-details">
                <div class="savings-detail">
                    <span class="label">Eingezahlt</span>
                    <span class="value">${this.bankUI.formatNumber(saving.initial_amount)}</span>
                </div>
                <div class="savings-detail">
                    <span class="label">Auszahlung</span>
                    <span class="value interest">${this.bankUI.formatNumber(potentialEarnings)}</span>
                </div>
            </div>
            
            <div class="savings-progress">
                <div class="progress-bar-container">
                    <div class="progress-bar ${saving.is_ready_for_withdrawal ? 'matured' : ''}" 
                         style="width: ${progressPercent}%"></div>
                </div>
                <div class="progress-text">
                    <span>Tag ${30 - daysRemaining} von 30</span>
                    <span>${progressPercent.toFixed(1)}%</span>
                </div>
            </div>
            
            <div class="maturity-info ${saving.is_ready_for_withdrawal ? 'ready' : ''}">
                ${saving.is_ready_for_withdrawal ? 
                    'Bereit zur Auszahlung!' : 
                    `Noch ${daysRemaining} Tag${daysRemaining !== 1 ? 'e' : ''}`}
            </div>
        `;
        
        return card;
    }
    
    // Sparbuch Details anzeigen
    showSavingsDetails(saving) {
        this.selectedSavings = saving;
        const modal = document.getElementById('savings-detail-modal');
        
        // Details füllen
        document.getElementById('savings-detail-title').textContent = saving.savings_name;
        document.getElementById('detail-savings-name').textContent = saving.savings_name;
        document.getElementById('detail-initial-amount').textContent = this.bankUI.formatNumber(saving.initial_amount);
        document.getElementById('detail-current-amount').textContent = this.bankUI.formatNumber(saving.current_amount);
        document.getElementById('detail-interest-rate').textContent = '0,12%';
        document.getElementById('detail-created-date').textContent = saving.created_at_formatted;
        document.getElementById('detail-maturity-date').textContent = saving.maturity_date_formatted;
        
        const statusText = saving.is_ready_for_withdrawal ? 'Fällig - Bereit zur Auszahlung' : 'Aktiv - Gesperrt bis Fälligkeit';
        document.getElementById('detail-status').textContent = statusText;
        
        const daysRemaining = Math.max(0, saving.days_remaining || 0);
        document.getElementById('detail-days-remaining').textContent = 
            saving.is_ready_for_withdrawal ? '0 (Fällig)' : daysRemaining.toString();
        
        // Zinsvorschau und Warnung
        const interestPreview = document.getElementById('interest-preview');
        const earlyWarning = document.getElementById('early-withdrawal-warning');
        const withdrawBtn = document.getElementById('withdraw-savings-btn');
        const withdrawBtnText = document.getElementById('withdraw-btn-text');
        
        if (saving.is_ready_for_withdrawal) {
            // FÄLLIGES SPARBUCH: Zinsen anzeigen
            interestPreview.classList.remove('hidden');
            earlyWarning.classList.add('hidden');
            
            const interestAmount = (saving.total_amount_with_interest || saving.current_amount) - saving.initial_amount;
            document.getElementById('preview-interest').textContent = this.bankUI.formatNumber(Math.max(0, interestAmount));
            document.getElementById('preview-total').textContent = 
                this.bankUI.formatNumber(saving.total_amount_with_interest || saving.current_amount);
            
            withdrawBtnText.textContent = 'Mit Zinsen auszahlen';
            withdrawBtn.className = 'btn btn-primary';
        } else {
            // VORZEITIGE AUFLÖSUNG: Warnung und nur Ursprungsbetrag anzeigen
            interestPreview.classList.remove('hidden');
            earlyWarning.classList.remove('hidden');
            
            // Zeige nur den ursprünglichen Betrag (keine Zinsen)
            document.getElementById('preview-interest').textContent = this.bankUI.formatNumber(0);
            document.getElementById('preview-total').textContent = this.bankUI.formatNumber(saving.initial_amount);
            
            // Warnung anpassen
            const warningText = earlyWarning.querySelector('p');
            warningText.textContent = `Vorzeitige Auflösung: Sie erhalten nur ${this.bankUI.formatNumber(saving.initial_amount)} (keine Zinsen)!`;
            
            withdrawBtnText.textContent = 'Vorzeitig auflösen';
            withdrawBtn.className = 'btn btn-secondary';
        }
        
        modal.classList.remove('hidden');
        modal.classList.add('fade-in');
    }
    
    // Sparbuch Modal verstecken
    hideSavingsModal() {
        const modal = document.getElementById('savings-detail-modal');
        modal.classList.add('hidden');
        modal.classList.remove('fade-in');
        this.selectedSavings = null;
    }
    
    // Sparbuch auflösen
    withdrawSavings() {
        if (!this.selectedSavings) return;
        
        // WICHTIG: Speichere die Daten BEVOR das Modal geschlossen wird
        const savingsToWithdraw = {
            id: this.selectedSavings.id,
            name: this.selectedSavings.savings_name,
            isReady: this.selectedSavings.is_ready_for_withdrawal
        };
        
        const isEarly = !savingsToWithdraw.isReady;
        
        let title, message, confirmText, type, buttonType;
        
        if (isEarly) {
            title = 'Sparbuch vorzeitig auflösen?';
            message = 'Möchten Sie das Sparbuch vorzeitig auflösen? Sie erhalten keine Zinsen!';
            confirmText = 'Vorzeitig auflösen';
            type = 'warning';
            buttonType = 'warning';
        } else {
            title = 'Sparbuch mit Zinsen auflösen?';
            message = `Möchten Sie das Sparbuch "${savingsToWithdraw.name}" mit Zinsen auflösen?`;
            confirmText = 'Mit Zinsen auflösen';
            type = 'success';
            buttonType = 'primary';
        }
        
        // Custom Modal anzeigen
        confirmModal.show({
            title: title,
            message: message,
            confirmText: confirmText,
            cancelText: 'Abbrechen',
            type: type,
            confirmButtonType: buttonType
        }).then(confirmed => {
            if (!confirmed) {
                console.log('[BANK SAVINGS] Benutzer hat abgebrochen');
                return;
            }
            
            console.log('[BANK SAVINGS] Starte Auflösung für Sparbuch ID:', savingsToWithdraw.id);
            
            this.bankUI.showLoading(true);
            this.hideSavingsModal();
            
            fetch(`https://DarkRoses_Bank/withdrawSavings`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({
                    savingsId: savingsToWithdraw.id
                })
            }).then(response => {
                console.log('[BANK SAVINGS] Fetch Response erhalten');
            }).catch(error => {
                console.error('[BANK SAVINGS] Withdraw Error:', error);
                this.bankUI.showLoading(false);
                this.bankUI.showNotification('Verbindungsfehler', 'error');
            });
        }).catch(error => {
            console.error('[BANK SAVINGS] Confirm Error:', error);
        });
    }
    
    // Gesamtsparvolumen aktualisieren
    updateTotalSavings() {
        const total = this.savings.reduce((sum, saving) => {
            return sum + (saving.total_amount_with_interest || saving.current_amount);
        }, 0);
        
        document.getElementById('total-savings').textContent = this.bankUI.formatNumber(total);
    }
    
    // Sparbücher aktualisieren
    updateSavings(savings) {
        this.savings = savings;
        this.renderSavings();
    }
    
    // Sparbuch erstellt Handler
    handleSavingsCreated(data) {
        this.bankUI.showLoading(false);
        
        if (data.success) {
            this.bankUI.showNotification('Sparbuch erfolgreich erstellt!', 'success');
            this.hideCreateSavingsForm();
            
            // Konten und Sparbücher neu laden
            fetch(`https://DarkRoses_Bank/requestAccounts`, { method: 'POST' });
            fetch(`https://DarkRoses_Bank/requestSavings`, { method: 'POST' });
        } else {
            this.bankUI.showNotification(data.message, 'error');
        }
    }
    
    // Sparbuch aufgelöst Handler
    handleSavingsWithdrawn(data) {
        this.bankUI.showLoading(false);
        
        if (data.success) {
            const savingsData = data.savingsData;
            let message = `${this.bankUI.formatNumber(savingsData.finalAmount)} erfolgreich ausgezahlt`;
            
            if (savingsData.wasMatured && savingsData.interestEarned > 0) {
                message += ` (inkl. ${this.bankUI.formatNumber(savingsData.interestEarned)} Zinsen)`;
            }
            
            this.bankUI.showNotification(message, 'success');
            
            // Konten und Sparbücher neu laden
            fetch(`https://DarkRoses_Bank/requestAccounts`, { method: 'POST' });
            fetch(`https://DarkRoses_Bank/requestSavings`, { method: 'POST' });
        } else {
            this.bankUI.showNotification(data.message, 'error');
        }
    }
}

class BankUI {
    constructor() {
        this.isOpen = false;
        this.accounts = [];
        this.selectedAccount = null;
        this.currentTransactionType = null;
        
        // Sparbuch Manager initialisieren
        this.savingsManager = new SavingsManager(this);
        
        this.init();
    }
    
    init() {
        this.bindEvents();
        this.hideUI();
    }
    
    bindEvents() {
        // Close buttons
        document.getElementById('close-btn').addEventListener('click', () => {
            this.closeBank();
        });
        
        document.getElementById('close-panel').addEventListener('click', () => {
            this.hideTransactionPanel();
        });
        
        // Navigation
        document.querySelectorAll('.nav-btn').forEach(btn => {
            btn.addEventListener('click', (e) => {
                this.switchTab(e.target.dataset.tab);
            });
        });
        
        // Create account form
        document.getElementById('create-account-form').addEventListener('submit', (e) => {
            e.preventDefault();
            this.createAccount();
        });
        
        // Transaction buttons
        document.getElementById('deposit-btn').addEventListener('click', () => {
            this.showTransactionForm('deposit');
        });
        
        document.getElementById('withdraw-btn').addEventListener('click', () => {
            this.showTransactionForm('withdraw');
        });
        
        // Transaction form
        document.getElementById('confirm-transaction').addEventListener('click', () => {
            this.confirmTransaction();
        });
        
        document.getElementById('cancel-transaction').addEventListener('click', () => {
            this.hideTransactionForm();
        });
        
        // Account select for transactions
        document.getElementById('account-select').addEventListener('change', (e) => {
            this.loadTransactionHistory(e.target.value);
        });
        
        // ESC key to close
        document.addEventListener('keydown', (e) => {
            if (e.key === 'Escape' && this.isOpen) {
                this.closeBank();
            }
        });
        
        // Amount input validation
        document.getElementById('amount-input').addEventListener('input', (e) => {
            let value = e.target.value;
            // Only allow positive integers
            value = value.replace(/[^0-9]/g, '');
            if (value && parseInt(value) < 1) {
                value = '1';
            }
            e.target.value = value;
        });
    }
    
    // NUI Message Handler
    handleMessage(data) {
        switch(data.type) {
            case 'openBank':
                this.openBank(data.playerName, data.bankName);
                break;
            case 'closeBank':
                this.hideUI();
                break;
            case 'updateAccounts':
                this.updateAccounts(data.accounts);
                break;
            case 'updateSavings':
                this.savingsManager.updateSavings(data.savings);
                break;
            case 'savingsCreated':
                this.savingsManager.handleSavingsCreated(data);
                break;
            case 'savingsWithdrawn':
                this.savingsManager.handleSavingsWithdrawn(data);
                break;
            case 'savingsInfo':
                // Für zukünftige Erweiterungen
                break;
            case 'accountCreated':
                this.handleAccountCreated(data);
                break;
            case 'transactionResult':
                this.handleTransactionResult(data);
                break;
            case 'accountInfo':
                this.updateAccountInfo(data.accountInfo);
                break;
            case 'transactionHistory':
                this.updateTransactionHistory(data.transactions);
                break;
        }
    }
    
    openBank(playerName, bankName) {
        this.isOpen = true;
        document.getElementById('player-name').textContent = playerName;
        document.querySelector('.bank-logo h1').textContent = bankName;
        this.showUI();
        this.switchTab('accounts');
    }
    
    closeBank() {
        this.isOpen = false;
        this.hideUI();
        this.hideTransactionPanel();
        
        // Notify NUI
        fetch(`https://DarkRoses_Bank/closeBank`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({})
        });
    }
    
    showUI() {
        const container = document.getElementById('bank-container');
        container.classList.remove('hidden');
        container.classList.add('fade-in');
    }
    
    hideUI() {
        const container = document.getElementById('bank-container');
        container.classList.add('hidden');
        container.classList.remove('fade-in');
    }
    
    switchTab(tabName) {
        // Update navigation
        document.querySelectorAll('.nav-btn').forEach(btn => {
            btn.classList.remove('active');
        });
        document.querySelector(`[data-tab="${tabName}"]`).classList.add('active');
        
        // Update content
        document.querySelectorAll('.tab-content').forEach(tab => {
            tab.classList.remove('active');
        });
        document.getElementById(`${tabName}-tab`).classList.add('active');
        
        // Load specific data
        if (tabName === 'transactions') {
            this.populateAccountSelect();
        }
        
        // Sparbücher laden wenn Sparbuch-Tab ausgewählt
        if (tabName === 'savings') {
            fetch(`https://DarkRoses_Bank/requestSavings`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({})
            });
        }
    }
    
    updateAccounts(accounts) {
        this.accounts = accounts;
        this.renderAccounts();
        this.updateTotalBalance();
        this.updateCreationCost();
    }
    
    renderAccounts() {
        const accountsList = document.getElementById('accounts-list');
        accountsList.innerHTML = '';
        
        if (this.accounts.length === 0) {
            accountsList.innerHTML = `
                <div class="no-accounts">
                    <i class="fas fa-university"></i>
                    <p>Noch keine Konten vorhanden</p>
                    <p>Erstellen Sie Ihr erstes Konto kostenlos!</p>
                </div>
            `;
            return;
        }
        
        this.accounts.forEach(account => {
            const accountCard = this.createAccountCard(account);
            accountsList.appendChild(accountCard);
        });
    }
    
    createAccountCard(account) {
        const card = document.createElement('div');
        card.className = 'account-card';
        card.addEventListener('click', () => this.selectAccount(account));
        
        const weeklyFee = account.account_type === 'standard' ? 10 : 15;
        const balance = parseFloat(account.balance) || 0;
        
        card.innerHTML = `
            <div class="account-info">
                <h3>${account.account_name}</h3>
                <div class="account-iban">IBAN: ${account.iban}</div>
                <div class="account-balance">${this.formatNumber(balance)}</div>
                <span class="account-type ${account.account_type}">${account.account_type}</span>
            </div>
        `;
        
        return card;
    }
    
    selectAccount(account) {
        this.selectedAccount = account;
        this.showTransactionPanel(account);
    }
    
    showTransactionPanel(account) {
        const panel = document.getElementById('transaction-panel');
        const weeklyFee = account.account_type === 'standard' ? 10 : 15;
        
        document.getElementById('selected-account-name').textContent = account.account_name;
        document.getElementById('selected-iban').textContent = account.iban;
        document.getElementById('selected-balance').textContent = `${this.formatNumber(account.balance)}`;
        document.getElementById('selected-fee').textContent = `${weeklyFee}`;
        
        panel.classList.remove('hidden');
        panel.classList.add('fade-in');
    }
    
    hideTransactionPanel() {
        const panel = document.getElementById('transaction-panel');
        panel.classList.add('hidden');
        panel.classList.remove('fade-in');
        this.hideTransactionForm();
        this.selectedAccount = null;
    }
    
    showTransactionForm(type) {
        this.currentTransactionType = type;
        const form = document.getElementById('transaction-form');
        const title = document.getElementById('form-title');
        
        title.textContent = type === 'deposit' ? 'Geld einzahlen' : 'Geld abheben';
        document.getElementById('amount-input').value = '';
        document.getElementById('amount-input').focus();
        
        form.classList.remove('hidden');
        form.classList.add('fade-in');
    }
    
    hideTransactionForm() {
        const form = document.getElementById('transaction-form');
        form.classList.add('hidden');
        form.classList.remove('fade-in');
        this.currentTransactionType = null;
    }
    
    confirmTransaction() {
        const amount = parseInt(document.getElementById('amount-input').value);
        
        if (!amount || amount < 1) {
            this.showNotification('Bitte geben Sie einen gültigen Betrag ein', 'error');
            return;
        }
        
        if (!this.selectedAccount) {
            this.showNotification('Kein Konto ausgewählt', 'error');
            return;
        }
        
        this.showLoading(true);
        
        fetch(`https://DarkRoses_Bank/${this.currentTransactionType}Money`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                iban: this.selectedAccount.iban,
                amount: amount
            })
        });
        
        this.hideTransactionForm();
    }
    
    createAccount() {
        const accountName = document.getElementById('account-name').value.trim();
        
        if (!accountName) {
            this.showNotification('Bitte geben Sie einen Kontonamen ein', 'error');
            return;
        }
        
        if (accountName.length < 3) {
            this.showNotification('Kontoname muss mindestens 3 Zeichen lang sein', 'error');
            return;
        }
        
        this.showLoading(true);
        
        console.log('[BANK] Sende createAccount Request...'); // Debug
        
        fetch(`https://DarkRoses_Bank/createAccount`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                accountName: accountName
            })
        }).then(response => {
            console.log('[BANK] Fetch Response:', response); // Debug
        }).catch(error => {
            console.error('[BANK] Fetch Error:', error); // Debug
            this.showLoading(false);
            this.showNotification('Verbindungsfehler', 'error');
        });
    }
    
    handleAccountCreated(data) {
        this.showLoading(false);
        
        if (data.success) {
            this.showNotification('Konto erfolgreich erstellt!', 'success');
            document.getElementById('account-name').value = '';
            this.switchTab('accounts');
        } else {
            this.showNotification(data.message, 'error');
        }
    }
    
    handleTransactionResult(data) {
        this.showLoading(false);
        
        if (data.success) {
            this.showNotification(
                `${data.transactionType === 'deposit' ? 'Einzahlung' : 'Abhebung'} erfolgreich!`, 
                'success'
            );
            
            // Update selected account balance
            if (this.selectedAccount) {
                this.selectedAccount.balance = data.newBalance;
                document.getElementById('selected-balance').textContent = `${this.formatNumber(data.newBalance)}`;
            }
        } else {
            this.showNotification(data.message, 'error');
        }
    }
    
    updateTotalBalance() {
        const total = this.accounts.reduce((sum, account) => sum + account.balance, 0);
        document.getElementById('total-balance').textContent = `${this.formatNumber(total)}`;
    }
    
    updateCreationCost() {
        const costDisplay = document.getElementById('creation-cost');
        const isFirstAccount = this.accounts.length === 0;
        const cost = isFirstAccount ? 0 : 500;
        
        costDisplay.querySelector('.amount').textContent = `${cost}`;
        costDisplay.style.borderColor = isFirstAccount ? 'rgba(0, 255, 136, 0.3)' : 'rgba(255, 215, 0, 0.3)';
        costDisplay.style.backgroundColor = isFirstAccount ? 'rgba(0, 255, 136, 0.1)' : 'rgba(255, 215, 0, 0.1)';
    }
    
    populateAccountSelect() {
        const select = document.getElementById('account-select');
        select.innerHTML = '<option value="">Konto auswählen...</option>';
        
        this.accounts.forEach(account => {
            const option = document.createElement('option');
            option.value = account.iban;
            option.textContent = `${account.account_name} (${account.iban})`;
            select.appendChild(option);
        });
    }
    
    loadTransactionHistory(iban) {
        if (!iban) {
            this.clearTransactionHistory();
            return;
        }
        
        fetch(`https://DarkRoses_Bank/getTransactionHistory`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                iban: iban,
                limit: 50
            })
        });
    }
    
    updateTransactionHistory(transactions) {
        const transactionsList = document.getElementById('transactions-list');
        transactionsList.innerHTML = '';
        
        if (transactions.length === 0) {
            transactionsList.innerHTML = `
                <div class="no-transactions">
                    <i class="fas fa-receipt"></i>
                    <p>Keine Transaktionen vorhanden</p>
                </div>
            `;
            return;
        }
        
        transactions.forEach(transaction => {
            const transactionItem = this.createTransactionItem(transaction);
            transactionsList.appendChild(transactionItem);
        });
    }
    
    createTransactionItem(transaction) {
        const item = document.createElement('div');
        item.className = 'transaction-item';
        
        const isIncoming = transaction.to_iban && !transaction.from_iban || 
                          (transaction.to_iban === this.getSelectedAccountIban());
        const isOutgoing = transaction.from_iban && !transaction.to_iban || 
                          (transaction.from_iban === this.getSelectedAccountIban() && transaction.to_iban);
        
        let typeText = '';
        let amountClass = '';
        let amountPrefix = '';
        
        switch(transaction.transaction_type) {
            case 'deposit':
                typeText = 'Einzahlung';
                amountClass = 'incoming';
                amountPrefix = '+';
                break;
            case 'withdraw':
                typeText = 'Abhebung';
                amountClass = 'outgoing';
                amountPrefix = '-';
                break;
            case 'transfer':
                if (isIncoming) {
                    typeText = 'Überweisung erhalten';
                    amountClass = 'incoming';
                    amountPrefix = '+';
                } else {
                    typeText = 'Überweisung gesendet';
                    amountClass = 'outgoing';
                    amountPrefix = '-';
                }
                break;
            case 'fee':
                typeText = 'Gebühr';
                amountClass = 'outgoing';
                amountPrefix = '-';
                break;
            case 'interest':
                typeText = 'Zinsen';
                amountClass = 'incoming';
                amountPrefix = '+';
                break;
        }
        
        const date = new Date(transaction.created_at).toLocaleString('de-DE', {
            day: '2-digit',
            month: '2-digit',
            year: 'numeric',
            hour: '2-digit',
            minute: '2-digit'
        });
        
        item.innerHTML = `
            <div class="transaction-info">
                <h4>${typeText}</h4>
                <p>${transaction.description || 'Keine Beschreibung'}</p>
            </div>
            <div class="transaction-amount ${amountClass}">
                <div class="amount">${amountPrefix}${this.formatNumber(transaction.amount)}</div>
                <div class="date">${date}</div>
            </div>
        `;
        
        return item;
    }
    
    getSelectedAccountIban() {
        const select = document.getElementById('account-select');
        return select.value;
    }
    
    clearTransactionHistory() {
        const transactionsList = document.getElementById('transactions-list');
        transactionsList.innerHTML = `
            <div class="no-transactions">
                <i class="fas fa-receipt"></i>
                <p>Wählen Sie ein Konto aus, um Transaktionen anzuzeigen</p>
            </div>
        `;
    }
    
    showLoading(show) {
        const overlay = document.getElementById('loading-overlay');
        if (show) {
            overlay.classList.remove('hidden');
        } else {
            overlay.classList.add('hidden');
        }
    }
    
    showNotification(message, type = 'info') {
        const container = document.getElementById('notification-container');
        const notification = document.createElement('div');
        notification.className = `notification ${type}`;
        
        notification.innerHTML = `
            <div class="notification-content">
                <i class="fas ${this.getNotificationIcon(type)}"></i>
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
                container.removeChild(notification);
            }, 400);
        }, 5000);
    }
    
    getNotificationIcon(type) {
        switch(type) {
            case 'success': return 'fa-check-circle';
            case 'error': return 'fa-exclamation-circle';
            case 'warning': return 'fa-exclamation-triangle';
            default: return 'fa-info-circle';
        }
    }
    
    formatNumber(number) {
        // Sicherstellen dass es eine gültige Zahl ist
        const num = parseFloat(number);
        if (isNaN(num)) {
            console.error('[BANK] formatNumber received NaN:', number);
            return '0';
        }
        return new Intl.NumberFormat('de-DE').format(num);
    }
}

// Initialize Bank UI
const bankUI = new BankUI();

// NUI Message Listener
window.addEventListener('message', function(event) {
    console.log('[BANK] Received message:', event.data); // Debug
    bankUI.handleMessage(event.data);
});

class ConfirmModal {
    constructor() {
        this.modal = null;
        this.resolveCallback = null;
        this.init();
    }
    
    init() {
        this.modal = document.getElementById('custom-confirm-modal');
        this.bindEvents();
    }
    
    bindEvents() {
        // Overlay klicken zum Schließen
        this.modal.querySelector('.confirm-modal-overlay').addEventListener('click', () => {
            this.close(false);
        });
        
        // Abbrechen Button
        document.getElementById('confirm-modal-cancel').addEventListener('click', () => {
            this.close(false);
        });
        
        // Bestätigen Button
        document.getElementById('confirm-modal-confirm').addEventListener('click', () => {
            this.close(true);
        });
        
        // ESC Taste
        document.addEventListener('keydown', (e) => {
            if (e.key === 'Escape' && !this.modal.classList.contains('hidden')) {
                this.close(false);
            }
        });
    }
    
    show(options = {}) {
        return new Promise((resolve) => {
            this.resolveCallback = resolve;
            
            // Standard-Optionen
            const config = {
                title: options.title || 'Bestätigung erforderlich',
                message: options.message || 'Sind Sie sicher?',
                confirmText: options.confirmText || 'Bestätigen',
                cancelText: options.cancelText || 'Abbrechen',
                type: options.type || 'question', // question, warning, danger, success
                confirmButtonType: options.confirmButtonType || 'primary' // primary, danger, warning
            };
            
            // Modal-Inhalte setzen
            document.getElementById('confirm-modal-title').textContent = config.title;
            document.getElementById('confirm-modal-message').textContent = config.message;
            document.getElementById('confirm-modal-confirm-text').textContent = config.confirmText;
            
            const cancelBtn = document.getElementById('confirm-modal-cancel');
            cancelBtn.innerHTML = `<i class="fas fa-times"></i> ${config.cancelText}`;
            
            // Icon setzen
            const icon = document.getElementById('confirm-modal-icon');
            icon.className = 'fas';
            
            switch (config.type) {
                case 'warning':
                    icon.classList.add('fa-exclamation-triangle', 'warning');
                    break;
                case 'danger':
                    icon.classList.add('fa-exclamation-circle', 'danger');
                    break;
                case 'success':
                    icon.classList.add('fa-check-circle', 'success');
                    break;
                default:
                    icon.classList.add('fa-question-circle');
            }
            
            // Confirm Button Typ setzen
            const confirmBtn = document.getElementById('confirm-modal-confirm');
            confirmBtn.className = `btn btn-${config.confirmButtonType}`;
            confirmBtn.innerHTML = `<i class="fas fa-check"></i> <span id="confirm-modal-confirm-text">${config.confirmText}</span>`;
            
            // Modal anzeigen
            this.modal.classList.remove('hidden');
            
            // Focus auf Confirm Button
            setTimeout(() => {
                confirmBtn.focus();
            }, 100);
        });
    }
    
    close(result) {
        this.modal.classList.add('hidden');
        
        if (this.resolveCallback) {
            this.resolveCallback(result);
            this.resolveCallback = null;
        }
    }
}

// Globale Confirm-Modal Instanz erstellen
const confirmModal = new ConfirmModal();

// Globale Confirm-Funktion (Ersatz für window.confirm)
window.customConfirm = function(message, options = {}) {
    return confirmModal.show({
        message: message,
        ...options
    });
};

