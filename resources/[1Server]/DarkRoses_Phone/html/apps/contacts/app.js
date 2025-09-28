
// Contacts App Functionality - KOMPLETT mit Anruf-Fix
$(document).ready(function() {
    // Dem System mitteilen, dass wir die Kontakte-App sind
    window.contactsAppLoaded = true;
    
    // Event-Listener für die tabChanged Events
    $(document).on("tabChanged", function(event, tab) {
        if (tab === "contacts") {
            $("#contact-details").addClass("hidden");
            $("#contact-form").addClass("hidden");
            $("#contacts-tab").addClass("active");
            $("#favorites-tab").removeClass("active");

            currentView = 'contacts';
            loadContacts();
            loadOwnPhoneNumber();
        }
    });
    
    let contacts = [];
    let filteredContacts = [];
    let currentView = 'contacts'; // 'contacts' oder 'favorites'
    let isDebugMode = false;
    let ownPhoneNumber = "(555) 618-3489"; // Default
    let currentThemeMode = 'dark'; // Default-Theme
    
    // Hilfsfunktion zur sicheren String-Konvertierung
    function safeString(value, fallback = "") {
        if (value === undefined || value === null) return fallback;
        try {
            return String(value);
        } catch (e) {
            return fallback;
        }
    }
    
    // Debug-Modus prüfen
    $.post('https://DarkRoses_Phone/checkDebugMode', JSON.stringify({}), function(response) {
        isDebugMode = response && response.debug === true;
    });
    
    // Debug-Logging Funktion
    function debugLog(...args) {
        if (isDebugMode) {
            console.log(...args);
        }
    }
    
    // Theme-Modus anwenden
    function applyThemeMode(mode) {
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
    
    // Beim Laden der App - Dialog muss versteckt sein
    $(document).ready(function() {
        $("#contact-details").addClass("hidden");
        $("#contact-form").addClass("hidden");
    });

    $(document).on("tabChanged", function(event, tab) {
        if (tab === "contacts") {
            // Sicherstellen, dass der Dialog versteckt ist
            $("#confirm-dialog").addClass("hidden");
            
            // Theme-Modus abrufen und anwenden
            getThemeMode();
            
            // Normale Funktionen laden
            loadContacts();
            loadOwnPhoneNumber();
        }
    });
    
    // Eigene Confirm-Funktion - Diese Funktion NICHT direkt aufrufen, nur über Event-Handler
    function showConfirmDialog(message, onConfirm, onCancel) {
        // Lösche zuerst jeden vorhandenen Dialog
        $("#confirm-dialog").remove();
        
        // Erzeuge den Dialog komplett neu mit kompaktem Design
        const dialogHTML = `
            <div id="confirm-dialog" class="custom-dialog" style="
                position: absolute;
                top: 0;
                left: 0;
                right: 0;
                bottom: 0;
                background-color: rgba(0, 0, 0, 0.7);
                z-index: 100;
                display: flex;
                justify-content: center;
                align-items: center;">
                <div class="dialog-content" style="
                    background-color: #222;
                    border-radius: 8px;
                    width: 80%;
                    max-width: 250px;
                    padding: 12px;
                    box-shadow: 0 0 10px rgba(0, 0, 0, 0.5);">
                    <h3 style="
                        color: white;
                        margin-top: 0;
                        font-size: 16px;
                        text-align: center;
                        margin-bottom: 8px;">Bestätigung</h3>
                    <p id="confirm-message" style="
                        color: white;
                        font-size: 14px;
                        margin-bottom: 12px;
                        text-align: center;">${message}</p>
                    <div class="dialog-buttons" style="
                        display: flex;
                        justify-content: space-between;">
                        <button id="confirm-cancel-btn" class="dialog-btn" style="
                            background-color: #333;
                            color: white;
                            border: none;
                            padding: 6px 12px;
                            border-radius: 4px;
                            cursor: pointer;
                            flex: 1;
                            margin: 0 4px;
                            font-size: 13px;">Abbrechen</button>
                        <button id="confirm-ok-btn" class="dialog-btn confirm-btn" style="
                            background-color: #e74c3c;
                            color: white;
                            border: none;
                            padding: 6px 12px;
                            border-radius: 4px;
                            cursor: pointer;
                            flex: 1;
                            margin: 0 4px;
                            font-size: 13px;">Löschen</button>
                    </div>
                </div>
            </div>
        `;
        
        // Dialog an den Body anhängen
        $("body").append(dialogHTML);
        
        // Event-Listener für Buttons
        $("#confirm-ok-btn").on("click", function() {
            // Dialog entfernen
            $("#confirm-dialog").remove();
            
            // Bestätigungs-Callback aufrufen
            if (typeof onConfirm === 'function') {
                onConfirm();
            }
        });
        
        $("#confirm-cancel-btn").on("click", function() {
            // Dialog entfernen
            $("#confirm-dialog").remove();
            
            // Abbruch-Callback aufrufen
            if (typeof onCancel === 'function') {
                onCancel();
            }
        });
    }
    
    // Eigene Telefonnummer laden
    function loadOwnPhoneNumber() {
        $.post('https://DarkRoses_Phone/getOwnPhoneNumber', JSON.stringify({}), function(response) {
            if (response && response.number) {
                ownPhoneNumber = response.number;
                $("#own-phone-number").text(ownPhoneNumber);
            }
        });
    }
    
    // Kontakte laden
    function loadContacts() {
        $("#contact-details").addClass("hidden");
        $("#contact-form").addClass("hidden");
        $("#contacts-tab").addClass("active");
        $("#favorites-tab").removeClass("active");
        $("#contacts-list").empty();
        $("#contacts-list").html('<div class="contacts-loading">Kontakte werden geladen...</div>');
        
        $.post('https://DarkRoses_Phone/getContacts', JSON.stringify({}), function(response) {
            if (response && Array.isArray(response.contacts)) {
                // Wandle alle favorite-Werte in entweder 0 oder 1 um und stelle sicher, dass alle erforderlichen Felder existieren
                contacts = (response.contacts || []).map(contact => {
                    if (!contact) return null;
                    
                    return {
                        id: contact.id || 0,
                        name: safeString(contact.name, "Unbenannt"),
                        number: safeString(contact.number, ""),
                        favorite: contact.favorite === true || contact.favorite === 1 || contact.favorite === "1" || contact.favorite === "true" ? 1 : 0,
                        avatar: safeString(contact.avatar, ""),
                        owner: safeString(contact.owner, "")
                    };
                }).filter(Boolean); // Entferne null/undefined Werte
                
                try {
                    filterAndRenderContacts();
                } catch (error) {
                    console.error("Fehler beim Rendern der Kontakte:", error);
                    $("#contacts-list").html('<div class="no-contacts">Fehler beim Anzeigen der Kontakte</div>');
                }
            } else {
                $("#contacts-list").html('<div class="no-contacts">Keine Kontakte gefunden</div>');
            }
        }).fail(function(error) {
            console.error("Fehler beim Laden der Kontakte:", error);
            $("#contacts-list").html('<div class="no-contacts">Fehler beim Laden der Kontakte</div>');
        });
    }
    
    // Kontakte nach Anfangsbuchstaben gruppieren und rendern
    function filterAndRenderContacts() {
        try {
            // Kontakte je nach aktuellem Tab filtern
            if (currentView === 'contacts') {
                filteredContacts = [...contacts];
                $("#contacts-tab").addClass('active');
                $("#favorites-tab").removeClass('active');
            } else {
                // Nur Favoriten anzeigen
                filteredContacts = contacts.filter(contact => contact && contact.favorite === 1);
                
                $("#favorites-tab").addClass('active');
                $("#contacts-tab").removeClass('active');
            }
            
            // Anzeige für leere Favoriten
            if (currentView === 'favorites' && filteredContacts.length === 0) {
                $("#contacts-list").html(`
                    <div class="no-favorites">
                        Keine Favoriten vorhanden
                    </div>
                    <img src="img/phone-mascot.png" alt="Mascot" class="empty-contacts-mascot">
                `);
                return;
            }
            
            // Nach Suchtext filtern, wenn vorhanden
            const searchInput = $("#contact-search");
            const searchText = searchInput && searchInput.val ? safeString(searchInput.val()).toLowerCase() : "";
            
            if (searchText) {
                filteredContacts = filteredContacts.filter(contact => {
                    if (!contact) return false;
                    const nameMatch = safeString(contact.name).toLowerCase().includes(searchText);
                    const numberMatch = safeString(contact.number).includes(searchText);
                    return nameMatch || numberMatch;
                });
            }
            
            // Kontakte alphabetisch sortieren
            filteredContacts.sort((a, b) => {
                if (!a || !b) return 0;
                const nameA = safeString(a.name).toLowerCase();
                const nameB = safeString(b.name).toLowerCase();
                return nameA.localeCompare(nameB);
            });
            
            // Wenn keine Kontakte gefunden wurden
            if (filteredContacts.length === 0) {
                const message = searchText 
                    ? `Keine Kontakte gefunden für "${searchText}"` 
                    : currentView === 'favorites' 
                        ? 'Keine Favoriten vorhanden' 
                        : 'Keine Kontakte vorhanden';
                
                $("#contacts-list").html(`<div class="no-contacts">${message}</div>`);
                return;
            }
            
            // Kontakte nach Anfangsbuchstaben gruppieren
            const groupedContacts = {};
            
            filteredContacts.forEach(contact => {
                if (!contact) return;
                
                // Ersten Buchstaben des Namens als Gruppenschlüssel verwenden
                const firstChar = safeString(contact.name).charAt(0).toUpperCase();
                const firstLetter = firstChar || "#"; // Fallback für leere Namen
                
                if (!groupedContacts[firstLetter]) {
                    groupedContacts[firstLetter] = [];
                }
                
                groupedContacts[firstLetter].push(contact);
            });
            
            // Gruppen alphabetisch sortieren
            const sortedGroups = Object.keys(groupedContacts).sort();
            
            // HTML für Kontaktliste erstellen
            let html = '';
            
            sortedGroups.forEach(group => {
                html += `
                    <div class="contacts-group">
                        <div class="contacts-group-header">${group}</div>
                `;
                
                groupedContacts[group].forEach(contact => {
                    if (!contact) return;
                    
                    // Initialen und Hintergrundfarbe für Avatar
                    const initials = safeString(contact.name).charAt(0).toUpperCase() || "?";
                    const avatarColor = getAvatarColor(contact.name);
                    
                    // Prüfen, ob ein Avatar-Bild vorhanden ist
                    const hasAvatar = contact.avatar && contact.avatar.trim() !== '';
                    const avatarClass = hasAvatar ? 'has-image' : '';
                    const avatarStyle = hasAvatar 
                        ? `background-image: url('${contact.avatar}'); background-color: transparent;` 
                        : `background-color: ${avatarColor};`;
                    
                    html += `
                        <div class="contact-item" data-id="${contact.id}">
                            <div class="contact-avatar ${avatarClass}" style="${avatarStyle}">
                                <span>${initials}</span>
                            </div>
                            <div class="contact-info">
                                <div class="contact-name">${safeString(contact.name)}${contact.favorite === 1 ? ' ★' : ''}</div>
                                <div class="contact-number">${contact.number || 'Keine Nummer'}</div>
                            </div>
                            <button class="contact-call" data-number="${contact.number || ''}">
                                <span class="icon icon-call"></span>
                            </button>
                        </div>
                    `;
                });
                
                html += '</div>';
            });
            
            $("#contacts-list").html(html);
            
            // Event-Listener für Kontakte hinzufügen
            $(".contact-item").click(function(e) {
                // Verhindern, dass der Klick auf den Anruf-Button das Kontaktdetails öffnet
                if ($(e.target).closest('.contact-call').length > 0) {
                    return;
                }
                
                const contactId = $(this).data('id');
                if (contactId) {
                    showContactDetails(contactId);
                }
            });
            
            // Event-Listener für Anruf-Buttons
            $(".contact-call").click(function(e) {
                e.stopPropagation(); // Verhindert, dass der Klick auf den Button die Kontaktdetails öffnet
                const phoneNumber = $(this).data('number');
                
                // Nur anrufen, wenn die Nummer nicht leer ist
                if (phoneNumber) {
                    callContact(phoneNumber);
                } else {
                    // Optional: Notification anzeigen, dass keine Nummer verfügbar ist
                    alert('Keine Telefonnummer verfügbar');
                }
            });
        } catch (error) {
            console.error("Fehler in filterAndRenderContacts:", error);
            $("#contacts-list").html('<div class="no-contacts">Fehler beim Anzeigen der Kontakte</div>');
        }
    }
    
    // Funktion zum Generieren einer Avatarfarbe basierend auf dem Namen
    function getAvatarColor(name) {
        try {
            // Sicherstellen, dass ein Name vorhanden ist
            const nameStr = safeString(name, "Unbenannt");
            
            // Liste von Farben im Material Design Stil
            const colors = [
                '#F44336', '#E91E63', '#9C27B0', '#673AB7', '#3F51B5', 
                '#2196F3', '#03A9F4', '#00BCD4', '#009688', '#4CAF50', 
                '#8BC34A', '#CDDC39', '#FFC107', '#FF9800', '#FF5722'
            ];
            
            // Einfache Hash-Funktion für den Namen
            let hash = 0;
            for (let i = 0; i < nameStr.length; i++) {
                hash = nameStr.charCodeAt(i) + ((hash << 5) - hash);
            }
            
            // Farbe basierend auf dem Hash auswählen
            const index = Math.abs(hash) % colors.length;
            return colors[index];
        } catch (error) {
            console.error("Fehler in getAvatarColor:", error);
            return "#CCCCCC"; // Fallback-Farbe
        }
    }
    
    // Kontaktdetails anzeigen
    function showContactDetails(contactId) {
        try {
            const contact = contacts.find(c => c && c.id === contactId);
            
            if (!contact) {
                debugLog("Kontakt nicht gefunden:", contactId);
                return;
            }
            
            // Kontaktdetails befüllen
            const name = safeString(contact.name, "Unbenannt");
            const avatarColor = getAvatarColor(name);
            const initials = name.charAt(0).toUpperCase() || "?";
            
            $("#detail-name").text(name);
            $("#detail-number").text(contact.number || 'Keine Nummer');
            $("#detail-number-inline").text(contact.number || 'Keine Nummer');
            $("#detail-favorite").text(contact.favorite === 1 ? 'Ja' : 'Nein');
            
            // Avatar anzeigen (Bild oder Initiale)
            const hasAvatar = contact.avatar && contact.avatar.trim() !== '';
            if (hasAvatar) {
                $("#detail-avatar").css({
                    "background-image": `url('${contact.avatar}')`,
                    "background-color": "transparent"
                }).addClass('has-image');
            } else {
                $("#detail-avatar").css({
                    "background-image": "none",
                    "background-color": avatarColor
                }).removeClass('has-image');
            }
            $("#detail-avatar").find("span").text(initials);
            
            // Favoritenstatus aktualisieren
            const favBtn = $("#favorite-contact-btn");
            const favIcon = favBtn.find(".icon");
            const favLabel = favBtn.find(".action-label");
            if (contact.favorite === 1) {
                favIcon.removeClass("icon-star-outline").addClass("icon-star-filled");
                favLabel.text("Entfernen");
            } else {
                favIcon.removeClass("icon-star-filled").addClass("icon-star-outline");
                favLabel.text("Favorit");
            }
            
            // Bearbeiten-Button mit Kontakt-ID versehen
            $("#edit-contact-btn").data("id", contactId);
            $("#delete-contact-btn").data("id", contactId);
            
            // Nur Nummer setzen, wenn vorhanden
            if (contact.number) {
                $("#call-contact-btn").data("number", contact.number).removeClass('disabled');
            } else {
                $("#call-contact-btn").addClass('disabled');
            }
            
            $("#favorite-contact-btn").data("id", contactId).data("favorite", contact.favorite);
            
            // Details anzeigen
            $("#contact-details").removeClass("hidden");
        } catch (error) {
            console.error("Fehler in showContactDetails:", error);
            alert("Fehler beim Anzeigen der Kontaktdetails");
        }
    }
    
    // KORRIGIERTE callContact Funktion - Wechselt automatisch zur Phone App
    function callContact(phoneNumber) {
        if (!phoneNumber || safeString(phoneNumber).trim() === '') {
            debugLog("Leere Telefonnummer, Anruf nicht möglich");
            return;
        }
        
        debugLog("Rufe an:", phoneNumber);
        
        // Direkt zur Phone App wechseln und Anruf starten
        try {
            // Alle Tabs ausblenden
            $(".phone-tab").removeClass("active");
            
            // Phone App aktivieren  
            $("#phone-dialer-screen").addClass("active");
            
            // Kurz warten und dann Anruf starten
            setTimeout(() => {
                const dialedNumber = $("#dialed-number");
                const callBtn = $("#call-btn");
                const keypadBtn = $("#keypad-tab-btn");
                
                if (dialedNumber.length > 0 && callBtn.length > 0) {
                    // Zur Keypad-Ansicht wechseln
                    if (keypadBtn.length > 0) {
                        keypadBtn.click();
                    }
                    
                    // Nummer eingeben und anrufen
                    dialedNumber.val(phoneNumber);
                    
                    setTimeout(() => {
                        callBtn.click();
                    }, 200);
                }
            }, 300);
            
        } catch (error) {
            debugLog("Fehler beim Anruf:", error);
        }
    }
    
    // Event-Listener für die Suche
    $("#contact-search").on("input", function() {
        try {
            filterAndRenderContacts();
        } catch (error) {
            console.error("Fehler bei der Suche:", error);
        }
    });

    $("#contact-name").on("input", function() {
        const nameVal = $(this).val().trim();
        $("#form-name-preview").text(nameVal || "Neuer Kontakt");
        if (!$("#form-avatar-preview").hasClass("has-image")) {
            const initials = nameVal ? nameVal.charAt(0).toUpperCase() : "#";
            $("#form-avatar-preview span").text(initials);
        }
    });

    $("#contact-number").on("input", function() {
        const numberVal = $(this).val().trim();
        $("#form-number-preview").text(numberVal || "Noch keine Nummer");
    });
    
    // Event-Listener für die Tabs
    $(document).on("click", "#contacts-tab", function() {
        try {
            currentView = 'contacts';
            filterAndRenderContacts();
            $("#contacts-tab").addClass("active");
            $("#favorites-tab").removeClass("active");
        } catch (error) {
            console.error("Fehler beim Tab-Wechsel:", error);
        }
    });
    
    $(document).on("click", "#favorites-tab", function() {
        try {
            currentView = 'favorites';
            filterAndRenderContacts();
            $("#favorites-tab").addClass("active");
            $("#contacts-tab").removeClass("active");
        } catch (error) {
            console.error("Fehler beim Tab-Wechsel:", error);
        }
    });
    
    // Event-Listener für das Zurück-Button in den Kontaktdetails
    $("#back-to-contacts-btn").click(function() {
        $("#contact-details").addClass("hidden");
    });
    
    // Alternative für Zurück-Button falls der normale Click-Handler nicht funktioniert
    $(document).on("click", "#back-to-contacts-btn", function() {
        console.log("Zurück-Button über delegierten Handler geklickt");
        $("#contact-details").addClass("hidden");
    });
    
    // Direkter Event-Listener für die Zurück-Buttons in allen Anwendungen
    $(document).on("click", ".back-btn", function() {
        console.log("Allgemeiner Zurück-Button geklickt");
        // Verstecke alle Detailansichten
        $(".contact-details, .contact-form").addClass("hidden");
        // Zur Homescreen-Ansicht wechseln
        $.post('https://DarkRoses_Phone/switchTab', JSON.stringify({
            tab: "home"
        }));
    });
    
    // Event-Listener für den Anruf-Button in den Kontaktdetails
    $("#call-contact-btn").click(function() {
        if ($(this).hasClass('disabled')) {
            alert('Keine Telefonnummer verfügbar');
            return;
        }
        
        const phoneNumber = $(this).data("number");
        callContact(phoneNumber);
    });
    
    // Event-Listener für den Favoriten-Button in den Kontaktdetails
    $("#favorite-contact-btn").click(function() {
        try {
            const contactId = $(this).data("id");
            const isFavorite = $(this).data("favorite");
            
            // Normalisieren des Favoriten-Status auf Zahlen (0/1) für die Datenbank
            const newFavoriteStatus = (isFavorite === 1 || isFavorite === true || isFavorite === "1" || isFavorite === "true") ? 0 : 1;
            
            $.post('https://DarkRoses_Phone/toggleFavoriteContact', JSON.stringify({
                id: contactId,
                favorite: newFavoriteStatus // Explizit 0 oder 1 senden
            }), function(response) {
                if (response && response.success) {
                    // Kontaktliste neu laden
                    loadContacts();
                    const favBtn = $("#favorite-contact-btn");
                    const favIcon = favBtn.find(".icon");
                    const favLabel = favBtn.find(".action-label");
                    if (newFavoriteStatus === 1) {
                        favIcon.removeClass("icon-star-outline").addClass("icon-star-filled");
                        favLabel.text("Entfernen");
                        $("#detail-favorite").text("Ja");
                    } else {
                        favIcon.removeClass("icon-star-filled").addClass("icon-star-outline");
                        favLabel.text("Favorit");
                        $("#detail-favorite").text("Nein");
                    }
                }
            });
        } catch (error) {
            console.error("Fehler beim Umschalten des Favoritenstatus:", error);
        }
    });
    
    // Event-Listener für den Löschen-Button in den Kontaktdetails
    $("#delete-contact-btn").click(function() {
        try {
            const contactId = $(this).data("id");
            
            if (contactId) {
                // Eigenen Dialog anzeigen statt confirm()
                showConfirmDialog("Möchtest du diesen Kontakt wirklich löschen?", function() {
                    // Wenn Bestätigt (OK geklickt)
                    console.log("Lösche Kontakt mit ID:", contactId);
                    
                    // Sende Request zum Löschen des Kontakts
                    $.post('https://DarkRoses_Phone/deleteContact', JSON.stringify({
                        id: contactId
                    }), function(response) {
                        console.log("Lösch-Antwort erhalten:", response);
                        
                        // Schließe Kontaktdetails
                        $("#contact-details").addClass("hidden");
                        
                        // Lade die Kontaktliste neu wenn erfolgreich
                        if (response && response.success) {
                            loadContacts();
                        } else {
                            console.error("Fehler beim Löschen:", response);
                        }
                    }).fail(function(error) {
                        console.error("Netzwerkfehler beim Löschen:", error);
                        // Schließe Kontaktdetails auch bei Fehler
                        $("#contact-details").addClass("hidden");
                    });
                }, function() {
                    // Wenn Abgebrochen (Cancel geklickt)
                    console.log("Löschen abgebrochen");
                });
            }
        } catch (error) {
            console.error("Fehler beim Löschen des Kontakts:", error);
            // Schließe Kontaktdetails auch bei Fehler
            $("#contact-details").addClass("hidden");
        }
    });
    
    // Event-Listener für den Hinzufügen-Button
    $(document).on("click", "#add-contact-btn", function() {
        try {
            // Formular zurücksetzen
            $("#contact-name").val("");
            $("#contact-number").val("");
            $("#contact-avatar-url").val("");
            $("#contact-favorite").prop("checked", false);

            $("#form-name-preview").text("Neuer Kontakt");
            $("#form-number-preview").text("Noch keine Nummer");
            $("#form-avatar-preview").css({
                "background-image": "none",
                "background-color": "rgba(255, 255, 255, 0.12)"
            }).removeClass("has-image");
            $("#form-avatar-preview span").text("#");
            
            // Formular anzeigen
            $("#contact-form").removeClass("hidden");
        } catch (error) {
            console.error("Fehler beim Öffnen des Hinzufügen-Formulars:", error);
        }
    });
    
    // Event-Listener für den Bearbeiten-Button
    $("#edit-contact-btn").click(function() {
        try {
            const contactId = $(this).data("id");
            const contact = contacts.find(c => c && c.id === contactId);
            
            if (!contact) return;
            
            // Formular mit Kontaktdaten füllen
            $("#contact-name").val(safeString(contact.name));
            $("#contact-number").val(safeString(contact.number));
            $("#contact-avatar-url").val(safeString(contact.avatar));
            $("#contact-favorite").prop("checked", contact.favorite === 1);
            
            const displayName = safeString(contact.name, "Kontakt");
            $("#form-name-preview").text(displayName);
            $("#form-number-preview").text(contact.number || "Noch keine Nummer");

            if (contact.avatar && contact.avatar.trim() !== '') {
                $("#form-avatar-preview").css({
                    "background-image": `url('${contact.avatar}')`,
                    "background-color": "transparent"
                }).addClass("has-image");
                $("#form-avatar-preview span").text("");
            } else {
                $("#form-avatar-preview").css({
                    "background-image": "none",
                    "background-color": "rgba(255, 255, 255, 0.12)"
                }).removeClass("has-image");
                const initials = displayName ? displayName.charAt(0).toUpperCase() : "#";
                $("#form-avatar-preview span").text(initials);
            }

            // Formular-Header für Bearbeiten anpassen
            $(".form-header h3").text("Kontakt bearbeiten");
            $("#save-contact-btn").data("mode", "edit").data("id", contactId);
            
            // Bild-Vorschau aktualisieren, falls vorhanden
            if (contact.avatar && contact.avatar.trim() !== '') {
                $(".avatar-preview").css({
                    "background-image": `url('${contact.avatar}')`,
                    "display": "block"
                }).addClass("visible");
            } else {
                $(".avatar-preview").css("display", "none").removeClass("visible");
            }
            
            // Formular anzeigen und Details ausblenden
            $("#contact-form").removeClass("hidden");
            $("#contact-details").addClass("hidden");
        } catch (error) {
            console.error("Fehler beim Bearbeiten des Kontakts:", error);
        }
    });
    
    // Event-Listener für den Abbrechen-Button im Formular
    $("#cancel-contact-btn").click(function() {
        $("#contact-form").addClass("hidden");
    });
    
    // Event-Listener für Bild-URL-Vorschau
    $("#contact-avatar-url").on("input", function() {
        try {
            const url = $(this).val().trim();
            
            // Einfache Prüfung, ob die URL gültig sein könnte
            if (url && url.match(/^https?:\/\//)) {
                // Zeige Vorschaubild, falls vorhanden
                $(".avatar-preview").css({
                    "background-image": `url('${url}')`,
                    "display": "block"
                }).addClass("visible");
                $("#form-avatar-preview").css({
                    "background-image": `url('${url}')`,
                    "background-color": "transparent"
                }).addClass("has-image");
                $("#form-avatar-preview span").text("");
            } else {
                $(".avatar-preview").css({
                    "display": "none"
                }).removeClass("visible");
                $("#form-avatar-preview").css({
                    "background-image": "none",
                    "background-color": "rgba(255, 255, 255, 0.12)"
                }).removeClass("has-image");
                const nameVal = $("#contact-name").val().trim();
                const initials = nameVal ? nameVal.charAt(0).toUpperCase() : "#";
                $("#form-avatar-preview span").text(initials);
            }
        } catch (error) {
            console.error("Fehler bei der Bildvorschau:", error);
        }
    });
    
    // Event-Listener für den Speichern-Button im Formular
    $("#save-contact-btn").click(function() {
        try {
            const name = $("#contact-name").val().trim();
            const number = $("#contact-number").val().trim();
            const avatar = $("#contact-avatar-url").val().trim();
            const favorite = $("#contact-favorite").is(":checked") ? 1 : 0;
            const mode = $(this).data("mode") || "add";
            const id = $(this).data("id");
            
            // Validierung
            if (!name) {
                alert("Bitte gib einen Namen ein.");
                return;
            }
            
            if (!number) {
                alert("Bitte gib eine Telefonnummer ein.");
                return;
            }
            
            // Avatar URL validieren
            if (avatar && !avatar.match(/^https?:\/\//)) {
                alert("Bitte gib eine gültige URL ein (beginnend mit http:// oder https://)");
                return;
            }
            
            // Daten für den Server vorbereiten
            const contactData = {
                name: name,
                number: number,
                avatar: avatar,
                favorite: favorite
            };
            
            // Je nach Modus verschiedene Endpoints aufrufen
            if (mode === "edit") {
                contactData.id = id;
                
                $.post('https://DarkRoses_Phone/updateContact', JSON.stringify(contactData), function(response) {
                    if (response && response.success) {
                        // Kontaktliste neu laden
                        loadContacts();
                        // Formular ausblenden
                        $("#contact-form").addClass("hidden");
                        // Formular zurücksetzen
                        $(".form-header h3").text("Neuer Kontakt");
                        $("#save-contact-btn").data("mode", "add").removeData("id");
                    }
                });
            } else {
                $.post('https://DarkRoses_Phone/addContact', JSON.stringify(contactData), function(response) {
                    if (response && response.success) {
                        // Kontaktliste neu laden
                        loadContacts();
                        // Formular ausblenden
                        $("#contact-form").addClass("hidden");
                    }
                });
            }
        } catch (error) {
            console.error("Fehler beim Speichern des Kontakts:", error);
            alert("Fehler beim Speichern des Kontakts");
        }
    });
    
    // Direkte Nachricht vom Server empfangen
    window.addEventListener('message', function(event) {
        try {
            const data = event.data;
            
            if (data && data.action === "updateContacts") {
                // Kontakte aktualisieren, wenn sich etwas geändert hat
                loadContacts();
            }
            
            // Sicherstellen, dass der Bestätigungsdialog bei neuen Nachrichten versteckt wird
            if (data && data.action === "show") {
                // Wenn die App wieder angezeigt wird, Hidden-Status zurücksetzen
                $("#confirm-dialog").addClass("hidden");
                $("#contact-form").addClass("hidden");
                $("#contact-details").addClass("hidden");
                
                // Wenn der aktuelle Tab "contacts" ist, Daten neu laden
                if (data.tab === "contacts") {
                    // Theme-Modus abrufen und anwenden
                    getThemeMode();
                    
                    // Kontakte neu laden
                    loadContacts();
                    loadOwnPhoneNumber();
                }
            }
            
            // Theme-Modus aktualisieren, wenn er von einer anderen App geändert wurde
            if (data && data.action === "updateThemeMode") {
                currentThemeMode = data.themeMode || 'dark';
                applyThemeMode(currentThemeMode);
            }
        } catch (error) {
            console.error("Fehler bei der Verarbeitung der Nachricht:", error);
        }
    });
    
    // Sicherstellen, dass der Dialog beim Laden versteckt ist
    $("#confirm-dialog").addClass("hidden");
});