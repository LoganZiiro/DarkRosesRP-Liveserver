$(document).ready(function() {
    // Variablen
    let currentTab = "home";
    let appConfigs = [];
    let isDebugMode = false;
    let appElementCache = {}; // Cache für Selektoren
    
    // App-ID-Mapping für spezielle Fälle
    const appIdMapping = {
        "phone": ["phone-dialer-screen", "phone-app-screen", "phone-screen"], // Versuche verschiedene IDs
        "contacts": ["contacts-screen"]
    };
    
    // Debug-Modus prüfen
    $.post('https://DarkRoses_Phone/checkDebugMode', JSON.stringify({}), function(response) {
        isDebugMode = response && response.debug === true;
        
        if (isDebugMode) {
            // Debug-Klasse hinzufügen
            $("#phone-container").addClass("debug-mode");
            
            // Positions-Indikator hinzufügen, falls nicht vorhanden
            if ($("#phone-container .phone-position-indicator").length === 0) {
                $("#phone-container").append('<div class="phone-position-indicator">Position: 50%, 50%</div>');
            }
            
            // Debug-Tasten-Listener für direkte App-Auswahl
            $(document).keydown(function(e) {
                // Alt+P wechselt direkt zur Phone-App
                if (e.altKey && e.key === 'p') {
                    console.log("ALT+P gedrückt: Versuche Phone-App zu öffnen");
                    forceOpenApp("phone");
                    return false; // Verhindere Standard-Browser-Verhalten
                }
                // Alt+C wechselt direkt zur Kontakte-App
                if (e.altKey && e.key === 'c') {
                    console.log("ALT+C gedrückt: Versuche Kontakte-App zu öffnen");
                    forceOpenApp("contacts");
                    return false;
                }
                // Alt+D zeigt Debug-Infos
                if (e.altKey && e.key === 'd') {
                    showDebugInfo();
                    return false;
                }
            });
        }
    });
    
    // Forciert das Öffnen einer App (Debug-Funktion)
    function forceOpenApp(appName) {
        console.log(`Forciere Öffnen von App: ${appName}`);
        
        // Alle Tabs ausblenden
        $(".phone-tab").removeClass("active");
        
        // Mögliche IDs für diese App
        const possibleIds = appIdMapping[appName] || [`${appName}-screen`];
        
        // Versuche jede mögliche ID
        let appFound = false;
        
        possibleIds.forEach(id => {
            const element = $(`#${id}`);
            if (element.length > 0) {
                console.log(`App-Element gefunden mit ID: #${id}`);
                element.addClass("active");
                appFound = true;
                
                // Event für App-spezifische Skripte auslösen
                $(document).trigger("tabChanged", [appName]);
                
                // Callback an Client
                $.post('https://DarkRoses_Phone/switchTab', JSON.stringify({
                    tab: appName
                }));
                
                // Cache aktualisieren
                appElementCache[appName] = id;
                currentTab = appName;
            }
        });
        
        if (!appFound) {
            console.error(`Keine App-Elemente gefunden für: ${appName}`);
            console.log("Verfügbare Tabs:", $(".phone-tab").map(function() { 
                return "#" + $(this).attr("id"); 
            }).get());
            
            // Zurück zum Home-Screen als Fallback
            $("#home-screen").addClass("active");
            currentTab = "home";
        }
    }
    
    // Zeigt Debug-Informationen an
    function showDebugInfo() {
        console.log("=== PHONE APP DEBUG INFO ===");
        console.log("Aktueller Tab:", currentTab);
        console.log("App-Element-Cache:", appElementCache);
        console.log("Alle phone-tab Elemente:", $(".phone-tab").map(function() { 
            return {
                id: $(this).attr("id"),
                classes: $(this).attr("class"),
                visible: $(this).is(":visible"),
                active: $(this).hasClass("active")
            };
        }).get());
    }
    
    // NUI Nachrichten vom Client empfangen
    window.addEventListener('message', function(event) {
        var data = event.data;
        
        if (data.action === "show") {
            $("#phone-container").removeClass("hidden");
            updateTime();
            
            // Hintergrundbild setzen, wenn verfügbar
            if (data.wallpaper) {
                $("#phone-screen").css("background-image", `url(${data.wallpaper})`);
            }
            
            // Tab wechseln wenn nötig
            if (data.tab) {
                switchTab(data.tab);
            } else {
                // Default zum Home-Screen, wenn kein Tab angegeben wurde
                switchTab("home");
            }
            
            // App-Konfigurationen laden, falls nicht bereits geladen
            if (appConfigs.length === 0) {
                loadAppConfigs();
            }
        } else if (data.action === "hide") {
            $("#phone-container").addClass("hidden");
        } else if (data.action === "updateWallpaper") {
            // Hintergrundbild aktualisieren
            $("#phone-screen").css("background-image", `url(${data.wallpaper})`);
        } else if (data.action === "setAppConfigs") {
            // App-Konfigurationen empfangen
            appConfigs = data.apps;
            renderAppGrid();
        } else if (data.action === "setPhonePosition" && data.posX !== undefined && data.posY !== undefined) {
            // Telefonposition aktualisieren
            setPhonePosition(data.posX, data.posY);
        } else if (data.action === "updatePhonePosition" && data.positionX !== undefined && data.positionY !== undefined) {
            // Benachrichtigung über Positionsänderung aus den Einstellungen
            if (isDebugMode) {
                console.log("Phone position updated:", data.positionX, data.positionY);
            }
        } else if (data.action === "setDebugMode") {
            // Debug-Modus setzen
            isDebugMode = data.debug === true;
            
            if (isDebugMode) {
                $("#phone-container").addClass("debug-mode");
                initializePositionDebug();
            } else {
                $("#phone-container").removeClass("debug-mode");
                $(".phone-position-indicator").remove();
            }
        }
    });
    
    // Telefonposition setzen (aus NUI-Nachricht)
    function setPhonePosition(posX, posY) {
        $("#phone-container").css({
            "left": posX + "px",
            "top": posY + "px",
            "transform": "none" // Überschreibt die transform: translate(-50%, -50%)
        });
        
        // Debug-Anzeige aktualisieren
        if (isDebugMode) {
            $(".phone-position-indicator").text(`Position: ${Math.round(posX)}px, ${Math.round(posY)}px`);
        }
    }
    
    // Initialisiere Debug-Anzeige für die Position
    function initializePositionDebug() {
        if (isDebugMode) {
            // Debug-Klasse hinzufügen
            $("#phone-container").addClass("debug-mode");
            
            // Positions-Indikator hinzufügen, falls nicht vorhanden
            if ($("#phone-container .phone-position-indicator").length === 0) {
                $("#phone-container").append('<div class="phone-position-indicator">Position: 50%, 50%</div>');
            }
        }
    }
    
    // Zeit aktualisieren
    function updateTime() {
        const date = new Date();
        let hours = date.getHours();
        let minutes = date.getMinutes();
        
        // Führende Nullen hinzufügen
        hours = hours < 10 ? "0" + hours : hours;
        minutes = minutes < 10 ? "0" + minutes : minutes;
        
        $("#phone-time").text(`${hours}:${minutes}`);
        
        // Zeit alle Minute aktualisieren
        setTimeout(updateTime, 60000);
    }
    
    // Tab wechseln - VERBESSERTE FUNKTION
    function switchTab(tab) {
        if (isDebugMode) {
            console.log("Wechsle zu Tab:", tab);
        }
        
        // Alle Tabs ausblenden
        $(".phone-tab").removeClass("active");
        
        // BEGINN FIX: Direkter Check für Phone-App
        if (tab === "phone") {
            // SPEZIALBEHANDLUNG FÜR DIE PHONE-APP
            // Suche explizit nach den Phone-App-Elementen
            const phoneElement = $("#phone-dialer-screen, #phone-app-screen, #phone-screen").first();
            
            if (phoneElement.length > 0) {
                if (isDebugMode) {
                    console.log("PHONE APP AKTIVIERT:", phoneElement.attr('id'));
                }
                
                // Sicherstellen, dass wir zuerst alle anderen App-Screens verstecken
                $("#contacts-screen").removeClass("active");
                $(".phone-tab").not(phoneElement).removeClass("active");
                
                // Phone App aktivieren
                phoneElement.addClass("active");
                
                // Event auslösen
                $(document).trigger("tabChanged", ["phone"]);
                
                // Aktuellen Tab setzen
                currentTab = "phone";
                
                // Callback an Client
                $.post('https://DarkRoses_Phone/switchTab', JSON.stringify({
                    tab: "phone"
                }));
                
                return; // Frühzeitiger Return, um andere Logik zu überspringen
            } else {
                console.error("Keine Phone-App-Elemente gefunden!");
            }
        }
        // ENDE FIX
        
        if (tab === "home") {
            // Home-Screen anzeigen
            $("#home-screen").addClass("active");
        } else {
            // Den entsprechenden App-Screen finden und anzeigen
            const appElement = $(`#${tab}-screen`);
            
            if (appElement.length > 0) {
                appElement.addClass("active");
            } else {
                console.warn(`App-Screen mit ID #${tab}-screen nicht gefunden!`);
                
                // Zurück zum Home-Screen, wenn die App nicht gefunden wurde
                $("#home-screen").addClass("active");
                tab = "home";
            }
        }
        
        currentTab = tab;
        
        // Event für App-spezifische Skripte auslösen
        $(document).trigger("tabChanged", [tab]);
        
        // Callback an Client
        $.post('https://DarkRoses_Phone/switchTab', JSON.stringify({
            tab: tab
        }));
    }
    
    // Home-Button
    $("#home-btn").click(function() {
        switchTab("home");
    });
    
    // Zurück-Buttons für dynamisch geladene Apps
    $(document).on("click", ".back-btn", function() {
        switchTab("home");
    });
    
    // App-Konfigurationen laden
    function loadAppConfigs() {
        $.post('https://DarkRoses_Phone/getAppConfigs', JSON.stringify({}), function(response) {
            if (response && Array.isArray(response.apps)) {
                appConfigs = response.apps;
                renderAppGrid();
            }
        });
    }
    
    // App-Grid rendern
    function renderAppGrid() {
        // App-Grid leeren
        $("#app-grid").empty();
        
        // Apps sortieren nach ID
        appConfigs.sort((a, b) => a.id - b.id);
        
        // Höchste App-ID ermitteln für das Grid-Layout
        const maxId = Math.max(...appConfigs.map(app => app.id), 0);
        
        // Erstelle ein Array von 1 bis maxId, um auch leere Plätze zu berücksichtigen
        const positions = Array.from({ length: maxId }, (_, i) => i + 1);
        
        // Für jede Position im Grid
        positions.forEach(position => {
            // Suche die App mit dieser ID
            const app = appConfigs.find(a => a.id === position);
            
            // Wenn eine App gefunden wurde und sie aktiviert ist
            if (app && app.enabled) {
                // App-Icon erstellen
                const appIcon = $(`
                    <div class="app-icon" data-app="${app.screen}">
                        <img src="${app.icon}" alt="${app.name}">
                        <span>${app.name}</span>
                    </div>
                `);
                
                // Event-Listener hinzufügen
                appIcon.click(function() {
                    const appScreen = $(this).data("app");
                    
                    if (isDebugMode) {
                        console.log("App geklickt:", appScreen);
                    }
                    
                    switchTab(appScreen);
                });
                
                // Zum Grid hinzufügen
                $("#app-grid").append(appIcon);
            } else {
                // Leeren Platz erstellen
                $("#app-grid").append('<div class="app-icon empty"></div>');
            }
        });
    }
    
    // Telefon schließen (ESC)
    document.onkeyup = function(data) {
        if (data.which == 27) { // ESC
            $.post('https://DarkRoses_Phone/closePhone', JSON.stringify({}));
            $("#phone-container").addClass("hidden");
        }
    };
    
    // Debug-Anzeige für Position initialisieren
    initializePositionDebug();
});