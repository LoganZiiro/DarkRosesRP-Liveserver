// Settings App Functionality - Updated with phone positioning
$(document).ready(function() {
    let availableWallpapers = [];
    let isDebugMode = false; // Will be set based on Config.Debug
    let currentThemeMode = 'dark'; // Default value
    
    // Variablen für Telefonposition
    let phonePositionX = 50; // Default Position X (in Prozent)
    let phonePositionY = 50; // Default Position Y (in Prozent)
    let positionChanged = false;
    
    // Check debug mode
    $.post('https://DarkRoses_Phone/checkDebugMode', JSON.stringify({}), function(response) {
        isDebugMode = response.debug === true;
    });
    
    // Debug logging function
    function debugLog(...args) {
        if (isDebugMode) {
            console.log('[Settings]', ...args);
        }
    }
    
    // Load settings when the app is opened
    $(document).on("tabChanged", function(event, tab) {
        if (tab === "settings") {
            loadSettings();
        }
    });
    
    // Load settings
    function loadSettings() {
        // Show loading status
        $("#settings-firstname").text("Loading...");
        $("#settings-lastname").text("Loading...");
        $("#settings-phonenumber").text("Loading...");
        $("#settings-balance").text("Loading...");
        
        // Load wallpapers
        requestAvailableWallpapers();
        
        // Telefonposition laden und Steuerelemente initialisieren
        loadPhonePosition();
        initializePositionControls();
        
        $.post('https://DarkRoses_Phone/getPlayerInfo', JSON.stringify({}), function(playerInfo) {
            if (playerInfo) {
                $("#settings-firstname").text(playerInfo.firstName || "Not available");
                $("#settings-lastname").text(playerInfo.lastName || "Not available");
                $("#settings-phonenumber").text(playerInfo.phoneNumber || "Not available");
                
                // Set theme mode if available
                if (playerInfo.themeMode) {
                    currentThemeMode = playerInfo.themeMode;
                    updateThemeButtons();
                    applyThemeMode(currentThemeMode);
                }
                
                // Format and display balance
                const balance = playerInfo.balance !== undefined ? playerInfo.balance : 0;
                $("#settings-balance").text(balance.toFixed(2) + " $");
                
                // Set color based on balance
                $("#settings-balance").removeClass("balance-positive balance-warning balance-negative");
                if (balance <= 0) {
                    $("#settings-balance").addClass("balance-negative");
                } else if (balance < 5) {
                    $("#settings-balance").addClass("balance-warning");
                } else {
                    $("#settings-balance").addClass("balance-positive");
                }
                
                // Position aktualisieren, wenn vorhanden
                if (playerInfo.positionX !== undefined && playerInfo.positionY !== undefined) {
                    phonePositionX = playerInfo.positionX;
                    phonePositionY = playerInfo.positionY;
                    updatePositionControls();
                }
            } else {
                $("#settings-firstname").text("Error loading");
                $("#settings-lastname").text("Error loading");
                $("#settings-phonenumber").text("Error loading");
                $("#settings-balance").text("Error loading");
                
                // Error handling - try again after 2 seconds
                setTimeout(function() {
                    loadSettings();
                }, 2000);
            }
        }).fail(function() {
            // On network error
            $("#settings-firstname").text("Connection error");
            $("#settings-lastname").text("Please try again");
            $("#settings-phonenumber").text("Error");
            $("#settings-balance").text("Error");
            
            // Try again after 3 seconds
            setTimeout(function() {
                loadSettings();
            }, 3000);
        });
    }
    
    // Update theme buttons
    function updateThemeButtons() {
        $(".theme-btn").removeClass("active");
        if (currentThemeMode === 'dark') {
            $("#theme-dark-btn").addClass("active");
        } else {
            $("#theme-light-btn").addClass("active");
        }
    }
    
    // Apply theme mode
    function applyThemeMode(mode) {
        debugLog("Applying theme mode:", mode);
        
        if (mode === 'light') {
            // Apply light mode
            $("#phone-container").addClass("light-mode");
            
            // Also apply to specific elements inside the phone
            $("#settings-screen").addClass("light-mode");
            $(".app-header").addClass("light-mode");
            $(".settings-content").addClass("light-mode");
        } else {
            // Apply dark mode (default)
            $("#phone-container").removeClass("light-mode");
            
            // Also remove from specific elements inside the phone
            $("#settings-screen").removeClass("light-mode");
            $(".app-header").removeClass("light-mode");
            $(".settings-content").removeClass("light-mode");
        }
    }
    
    // Event listeners for theme buttons
    $("#theme-dark-btn").click(function() {
        currentThemeMode = 'dark';
        updateThemeButtons();
        applyThemeMode(currentThemeMode);
        
        // Send to server
        $.post('https://DarkRoses_Phone/setThemeMode', JSON.stringify({
            themeMode: currentThemeMode
        }));
    });
    
    $("#theme-light-btn").click(function() {
        currentThemeMode = 'light';
        updateThemeButtons();
        applyThemeMode(currentThemeMode);
        
        // Send to server
        $.post('https://DarkRoses_Phone/setThemeMode', JSON.stringify({
            themeMode: currentThemeMode
        }));
    });
    
    // Update wallpaper grid
    function updateWallpaperGrid() {
        debugLog("Updating wallpaper grid with:", availableWallpapers);
        
        // Clear wallpaper grid
        $(".wallpaper-grid").empty();
        
        // Check if wallpapers are available
        if (!availableWallpapers || availableWallpapers.length === 0) {
            debugLog("No wallpapers available");
            $(".wallpaper-grid").append('<div class="no-wallpapers">No wallpapers available</div>');
            return;
        }
        
        // Add all available wallpapers
        availableWallpapers.forEach(function(wallpaper) {
            // Make sure url and name are available
            const url = wallpaper.url || '';
            const name = wallpaper.name || 'Unnamed';
            
            // Check if URL is valid
            if (url.trim() === '') {
                debugLog("Skipping wallpaper with empty URL:", wallpaper);
                return;
            }
            
            debugLog("Adding wallpaper:", name, url);
            
            // Create wallpaper item
            const wallpaperItem = $(`
                <div class="wallpaper-item" data-url="${url}">
                    <span class="wallpaper-name">${name}</span>
                </div>
            `);
            
            // Set background image
            wallpaperItem.css('background-image', `url('${url}')`);
            
            // Add to grid
            $(".wallpaper-grid").append(wallpaperItem);
        });
        
        // Add event listeners for clicks on wallpapers
        $(".wallpaper-item").click(function() {
            const wallpaperUrl = $(this).data("url");
            debugLog("Selected wallpaper:", wallpaperUrl);
            
            // Mark selection
            $('.wallpaper-item').removeClass('selected');
            $(this).addClass('selected');
            
            // Set wallpaper
            $.post('https://DarkRoses_Phone/setWallpaper', JSON.stringify({
                wallpaperUrl: wallpaperUrl
            }));
        });
        
        // Show debug info in grid
        if (isDebugMode) {
            $(".wallpaper-grid").append(`<div class="debug-info">Loaded wallpapers: ${availableWallpapers.length}</div>`);
        }
    }
    
    // Get available wallpapers
    function requestAvailableWallpapers() {
        debugLog("Requesting available wallpapers");
        $.post('https://DarkRoses_Phone/getAvailableWallpapers', JSON.stringify({}), function(response) {
            debugLog("Response from getAvailableWallpapers:", response);
            
            // Check if response exists and handle different response formats
            if (response) {
                if (Array.isArray(response)) {
                    availableWallpapers = response;
                    updateWallpaperGrid();
                } else if (response.wallpapers && Array.isArray(response.wallpapers)) {
                    availableWallpapers = response.wallpapers;
                    updateWallpaperGrid();
                } else {
                    console.error("Unexpected response format:", response);
                    $(".wallpaper-grid").html('<div class="no-wallpapers">Error loading wallpapers</div>');
                }
            } else {
                console.error("No response from server");
                $(".wallpaper-grid").html('<div class="no-wallpapers">No response from server</div>');
            }
        }).fail(function(error) {
            console.error("Failed to get wallpapers:", error);
            $(".wallpaper-grid").html('<div class="no-wallpapers">Connection error</div>');
        });
    }
    
    // Event listener for custom wallpaper
    $("#set-custom-wallpaper-btn").click(function() {
        const wallpaperUrl = $("#custom-wallpaper-url").val().trim();
        
        if (wallpaperUrl !== '') {
            $.post('https://DarkRoses_Phone/setWallpaper', JSON.stringify({
                wallpaperUrl: wallpaperUrl
            }));
        }
    });
    
    // Event listener for resetting wallpaper
    $("#reset-wallpaper-btn").click(function() {
        $.post('https://DarkRoses_Phone/resetWallpaper', JSON.stringify({}));
        $("#custom-wallpaper-url").val('');
    });
    
    // Positionsslider initialisieren
    function initializePositionControls() {
        // Aktuelle Werte setzen
        updatePositionControls();
        
        // Event-Listener für X-Slider
        $("#position-x-slider").on("input", function() {
            const value = parseInt($(this).val());
            phonePositionX = value;
            $("#position-x-value").text(value + "%");
            updatePhonePreview(value, phonePositionY);
            positionChanged = true;
        });
        
        // Event-Listener für Y-Slider
        $("#position-y-slider").on("input", function() {
            const value = parseInt($(this).val());
            phonePositionY = value;
            $("#position-y-value").text(value + "%");
            updatePhonePreview(phonePositionX, value);
            positionChanged = true;
        });
        
        // Event-Listener für Speichern-Button
        $("#save-position-btn").click(function() {
            if (positionChanged) {
                savePhonePosition(phonePositionX, phonePositionY);
                positionChanged = false;
                
                // Aktualisiere tatsächliche Telefonposition erst nach dem Speichern
                $.post('https://DarkRoses_Phone/previewPhonePosition', JSON.stringify({
                    positionX: phonePositionX,
                    positionY: phonePositionY
                }));
            }
        });
        
        // Event-Listener für Zurücksetzen-Button
        $("#reset-position-btn").click(function() {
            phonePositionX = 50;
            phonePositionY = 50;
            $("#position-x-slider").val(50);
            $("#position-y-slider").val(50);
            $("#position-x-value").text("50%");
            $("#position-y-value").text("50%");
            updatePhonePreview(50, 50);
            
            // Direkt speichern und anwenden beim Zurücksetzen
            savePhonePosition(50, 50);
            $.post('https://DarkRoses_Phone/previewPhonePosition', JSON.stringify({
                positionX: 50,
                positionY: 50
            }));
            
            positionChanged = false;
        });
    }
    
    // UI-Elemente für Position aktualisieren
    function updatePositionControls() {
        $("#position-x-slider").val(phonePositionX);
        $("#position-y-slider").val(phonePositionY);
        $("#position-x-value").text(phonePositionX + "%");
        $("#position-y-value").text(phonePositionY + "%");
        
        // Vorschau aktualisieren
        updatePhonePreview(phonePositionX, phonePositionY);
    }
    
    // Telefonvorschau aktualisieren
    function updatePhonePreview(x, y) {
        $(".phone-preview").css({
            "left": x + "%",
            "top": y + "%"
        });
        
        // Live-Vorschau deaktiviert - nur die Miniaturvorschau wird aktualisiert
        // Die tatsächliche Telefonposition wird erst beim Klicken auf "Speichern" aktualisiert
    }
    
    // Telefonposition speichern
    function savePhonePosition(x, y) {
        $.post('https://DarkRoses_Phone/setPhonePosition', JSON.stringify({
            positionX: x,
            positionY: y
        }));
        
        // Benachrichtigung anzeigen (optional)
        if (isDebugMode) {
            debugLog("Telefonposition gespeichert:", x, y);
        }
    }
    
    // Telefonposition laden
    function loadPhonePosition() {
        $.post('https://DarkRoses_Phone/getPhonePosition', JSON.stringify({}), function(response) {
            if (response) {
                phonePositionX = response.positionX !== undefined ? response.positionX : 50;
                phonePositionY = response.positionY !== undefined ? response.positionY : 50;
                
                // UI aktualisieren
                updatePositionControls();
                
                if (isDebugMode) {
                    debugLog("Telefonposition geladen:", phonePositionX, phonePositionY);
                }
            }
        });
    }
    
    // Directly handle messages from the server
    window.addEventListener('message', function(event) {
        var data = event.data;
        
        if (data.action === "setAvailableWallpapers" && data.wallpapers) {
            debugLog("Received wallpapers via window message:", data.wallpapers);
            availableWallpapers = data.wallpapers;
            updateWallpaperGrid();
        } else if (data.action === "setDebugMode") {
            isDebugMode = data.debug === true;
            debugLog("Debug mode set to:", isDebugMode);
        } else if (data.action === "updateThemeMode") {
            currentThemeMode = data.themeMode || 'dark';
            updateThemeButtons();
            applyThemeMode(currentThemeMode);
        } else if (data.action === "show" && data.tab === "settings") {
            // When the phone is shown and the settings tab is active
            setTimeout(function() {
                applyThemeMode(currentThemeMode);
            }, 100);
        } else if (data.action === "updatePhonePosition" && data.positionX !== undefined && data.positionY !== undefined) {
            phonePositionX = data.positionX;
            phonePositionY = data.positionY;
            
            // UI aktualisieren, wenn Settings App geöffnet ist
            if ($("#position-x-slider").length > 0) {
                updatePositionControls();
            }
        }
    });
});