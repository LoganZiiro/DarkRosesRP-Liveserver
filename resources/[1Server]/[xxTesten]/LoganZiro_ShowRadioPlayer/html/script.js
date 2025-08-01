window.addEventListener('message', function(event) {
    const data = event.data;
    
    if (data.type === 'updateCounter') {
        updateCounter(data.count, data.frequency, data.show);
    } else if (data.type === 'hideCounter') {
        hideCounter();
    }
});

function updateCounter(count, frequency, show) {
    const counterElement = document.getElementById('radioCounter');
    const playerCountElement = document.getElementById('playerCount');
    const frequencyElement = document.getElementById('frequency');
    
    if (show && frequency && frequency !== "") {
        playerCountElement.textContent = count;
        frequencyElement.textContent = frequency;
        counterElement.classList.remove('hidden');
    } else {
        counterElement.classList.add('hidden');
    }
}

function hideCounter() {
    const counterElement = document.getElementById('radioCounter');
    counterElement.classList.add('hidden');
}