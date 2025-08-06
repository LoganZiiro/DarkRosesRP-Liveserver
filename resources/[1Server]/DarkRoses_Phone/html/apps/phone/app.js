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
    
    // Lautsprecher-UI aktualisieren
    function updateSpeakerUI() {
        const speakerBtn = $("#speaker-toggle-btn");
        const speakerIcon = $("#speaker-icon");
        const speakerIndicator = $("#speaker-indicator");
        const speakerHint = $("#speaker-hint");
        
        if (activeCall && activeCall.status === 'active') {
            // Lautsprecher-Button nur bei aktiven Anrufen anzeigen
            if (speakerAvailable) {
                speakerBtn.removeClass('hidden');
                
                // Button-Status aktualisieren
                if (isSpeakerMode) {
                    speakerBtn.addClass('active');
                    speakerIcon.attr('src', 'img/speaker-on-icon.png');
                    speakerIcon.attr('alt', 'Lautsprecher aus');
                    
                    // Indikator anzeigen
                    speakerIndicator.removeClass('hidden').addClass('active');
                } else {
                    speakerBtn.removeClass('active');
                    speakerIcon.attr('src', 'img/speaker-off-icon.png');
                    speakerIcon.attr('alt', 'Lautsprecher an');
                    
                    // Indikator verstecken
                    speakerIndicator.addClass('hidden').removeClass('active');
                }
                
                // Hinweis nur am Anfang des Anrufs zeigen
                if (!isSpeakerMode && !speakerHint.hasClass('shown-once')) {
                    speakerHint.removeClass('hidden');
                    
                    // Nach 5 Sekunden wieder verstecken
                    setTimeout(() => {
                        speakerHint.addClass('hidden').addClass('shown-once');
                    }, 5000);
                }
            } else {
                speakerBtn.addClass('hidden');
                speakerIndicator.addClass('hidden');
                speakerHint.addClass('hidden');
            }
        } else {
            // Bei inaktiven Anrufen alles verstecken
            speakerBtn.addClass('hidden');
            speakerIndicator.addClass('hidden');
            speakerHint.addClass('hidden');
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
    
    // Eingehenden Anruf anzeigen
    function showIncomingCall(caller) {
        debugLog('Eingehender Anruf von:', caller);
        
        // Avatar initialisieren
        const initials = caller.name ? caller.name.charAt(0).toUpperCase() : '#';
        const avatarColor = getAvatarColor(caller.name || caller.number);
        
        // Avatar anzeigen
        $(".call-avatar").css('background-color', avatarColor);
        $(".call-avatar span").text(initials);
        
        // Name und Nummer anzeigen
        $("#call-info-name").text(caller.name || 'Unbekannt');
        $("#call-info-number").text(caller.number || '');
        
        // Anrufstatus setzen
        $("#call-status-text").text('Eingehender Anruf');
        $("#call-timer").addClass('hidden');
        
        // Button-Sichtbarkeit anpassen für eingehenden Anruf
        $("#accept-call-btn").removeClass('hidden'); // Annahme-Button anzeigen
        $("#end-call-btn").removeClass('hidden');     // Ablehnungs-Button anzeigen
        $("#speaker-toggle-btn").addClass('hidden');  // Lautsprecher-Button verstecken
        
        // Dialog anzeigen
        $("#call-info-dialog").removeClass('hidden');
        
        // Aktiven Anruf setzen
        activeCall = {
            number: caller.number,
            name: caller.name,
            direction: 'incoming',
            status: 'ringing'
        };
        
        // Lautsprecher-Status laden für zukünftige Verwendung
        loadSpeakerStatus();
    }
    
    // Ausgehenden Anruf starten
    function startOutgoingCall(number) {
        debugLog('Starte ausgehenden Anruf:', number);
        
        // Kontakt für die Nummer suchen
        $.post('https://DarkRoses_Phone/findContactByNumber', JSON.stringify({
            number: number
        }), function(response) {
            const contact = response && response.contact;
            
            // Avatar initialisieren
            const initials = contact && contact.name ? contact.name.charAt(0).toUpperCase() : '#';
            const avatarColor = getAvatarColor(contact ? contact.name : number);
            
            // Avatar anzeigen
            $(".call-avatar").css('background-color', avatarColor);
            $(".call-avatar span").text(initials);
            
            // Name und Nummer anzeigen
            $("#call-info-name").text(contact ? contact.name : number);
            $("#call-info-number").text(number);
            
            // Anrufstatus setzen
            $("#call-status-text").text('Anrufen...');
            $("#call-timer").addClass('hidden');
            
            // Button-Sichtbarkeit anpassen für ausgehenden Anruf
            $("#accept-call-btn").addClass('hidden');  // Annahme-Button ausblenden
            $("#end-call-btn").removeClass('hidden');  // Nur Auflegen anzeigen
            $("#speaker-toggle-btn").addClass('hidden'); // Lautsprecher-Button verstecken
            
            // Dialog anzeigen
            $("#call-info-dialog").removeClass('hidden');
            
            // Aktiven Anruf setzen
            activeCall = {
                number: number,
                name: contact ? contact.name : number,
                direction: 'outgoing',
                status: 'calling'
            };
            
            // Anruf an Server senden
            $.post('https://DarkRoses_Phone/startCall', JSON.stringify({
                number: number
            }));
            
            // Lautsprecher-Status laden
            loadSpeakerStatus();
        });
    }
    
    // Anruf annehmen
    function acceptCall() {
        if (!activeCall) return;
        
        debugLog('Anruf angenommen:', activeCall.number);
        
        // Anrufstatus aktualisieren
        activeCall.status = 'active';
        $("#call-status-text").text('Anruf aktiv');
        $("#call-timer").removeClass('hidden');
        
        // Button-Sichtbarkeit anpassen für aktiven Anruf
        $("#accept-call-btn").addClass('hidden');  // Annahme-Button ausblenden
        $("#end-call-btn").removeClass('hidden');  // Nur Auflegen anzeigen
        
        // Timer starten
        startCallTimer();
        
        // Server benachrichtigen
        $.post('https://DarkRoses_Phone/acceptCall', JSON.stringify({
            number: activeCall.number
        }));
        
        // Lautsprecher-UI aktualisieren
        setTimeout(() => {
            loadSpeakerStatus();
            updateSpeakerUI();
        }, 500);
    }
    
    // Anruf beenden
    function endCall() {
        if (!activeCall) return;
        
        debugLog('Anruf beendet:', activeCall.number);
        
        // Server benachrichtigen
        $.post('https://DarkRoses_Phone/endCall', JSON.stringify({
            number: activeCall.number,
            duration: callDuration
        }));
        
        // Timer stoppen
        stopCallTimer();
        
        // Dialog ausblenden
        $("#call-info-dialog").addClass('hidden');
        
        // Lautsprecher-Status zurücksetzen
        isSpeakerMode = false;
        updateSpeakerUI();
        
        // Anruf zurücksetzen
        activeCall = null;
        
        // Anrufliste neu laden
        loadCallHistory();
    }
    
    // Anruf ablehnen
    function rejectCall() {
        if (!activeCall) return;
        
        debugLog('Anruf abgelehnt:', activeCall.number);
        
        // Server benachrichtigen
        $.post('https://DarkRoses_Phone/rejectCall', JSON.stringify({
            number: activeCall.number
        }));
        
        // Dialog ausblenden
        $("#call-info-dialog").addClass('hidden');
        
        // Anruf zurücksetzen
        activeCall = null;
        
        // Anrufliste neu laden
        loadCallHistory();
    }
    
    // Timer für Anrufdauer starten
    function startCallTimer() {
        callDuration = 0;
        updateCallTimerDisplay();
        
        callTimer = setInterval(function() {
            callDuration++;
            updateCallTimerDisplay();
        }, 1000);
    }
    
    // Timer für Anrufdauer stoppen
    function stopCallTimer() {
        if (callTimer) {
            clearInterval(callTimer);
            callTimer = null;
        }
    }
    
    // Anruf-Timer anzeigen
    function updateCallTimerDisplay() {
        const minutes = Math.floor(callDuration / 60);
        const seconds = callDuration % 60;
        
        const formattedMinutes = String(minutes).padStart(2, '0');
        const formattedSeconds = String(seconds).padStart(2, '0');
        
        $("#call-timer").text(`${formattedMinutes}:${formattedSeconds}`);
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
                    <div class="call-item" data-number="${call.num}">
                        <div class="call-avatar" style="background-color: ${avatarColor}">
                            <span>${initials}</span>
                        </div>
                        <div class="call-info">
                            <div class="call-name">${call.name || call.num}</div>
                            <div class="call-details">
                                <span class="call-type ${callTypeClass}">
                                    <img src="${callTypeIcon}" class="call-type-icon">
                                </span>
                                <span class="call-time">${callTime}</span>
                            </div>
                        </div>
                        <button class="call-action" data-number="${call.num}">
                            <img src="img/call-icon.png" alt="Anrufen">
                        </button>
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
    $("#end-call-btn").click(function() {
        if (activeCall) {
            if (activeCall.status === 'ringing' && activeCall.direction === 'incoming') {
                rejectCall();
            } else {
                endCall();
            }
        }
    });

    // Event-Listener für Annehmen-Button
    $("#accept-call-btn").click(function() {
        if (activeCall && activeCall.status === 'ringing' && activeCall.direction === 'incoming') {
            acceptCall();
        }
    });
    
    // YACA LAUTSPRECHER EVENT-LISTENER
    
    // Lautsprecher-Toggle Event
    $("#speaker-toggle-btn").click(function() {
        if (!activeCall || activeCall.status !== 'active') {
            return;
        }
        
        // Button-Animation
        $(this).addClass('switching');
        setTimeout(() => {
            $(this).removeClass('switching');
        }, 500);
        
        // Toggle-Request an Server senden
        $.post('https://DarkRoses_Phone/toggleSpeaker', JSON.stringify({}), function(response) {
            if (response && response.success) {
                isSpeakerMode = response.speakerMode;
                updateSpeakerUI();
                
                if (isDebugMode) {
                    console.log('[Speaker] Toggle erfolgreich:', isSpeakerMode);
                }
            }
        });
    });
    
    // Tooltip für Lautsprecher-Button
    $("#speaker-toggle-btn").hover(
        function() {
            $(this).attr('title', isSpeakerMode ? 'Lautsprecher ausschalten' : 'Lautsprecher einschalten');
        }
    );
    
    // Nachrichten vom Server empfangen
    window.addEventListener('message', function(event) {
        const data = event.data;
        
        if (data.action === "incomingCall") {
            // Eingehenden Anruf anzeigen
            showIncomingCall({
                name: data.name,
                number: data.number
            });
        } else if (data.action === "callAccepted") {
            // Anruf wurde angenommen
            acceptCall();
        } else if (data.action === "callEnded") {
            // Anruf wurde beendet
            endCall();
        } else if (data.action === "callRejected") {
            // Anruf wurde abgelehnt
            rejectCall();
        } else if (data.action === "updateCallHistory") {
            // Anrufliste aktualisieren
            loadCallHistory();
        } else if (data.action === "updateThemeMode") {
            // Theme-Modus aktualisieren
            currentThemeMode = data.themeMode || 'dark';
            applyThemeMode(currentThemeMode);
        } else if (data.action === "show" && data.tab === "phone") {
            // Wenn das Telefon angezeigt wird und die phone-Tab aktiv ist
            debugLog('Phone app visible via "show" message');
            setTimeout(function() {
                initializePhoneApp();
                applyThemeMode(currentThemeMode);
            }, 100);
        } else if (data.action === "speakerStatusChanged") {
            // Lautsprecher-Status vom Server aktualisiert
            isSpeakerMode = data.enabled || false;
            updateSpeakerUI();
            
            if (isDebugMode) {
                console.log('[Speaker] Status vom Server aktualisiert:', isSpeakerMode);
            }
        } else if (data.action === "phoneAnimationChanged") {
            // Animation-Änderung vom Animation-System
            if (data.animationType === 'speaker') {
                // Telefon wurde weggesteckt - UI entsprechend anpassen
                if (activeCall && activeCall.status === 'active') {
                    // Kurze Verzögerung für Lautsprecher-Aktivierung
                    setTimeout(() => {
                        loadSpeakerStatus();
                    }, 200);
                }
            } else if (data.animationType === 'calling' && isSpeakerMode) {
                // Telefon wurde wieder rausgeholt - Lautsprecher deaktiviert
                setTimeout(() => {
                    loadSpeakerStatus();
                }, 200);
            }
        }
    });
    
    // Keyboard-Eingabe für Tastatur
    $(document).keydown(function(e) {
        // Nur wenn die Tastatur aktiv ist
        if (currentTab !== 'keypad') {
            // Keyboard-Shortcuts für Lautsprecher
            if (activeCall && activeCall.status === 'active') {
                // 'S' für Speaker Toggle
                if (e.key.toLowerCase() === 's' && speakerAvailable) {
                    e.preventDefault();
                    $("#speaker-toggle-btn").click();
                }
                
                // 'L' für Lautsprecher Toggle (alternative)
                if (e.key.toLowerCase() === 'l' && speakerAvailable) {
                    e.preventDefault();
                    $("#speaker-toggle-btn").click();
                }
                
                // 'H' für Hide/Hold (Telefon wegstecken/rausholen)
                if (e.key.toLowerCase() === 'h') {
                    e.preventDefault();
                    $("#speaker-toggle-btn").click();
                }
            }
            return;
        }
        
        const key = e.key;
        
        // Nummern, * und # zulassen
        if (/^[0-9*#]$/.test(key)) {
            handleKeypadInput(key);
        } else if (key === 'Backspace') {
            // Letztes Zeichen löschen
            const input = $("#dialed-number");
            input.val(input.val().slice(0, -1));
        } else if (key === 'Enter') {
            // Anrufen
            const number = $("#dialed-number").val();
            if (number && number.trim() !== '') {
                startOutgoingCall(number);
            }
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
});