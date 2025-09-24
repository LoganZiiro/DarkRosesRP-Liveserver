// Police App JavaScript
class PoliceApp {
    constructor() {
        this.init();
    }
    
    init() {
        this.setupEventListeners();
    }
    
    setupEventListeners() {
        // Police Cards
        document.querySelectorAll('.police-card').forEach(card => {
            card.addEventListener('click', function() {
                const cardType = this.querySelector('h3').textContent;
                console.log('Police card clicked:', cardType);
                // Hier würde die spezifische Polizei-Funktionalität implementiert werden
            });
        });
    }
}

// Initialize when DOM is loaded
document.addEventListener('DOMContentLoaded', () => {
    new PoliceApp();
});

// Listen for theme changes from parent
window.addEventListener('message', (event) => {
    if (event.data.type === 'themeChange') {
        const policeApp = document.querySelector('.police-app');
        if (event.data.darkMode) {
            policeApp.classList.add('dark-mode');
        } else {
            policeApp.classList.remove('dark-mode');
        }
    }
});
