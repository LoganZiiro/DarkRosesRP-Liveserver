// ui/script.js

// Diese Funktion wird ausgeführt, sobald das HTML-Dokument vollständig geladen ist.
$(document).ready(function() {
    console.log('[YACA-LUA-NUI] NUI HTML ist geladen.');

    // Sende eine Nachricht an Lua, dass die NUI bereit ist.
    // Stelle sicher, dass "DEIN_RESSOURCEN_NAME" mit dem Namen deiner Ressource
    // in fxmanifest.lua übereinstimmt.
    fetch(`https://DEIN_RESSOURCEN_NAME/nuiReady`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({ message: 'NUI is ready and loaded!' })
    })
    .then(resp => resp.json())
    .then(respData => {
        console.log('[YACA-LUA-NUI] nuiReady POST erfolgreich. Antwort von Lua:', respData);
    })
    .catch(error => {
        console.error('[YACA-LUA-NUI] Fehler beim Senden von nuiReady:', error);
    });
});

// Dieser Listener empfängt Nachrichten, die von Lua mit SendNUIMessage gesendet werden.
window.addEventListener('message', function(event) {
    const data = event.data;

    // Für Debugging: Zeige alle empfangenen Nachrichten in der Browser-Konsole
    // console.log('[YACA-LUA-NUI] Nachricht von Lua empfangen:', JSON.stringify(data));

    switch (data.type) {
        case 'setTalkingState':
            console.log('[YACA-LUA-NUI] setTalkingState empfangen:', data.state);
            const micIndicator = document.getElementById('mic-indicator');
            if (micIndicator) {
                micIndicator.style.backgroundColor = data.state ? 'green' : 'red'; // Grün = spricht, Rot = spricht nicht
            }
            break;

        case 'updateVoiceSettings':
            console.log('[YACA-LUA-NUI] updateVoiceSettings empfangen:', data.payload);
            const rangeIndicator = document.getElementById('range-indicator');
            if (rangeIndicator && data.payload) {
                rangeIndicator.textContent = `Reichweite: ${data.payload.rangeName} (${data.payload.rangeValue}m)`;
            }
            break;

        // Hier könnten später weitere Nachrichten-Typen von Lua behandelt werden
        // z.B. um die gesamte UI ein-/auszublenden:
        // case 'setUIVisible':
        //     const container = document.getElementById('yaca-ui-container');
        //     if (container) {
        //         container.style.display = data.visible ? 'block' : 'none';
        //     }
        //     break;
    }
});