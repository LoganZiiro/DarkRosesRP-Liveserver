// Register App JavaScript
class RegisterApp {
    constructor() {
        this.form = document.getElementById('register-form');
        this.messageDiv = document.getElementById('register-message');
        this.switchToLogin = document.getElementById('switch-to-login');

        this.passwordInput = document.getElementById('password');
        this.strengthFill = document.querySelector('.strength-fill');
        this.strengthText = document.querySelector('.strength-text');

        this.init();
    }
    
    init() {
        this.setupEventListeners();
        this.checkForMessages();
        this.setupResizeObserver();
    }
    
    setupEventListeners() {
        // Form Submit
        this.form.addEventListener('submit', (e) => {
            e.preventDefault();
            this.handleRegister();
        });
        
        // Switch to Login
        this.switchToLogin.addEventListener('click', (e) => {
            e.preventDefault();
            this.switchToLoginPage();
        });
        
        // Password Strength Check
        this.passwordInput.addEventListener('input', () => {
            this.checkPasswordStrength();
            this.validatePasswordMatch();
        });
        
        // Confirm Password Check
        this.confirmPasswordInput.addEventListener('input', () => {
            this.validatePasswordMatch();
        });
        
        // Input Validation
        this.setupInputValidation();

        // Passwort Stärke
        this.setupPasswordStrength();

        // PostMessage Listener für dynamische Höhe
        window.addEventListener('message', (event) => {
            if (event.data.type === 'setHeight') {
                document.body.style.height = `${event.data.height}px`;
                document.documentElement.style.height = `${event.data.height}px`;
            }
        });
    }
    
    setupInputValidation() {
        const inputs = this.form.querySelectorAll('input[required]');
        inputs.forEach(input => {
            input.addEventListener('blur', () => {
                this.validateInput(input);
            });
            
            input.addEventListener('input', () => {
                this.clearInputError(input);
            });
        });
    }
    
    validateInput(input) {
        const value = input.value.trim();
        const fieldName = input.name;
        
        if (!value) {
            this.showInputError(input, `${this.getFieldLabel(fieldName)} ist erforderlich`);
            return false;
        }
        
        switch(fieldName) {
            case 'username':
                if (value.length < 3) {
                    this.showInputError(input, 'Benutzername muss mindestens 3 Zeichen lang sein');
                    return false;
                }
                if (!/^[a-zA-Z0-9_]+$/.test(value)) {
                    this.showInputError(input, 'Benutzername darf nur Buchstaben, Zahlen und Unterstriche enthalten');
                    return false;
                }
                break;
                
            case 'password':
                if (value.length < 6) {
                    this.showInputError(input, 'Passwort muss mindestens 6 Zeichen lang sein');
                    return false;
                }
                break;
                
            case 'confirm-password':
                if (value !== this.passwordInput.value) {
                    this.showInputError(input, 'Passwörter stimmen nicht überein');
                    return false;
                }
                break;
                
            case 'admin-code':
                if (value.length < 4) {
                    this.showInputError(input, 'Admin Code muss mindestens 4 Zeichen lang sein');
                    return false;
                }
                break;
                
            case 'email':
                if (value && !this.isValidEmail(value)) {
                    this.showInputError(input, 'Bitte geben Sie eine gültige E-Mail-Adresse ein');
                    return false;
                }
                break;
        }
        
        this.clearInputError(input);
        return true;
    }
    
    isValidEmail(email) {
        const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        return emailRegex.test(email);
    }
    
    checkPasswordStrength() {
        const password = this.passwordInput.value;
        const strength = this.calculatePasswordStrength(password);
        
        this.strengthFill.className = 'strength-fill';
        this.strengthText.className = 'strength-text';
        
        if (password.length === 0) {
            this.strengthText.textContent = 'Passwort eingeben';
            return;
        }
        
        switch(strength.level) {
            case 'weak':
                this.strengthFill.classList.add('weak');
                this.strengthText.classList.add('weak');
                this.strengthText.textContent = 'Schwach - ' + strength.feedback;
                break;
            case 'fair':
                this.strengthFill.classList.add('fair');
                this.strengthText.classList.add('fair');
                this.strengthText.textContent = 'Mittel - ' + strength.feedback;
                break;
            case 'good':
                this.strengthFill.classList.add('good');
                this.strengthText.classList.add('good');
                this.strengthText.textContent = 'Gut - ' + strength.feedback;
                break;
            case 'strong':
                this.strengthFill.classList.add('strong');
                this.strengthText.classList.add('strong');
                this.strengthText.textContent = 'Stark - ' + strength.feedback;
                break;
        }
    }
    
    calculatePasswordStrength(password) {
        let score = 0;
        let feedback = [];
        
        if (password.length >= 8) score += 1;
        else feedback.push('mindestens 8 Zeichen');
        
        if (/[a-z]/.test(password)) score += 1;
        else feedback.push('Kleinbuchstaben');
        
        if (/[A-Z]/.test(password)) score += 1;
        else feedback.push('Großbuchstaben');
        
        if (/[0-9]/.test(password)) score += 1;
        else feedback.push('Zahlen');
        
        if (/[^a-zA-Z0-9]/.test(password)) score += 1;
        else feedback.push('Sonderzeichen');
        
        if (password.length >= 12) score += 1;
        
        if (score <= 2) {
            return { level: 'weak', feedback: feedback.join(', ') || 'zu einfach' };
        } else if (score <= 3) {
            return { level: 'fair', feedback: 'könnte besser sein' };
        } else if (score <= 4) {
            return { level: 'good', feedback: 'gutes Passwort' };
        } else {
            return { level: 'strong', feedback: 'sehr starkes Passwort' };
        }
    }
    
    validatePasswordMatch() {
        const password = this.passwordInput.value;
        const confirmPassword = this.confirmPasswordInput.value;
        
        if (confirmPassword && password !== confirmPassword) {
            this.showInputError(this.confirmPasswordInput, 'Passwörter stimmen nicht überein');
            return false;
        } else if (confirmPassword && password === confirmPassword) {
            this.clearInputError(this.confirmPasswordInput);
            this.confirmPasswordInput.classList.add('success');
            return true;
        }
        
        return true;
    }
    
    showInputError(input, message) {
        this.clearInputError(input);
        
        input.classList.add('error');
        input.classList.remove('success');
        
        const errorDiv = document.createElement('div');
        errorDiv.className = 'input-error';
        errorDiv.textContent = message;
        
        input.parentNode.appendChild(errorDiv);
    }
    
    clearInputError(input) {
        input.classList.remove('error', 'success');
        
        const errorDiv = input.parentNode.querySelector('.input-error');
        if (errorDiv) {
            errorDiv.remove();
        }
    }
    
    getFieldLabel(fieldName) {
        const labels = {
            'username': 'Benutzername',
            'password': 'Passwort',
            'confirm-password': 'Passwort bestätigen',
            'admin-code': 'Admin Code',
            'email': 'E-Mail'
        };
        return labels[fieldName] || fieldName;
    }
    
    async handleRegister() {
        const formData = new FormData(this.form);
        const userData = {
            username: formData.get('username').trim(),
            password: formData.get('password'),
            confirmPassword: formData.get('confirm-password'),
            adminCode: formData.get('admin-code').trim(),
            email: formData.get('email').trim(),
            terms: formData.get('terms') === 'on'
        };
        
        // Validate all inputs
        const inputs = this.form.querySelectorAll('input[required]');
        let isValid = true;
        
        inputs.forEach(input => {
            if (!this.validateInput(input)) {
                isValid = false;
            }
        });
        
        // Check terms acceptance
        if (!userData.terms) {
            this.showMessage('Bitte akzeptieren Sie die Nutzungsbedingungen', 'error');
            return;
        }
        
        if (!isValid) {
            this.showMessage('Bitte korrigieren Sie die Fehler', 'error');
            return;
        }
        
        // Show loading state
        this.setLoadingState(true);
        
        try {
            // Send to FiveM
            const result = await this.sendToFiveM('registerUser', userData);
            
            if (result.success) {
                this.showMessage('Registrierung erfolgreich! Sie können sich jetzt anmelden.', 'success');
                
                // Clear form
                this.form.reset();
                this.strengthText.textContent = 'Passwort eingeben';
                this.strengthFill.className = 'strength-fill';
                
                // Switch to login after success
                setTimeout(() => {
                    this.switchToLoginPage();
                }, 2000);
            } else {
                this.showMessage(result.message || 'Registrierung fehlgeschlagen', 'error');
            }
        } catch (error) {
            console.error('Register error:', error);
            this.showMessage('Ein Fehler ist aufgetreten. Bitte versuchen Sie es erneut.', 'error');
        } finally {
            this.setLoadingState(false);
        }
    }
    
    setLoadingState(loading) {
        const submitBtn = this.form.querySelector('.register-btn');
        const btnText = submitBtn.querySelector('.btn-text');
        const btnLoader = submitBtn.querySelector('.btn-loader');
        
        if (loading) {
            submitBtn.disabled = true;
            btnText.style.display = 'none';
            btnLoader.style.display = 'inline-block';
        } else {
            submitBtn.disabled = false;
            btnText.style.display = 'inline-block';
            btnLoader.style.display = 'none';
        }
    }
    
    showMessage(message, type = 'info') {
        this.messageDiv.textContent = message;
        this.messageDiv.className = `message ${type}`;
        this.messageDiv.style.display = 'block';
        
        // Auto-hide after 5 seconds
        setTimeout(() => {
            this.messageDiv.style.display = 'none';
        }, 5000);
    }
    
    switchToLoginPage() {
        // Send message to parent to switch to login app
        if (window.parent && window.parent.postMessage) {
            window.parent.postMessage({
                type: 'switchApp',
                app: 'login'
            }, '*');
        }
    }
    
    checkForMessages() {
        // Check for any stored messages from previous sessions
        const storedMessage = sessionStorage.getItem('register_message');
        if (storedMessage) {
            const messageData = JSON.parse(storedMessage);
            this.showMessage(messageData.text, messageData.type);
            sessionStorage.removeItem('register_message');
        }
    }
    
    sendToFiveM(action, data) {
        return new Promise((resolve, reject) => {
            // Check if we're in FiveM environment
            if (typeof SendNUIMessage !== 'undefined') {
                SendNUIMessage({
                    type: action,
                    data: data
                });
                
                // Listen for response
                const responseHandler = (event) => {
                    if (event.data.type === `${action}Response`) {
                        window.removeEventListener('message', responseHandler);
                        resolve(event.data.data);
                    }
                };
                
                window.addEventListener('message', responseHandler);
                
                // Timeout after 10 seconds
                setTimeout(() => {
                    window.removeEventListener('message', responseHandler);
                    reject(new Error('Request timeout'));
                }, 10000);
            } else {
                // Fallback for testing outside FiveM
                console.log('Register request:', { action, data });
                setTimeout(() => {
                    resolve({ success: true, message: 'Test registration successful' });
                }, 1000);
            }
        });
    }

    setupResizeObserver() {
        if (typeof ResizeObserver === 'undefined') return;
        const observer = new ResizeObserver(entries => {
            for (const entry of entries) {
                const height = entry.contentRect.height;
                window.parent.postMessage({
                    type: 'appHeightChanged',
                    height,
                    app: 'register'
                }, '*');
            }
        });
        observer.observe(document.body);
    }
}

// Initialize when DOM is loaded
document.addEventListener('DOMContentLoaded', () => {
    new RegisterApp();
});

// Listen for theme changes from parent
window.addEventListener('message', (event) => {
    if (event.data.type === 'themeChange') {
        const registerApp = document.querySelector('.register-app');
        if (event.data.darkMode) {
            registerApp.classList.add('dark-mode');
        } else {
            registerApp.classList.remove('dark-mode');
        }
    }
});
