window.addEventListener('message', function(event) {
    if (event.data.type === 'tempomat') {
        const ui = document.getElementById('tempomat-ui');
        const status = document.getElementById('tempomat-status');
        const speed = document.getElementById('tempomat-speed');

        if (event.data.active) {
            ui.style.display = 'block';
            status.textContent = 'Tempomat: An';
            speed.textContent = `Geschwindigkeit: ${event.data.speed} km/h`;
        } else {
            ui.style.display = 'none';
        }
    }
});
