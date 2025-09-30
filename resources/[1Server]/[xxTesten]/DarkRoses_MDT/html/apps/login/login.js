// Login App JavaScript
class LoginApp {
    constructor() {
        this.form = document.getElementById('login-form');
        this.messageDiv = document.getElementById('login-message');
        this.switchToRegister = document.getElementById('switch-to-register');
        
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
            this.handleLogin();
        });
        
        // Switch to Register
        this.switchToRegister.addEventListener('click', (e) => {
            e.preventDefault();
            this.switchToRegisterPage();
        });

        // PostMessage Listener für dynamische Höhe und Login-Errors
        window.addEventListener('message', (event) => {
            if (event.data.type === 'setHeight') {
                document.body.style.height = `${event.data.height}px`;
                document.documentElement.style.height = `${event.data.height}px`;
            } else if (event.data.type === 'loginError') {
                this.showMessage(event.data.data?.message || 'Login fehlgeschlagen', 'error');
                this.setLoadingState(false);
            }
        });

        // Input Validation
        this.setupInputValidation();
    }
    
    setupInputValidation() {
        const inputs = this.form.querySelectorAll('input');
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
        
        if (fieldName === 'username' && value.length < 3) {
            this.showInputError(input, 'Benutzername muss mindestens 3 Zeichen lang sein');
            return false;
        }
        
        if (fieldName === 'password' && value.length < 6) {
            this.showInputError(input, 'Passwort muss mindestens 6 Zeichen lang sein');
            return false;
        }
        
        this.clearInputError(input);
        return true;
    }
    
    showInputError(input, message) {
        this.clearInputError(input);
        
        input.classList.add('has-error');

        const errorDiv = document.createElement('div');
        errorDiv.className = 'input-error';
        errorDiv.textContent = message;
        
        const wrapper = input.closest('.input-wrapper') || input.parentNode;
        wrapper.appendChild(errorDiv);
    }
    
    clearInputError(input) {
        input.classList.remove('has-error');
        
        const wrapper = input.closest('.input-wrapper') || input.parentNode;
        const errorDiv = wrapper.querySelector('.input-error');
        if (errorDiv) {
            errorDiv.remove();
        }
    }
    
    getFieldLabel(fieldName) {
        const labels = {
            'username': 'Benutzername',
            'password': 'Passwort'
        };
        return labels[fieldName] || fieldName;
    }
    
    async handleLogin() {
        const formData = new FormData(this.form);
        const username = formData.get('username').trim();
        const password = formData.get('password');
        
        // Validate all inputs
        const inputs = this.form.querySelectorAll('input[required]');
        let isValid = true;
        
        inputs.forEach(input => {
            if (!this.validateInput(input)) {
                isValid = false;
            }
        });
        
        if (!isValid) {
            this.showMessage('Bitte korrigieren Sie die Fehler', 'error');
            return;
        }
        
        // Show loading state
        this.setLoadingState(true);

        try {
            // Sende Login-Request direkt an den Parent
            if (window.parent && window.parent.postMessage) {
                window.parent.postMessage({
                    type: 'loginUser',
                    data: {
                        username: username,
                        password: password,
                        remember: false
                    }
                }, '*');
                
                this.showMessage('Erfolgreich angemeldet!', 'success');
                
                // Redirect after success mit Benutzerdaten
                setTimeout(() => {
                    this.redirectToMain(username);
                }, 1500);
            } else {
                this.showMessage('Keine Verbindung zum Hauptfenster', 'error');
            }
        } catch (error) {
            console.error('Login error:', error);
            this.showMessage('Anmeldung fehlgeschlagen: ' + error.message, 'error');
        }

        this.setLoadingState(false);
    }
    
    setLoadingState(loading) {
        const submitBtn = this.form.querySelector('.login-btn');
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
        this.messageDiv.textContent = message;
        this.messageDiv.className = `message ${type}`;
        this.messageDiv.style.display = 'block';
        
        // Auto-hide after 5 seconds
        setTimeout(() => {
            this.messageDiv.style.display = 'none';
        }, 5000);
    }
    
    switchToRegisterPage() {
        // Send message to parent to switch to register app
        if (window.parent && window.parent.postMessage) {
            window.parent.postMessage({
                type: 'switchApp',
                app: 'register'
            }, '*');
        }
    }
    
    redirectToMain(username) {
        // Send message to parent to redirect to main page
        if (window.parent && window.parent.postMessage) {
            window.parent.postMessage({
                type: 'loginSuccess',
                data: {
                    username: username
                }
            }, '*');
        }
    }
    
    testLogin() {
        console.log('Test login triggered');
        this.showMessage('Test Login gestartet...', 'info');
        
        // Simuliere erfolgreichen Login
        setTimeout(() => {
            this.showMessage('Test Login erfolgreich!', 'success');
            
            // Direkt zur Hauptseite navigieren
            setTimeout(() => {
                this.redirectToMain();
            }, 1000);
        }, 500);
    }
    
    checkForMessages() {
        // Check for any stored messages from previous sessions
        const storedMessage = sessionStorage.getItem('login_message');
        if (storedMessage) {
            const messageData = JSON.parse(storedMessage);
            this.showMessage(messageData.text, messageData.type);
            sessionStorage.removeItem('login_message');
        }
    }
    
    sendToFiveM(action, data) {
        return new Promise((resolve, reject) => {
            console.log('Sending FiveM request:', action, data);
            
            // Check if we're in FiveM environment
            if (typeof fetch !== 'undefined' && typeof GetParentResourceName !== 'undefined') {
                // Sende Request an FiveM Server
                fetch(`https://${GetParentResourceName()}/${action}`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json; charset=UTF-8' },
                    body: JSON.stringify(data)
                })
                .then(response => {
                    console.log('FiveM response status:', response.status);
                    return response.json();
                })
                .then(result => {
                    console.log('FiveM response data:', result);
                    resolve(result);
                })
                .catch(error => {
                    console.error('FiveM request failed:', error);
                    reject(error);
                });
            } else if (typeof SendNUIMessage !== 'undefined') {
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
                console.log('Login request:', { action, data });
                setTimeout(() => {
                    resolve({ success: true, message: 'Test login successful' });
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
                    app: 'login'
                }, '*');
            }
        });
        observer.observe(document.body);
    }
}

// Initialize when DOM is loaded
document.addEventListener('DOMContentLoaded', () => {
    new LoginApp();
});

// Listen for theme changes from parent
window.addEventListener('message', (event) => {
    if (event.data.type === 'themeChange') {
        const loginApp = document.querySelector('.login-app');
        if (event.data.darkMode) {
            loginApp.classList.add('dark-mode');
        } else {
            loginApp.classList.remove('dark-mode');
        }
    }
});
