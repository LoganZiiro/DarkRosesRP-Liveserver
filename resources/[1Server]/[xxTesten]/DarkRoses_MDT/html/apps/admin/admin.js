document.addEventListener('DOMContentLoaded', () => {
    console.log('[AdminApp] Admin App geladen');

    window.addEventListener('message', (event) => {
        if (event.data.type === 'themeChange') {
            const root = document.querySelector('.admin-app');
            if (!root) return;
            if (event.data.darkMode) {
                root.classList.add('dark-mode');
            } else {
                root.classList.remove('dark-mode');
            }
        }
    });
});
