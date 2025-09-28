$(document).ready(function() {
    // Variablen
    let currentTab = "home";
    let appConfigs = [];
    let isDebugMode = false;
    let appElementCache = {}; // Cache für Selektoren
    
    // WICHTIG: Spezifische Element-IDs für jede App
    const appElementIds = {
        "phone": "phone-dialer-screen",      // Phone-App verwendet phone-dialer-screen
        "contacts": "contacts-screen",        // Contacts-App verwendet contacts-screen
        "settings": "settings-screen",         // Settings-App verwendet settings-screen
        "messenger": "messenger-screen"       // Messenger-App verwendet messenger-screen
    };
    
    // Debug-Modus prüfen
    $.post('https://DarkRoses_Phone/checkDebugMode', JSON.stringify({}), function(response) {
        isDebugMode = response && response.debug === true;
        
        if (isDebugMode) {
            console.log("DEBUG MODE AKTIVIERT");
            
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
                    return false;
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
        console.log(`=== FORCE OPEN APP: ${appName} ===`);
        
        // Alle Tabs ausblenden
        $(".phone-tab").removeClass("active");
        console.log("Alle Tabs deaktiviert");
        
        // Spezifische Element-ID für diese App
        const elementId = appElementIds[appName];
        
        if (elementId) {
            const element = $(`#${elementId}`);
            
            if (element.length > 0) {
                console.log(`✓ App-Element gefunden: #${elementId}`);
                element.addClass("active");
                
                // Event für App-spezifische Skripte auslösen
                $(document).trigger("tabChanged", [appName]);
                
                // Callback an Client
                $.post('https://DarkRoses_Phone/switchTab', JSON.stringify({
                    tab: appName
                }));
                
                currentTab = appName;
                
                console.log(`✓ App ${appName} erfolgreich geöffnet`);
            } else {
                console.error(`✗ Element #${elementId} nicht gefunden!`);
            }
        } else {
            console.error(`✗ Keine Element-ID definiert für App: ${appName}`);
        }
        
        // Debug: Zeige aktuellen Status
        setTimeout(() => {
            showActiveElements();
        }, 100);
    }
    
    // Zeigt alle aktiven Elemente an
    function showActiveElements() {
        console.log("=== AKTIVE ELEMENTE ===");
        $(".phone-tab.active").each(function() {
            const id = $(this).attr('id');
            const classes = $(this).attr('class');
            console.log(`Aktiv: #${id} - Klassen: ${classes}`);
        });
        console.log("=====================");
    }
    
    // Zeigt Debug-Informationen an
    function showDebugInfo() {
        console.log("=== PHONE APP DEBUG INFO ===");
        console.log("Aktueller Tab:", currentTab);
        console.log("App-Element-Cache:", appElementCache);
        console.log("App-Konfigurationen:", appConfigs);
        
        console.log("\n=== VERFÜGBARE ELEMENTE ===");
        Object.keys(appElementIds).forEach(appName => {
            const elementId = appElementIds[appName];
            const element = $(`#${elementId}`);
            console.log(`${appName}: #${elementId} - Existiert: ${element.length > 0} - Aktiv: ${element.hasClass('active')}`);
        });
        
        console.log("\n=== ALLE PHONE-TAB ELEMENTE ===");
        $(".phone-tab").each(function() {
            const id = $(this).attr('id');
            const classes = $(this).attr('class');
            const visible = $(this).is(":visible");
            const active = $(this).hasClass("active");
            console.log(`#${id} - Klassen: ${classes} - Sichtbar: ${visible} - Aktiv: ${active}`);
        });
        
        console.log("============================");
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
    
    // Tab wechseln - KOMPLETT NEU GESCHRIEBEN MIT SPEZIFISCHEN IDs
    function switchTab(tab) {
        if (isDebugMode) {
            console.log(`\n=== WECHSLE ZU TAB: ${tab} ===`);
        }
        
        // Alle Tabs ausblenden
        $(".phone-tab").removeClass("active");
        
        if (isDebugMode) {
            console.log("Alle phone-tab Elemente deaktiviert");
        }
        
        if (tab === "home") {
            // Home-Screen anzeigen
            $("#home-screen").addClass("active");
            currentTab = "home";
            
            if (isDebugMode) {
                console.log("✓ Home-Screen aktiviert");
            }
            
            // Event auslösen
            $(document).trigger("tabChanged", ["home"]);
            
            // Callback an Client
            $.post('https://DarkRoses_Phone/switchTab', JSON.stringify({
                tab: "home"
            }));
            
            return;
        }
        
        // Spezifische Element-ID für diese App
        const elementId = appElementIds[tab];
        
        if (!elementId) {
            console.error(`✗ Keine Element-ID definiert für App: ${tab}`);
            console.log("Verfügbare Apps:", Object.keys(appElementIds));
            
            // Fallback zum Home-Screen
            $("#home-screen").addClass("active");
            currentTab = "home";
            return;
        }
        
        // Element suchen und aktivieren
        const element = $(`#${elementId}`);
        
        if (element.length > 0) {
            if (isDebugMode) {
                console.log(`✓ Element gefunden: #${elementId}`);
            }
            
            element.addClass("active");
            currentTab = tab;
            
            if (isDebugMode) {
                console.log(`✓ App ${tab} aktiviert`);
            }
            
            // Event für App-spezifische Skripte auslösen
            $(document).trigger("tabChanged", [tab]);
            
            // Callback an Client
            $.post('https://DarkRoses_Phone/switchTab', JSON.stringify({
                tab: tab
            }));
            
        } else {
            console.error(`✗ Element #${elementId} nicht gefunden für App: ${tab}`);
            
            // Debug: Zeige alle verfügbaren Elemente
            if (isDebugMode) {
                console.log("Verfügbare .phone-tab Elemente:");
                $(".phone-tab").each(function() {
                    console.log(`  - #${$(this).attr('id')}`);
                });
            }
            
            // Fallback zum Home-Screen
            $("#home-screen").addClass("active");
            currentTab = "home";
        }
        
        // Debug: Status nach dem Wechsel anzeigen
        if (isDebugMode) {
            setTimeout(() => {
                showActiveElements();
            }, 100);
        }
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
                
                if (isDebugMode) {
                    console.log("App-Konfigurationen geladen:", appConfigs);
                }
                
                renderAppGrid();
            }
        });
    }
    
    // App-Grid rendern
    function renderAppGrid() {
        if (!appConfigs || appConfigs.length === 0) {
            console.warn("Keine App-Konfigurationen zum Rendern verfügbar");
            return;
        }
        
        // App-Grid leeren
        $("#app-grid").empty();
        
        // Apps sortieren nach ID
        appConfigs.sort((a, b) => a.id - b.id);
        
        if (isDebugMode) {
            console.log("Rendere App-Grid mit Apps:", appConfigs.map(app => `ID:${app.id} ${app.name} (${app.screen})`));
        }
        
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
                        console.log(`\nApp-Icon geklickt: ${appScreen} (${app.name})`);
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
        
        if (isDebugMode) {
            console.log("App-Grid erfolgreich gerendert");
        }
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