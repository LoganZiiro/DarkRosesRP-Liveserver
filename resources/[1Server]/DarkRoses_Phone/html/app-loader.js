// App-Loader.js
// Dieses Skript lädt dynamisch HTML, CSS und JavaScript für die konfigurierten Apps

$(document).ready(function() {
    // Variablen
    let loadedApps = {};
    let appConfigs = [];
    let isDebugMode = false; // Debug-Flag
    
    // Debug-Modus prüfen
    $.post('https://DarkRoses_Phone/checkDebugMode', JSON.stringify({}), function(response) {
        isDebugMode = response && response.debug === true;
    });
    
    // Debug-Logging Funktion
    function debugLog(...args) {
        if (isDebugMode) {
            console.log('[AppLoader]', ...args);
        }
    }
    
    // App-Konfigurationen laden
    function loadAppConfigs(callback) {
        $.post('https://DarkRoses_Phone/getAppConfigs', JSON.stringify({}), function(response) {
            if (response && Array.isArray(response.apps)) {
                appConfigs = response.apps;
                
                if (typeof callback === 'function') {
                    callback(appConfigs);
                }
            }
        });
    }
    
    // App-Inhalte laden
    function loadAppContents() {
        // Starte mit leerer .app-container
        debugLog("Lade App-Inhalte...");
        $("#app-container").empty();
        
        // Für jede App in der Konfiguration
        appConfigs.forEach(function(app) {
            if (app.enabled && !loadedApps[app.screen]) {
                debugLog(`Lade App: ${app.name} (${app.screen})`);
                
                // Pfad zur App berechnen
                const appPath = `apps/${app.screen}`;
                
                // HTML laden
                $.ajax({
                    url: `${appPath}/app.html`,
                    dataType: 'html',
                    success: function(html) {
                        // BUGFIX: Keine ID-Ersetzung mehr, das hat Probleme verursacht
                        // Wir respektieren jetzt die original HTML-Struktur jeder App
                        
                        // HTML zum Container hinzufügen
                        $("#app-container").append(html);
                        
                        // CSS laden
                        $("<link/>", {
                            rel: "stylesheet",
                            type: "text/css",
                            href: `${appPath}/app.css`
                        }).appendTo("head");
                        
                        // JavaScript laden
                        $.getScript(`${appPath}/app.js`)
                            .done(function() {
                                debugLog(`${app.name} JavaScript geladen`);
                                // Event auslösen, dass die App geladen wurde
                                $(document).trigger("appLoaded", [app.screen]);
                            })
                            .fail(function(jqxhr, settings, exception) {
                                console.error(`Fehler beim Laden von ${app.name} JavaScript:`, exception);
                            });
                        
                        // Markieren, dass die App geladen wurde
                        loadedApps[app.screen] = true;
                        
                        // Zusätzliches Debugging für die Phone-App
                        if (app.screen === 'phone' && isDebugMode) {
                            debugLog("Phone-App HTML geladen. ID-Check:");
                            debugLog("#phone-app-screen exists:", $("#phone-app-screen").length > 0);
                            debugLog("#phone-screen exists:", $("#phone-screen").length > 0);
                            debugLog("#phone-dialer-screen exists:", $("#phone-dialer-screen").length > 0);
                        }

                        if (app.screen === 'messenger' && isDebugMode) {
                            debugLog("Messenger-App HTML geladen. ID-Check:");
                            debugLog("#messenger-screen exists:", $("#messenger-screen").length > 0);
                        }
                    },
                    error: function(xhr, status, error) {
                        console.error(`Fehler beim Laden von ${app.name} HTML:`, error);
                    }
                });
            }
        });
    }
    
    // Beim App-Start die Konfigurationen laden und dann die Apps
    window.addEventListener('message', function(event) {
        var data = event.data;
        
        if (data.action === "show") {
            // App-Konfigurationen laden und dann App-Inhalte
            if (Object.keys(loadedApps).length === 0) {
                loadAppConfigs(function() {
                    loadAppContents();
                });
            }
        }
    });
    
    // Spezielle Debugging-Funktionen für die Phone-App
    $(document).on("appLoaded", function(event, appName) {
        if (appName === 'phone' && isDebugMode) {
            debugLog("Phone-App wurde geladen, prüfe DOM-Struktur:");
            setTimeout(function() {
                const phoneAppElement = $("#phone-app-screen, #phone-dialer-screen");
                debugLog("Phone app elements found:", phoneAppElement.length);
                
                if (phoneAppElement.length > 0) {
                    debugLog("Phone app parent:", phoneAppElement.parent().attr('id'));
                    debugLog("Phone app classes:", phoneAppElement.attr('class'));
                }
                
                // Prüfen, ob die phone-tab Klasse korrekt gesetzt ist
                const phoneTabs = $(".phone-tab");
                debugLog("Total phone-tab elements:", phoneTabs.length);
                phoneTabs.each(function() {
                    debugLog("Tab ID:", $(this).attr('id'));
                });
            }, 500);
        }
    });
});