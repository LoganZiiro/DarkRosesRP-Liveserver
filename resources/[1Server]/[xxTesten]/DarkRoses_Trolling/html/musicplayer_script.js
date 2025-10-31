let currentVolume = 50;
let isPlaying = false;

// NUI Message Handler
window.addEventListener('message', function(event) {
    const data = event.data;
    
    switch(data.action) {
        case 'showPlayer':
            showPlayer(data);
            break;
        case 'hidePlayer':
            hidePlayer();
            break;
        case 'updatePlayState':
            updatePlayState(data.isPlaying);
            break;
        case 'updateVolume':
            updateVolume(data.volume);
            break;
    }
});

function showPlayer(data) {
    const player = document.getElementById('musicPlayer');
    const trackName = document.getElementById('trackName');
    const albumCover = document.getElementById('albumCover');
    const volumeSlider = document.getElementById('volumeSlider');
    
    if (data.track) {
        trackName.textContent = data.track.name || 'Unbekannter Track';
        
        if (data.track.albumCover) {
            albumCover.src = data.track.albumCover;
            albumCover.style.display = 'block';
        } else {
            albumCover.style.display = 'none';
        }
    }
    
    if (data.volume !== undefined) {
        currentVolume = Math.round(data.volume * 100);
        volumeSlider.value = currentVolume;
        updateVolumeDisplay(currentVolume);
    }
    
    if (data.isPlaying !== undefined) {
        isPlaying = data.isPlaying;
    }
    
    player.style.display = 'flex';
}

function hidePlayer() {
    const player = document.getElementById('musicPlayer');
    player.style.display = 'none';
}

function updatePlayState(playing) {
    isPlaying = playing;
}

function updateVolume(volume) {
    currentVolume = Math.round(volume * 100);
    const volumeSlider = document.getElementById('volumeSlider');
    volumeSlider.value = currentVolume;
    updateVolumeDisplay(currentVolume);
}

function updateVolumeDisplay(volume) {
    const volumeValue = document.getElementById('volumeValue');
    volumeValue.textContent = volume + '%';
}

// Event Listeners
document.getElementById('closeBtn').addEventListener('click', function() {
    fetch(`https://${GetParentResourceName()}/closePlayer`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({})
    }).then(resp => resp.json()).then(data => {
        // Response wird von Client behandelt
    });
});

document.getElementById('volumeSlider').addEventListener('input', function(e) {
    const volume = parseInt(e.target.value);
    currentVolume = volume;
    updateVolumeDisplay(volume);
    
    fetch(`https://${GetParentResourceName()}/changeVolume`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            volume: volume / 100
        })
    }).then(resp => resp.json()).then(data => {
        // Response wird von Client behandelt
    });
});

// ESC Taste zum Schließen
document.addEventListener('keydown', function(e) {
    if (e.key === 'Escape') {
        const player = document.getElementById('musicPlayer');
        if (player.style.display !== 'none') {
            document.getElementById('closeBtn').click();
        }
    }
});

