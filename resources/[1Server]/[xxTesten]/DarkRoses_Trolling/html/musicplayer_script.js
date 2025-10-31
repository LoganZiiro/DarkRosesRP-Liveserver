let currentVolume = 50;
let isPlaying = false;

// Video Player Variablen (wird nach DOM-Load gesetzt)
let videoContainer = null;
let videoPlayer = null;

// Initialisiere Video-Elemente wenn DOM geladen ist
document.addEventListener('DOMContentLoaded', function() {
    videoContainer = document.getElementById('videoContainer');
    videoPlayer = document.getElementById('videoPlayer');
});

// Falls DOM bereits geladen ist
if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', function() {
        videoContainer = document.getElementById('videoContainer');
        videoPlayer = document.getElementById('videoPlayer');
    });
} else {
    videoContainer = document.getElementById('videoContainer');
    videoPlayer = document.getElementById('videoPlayer');
}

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
        case 'showVideo':
            showVideo(data);
            break;
        case 'hideVideo':
            hideVideo();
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

// Video-Funktionen
function showVideo(data) {
    if (!data.videoUrl) {
        return;
    }

    // Stelle sicher, dass Elemente vorhanden sind
    if (!videoContainer || !videoPlayer) {
        videoContainer = document.getElementById('videoContainer');
        videoPlayer = document.getElementById('videoPlayer');
        
        if (!videoContainer || !videoPlayer) {
            console.error('Video-Elemente nicht gefunden!');
            return;
        }
    }

    // Setze Video-Quelle
    videoPlayer.src = data.videoUrl;
    videoPlayer.volume = data.volume !== undefined ? data.volume : 1.0;
    videoPlayer.loop = data.loop !== undefined ? data.loop : false;
    videoPlayer.autoplay = data.autoplay !== undefined ? data.autoplay : true;

    // Zeige Container
    videoContainer.classList.remove('hidden');

    // Video-Events (nur einmal hinzufügen)
    videoPlayer.onended = function() {
        if (!videoPlayer.loop) {
            fetch(`https://${GetParentResourceName()}/videoEnded`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify({})
            }).then(resp => resp.json()).then(data => {});
        }
    };

    videoPlayer.onerror = function() {
        fetch(`https://${GetParentResourceName()}/videoError`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({})
        }).then(resp => resp.json()).then(data => {});
    };

    // Starte Video
    if (data.autoplay) {
        videoPlayer.play().catch(function(error) {
            console.error('Video konnte nicht gestartet werden:', error);
            fetch(`https://${GetParentResourceName()}/videoError`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify({})
            }).then(resp => resp.json()).then(data => {});
        });
    }
}

function hideVideo() {
    if (!videoContainer || !videoPlayer) {
        videoContainer = document.getElementById('videoContainer');
        videoPlayer = document.getElementById('videoPlayer');
        
        if (!videoContainer || !videoPlayer) {
            return;
        }
    }
    
    videoPlayer.pause();
    videoPlayer.src = '';
    videoContainer.classList.add('hidden');
}

// ESC Taste zum Schließen
document.addEventListener('keydown', function(e) {
    if (e.key === 'Escape' || e.keyCode === 27) {
        const player = document.getElementById('musicPlayer');
        if (player.style.display !== 'none') {
            document.getElementById('closeBtn').click();
        }
        
        // ESC für Video schließen
        if (!videoContainer.classList.contains('hidden')) {
            hideVideo();
            fetch(`https://${GetParentResourceName()}/videoEnded`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify({})
            }).then(resp => resp.json()).then(data => {});
        }
    }
});

