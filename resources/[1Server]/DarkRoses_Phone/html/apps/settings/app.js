// Settings App Functionality - Updated with phone positioning
$(document).ready(function() {
    let availableWallpapers = [];
    let isDebugMode = false; // Will be set based on Config.Debug
    let currentThemeMode = 'dark'; // Default value
    
    // Variablen für Telefonposition
    let phonePositionX = 50; // Default Position X (in Prozent)
    let phonePositionY = 50; // Default Position Y (in Prozent)
    let positionChanged = false;
    
    // Zustandsvariablen für Drag-Modus
    let isPositionModeActive = false;
    let isDraggingPhone = false;
    let dragOffsetX = 0;
    let dragOffsetY = 0;
    let dragPointerId = null;
    let lastPreviewSentAt = 0;
    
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
    
    // Panel Navigation
    const PANEL_ORDER = ["appearance", "wallpaper", "position"];
    let activePanel = "appearance";

    function setActivePanel(panel) {
        if (activePanel === panel) return;

        $(".settings-menu-item").removeClass("active");
        $(`.settings-menu-item[data-target="${panel}"]`).addClass("active");

        $(".settings-panel").removeClass("active");
        $(`.settings-panel[data-panel="${panel}"]`).addClass("active");

        activePanel = panel;
    }

    $(document).on("click", ".settings-menu-item", function() {
        const target = $(this).data("target");
        if (PANEL_ORDER.includes(target)) {
            setActivePanel(target);
        }
    });

    // Load settings
    function loadSettings() {
        // Show loading status
        $("#settings-phonenumber").text("Tel.: Loading...");
        $("#settings-balance").text("Guthaben: Loading...");
        $("#settings-fullname").text("Wird geladen...");
        $("#settings-avatar-letter").text("-");
        
        // Load wallpapers
        requestAvailableWallpapers();
        
        // Telefonposition laden und Steuerelemente initialisieren
        loadPhonePosition();
        initializePositionControls();
        
        $.post('https://DarkRoses_Phone/getPlayerInfo', JSON.stringify({}), function(playerInfo) {
            if (playerInfo) {
                const firstName = playerInfo.firstName || "Not available";
                const lastName = playerInfo.lastName || "Not available";
                const phoneNumber = playerInfo.phoneNumber || "Not available";
                $("#settings-phonenumber").text(`Tel.: ${phoneNumber}`);

                const fullName = `${firstName} ${lastName}`.trim();
                $("#settings-fullname").text(fullName);

                const avatarLetter = (firstName?.[0] || lastName?.[0] || "?").toUpperCase();
                $("#settings-avatar-letter").text(avatarLetter);
                
                // Set theme mode if available
                if (playerInfo.themeMode) {
                    currentThemeMode = playerInfo.themeMode;
                    updateThemeButtons();
                    applyThemeMode(currentThemeMode);
                }
                
                // Format and display balance
                const balanceValue = playerInfo.balance !== undefined ? playerInfo.balance : 0;
                $("#settings-balance").text(`Guthaben: ${balanceValue.toFixed(2)} $`);
                
                // Set color based on balance
                $("#settings-balance").removeClass("balance-positive balance-warning balance-negative");
                if (balanceValue <= 0) {
                    $("#settings-balance").addClass("balance-negative");
                } else if (balanceValue < 5) {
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
                $("#settings-phonenumber").text("Tel.: Error loading");
                $("#settings-balance").text("Guthaben: Error loading");
                
                // Error handling - try again after 2 seconds
                setTimeout(function() {
                    loadSettings();
                }, 2000);
            }
        }).fail(function() {
            // On network error
            $("#settings-firstname").text("Connection error");
            $("#settings-lastname").text("Please try again");
            $("#settings-phonenumber").text("Tel.: Error");
            $("#settings-balance").text("Guthaben: Error");
            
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
        
        const targets = ["#phone-container", "#settings-screen", ".app-header", ".settings-content", ".settings-panel", ".settings-menu-item", ".user-card"]; 

        if (mode === 'light') {
            targets.forEach((selector) => $(selector).addClass("light-mode"));
        } else {
            targets.forEach((selector) => $(selector).removeClass("light-mode"));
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
    
    // Positionssteuerung initialisieren
    function initializePositionControls() {
        updatePositionControls();
    }

    function updatePositionControls() {
        $("#position-x-value").text(phonePositionX + "%");
        $("#position-y-value").text(phonePositionY + "%");
    }

    function toggleGlobalPositionMode(enable) {
        const button = $("#toggle-position-mode");
        const resetBtn = $("#reset-position-btn");
        const phoneContainer = $("#phone-container");

        if (enable) {
            button.text("Position speichern");
            button.addClass("active");
            resetBtn.prop("disabled", true);
            phoneContainer.addClass("drag-mode");
            phoneContainer.css("will-change", "left, top");

            preparePhoneForDrag();
            syncPositionFromPhone();

            phoneContainer.off("pointerdown.positionDrag");
            $(document).off("pointermove.positionDrag pointerup.positionDrag pointercancel.positionDrag");

            phoneContainer.on("pointerdown.positionDrag", startPointerDrag);
            $(document).on("pointermove.positionDrag", handlePointerMove);
            $(document).on("pointerup.positionDrag pointercancel.positionDrag", stopPointerDrag);
        } else {
            button.text("Position starten");
            button.removeClass("active");
            resetBtn.prop("disabled", false);
            phoneContainer.removeClass("drag-mode");

            phoneContainer.css("will-change", "");

            phoneContainer.off("pointerdown.positionDrag");
            $(document).off("pointermove.positionDrag pointerup.positionDrag pointercancel.positionDrag");

            stopPointerDrag();

            if (positionChanged) {
                savePhonePosition(phonePositionX, phonePositionY);
                positionChanged = false;
            }
        }
    }

    function startPointerDrag(event) {
        const pointer = event.originalEvent || event;
        if (pointer.button !== undefined && pointer.button !== 0) {
            return;
        }

        event.preventDefault();

        const phoneContainer = $("#phone-container");
        const rect = phoneContainer[0].getBoundingClientRect();

        dragOffsetX = pointer.clientX - rect.left;
        dragOffsetY = pointer.clientY - rect.top;
        dragPointerId = pointer.pointerId !== undefined ? pointer.pointerId : null;
        isDraggingPhone = true;

        $(document.body).addClass("phone-dragging");
        movePhoneTo(pointer.clientX - dragOffsetX, pointer.clientY - dragOffsetY, { emitPreview: false });
    }

    function handlePointerMove(event) {
        const pointer = event.originalEvent || event;
        if (!isDraggingPhone) return;
        if (dragPointerId !== null && pointer.pointerId !== undefined && pointer.pointerId !== dragPointerId) {
            return;
        }

        event.preventDefault();
        schedulePhoneMove(pointer.clientX - dragOffsetX, pointer.clientY - dragOffsetY);
    }

    function stopPointerDrag(event) {
        if (!isDraggingPhone) return;

        const pointer = event && (event.originalEvent || event);
        if (dragPointerId !== null && pointer && pointer.pointerId !== undefined && pointer.pointerId !== dragPointerId) {
            return;
        }

        isDraggingPhone = false;
        if (dragPointerId !== null) {
            const phoneContainer = $("#phone-container");
            if (phoneContainer[0].releasePointerCapture) {
                try {
                    phoneContainer[0].releasePointerCapture(dragPointerId);
                } catch (e) {
                    // capture already released
                }
            }
        }

        dragPointerId = null;
        dragOffsetX = 0;
        dragOffsetY = 0;
        $(document.body).removeClass("phone-dragging");
        cancelPendingDrag();
    }

    function schedulePhoneMove(left, top) {
        movePhoneTo(left, top);
    }

    function cancelPendingDrag() {
        // no-op after refactor
    }

    function movePhoneTo(left, top, options = {}) {
        const phoneContainer = $("#phone-container");
        const rect = phoneContainer[0].getBoundingClientRect();

        const screenW = window.innerWidth;
        const screenH = window.innerHeight;
        const width = rect.width;
        const height = rect.height;

        let clampedLeft = Math.max(0, Math.min(screenW - width, left));
        let clampedTop = Math.max(0, Math.min(screenH - height, top));

        phoneContainer.css({
            left: clampedLeft,
            top: clampedTop,
            transform: "none"
        });

        const centerX = clampedLeft + width / 2;
        const centerY = clampedTop + height / 2;
        phonePositionX = Math.round((centerX / screenW) * 100);
        phonePositionY = Math.round((centerY / screenH) * 100);
        phonePositionX = Math.max(0, Math.min(100, phonePositionX));
        phonePositionY = Math.max(0, Math.min(100, phonePositionY));

        updatePositionControls();
        positionChanged = true;

        const now = performance.now();
        const shouldEmit = options.emitPreview !== false && (now - lastPreviewSentAt > 40);

        if (shouldEmit) {
            lastPreviewSentAt = now;
            $.post('https://DarkRoses_Phone/previewPhonePosition', JSON.stringify({
                positionX: phonePositionX,
                positionY: phonePositionY
            }));
        }
    }

    function preparePhoneForDrag() {
        const phoneContainer = $("#phone-container");
        if (!phoneContainer.length) return;

        const rect = phoneContainer[0].getBoundingClientRect();

        phoneContainer.css({
            left: rect.left,
            top: rect.top,
            transform: "none"
        });

        syncPositionFromPhone();
    }

    function syncPositionFromPhone() {
        const phoneContainer = $("#phone-container");
        const rect = phoneContainer[0].getBoundingClientRect();
        const screenW = window.innerWidth;
        const screenH = window.innerHeight;

        const centerX = rect.left + rect.width / 2;
        const centerY = rect.top + rect.height / 2;

        phonePositionX = Math.round((centerX / screenW) * 100);
        phonePositionY = Math.round((centerY / screenH) * 100);

        updatePositionControls();
    }

    $("#toggle-position-mode").off("click.position").on("click.position", function() {
        isPositionModeActive = !isPositionModeActive;
        toggleGlobalPositionMode(isPositionModeActive);

        if (isPositionModeActive) {
            preparePhoneForDrag();
        }

        $.post('https://DarkRoses_Phone/togglePositionMode', JSON.stringify({
            active: isPositionModeActive
        }));
    });

    $("#reset-position-btn").off("click.position").on("click.position", function() {
        if (isPositionModeActive) {
            isPositionModeActive = false;
            toggleGlobalPositionMode(false);
        }

        phonePositionX = 50;
        phonePositionY = 50;
        updatePositionControls();

        savePhonePosition(50, 50);
        $.post('https://DarkRoses_Phone/previewPhonePosition', JSON.stringify({
            positionX: 50,
            positionY: 50
        }));

        positionChanged = false;
    });
    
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

            if ($("#toggle-position-mode").length > 0) {
                updatePositionControls();
            }
        }
    });
});