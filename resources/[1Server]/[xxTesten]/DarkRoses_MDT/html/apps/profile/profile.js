// Profile App JavaScript
class ProfileApp {
    constructor() {
        this.init();
    }
    
    init() {
        this.setupEventListeners();
    }
    
    setupEventListeners() {
        // Profile buttons
        document.querySelectorAll('.profile-btn').forEach(btn => {
            btn.addEventListener('click', (e) => {
                const buttonText = e.target.textContent;
                this.handleProfileAction(buttonText);
            });
        });
    }
    
    handleProfileAction(action) {
        switch(action) {
            case 'Profil bearbeiten':
                console.log('Edit profile clicked');
                // Hier würde die Profil-Bearbeitung implementiert werden
                break;
            case 'Passwort ändern':
                console.log('Change password clicked');
                // Hier würde die Passwort-Änderung implementiert werden
                break;
            case 'Abmelden':
                this.logout();
                break;
        }
    }
    
    logout() {
        if (confirm('Möchten Sie sich wirklich abmelden?')) {
            // An FiveM senden
            if (typeof SendNUIMessage !== 'undefined') {
                SendNUIMessage({
                    type: 'logoutUser'
                });
            }
            
            // Nachricht an Parent senden
            if (window.parent && window.parent.postMessage) {
                window.parent.postMessage({
                    type: 'redirectToMain'
                }, '*');
            }
        }
    }
}

// Initialize when DOM is loaded
document.addEventListener('DOMContentLoaded', () => {
    const usernameEl = document.querySelector('[data-profile="username"]');
    const memberSinceEl = document.querySelector('[data-profile="membersince"]');

    window.addEventListener('message', (event) => {
        if (event.data.type === 'profileData') {
            const payload = event.data.data || {};
            if (usernameEl) usernameEl.textContent = payload.username || 'Unbekannt';
            if (memberSinceEl) memberSinceEl.textContent = payload.memberSince || '-';
        }

        if (event.data.type === 'themeChange') {
            const root = document.querySelector('.profile-app');
            root?.classList.toggle('dark-mode', event.data.darkMode);
        }
    });
});
