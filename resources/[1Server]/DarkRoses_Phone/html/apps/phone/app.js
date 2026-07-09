// Phone App Functionality with Theme Support & YACA Speaker
$(document).ready(function() {
    // Variablen
    let callHistory = [];
    let currentTab = 'history';
    let isDebugMode = false;
    let activeCall = null;
    let callTimer = null;
    let callDuration = 0;
    let currentThemeMode = 'dark'; // Default theme
    let ownPhoneNumber = "(555) 618-3489"; // Default
    let phoneAppInitialized = false; // Flag zur Kontrolle der Initialisierung
    
    // YACA Lautsprecher Variablen
    let isSpeakerMode = false;
    let speakerAvailable = false;
    
    // Debug-Modus prüfen
    $.post('https://DarkRoses_Phone/checkDebugMode', JSON.stringify({}), function(response) {
        isDebugMode = response && response.debug === true;
    });
    
    // Debug-Logging Funktion
    function debugLog(...args) {
        if (isDebugMode) {
            console.log('[PhoneApp]', ...args);
        }
    }
    
    // Theme-Modus anwenden
    function applyThemeMode(mode) {
        debugLog('Applying theme mode to phone app:', mode);
        if (mode === 'light') {
            $("#phone-container").addClass("light-mode");
        } else {
            $("#phone-container").removeClass("light-mode");
        }
    }
    
    // Theme-Modus abrufen
    function getThemeMode() {
        $.post('https://DarkRoses_Phone/getThemeMode', JSON.stringify({}), function(response) {
            if (response && response.themeMode) {
                currentThemeMode = response.themeMode;
                applyThemeMode(currentThemeMode);
            }
        });
    }
    
    // Eigene Telefonnummer laden
    function loadOwnPhoneNumber() {
        $.post('https://DarkRoses_Phone/getOwnPhoneNumber', JSON.stringify({}), function(response) {
            if (response && response.number) {
                ownPhoneNumber = response.number;
            }
        });
    }
    
    // YACA Lautsprecher-Status laden
    function loadSpeakerStatus() {
        $.post('https://DarkRoses_Phone/getSpeakerStatus', JSON.stringify({}), function(response) {
            if (response) {
                isSpeakerMode = response.enabled || false;
                speakerAvailable = response.available || false;

                updateSpeakerUI();

                if (isDebugMode) {
                    console.log('[Speaker] Status geladen:', response);
                }
            }
        });
    }

    function updateSpeakerUI() {
        const isActiveCall = activeCall && activeCall.status === 'active';
        const canUseSpeaker = speakerAvailable && isActiveCall;

        speakerToggleBtn.toggleClass('disabled', !canUseSpeaker);

        if (!canUseSpeaker) {
            isSpeakerMode = false;
            updateSpeakerUIState(false);
        } else {
            updateSpeakerUIState(isSpeakerMode);
        }
    }
    
    // Initialisierungsfunktion für die App
    function initializePhoneApp() {
        if (phoneAppInitialized) return; // Vermeide mehrfache Initialisierung
        
        debugLog('Initialisiere Phone App...');
        
        // Theme-Modus abrufen und anwenden
        getThemeMode();
        
        // Anrufliste laden
        loadCallHistory();
        
        // Eigene Nummer laden
        loadOwnPhoneNumber();
        
        // Lautsprecher-Status laden
        loadSpeakerStatus();
        
        // Initial den History-Tab aktivieren
        switchTab('history');
        
        // App als initialisiert markieren
        phoneAppInitialized = true;
        
        debugLog('Phone App erfolgreich initialisiert.');
    }
    
    // App initialisieren, wenn sie geöffnet wird
    $(document).on("tabChanged", function(event, tab) {
        debugLog('Tab changed:', tab);
        
        if (tab === "phone") {
            debugLog('Phone App geöffnet');
            
            // WICHTIG: Verzögerung hinzufügen, um sicherzustellen, dass alle Elemente geladen sind
            setTimeout(function() {
                initializePhoneApp();
            }, 100);
        }
    });
    
    const callDialog = $("#call-info-dialog");
    const callAvatar = $("#call-avatar");
    const callInfoName = $("#call-info-name");
    const callInfoNumber = $("#call-info-number");
    const callStatusText = $("#call-status-text");
    const callSessionTimer = $("#call-session-timer");
    const muteToggleBtn = $("#mute-toggle-btn");
    const groupCallBtn = $("#group-call-btn");
    const speakerToggleBtn = $("#speaker-toggle-btn");
    const acceptCallBtn = $("#accept-call-btn");
    const endCallBtn = $("#end-call-btn");

    function showCallDialog() {
        callDialog.removeClass("hidden");
    }

    function hideCallDialog() {
        callDialog.addClass("hidden");
    }

    function updateTimerVisibility(isVisible) {
        callSessionTimer.toggleClass("hidden", !isVisible);
    }

    function setTimerDisplay(value) {
        callSessionTimer.text(value);
    }

    function updateMuteUI(isMuted) {
        muteToggleBtn.attr("data-state", isMuted ? "on" : "off");
        muteToggleBtn.toggleClass("active", isMuted);
    }

    function updateSpeakerUIState(isActive) {
        speakerToggleBtn.attr("data-state", isActive ? "on" : "off");
        speakerToggleBtn.toggleClass("active", isActive);
    }

    function resetCallControls() {
        updateMuteUI(false);
        updateSpeakerUIState(false);
        groupCallBtn.addClass("disabled");
        $("#group-invite-panel").addClass("hidden");
        $("#call-participants-row").addClass("hidden").empty();
    }

    // Gruppenanruf: Teilnehmerliste rendern und verwalten
    function updateGroupCallUI() {
        const isActiveCall = activeCall && activeCall.status === 'active' && !activeCall.isGroupInvite;
        groupCallBtn.toggleClass('disabled', !isActiveCall);
        if (!isActiveCall) {
            $("#group-invite-panel").addClass("hidden");
        }
    }

    function renderParticipants() {
        const row = $("#call-participants-row");

        if (!activeCall || !activeCall.participants || activeCall.participants.length <= 2) {
            row.addClass("hidden").empty();
            return;
        }

        callInfoName.text('Gruppenanruf');
        callInfoNumber.text(activeCall.participants.length + ' Teilnehmer');

        let html = '';
        activeCall.participants.forEach(p => {
            const isSelf = p.number === ownPhoneNumber;
            const label = isSelf ? 'Du' : (p.name || p.number);
            const initials = label.charAt(0).toUpperCase();
            const avatarColor = getAvatarColor(label);
            const stateClass = p.status === 'active' ? 'active' : 'ringing';

            html += `
                <div class="participant-chip ${stateClass}" title="${label}">
                    <span class="participant-avatar" style="background-color: ${avatarColor}">${initials}</span>
                    <span class="participant-name">${label}</span>
                </div>
            `;
        });

        row.removeClass("hidden").html(html);
    }

    function resolveParticipantName(number) {
        $.post('https://DarkRoses_Phone/findContactByNumber', JSON.stringify({
            number: number
        }), function(response) {
            if (response && response.contact && activeCall && activeCall.participants) {
                const p = activeCall.participants.find(pp => pp.number === number);
                if (p) {
                    p.name = response.contact.name;
                    renderParticipants();
                }
            }
        });
    }

    function ensureParticipantsInitialized() {
        if (!activeCall) return;
        if (!activeCall.participants) {
            activeCall.participants = [
                { number: ownPhoneNumber, name: 'Du', status: 'active', isHost: true },
                { number: activeCall.number, name: activeCall.name, status: 'active', isHost: false }
            ];
        }
    }

    function addOrUpdateParticipant(number, status, name) {
        if (!activeCall) return;
        ensureParticipantsInitialized();

        const existing = activeCall.participants.find(p => p.number === number);
        if (existing) {
            existing.status = status;
            if (name) existing.name = name;
        } else {
            activeCall.participants.push({ number: number, name: name || number, status: status, isHost: false });
            resolveParticipantName(number);
        }

        renderParticipants();
    }

    function removeParticipant(number) {
        if (!activeCall || !activeCall.participants) return;
        activeCall.participants = activeCall.participants.filter(p => p.number !== number);
        renderParticipants();
    }

    function handleMuteToggle() {
        if (!activeCall || activeCall.status !== "active") return;

        const isMuted = muteToggleBtn.attr("data-state") === "on";
        const newState = !isMuted;
        updateMuteUI(newState);

        $.post('https://DarkRoses_Phone/toggleMute', JSON.stringify({
            muted: newState
        }));
    }

    function handleSpeakerToggle() {
        if (!activeCall || activeCall.status !== 'active') {
            return;
        }

        speakerToggleBtn.addClass('switching');
        setTimeout(() => {
            speakerToggleBtn.removeClass('switching');
        }, 500);

        $.post('https://DarkRoses_Phone/toggleSpeaker', JSON.stringify({}), function(response) {
            if (response && response.success) {
                isSpeakerMode = response.speakerMode;
                updateSpeakerUIState(isSpeakerMode);

                if (isDebugMode) {
                    console.log('[Speaker] Toggle erfolgreich:', isSpeakerMode);
                }
            }
        });
    }

    muteToggleBtn.on("click", handleMuteToggle);
    speakerToggleBtn.on("click", handleSpeakerToggle);

    function populateCallHeader(name, number) {
        const initials = name ? name.charAt(0).toUpperCase() : '#';
        const avatarColor = getAvatarColor(name || number);

        callAvatar.css('background-color', avatarColor);
        callAvatar.find('span').text(initials);
        callInfoName.text(name || 'Unbekannt');
        callInfoNumber.text(number || '');
    }

    function showIncomingCall(caller) {
        populateCallHeader(caller.name, caller.number);

        callStatusText.text('Eingehender Anruf');
        updateTimerVisibility(false);

        acceptCallBtn.removeClass('hidden');
        endCallBtn.removeClass('hidden');
        speakerToggleBtn.addClass('hidden');
        updateMuteUI(false);

        showCallDialog();

        activeCall = {
            number: caller.number,
            name: caller.name,
            direction: 'incoming',
            status: 'ringing'
        };

        loadSpeakerStatus();
    }

    function startOutgoingCall(number) {
        $.post('https://DarkRoses_Phone/findContactByNumber', JSON.stringify({
            number: number
        }), function(response) {
            const contact = response && response.contact;
            const displayName = contact ? contact.name : number;

            populateCallHeader(displayName, number);

            callStatusText.text('Anrufen...');
            updateTimerVisibility(false);

            acceptCallBtn.addClass('hidden');
            endCallBtn.removeClass('hidden');
            speakerToggleBtn.addClass('hidden');
            updateMuteUI(false);

            showCallDialog();

            activeCall = {
                number: number,
                name: displayName,
                direction: 'outgoing',
                status: 'calling'
            };

            $.post('https://DarkRoses_Phone/startCall', JSON.stringify({
                number: number
            }));

            loadSpeakerStatus();
        });
    }

    function acceptCall() {
        if (!activeCall) return;

        activeCall.status = 'active';
        callStatusText.text('Anruf aktiv');
        updateTimerVisibility(true);

        acceptCallBtn.addClass('hidden');
        endCallBtn.removeClass('hidden');
        speakerToggleBtn.removeClass('hidden');
        updateSpeakerUI();

        ensureParticipantsInitialized();
        renderParticipants();
        updateGroupCallUI();

        startCallTimer();

        $.post('https://DarkRoses_Phone/acceptCall', JSON.stringify({
            number: activeCall.number
        }));

        setTimeout(() => {
            loadSpeakerStatus();
        }, 500);
    }

    function endCall() {
        if (!activeCall) return;

        $.post('https://DarkRoses_Phone/endCall', JSON.stringify({
            number: activeCall.number,
            duration: callDuration
        }));

        stopCallTimer();
        hideCallDialog();

        isSpeakerMode = false;
        updateSpeakerUIState(false);
        updateMuteUI(false);
        resetCallControls();

        activeCall = null;
        loadCallHistory();
    }

    function rejectCall() {
        if (!activeCall) return;

        $.post('https://DarkRoses_Phone/rejectCall', JSON.stringify({
            number: activeCall.number
        }));

        hideCallDialog();
        resetCallControls();
        activeCall = null;
        loadCallHistory();
    }

    // Gruppenanruf: eingehende Einladung anzeigen
    function showIncomingGroupCall(data) {
        populateCallHeader(data.number, data.number);

        callStatusText.text('Gruppenanruf-Einladung');
        updateTimerVisibility(false);

        acceptCallBtn.removeClass('hidden');
        endCallBtn.removeClass('hidden');
        speakerToggleBtn.addClass('hidden');
        groupCallBtn.addClass('disabled');
        updateMuteUI(false);

        showCallDialog();

        activeCall = {
            id: data.id,
            number: data.number,
            name: data.number,
            direction: 'incoming',
            status: 'ringing',
            isGroupInvite: true,
            participants: (data.participants || []).map(p => ({
                number: p.number,
                name: p.number,
                status: p.status,
                isHost: p.isHost
            }))
        };

        renderParticipants();
    }

    // Gruppenanruf-Einladung annehmen
    function acceptGroupCallInvite() {
        if (!activeCall || !activeCall.isGroupInvite) return;

        $.post('https://DarkRoses_Phone/acceptGroupCall', JSON.stringify({}), function(response) {
            if (response && response.success) {
                activeCall.status = 'active';
                activeCall.direction = 'incoming';
                activeCall.isGroupInvite = false;

                callStatusText.text('Anruf aktiv');
                updateTimerVisibility(true);

                acceptCallBtn.addClass('hidden');
                endCallBtn.removeClass('hidden');
                speakerToggleBtn.removeClass('hidden');
                updateSpeakerUI();

                if (response.participants && response.participants.length) {
                    activeCall.participants = response.participants.map(p => ({
                        number: p.number,
                        name: p.number === ownPhoneNumber ? 'Du' : p.number,
                        status: p.status,
                        isHost: p.isHost
                    }));
                }

                renderParticipants();
                updateGroupCallUI();
                startCallTimer();

                setTimeout(() => {
                    loadSpeakerStatus();
                }, 500);
            } else {
                hideCallDialog();
                resetCallControls();
                activeCall = null;
            }
        });
    }

    // Gruppenanruf-Einladung ablehnen
    function rejectGroupCall() {
        if (!activeCall) return;

        $.post('https://DarkRoses_Phone/rejectGroupCall', JSON.stringify({}));

        hideCallDialog();
        resetCallControls();
        activeCall = null;
    }

    function startCallTimer() {
        callDuration = 0;
        setTimerDisplay("00:00");

        callTimer = setInterval(function() {
            callDuration++;
            const minutes = Math.floor(callDuration / 60);
            const seconds = callDuration % 60;
            setTimerDisplay(`${String(minutes).padStart(2, '0')}:${String(seconds).padStart(2, '0')}`);
        }, 1000);
    }

    function stopCallTimer() {
        if (callTimer) {
            clearInterval(callTimer);
            callTimer = null;
        }
        updateTimerVisibility(false);
    }

    // Funktion zum Generieren einer Avatarfarbe basierend auf dem Namen/Nummer
    function getAvatarColor(text) {
        // Liste von Farben im Material Design Stil
        const colors = [
            '#F44336', '#E91E63', '#9C27B0', '#673AB7', '#3F51B5', 
            '#2196F3', '#03A9F4', '#00BCD4', '#009688', '#4CAF50', 
            '#8BC34A', '#CDDC39', '#FFC107', '#FF9800', '#FF5722'
        ];
        
        // Einfache Hash-Funktion für den Text
        let hash = 0;
        const str = String(text || '');
        for (let i = 0; i < str.length; i++) {
            hash = str.charCodeAt(i) + ((hash << 5) - hash);
        }
        
        // Farbe basierend auf dem Hash auswählen
        const index = Math.abs(hash) % colors.length;
        return colors[index];
    }
    
    // Anrufliste laden
    function loadCallHistory() {
        $(".call-list").html('<div class="calls-loading">Anrufliste wird geladen...</div>');
        
        $.post('https://DarkRoses_Phone/getCallHistory', JSON.stringify({}), function(response) {
            if (response && Array.isArray(response.calls)) {
                callHistory = response.calls;
                renderCallHistory();
            } else {
                $(".call-list").html('<div class="no-calls">Keine Anrufe gefunden</div>');
            }
        }).fail(function() {
            $(".call-list").html('<div class="no-calls">Fehler beim Laden der Anrufliste</div>');
        });
    }
    
    // Anrufliste rendern
    function renderCallHistory() {
        if (!callHistory || callHistory.length === 0) {
            $(".call-list").html('<div class="no-calls">Keine Anrufe gefunden</div>');
            return;
        }
        
        // Nach Datum gruppieren
        const groupedCalls = {};
        
        // Aktuelles Datum für Vergleiche
        const now = new Date();
        const today = new Date(now.getFullYear(), now.getMonth(), now.getDate()).getTime();
        const yesterday = today - 86400000; // 1 Tag in Millisekunden
        
        callHistory.forEach(call => {
            // Parse und formatieren des Anrufdatums
            const callDate = new Date(call.time * 1000);
            const callDay = new Date(callDate.getFullYear(), callDate.getMonth(), callDate.getDate()).getTime();
            
            let dateGroup;
            
            if (callDay === today) {
                dateGroup = 'Heute';
            } else if (callDay === yesterday) {
                dateGroup = 'Gestern';
            } else {
                // Formatiertes Datum für ältere Anrufe
                dateGroup = callDate.toLocaleDateString('de-DE', {
                    day: '2-digit',
                    month: '2-digit',
                    year: 'numeric'
                });
            }
            
            if (!groupedCalls[dateGroup]) {
                groupedCalls[dateGroup] = [];
            }
            
            groupedCalls[dateGroup].push(call);
        });
        
        // HTML für Anrufliste erstellen
        let html = '';
        
        // Gruppen in Reihenfolge durchgehen (Heute, Gestern, ältere Daten)
        const groupOrder = Object.keys(groupedCalls).sort((a, b) => {
            if (a === 'Heute') return -1;
            if (b === 'Heute') return 1;
            if (a === 'Gestern') return -1;
            if (b === 'Gestern') return 1;
            return 0;
        });
        
        groupOrder.forEach(group => {
            html += `
                <div class="call-group">
                    <div class="call-group-header">${group}</div>
            `;
            
            // Anrufe innerhalb der Gruppe nach Zeit sortieren (neueste zuerst)
            const sortedCalls = groupedCalls[group].sort((a, b) => b.time - a.time);
            
            sortedCalls.forEach(call => {
                // Anruftyp-Icon und Farbe bestimmen
                let callTypeClass, callTypeIcon;
                
                if (call.type === 'incoming' && call.duration > 0) {
                    callTypeClass = 'call-type-incoming';
                    callTypeIcon = 'img/incoming-call-icon.png';
                } else if (call.type === 'outgoing') {
                    callTypeClass = 'call-type-outgoing';
                    callTypeIcon = 'img/outgoing-call-icon.png';
                } else {
                    callTypeClass = 'call-type-missed';
                    callTypeIcon = 'img/missed-call-icon.png';
                }
                
                // Uhrzeit formatieren
                const callTime = new Date(call.time * 1000).toLocaleTimeString('de-DE', {
                    hour: '2-digit',
                    minute: '2-digit'
                });
                
                // Initialen für Avatar
                const initials = call.name ? call.name.charAt(0).toUpperCase() : call.num.charAt(0);
                const avatarColor = getAvatarColor(call.name || call.num);
                
                // Anruf-Item HTML
                html += `
                    <div class="call-item" data-number="${call.num}" data-name="${call.name || ""}">
                        <div class="call-avatar" style="background-color: ${avatarColor}">
                            <span>${initials}</span>
                        </div>
                        <div class="call-info">
                            <div class="call-name">${(call.name || call.num)}${call.favorite === 1 ? ' ★' : ''}</div>
                            <div class="call-details">
                                <span class="call-type ${call.type}"><span class="call-type-icon">${call.type === 'incoming' ? '↑' : call.type === 'outgoing' ? '↓' : '✖'}</span>${call.typeLabel || ''}</span>
                                <span class="call-time">${callTime}</span>
                            </div>
                        </div>
                        <button class="call-action" data-number="${call.num}"><span class="icon icon-call"></span></button>
                    </div>
                `;
            });
            
            html += '</div>';
        });
        
        $(".call-list").html(html);
        
        // Event-Listener für Anruf-Buttons
        $(".call-action").click(function(e) {
            e.stopPropagation();
            const number = $(this).data('number');
            if (number) {
                startOutgoingCall(number);
            }
        });
        
        // Event-Listener für Klick auf Anruf-Item
        $(".call-item").click(function() {
            const number = $(this).data('number');
            if (number) {
                // Kontakt-Details anzeigen wenn verfügbar, sonst anrufen
                $.post('https://DarkRoses_Phone/findContactByNumber', JSON.stringify({
                    number: number
                }), function(response) {
                    if (response && response.contact) {
                        // Kontakt gefunden - Details anzeigen
                        // (Diese Funktion müsste in der contacts App implementiert sein)
                        $.post('https://DarkRoses_Phone/showContactDetails', JSON.stringify({
                            id: response.contact.id
                        }));
                    } else {
                        // Kein Kontakt gefunden - Anrufen
                        startOutgoingCall(number);
                    }
                });
            }
        });
    }
    
    // Tastatur-Eingabe verarbeiten
    function handleKeypadInput(key) {
        const input = $("#dialed-number");
        input.val(input.val() + key);
    }
    
    // Tastatur-Eingabe löschen
    function clearKeypadInput() {
        $("#dialed-number").val('');
    }
    
    // Tab wechseln
    function switchTab(tab) {
        currentTab = tab;
        
        debugLog('Switching to tab:', tab);
        
        // Tab-Buttons aktualisieren
        $(".tab-btn").removeClass('active');
        
        // Inhalte ausblenden
        $(".phone-content").removeClass('active');
        
        if (tab === 'history') {
            $("#history-tab-btn").addClass('active');
            $("#call-history").addClass('active');
            // Anrufliste neu laden
            loadCallHistory();
        } else if (tab === 'keypad') {
            $("#keypad-tab-btn").addClass('active');
            $("#keypad").addClass('active');
        }
    }
    
    // Event-Listener für Tab-Buttons
    $("#history-tab-btn").click(function() {
        debugLog('History tab button clicked');
        switchTab('history');
    });
    
    $("#keypad-tab-btn").click(function() {
        debugLog('Keypad tab button clicked');
        switchTab('keypad');
    });
    
    // Event-Listener für Tastatur-Buttons
    $(".keypad-btn").click(function() {
        const key = $(this).data('key');
        handleKeypadInput(key);
    });
    
    // Event-Listener für Löschen-Button
    $("#clear-number-btn").click(function() {
        clearKeypadInput();
    });
    
    // Event-Listener für Anrufen-Button
    $("#call-btn").click(function() {
        const number = $("#dialed-number").val();
        if (number && number.trim() !== '') {
            startOutgoingCall(number);
        }
    });
    
    // Event-Listener für Auflegen-Button
    endCallBtn.click(function() {
        if (activeCall) {
            if (activeCall.isGroupInvite) {
                rejectGroupCall();
            } else if (activeCall.status === 'ringing' && activeCall.direction === 'incoming') {
                rejectCall();
            } else {
                endCall();
            }
        }
    });

    // Event-Listener für Annehmen-Button
    acceptCallBtn.click(function() {
        if (activeCall && activeCall.status === 'ringing') {
            if (activeCall.isGroupInvite) {
                acceptGroupCallInvite();
            } else if (activeCall.direction === 'incoming') {
                acceptCall();
            }
        }
    });

    // Gruppenanruf: Einladen-Panel öffnen/schließen
    groupCallBtn.on("click", function() {
        if (groupCallBtn.hasClass("disabled")) return;
        $("#group-invite-panel").toggleClass("hidden");
        $("#group-invite-number").val('').focus();
    });

    $("#group-invite-send-btn").on("click", function() {
        const number = $("#group-invite-number").val();
        if (!number || number.trim() === '') return;

        const trimmedNumber = number.trim();

        $.post('https://DarkRoses_Phone/inviteToGroupCall', JSON.stringify({
            number: trimmedNumber
        }), function(response) {
            if (response && response.success) {
                addOrUpdateParticipant(trimmedNumber, 'ringing');
                $("#group-invite-number").val('');
                $("#group-invite-panel").addClass("hidden");
            }
        });
    });

    $("#group-invite-number").on("keydown", function(e) {
        if (e.key === "Enter") {
            e.preventDefault();
            $("#group-invite-send-btn").click();
        }
    });

    // Keyboard-Eingabe für Tastatur
    $(document).keydown(function(e) {
        if (currentTab !== 'keypad') {
            if (activeCall && activeCall.status === 'active' && speakerAvailable) {
                if (['s', 'l', 'h'].includes(e.key.toLowerCase())) {
                    e.preventDefault();
                    speakerToggleBtn.click();
                }
            }
            return;
        }

        const key = e.key;

        if (/^[0-9*#]$/.test(key)) {
            handleKeypadInput(key);
        } else if (key === 'Backspace') {
            const input = $("#dialed-number");
            input.val(input.val().slice(0, -1));
        } else if (key === 'Enter') {
            const number = $("#dialed-number").val();
            if (number && number.trim() !== '') {
                startOutgoingCall(number);
            }
        }
    });

    window.addEventListener('message', function(event) {
        const data = event.data;

        if (data.action === "incomingCall") {
            showIncomingCall({
                name: data.name,
                number: data.number
            });
        } else if (data.action === "callAccepted") {
            acceptCall();
        } else if (data.action === "callEnded") {
            endCall();
        } else if (data.action === "callRejected") {
            rejectCall();
        } else if (data.action === "speakerStatusChanged") {
            isSpeakerMode = data.enabled || false;
            updateSpeakerUIState(isSpeakerMode);
        } else if (data.action === "muteStatusChanged") {
            updateMuteUI(!!data.muted);
        } else if (data.action === "incomingGroupCall") {
            showIncomingGroupCall({
                number: data.number,
                id: data.id,
                participants: data.participants
            });
        } else if (data.action === "groupParticipantJoined") {
            addOrUpdateParticipant(data.number, 'active');
        } else if (data.action === "groupParticipantLeft") {
            removeParticipant(data.number);
        }
    });
    
    // Debug-Funktionen für Lautsprecher
    if (isDebugMode) {
        window.debugSpeaker = function() {
            console.log('=== SPEAKER DEBUG ===');
            console.log('isSpeakerMode:', isSpeakerMode);
            console.log('speakerAvailable:', speakerAvailable);
            console.log('activeCall:', activeCall);
            console.log('Button visible:', !$("#speaker-toggle-btn").hasClass('hidden'));
            console.log('Indicator visible:', !$("#speaker-indicator").hasClass('hidden'));
            console.log('====================');
        };
        
        // Tastenkombination Alt+S für Speaker-Debug
        $(document).keydown(function(e) {
            if (e.altKey && e.key.toLowerCase() === 's') {
                window.debugSpeaker();
            }
        });
    }
    
    // Force-Initialisierung, wenn alles geladen ist
    $(window).on('load', function() {
        debugLog('Window load event - checking if phone app is visible');
        if ($("#phone-dialer-screen").is(":visible")) {
            debugLog('Phone App ist sichtbar beim Window load');
            initializePhoneApp();
        }
        
        // Zusätzliche Verzögerung, um sicherzustellen, dass die Initialisierung durchgeführt wird
        setTimeout(function() {
            if ($("#phone-dialer-screen").is(":visible") && !phoneAppInitialized) {
                debugLog('Phone App ist sichtbar nach Verzögerung - initialisiere jetzt');
                initializePhoneApp();
            }
        }, 500);
    });
    
    // WICHTIG: Sofort versuchen zu initialisieren, wenn das DOM bereit ist
    setTimeout(function() {
        if ($("#phone-dialer-screen").is(":visible")) {
            debugLog('Phone App ist sichtbar beim Dokument ready');
            initializePhoneApp();
        }
    }, 100);
    
    // Global verfügbare Funktionen für externe Nutzung
    window.showIncomingCall = showIncomingCall;
    window.acceptCall = acceptCall;
    window.endCall = endCall;
    window.rejectCall = rejectCall;
    window.initializePhoneApp = initializePhoneApp;

    const callSearchInput = $("#call-search");
    const dialerSearchRow = $("#dialer-search-row");
    const callHistoryPanel = $("#call-history");
    const keypadPanel = $("#keypad");

    function showHistoryPanel() {
        callHistoryPanel.removeClass("hidden").addClass("active");
        keypadPanel.removeClass("active").addClass("hidden");
        $("#history-tab-btn").addClass("active");
        $("#keypad-tab-btn").removeClass("active");
        dialerSearchRow.show();
    }

    function showKeypadPanel() {
        callHistoryPanel.removeClass("active").addClass("hidden");
        keypadPanel.removeClass("hidden").addClass("active");
        $("#history-tab-btn").removeClass("active");
        $("#keypad-tab-btn").addClass("active");
        dialerSearchRow.hide();
    }

    function renderKeypad() {
        const keypadGrid = $(".keypad-grid");
        const keys = [
            { key: "1", sub: "" },
            { key: "2", sub: "ABC" },
            { key: "3", sub: "DEF" },
            { key: "4", sub: "GHI" },
            { key: "5", sub: "JKL" },
            { key: "6", sub: "MNO" },
            { key: "7", sub: "PQRS" },
            { key: "8", sub: "TUV" },
            { key: "9", sub: "WXYZ" },
            { key: "*", sub: "" },
            { key: "0", sub: "+" },
            { key: "#", sub: "" }
        ];

        keypadGrid.empty();

        keys.forEach(({ key, sub }) => {
            const button = $(`
                <button class="keypad-btn" data-key="${key}">
                    <span class="digit">${key}</span>
                    ${sub ? `<span class="digit-sub">${sub}</span>` : ""}
                </button>
            `);
            keypadGrid.append(button);
        });
    }

    $("#history-tab-btn").on("click", showHistoryPanel);
    $("#keypad-tab-btn").on("click", showKeypadPanel);

    showHistoryPanel();

    $("#dialed-number").on("focus", showKeypadPanel);
    $(".dialer-search-bar input").on("focus", showHistoryPanel);

    callSearchInput.on("input", function() {
        const value = $(this).val().toLowerCase();
        $(".call-item").each(function() {
            const text = $(this).text().toLowerCase();
            $(this).toggle(text.includes(value));
        });
    });

    renderKeypad();

    $(document).on("click", ".keypad-btn", function() {
        const key = $(this).data("key");
        const input = $("#dialed-number");
        input.val(input.val() + key);
        input.trigger("input");
    });
});