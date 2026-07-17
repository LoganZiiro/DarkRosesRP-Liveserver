// ============================================================
// Homelands Funkgerät - NUI Logik
// ============================================================

const IN_GAME = typeof GetParentResourceName === 'function';
const RESOURCE = IN_GAME ? GetParentResourceName() : 'homelands_funk';

// Aktueller Zustand (kommt per Message vom Client-Script)
let state = {
    enabled: false,
    primary: 1,
    secondary: -1,
    channelCount: 9,
    channels: {},
};
let speakerOn = true; // Lautsprecher an = kein Ohrhörer
let selectedChannel = 1;
let txChannels = new Set();
let rxChannels = new Set();
let draggingVolume = false;

const $ = (id) => document.getElementById(id);

function post(cb, data) {
    if (!IN_GAME) {
        console.log('[demo] ' + cb, data || {});
        return Promise.resolve();
    }

    return fetch(`https://${RESOURCE}/${cb}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(data || {}),
    }).catch(() => {});
}

// ============================================================
// Rendering
// ============================================================

function channelData(ch) {
    return state.channels[ch] || { frequency: '0', volume: 1, stereo: 'STEREO', muted: false };
}

function freqText(ch) {
    const data = channelData(ch);
    return data.frequency && data.frequency !== '0' ? data.frequency + ' MHz' : '---';
}

function render() {
    // Display
    $('display-primary').textContent = `CH ${state.primary} · ${freqText(state.primary)}`;
    $('display-secondary').textContent =
        state.secondary !== -1 ? `CH ${state.secondary} · ${freqText(state.secondary)}` : 'aus';

    const power = $('status-power');
    power.textContent = state.enabled ? '● AN' : '● AUS';
    power.classList.toggle('on', state.enabled);

    const speaker = $('status-speaker');
    speaker.textContent = speakerOn ? '🔊 Lautsprecher' : '🎧 Ohrhörer';
    speaker.classList.toggle('earpiece', !speakerOn);

    $('tx-dot').classList.toggle('active', txChannels.size > 0);
    $('rx-dot').classList.toggle('active', rxChannels.size > 0);

    // Kanal-Buttons
    const grid = $('channel-grid');
    grid.innerHTML = '';
    for (let ch = 1; ch <= state.channelCount; ch++) {
        const btn = document.createElement('button');
        btn.className = 'channel-btn' + (ch === selectedChannel ? ' selected' : '');
        btn.textContent = ch;

        if (ch === state.primary) {
            const badge = document.createElement('span');
            badge.className = 'badge p';
            badge.textContent = 'P';
            btn.appendChild(badge);
        } else if (ch === state.secondary) {
            const badge = document.createElement('span');
            badge.className = 'badge';
            badge.textContent = 'S';
            btn.appendChild(badge);
        }

        btn.addEventListener('click', () => {
            selectedChannel = ch;
            render();
            syncPanelInputs(true);
        });

        grid.appendChild(btn);
    }

    // Panel
    $('panel-channel').textContent = selectedChannel;
    syncPanelInputs(false);

    const data = channelData(selectedChannel);

    for (const btn of $('stereo-segment').children) {
        btn.classList.toggle('active', btn.dataset.mode === data.stereo);
    }

    $('btn-mute').classList.toggle('active', data.muted);
    $('btn-mute').textContent = data.muted ? '🔇' : '🔊';

    $('btn-primary').classList.toggle('active', selectedChannel === state.primary);
    $('btn-primary').textContent = selectedChannel === state.primary ? 'Primär ✓' : 'Als Primär';

    $('btn-secondary').classList.toggle('active', selectedChannel === state.secondary);
    $('btn-secondary').textContent = selectedChannel === state.secondary ? 'Sekundär ✕' : 'Als Sekundär';

    // Footer
    $('btn-power').classList.toggle('on', state.enabled);
    const ear = $('btn-earpiece');
    ear.textContent = speakerOn ? '🎧 Ohrhörer: raus' : '🎧 Ohrhörer: drin';
    ear.classList.toggle('earpiece', !speakerOn);
}

// Eingabefelder nur ueberschreiben, wenn der Spieler nicht gerade tippt/zieht
function syncPanelInputs(force) {
    const data = channelData(selectedChannel);

    const input = $('freq-input');
    if (force || document.activeElement !== input) {
        input.value = data.frequency !== '0' ? data.frequency : '';
    }

    if (force || !draggingVolume) {
        const vol = Math.round((data.volume ?? 1) * 100);
        $('volume-slider').value = vol;
        $('volume-value').textContent = vol + '%';
    }
}

function hint(text) {
    $('panel-hint').textContent = text;
    setTimeout(() => {
        if ($('panel-hint').textContent === text) {
            $('panel-hint').textContent = '';
        }
    }, 3000);
}

// ============================================================
// Interaktionen
// ============================================================

$('freq-set').addEventListener('click', () => {
    const value = $('freq-input').value.trim().replace(',', '.');
    if (!value || isNaN(parseFloat(value))) {
        hint('Ungültige Frequenz');
        return;
    }

    post('setFrequency', { channel: selectedChannel, frequency: value });
});

$('freq-input').addEventListener('keydown', (e) => {
    if (e.key === 'Enter') {
        $('freq-set').click();
        e.target.blur();
    }
    e.stopPropagation();
});

$('freq-leave').addEventListener('click', () => {
    post('leaveChannel', { channel: selectedChannel });
});

$('volume-slider').addEventListener('input', (e) => {
    $('volume-value').textContent = e.target.value + '%';
});

$('volume-slider').addEventListener('pointerdown', () => (draggingVolume = true));

$('volume-slider').addEventListener('change', (e) => {
    draggingVolume = false;
    const vol = parseInt(e.target.value, 10);
    post('setVolume', { channel: selectedChannel, volume: vol });

    if (!state.channels[selectedChannel]) state.channels[selectedChannel] = {};
    state.channels[selectedChannel].volume = vol / 100;
});

for (const btn of $('stereo-segment').children) {
    btn.addEventListener('click', () => {
        post('setStereo', { channel: selectedChannel, mode: btn.dataset.mode });

        if (!state.channels[selectedChannel]) state.channels[selectedChannel] = {};
        state.channels[selectedChannel].stereo = btn.dataset.mode;
        render();
    });
}

$('btn-mute').addEventListener('click', () => {
    const data = channelData(selectedChannel);
    if (data.frequency === '0') {
        hint('Kanal hat keine Frequenz');
        return;
    }

    post('setMute', { channel: selectedChannel, state: !data.muted });
});

$('btn-primary').addEventListener('click', () => {
    if (selectedChannel === state.primary) return;

    if (selectedChannel === state.secondary) {
        hint('Kanal ist bereits Sekundär');
        return;
    }

    post('setPrimary', { channel: selectedChannel });
});

$('btn-secondary').addEventListener('click', () => {
    if (selectedChannel === state.secondary) {
        // Sekundaerkanal wieder entfernen
        post('setSecondary', { channel: -1 });
        return;
    }

    if (selectedChannel === state.primary) {
        hint('Kanal ist bereits Primär');
        return;
    }

    post('setSecondary', { channel: selectedChannel });
});

$('btn-power').addEventListener('click', () => {
    post('toggleRadio', { state: !state.enabled });
});

$('btn-earpiece').addEventListener('click', () => {
    post('toggleSpeaker');

    if (!IN_GAME) {
        speakerOn = !speakerOn;
        render();
    }
});

document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
        post('close');
        if (!IN_GAME) {
            // Im Browser-Demo nicht schliessen
            return;
        }
        $('radio-container').classList.add('hidden');
    }
});

// ============================================================
// Messages vom Client-Script
// ============================================================

window.addEventListener('message', (event) => {
    const msg = event.data;
    if (!msg || !msg.action) return;

    switch (msg.action) {
        case 'open':
            $('radio-container').classList.remove('hidden');
            txChannels.clear();
            rxChannels.clear();
            break;

        case 'close':
            $('radio-container').classList.add('hidden');
            break;

        case 'state':
            state = msg.state;
            if (selectedChannel > state.channelCount) selectedChannel = 1;
            render();
            break;

        case 'speakerState':
            speakerOn = msg.speaker;
            render();
            break;

        case 'txState':
            if (msg.state) txChannels.add(msg.channel);
            else txChannels.delete(msg.channel);
            render();
            break;

        case 'rxState':
            if (msg.state) rxChannels.add(msg.channel);
            else rxChannels.delete(msg.channel);
            render();
            break;
    }
});

// ============================================================
// Browser-Demo (ausserhalb von FiveM)
// ============================================================

if (!IN_GAME) {
    state = {
        enabled: true,
        primary: 1,
        secondary: 3,
        channelCount: 9,
        channels: {
            1: { frequency: '444.4', volume: 1, stereo: 'STEREO', muted: false },
            3: { frequency: '187.2', volume: 0.66, stereo: 'MONO_LEFT', muted: false },
            5: { frequency: '911.9', volume: 0.33, stereo: 'MONO_RIGHT', muted: true },
        },
    };
    $('radio-container').classList.remove('hidden');
    txChannels.add(1);
    render();
} else {
    render();
}
