// Register App JavaScript
class RegisterApp {
    constructor() {
        this.form = document.getElementById('register-form');
        this.messageDiv = document.getElementById('register-message');
        this.switchToLogin = document.getElementById('switch-to-login');

        this.passwordInput = document.getElementById('password');
        this.confirmPasswordInput = document.getElementById('confirm-password');
        this.adminCodeInput = document.getElementById('admin-code');
        this.usernameInput = document.getElementById('username');
        this.firstnameInput = document.getElementById('firstname');
        this.lastnameInput = document.getElementById('lastname');
        this.strengthFill = document.getElementById('strength-fill');
        this.strengthText = document.getElementById('strength-text');

        this.init();
    }

    init() {
        this.setupEventListeners();
        this.setupInputValidation();
        this.setupPasswordStrength();
        this.setupResizeObserver();
        this.checkForMessages();
    }

    setupEventListeners() {
        if (this.form) {
            this.form.addEventListener('submit', (event) => {
                event.preventDefault();
                this.handleRegister();
            });
        }

        if (this.switchToLogin) {
            this.switchToLogin.addEventListener('click', (event) => {
                event.preventDefault();
                this.switchToLoginPage();
            });
        }

        if (this.passwordInput) {
            this.passwordInput.addEventListener('input', () => {
                this.updatePasswordStrength();
                this.validatePasswordMatch();
            });
        }

        if (this.confirmPasswordInput) {
            this.confirmPasswordInput.addEventListener('input', () => {
                this.validatePasswordMatch();
            });
        }

        window.addEventListener('message', (event) => {
            if (event.data.type === 'setHeight') {
                document.body.style.height = `${event.data.height}px`;
                document.documentElement.style.height = `${event.data.height}px`;
            }

            if (event.data.type === 'registerUserResponse') {
                this.setLoadingState(false);
                const { success, message } = event.data;
                if (success) {
                    this.showMessage(message || 'Registrierung erfolgreich!', 'success');
                    this.form.reset();
                    this.resetStrengthIndicator();
                    setTimeout(() => this.switchToLoginPage(), 2000);
                } else {
                    this.showMessage(message || 'Registrierung fehlgeschlagen.', 'error');
                }
            }
        });
    }

    setupInputValidation() {
        if (!this.form) return;
        const inputs = this.form.querySelectorAll('input');
        inputs.forEach((input) => {
            input.addEventListener('blur', () => this.validateInput(input));
            input.addEventListener('input', () => this.clearInputError(input));
        });
    }

    setupPasswordStrength() {
        if (!this.strengthFill || !this.strengthText) return;
        this.resetStrengthIndicator();
    }

    resetStrengthIndicator() {
        if (!this.strengthFill || !this.strengthText) return;
        this.strengthFill.className = 'strength-fill';
        this.strengthText.className = 'strength-text';
        this.strengthText.textContent = 'Passwort eingeben';
    }

    validateInput(input) {
        if (!input) return false;
        const value = input.value.trim();
        const field = input.name;

        if (!value && input.required) {
            this.showInputError(input, `${this.getFieldLabel(field)} ist erforderlich`);
            return false;
        }

        switch (field) {
            case 'firstname':
                if (value.length < 2) {
                    this.showInputError(input, 'Vorname muss mindestens 2 Zeichen lang sein');
                    return false;
                }
                if (!/^[a-zA-ZäöüÄÖÜß\s-]+$/.test(value)) {
                    this.showInputError(input, 'Vorname darf nur Buchstaben, Leerzeichen und Bindestriche enthalten');
                    return false;
                }
                break;

            case 'lastname':
                if (value.length < 2) {
                    this.showInputError(input, 'Nachname muss mindestens 2 Zeichen lang sein');
                    return false;
                }
                if (!/^[a-zA-ZäöüÄÖÜß\s-]+$/.test(value)) {
                    this.showInputError(input, 'Nachname darf nur Buchstaben, Leerzeichen und Bindestriche enthalten');
                    return false;
                }
                break;

            case 'username':
                if (value.length < 3) {
                    this.showInputError(input, 'Benutzername muss mindestens 3 Zeichen lang sein');
                    return false;
                }
                if (!/^[a-zA-Z0-9_]+$/.test(value)) {
                    this.showInputError(input, 'Nur Buchstaben, Zahlen und Unterstriche erlaubt');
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
        }

        this.clearInputError(input);
        return true;
    }

    showInputError(input, message) {
        if (!input) return;
        this.clearInputError(input);
        input.classList.add('has-error');

        const errorDiv = document.createElement('div');
        errorDiv.className = 'input-error';
        errorDiv.textContent = message;

        const wrapper = input.closest('.input-wrapper') || input.parentNode;
        wrapper.appendChild(errorDiv);
    }

    clearInputError(input) {
        if (!input) return;
        input.classList.remove('has-error');

        const wrapper = input.closest('.input-wrapper') || input.parentNode;
        const errorDiv = wrapper.querySelector('.input-error');
        if (errorDiv) {
            errorDiv.remove();
        }
    }

    validatePasswordMatch() {
        if (!this.passwordInput || !this.confirmPasswordInput) return true;
        const password = this.passwordInput.value;
        const confirmPassword = this.confirmPasswordInput.value;

        if (confirmPassword && password !== confirmPassword) {
            this.showInputError(this.confirmPasswordInput, 'Passwörter stimmen nicht überein');
            return false;
        }

        this.clearInputError(this.confirmPasswordInput);
        return true;
    }

    updatePasswordStrength() {
        if (!this.passwordInput) return;
        const password = this.passwordInput.value || '';

        if (password.length === 0) {
            this.resetStrengthIndicator();
            return;
        }

        const strength = this.calculatePasswordStrength(password);
        this.strengthFill.className = `strength-fill ${strength.level}`;
        this.strengthText.className = `strength-text ${strength.level}`;
        this.strengthText.textContent = strength.label;
    }

    calculatePasswordStrength(password) {
        let score = 0;

        if (password.length >= 8) score += 1;
        if (/[a-z]/.test(password)) score += 1;
        if (/[A-Z]/.test(password)) score += 1;
        if (/[0-9]/.test(password)) score += 1;
        if (/[^a-zA-Z0-9]/.test(password)) score += 1;

        if (score <= 2) {
            return { level: 'weak', label: 'Schwach – bitte stärkeres Passwort wählen' };
        }
        if (score === 3) {
            return { level: 'fair', label: 'Mittel – noch ausbaufähig' };
        }
        if (score === 4) {
            return { level: 'good', label: 'Gut – fast geschafft' };
        }
        return { level: 'strong', label: 'Stark – sehr gutes Passwort' };
    }

    async handleRegister() {
        if (!this.form) return;

        const formData = new FormData(this.form);
        const userData = {
            firstname: formData.get('firstname').trim(),
            lastname: formData.get('lastname').trim(),
            username: formData.get('username').trim(),
            password: formData.get('password'),
            confirmPassword: formData.get('confirm-password'),
            adminCode: formData.get('admin-code').trim()
        };

        let isValid = true;
        const requiredInputs = this.form.querySelectorAll('input[required]');
        requiredInputs.forEach((input) => {
            if (!this.validateInput(input)) {
                isValid = false;
            }
        });

        if (!isValid) {
            this.showMessage('Bitte korrigieren Sie die rot markierten Felder.', 'error');
            return;
        }

        this.setLoadingState(true);

        window.parent.postMessage({
            type: 'registerUser',
            data: userData
        }, '*');
    }

    setLoadingState(loading) {
        if (!this.form) return;
        const submitBtn = this.form.querySelector('.register-btn');
        if (!submitBtn) return;

        if (loading) {
            submitBtn.disabled = true;
            submitBtn.classList.add('loading');
            submitBtn.setAttribute('aria-busy', 'true');
        } else {
            submitBtn.disabled = false;
            submitBtn.classList.remove('loading');
            submitBtn.removeAttribute('aria-busy');
        }
    }

    showMessage(message, type = 'info') {
        if (!this.messageDiv) return;
        this.messageDiv.textContent = message;
        this.messageDiv.className = `message ${type}`;
        this.messageDiv.style.display = 'block';

        clearTimeout(this.hideMessageTimeout);
        this.hideMessageTimeout = setTimeout(() => {
            this.messageDiv.style.display = 'none';
        }, 5000);
    }

    switchToLoginPage() {
        if (window.parent && window.parent.postMessage) {
            window.parent.postMessage({
                type: 'switchApp',
                app: 'login'
            }, '*');
        }
    }

    checkForMessages() {
        const storedMessage = sessionStorage.getItem('register_message');
        if (storedMessage) {
            const payload = JSON.parse(storedMessage);
            this.showMessage(payload.text, payload.type);
            sessionStorage.removeItem('register_message');
        }
    }

    setupResizeObserver() {
        if (typeof ResizeObserver === 'undefined') return;
        const observer = new ResizeObserver((entries) => {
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

    getFieldLabel(field) {
        const labels = {
            'firstname': 'Vorname',
            'lastname': 'Nachname',
            'username': 'Benutzername',
            'password': 'Passwort',
            'confirm-password': 'Passwort bestätigen',
            'admin-code': 'Admin Code'
        };
        return labels[field] || field;
    }
}

document.addEventListener('DOMContentLoaded', () => {
    new RegisterApp();
});

window.addEventListener('message', (event) => {
    if (event.data.type === 'themeChange') {
        const registerApp = document.querySelector('.register-app');
        if (!registerApp) return;
        if (event.data.darkMode) {
            registerApp.classList.add('dark-mode');
        } else {
            registerApp.classList.remove('dark-mode');
        }
    }
});

