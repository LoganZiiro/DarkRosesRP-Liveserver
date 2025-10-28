--- DO NOT REUPLOAD, SELL OR ENCRYPT. ---
--- RPEmotes by TayMcKenzieNZ, Mathu_lmn and MadsL, maintained by TayMcKenzieNZ ---
--- Download OFFICIAL version and updates ONLY a thttps://www.buymeacoffee.com/taymckenzienz/e/235726 ---
--- IT IS NOT ASSOCIATED WITH PRINCEALBERT, NOORS_NAHAS, POPCORN RP OR WHITE CUSTOMS ---

Config = {
    -- MENU OPTIONS
    MenuLanguage = 'de', -- Change the language of the menu here. By default, it is set to 'en' = English.
    DebugDisplay = true, -- Set this to true to enable some extra prints.
    EnableCancelKeybind = true,  -- Set this to false if you have something else on X, and then just use /e c to cancel emotes.
    CancelEmoteKey = 'x', -- Get the button string here https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/.
    MenuKeybindEnabled = true, -- You can disable the menu keybind here
    MenuKeybind = 'f4', -- The keybind you set here will be server-sided for new players. Existing players can set their own in the ESC menu keybind settings.
    FavKeybindEnabled = true, -- You can disable the Favorite emote keybinding here.
    FavKeybind = 'capital', -- Get the button string here https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/.
    SqlKeybinding = true, -- If you have the SQL imported enable this to turn on keybinding.
    NotificationsAsChatMessage = false, -- If you don't like native GTA 5 notifications, you can disable them here to have messages in the chat.
    Framework = 'false', -- Used for few framework-dependent things. Accepted values: 'qb-core', false.
    Search = true, -- Used to enable or disable the search feature in the menu.
    CancelPreviousEmote = true,     -- If turned on, playing an emote will cancel the previous one.
	
	
	-- MENU CUSTOMIZATION OPTIONS
    MenuTitle = 'Dark Roses', -- You can change the name of the menu here or leave it blank to remove the text in front of the custom banners. This is blank by default.
    -- You can set the menu's title font :
    -- 0 : Chalet London
    -- 1 : House Script
    -- 2 : Monospace
    -- 4 : Chalet Comprime Cologne
    -- 7 : Pricedown
    MenuFont = 2,
    -- Sets the title to have an outline or not
	TitleColour = { R = 255, G = 0, B = 255, A = 255 }, --- The colour of the menu banner text in RGB. This is white by default aka 255, 255, 255. See https://www.rapidtables.com/web/color/RGB_Color.html for colours.
    TitleOutline = true,
    MenuPosition = 'right', -- You can change the menu position here. Use 'left' or 'right'
    CustomMenuEnabled = true, -- You can change the header image for the menu here, Note this might cause an issue of the image getting stuck on people's screens.
	-- Menu Images can be stored in the 'banners' folder, Imgur or any image hosting website. For gifs, please use GIPHY or a discord channel with the same width and length. Use a 512 x 128 image!
	-- the image named needs to be updated below, as well as inside of the fxmanifest.lua file!
    MenuImage = 'banners/bmacbanner.png',


	-- COMBAT CAR, AND PLAYER MOVEMENT OPTIONS
    DisarmPlayer = false, -- Set this to true if you want to disarm the player when they play an emote..
    AllowPunching = false, -- Set this to true if you want to allow people punching while emotes are playing
    AllowedInCars = true, -- Set this false if you want to disable emotes in cars.
    AllowInWater = false, -- If turned off, opening the menu and playing an emote will not be possible while swimming.
	
	
	-- RAGDOLL OPTIONS
    RagdollEnabled = true,     -- You can enable or disable the Ragdoll keybinding here. It is false by default as to not conflict with frameworks
	RagdollWhileEmote = true, -- Set this to false if you would prefer your players to not be able to ragdoll white emoting.
    RagdollKeybind = 'u', -- Get the button string here https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/.


    -- EXPRESSION OPTIONS
    ExpressionsEnabled = true, -- You can disable the Facial Expressions menu here. 
	PersistentExpression = true, -- Saves expression style to client via KVP and applies them upon joining any server with RPEmotes installed.
    
	-- WALK RELATED OPTIONS
	WalkingStylesEnabled = true, -- You can disable the Walking Styles menu here.
    PersistentWalk = true, -- Saves walkstyles style to client via KVP and applies them upon joining any server with RPEmotes installed. This is also reapplied upon exiting a vehicle.
    
	
	-- DISABLE EMOTE SETS
	SharedEmotesEnabled = true, -- You can disable the Shared Emotes here.This is set to 'true' by default.
    AnimalEmotesEnabled = true, -- You can enable the Animal Emotes here.This is set to 'true' by default.
	AdultEmotesDisabled = false, -- You can disable the Adult Emotes here. This is set to 'false' by default.
	PrideEmotesDisabled = false, -- You can disable the Pride Emotes here.This is set to 'false' by default.
	
	
	-- HANDS UP OPTIONS 
    HandsupEnabled = true, -- You can enable / disable the handsup here / change the keybind. It is currently set to Y however disabled by default as to not conflict with qb-core servers.
    HandsupKeybind = 'Y', -- Get the button string here https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/.
    HandsupKeybindEnabled = true, -- Set this to false if you would for whatever reason prefer people use the chat commannd /handsup.
    HandsupKeybindInCarEnabled = true,
    PersistentEmoteAfterHandsup = true, -- If true, you will play the emote you were playing previously after you cancel your handsup animation. This is enabled by default with the 'true' value.


	-- POINTING OPTIONS
    PointingEnabled = true, -- You can enable / disable the finger pointing here / change the keybind. It is currently set to B however disabled by default as to not conflict with qb-core servers.
    PointingKeybindEnabled = true,
    PointingKeybind = 'B', -- Get the button string here https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/.
    PointingKeybindInCarEnabled = true,
    PersistentEmoteAfterPointing = true, -- If true, you will play the emote you were playing previously after you stop pointing.


	-- CROUCHING OPTIONS
    CrouchEnabled = true, -- Enabled by default as this is an integral part of RPEmotes
    CrouchKeybindEnabled = true, -- If true, crouching will use keybinds.
    CrouchKeybind = 'lcontrol', -- The default crouch keybind, get the button string here: https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/
    CrouchOverride = true, -- If true, you won't enter stealth mode even if the crouch key and the "duck" key are the same.This is enabled by default.
	
	-- CRAWLING OPTIONS
    CrawlEnabled = true, -- If crawling should be enabled.
    CrawlKeybindEnabled = true, -- If true, crawling will use keybinds.
    CrawlKeybind = 'rcontrol', -- The default crawl keybind, get the button string here: https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/



	-- BINOCULAR OPTIONS
    BinocularsEnabled = true, -- Enable / disable the /binoculars command in chat. This is enabled by default as it is an integral part of RPEmotes
    AllowVisionsToggling = true, -- If set to true, you'll be able to toggle between different vision modes in the binoculars
    
    -- NEWS CAMERA OPTIONS
    NewscamEnabled = true, -- If set to true, the /newscam command will be enabled. This is enabled by default as it is an integral part of RPEmotes
	
	-- OFFICAL UPDATES CHECKER
	CheckForUpdates = false, -- This is set to false by default as the official RPEmotes script is hosted on Buymeacoffee, not GitHub like a PopcornRP clown.
	

}

Config.KeybindKeys = {
    ['num4'] = 108,
    ['num5'] = 110,
    ['num6'] = 109,
    ['num7'] = 117,
    ['num8'] = 111,
    ['num9'] = 118
}


-- ANIMATION PREVIEW SYSTEM
Config.EnableEmotePreview = true           -- Aktiviert/Deaktiviert das Vorschau-System
Config.PreviewTransparency = 150          -- Transparenz des Vorschau-Peds (0-255)
Config.PreviewDistance = 2.0              -- Entfernung vom Spieler zum Vorschau-Ped
Config.PreviewNPCDistance = 1.5           -- Entfernung für NPC bei Shared Emotes
Config.PreviewAutoCleanup = 10.0          -- Maximale Entfernung bevor Auto-Cleanup
Config.PreviewHoverDelay = 200             -- Verzögerung in ms bevor Vorschau startet (reduziert für bessere Responsivität)
Config.EnablePreviewToggleKey = false      -- F11-Taste deaktiviert - wird über Menü gesteuert
Config.DebugEmotePreview = true           -- Debug-Ausgaben in der Konsole aktivieren

-- Modelle für NPCs bei Shared Emotes
Config.PreviewNPCModels = {
    "a_m_y_business_01",
    "a_f_y_business_01", 
    "a_m_y_hipster_01",
    "a_f_y_hipster_01",
    "a_m_y_downtown_01",
    "a_f_y_downtown_01",
    "a_m_y_genstreet_01",
    "a_f_y_genstreet_01"
}