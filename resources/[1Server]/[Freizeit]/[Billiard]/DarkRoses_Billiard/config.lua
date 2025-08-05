Config = {
    Framework = 1, --[ 1 = ESX / 2 = QBCore / 3 = Other ] Choose your framework
	SocietySystem = 1, --[ 1 = esx_addonaccount / 2 = qb-bossmenu / 3 = qb-management ]

	FrameworkTriggers = {
		notify = 'ESX', -- [ ESX = 'esx:showNotification' / QBCore = 'QBCore:Notify' ] Set the notification event, if left blank, default will be used
		object = 'ESX', --[ ESX = 'esx:getSharedObject' / QBCore = 'QBCore:GetObject' ] Set the shared object event, if left blank, default will be used (deprecated for QBCore)
		resourceName = 'ESX', -- [ ESX = 'es_extended' / QBCore = 'qb-core' ] Set the resource name, if left blank, automatic detection will be performed
	},
    
    NotificationDistance = 10.0,
    PropsToRemove = {
        vector3(1992.803, 3047.312, 46.22865),
    },

    -- qtarget
	UseQTarget = false,

	-- BT-Target
	UseBTTarget = false,

	-- QB-Target
	UseQBTarget = false,

	-- OX-Target
	UseOXTarget = false,

    --[[
        Uses esx/qbcore notifications. Set to false for native GTA notifications
    ]]
    UseFrameworkNotification = true,

    --[[
        -- To use custom menu, implement following client handlers
        AddEventHandler('rcore_pool:openMenu', function()
            -- open menu with your system
        end)

        AddEventHandler('rcore_pool:closeMenu', function()
            -- close menu, player has walked far from table
        end)


        -- After selecting game type, trigger one of the following setupTable events
        TriggerEvent('rcore_pool:setupTable', 'BALL_SETUP_9_BALL')
        TriggerEvent('rcore_pool:setupTable', 'BALL_SETUP_STRAIGHT_POOL')
    ]]
    CustomMenu = false,

    --[[
        When you want your players to pay to play pool, set this to true and set BallSetupCost
    ]]
    PayForSettingBalls = true,
    BallSetupCost = 5, -- for example: 1 or 200 - MUST be number

    SocietyPrefix = 'society_',
    PayToSociety = {
        -- {poolTableCoords = vector3(-572.91, 288.42, 79.17), society = 'jobname'}
    },

    DrawShotPreviewLine = true,

    --[[
        You can integrate pool cue into your system with

        SERVERSIDE HANDLERS
            - rcore_pool:onReturnCue - called when player takes cue
            - rcore_pool:onTakeCue   - called when player returns cue
            - rcore_pool:requestPoolCue   - forces player to take cue in hand
            - rcore_pool:requestRemoveCue - removes cue from player's hand

        This prevents players from taking cue from cue rack if `false`
    ]]
    AllowTakePoolCueFromStand = true,

    --[[
        This option is for servers whose anticheats prevents
        this script from setting players invisible.

        When player's ped is blocking camera when aiming,
        set this to true
    ]]
    DoNotRotateAroundTableWhenAiming = false,
    
    AllowedPoolPlaces = nil, -- {vector3(-574.52, 288.8, 79.17)},

    --[[
        When set to true, you MUST send the following server->client event
        when changing player's bucket

        TriggerClientEvent('rcore_pool:setBucket', serverId, bucketId)
    ]]
    UseBuckets = false,

    Debug = false,

    MenuColor = {147, 184, 168},
    Keys = {
        BACK = {code = 200, label = 'INPUT_FRONTEND_PAUSE_ALTERNATE'},
        ENTER = {code = 38, label = 'INPUT_PICKUP'},
        SETUP_MODIFIER = {code = 21, label = 'INPUT_SPRINT'},
        CUE_HIT = {code = 179, label = 'INPUT_CELLPHONE_EXTRA_OPTION'},
        CUE_LEFT = {code = 174, label = 'INPUT_CELLPHONE_LEFT'},
        CUE_RIGHT = {code = 175, label = 'INPUT_CELLPHONE_RIGHT'},
        AIM_SLOWER = {code = 21, label = 'INPUT_SPRINT'},
        BALL_IN_HAND = {code = 29, label = 'INPUT_SPECIAL_ABILITY_SECONDARY'},

        BALL_IN_HAND_LEFT = {code = 174, label = 'INPUT_CELLPHONE_LEFT'},
        BALL_IN_HAND_RIGHT = {code = 175, label = 'INPUT_CELLPHONE_RIGHT'},
        BALL_IN_HAND_UP = {code = 172, label = 'INPUT_CELLPHONE_UP'},
        BALL_IN_HAND_DOWN = {code = 173, label = 'INPUT_CELLPHONE_DOWN'},
    },
    Text = {
        BACK = "Zurück",
        HIT = "Treffer",
        BALL_IN_HAND = "Ball in der Hand",
        BALL_IN_HAND_BACK = "Zurück",
        AIM_LEFT = "Nach links zielen",
        AIM_RIGHT = "Nach rechts zielen",
        AIM_SLOWER = "Langsamer zielen",

        POOL = "Billard",
        POOL_GAME = 'Billardspiel',
        POOL_SUBMENU = 'Spielkonfiguration auswählen',
        TYPE_8_BALL = '8-Ball',
        TYPE_STRAIGHT = 'Normales Billard',

        HINT_SETUP = 'Tisch aufbauen',
        HINT_TAKE_CUE = 'Billardqueue entnehmen',
        HINT_RETURN_CUE = 'Billardqueue zurück hängen',
        HINT_HINT_TAKE_CUE = 'Um zu spielen brauchst du ein Billardqueue.',
        HINT_PLAY = 'Spielen',

        BALL_IN_HAND_LEFT = 'Links',
        BALL_IN_HAND_RIGHT = 'Rechts',
        BALL_IN_HAND_UP = 'Aufwärts',
        BALL_IN_HAND_DOWN = 'Nach unten',
        BALL_POCKETED = '%s wurde eingelocht',
        BALL_IN_HAND_NOTIFY = 'Spieler hat Spielball in die Hand genommen',
        BALL_LABELS = {
            [-1] = 'Weisser Ball',
            [1] = 'Ganze 1',
            [2] = 'Ganze 2',
            [3] = 'Ganze 3',
            [4] = 'Ganze 4',
            [5] = 'Ganze 5',
            [6] = 'Ganze 6',
            [7] = 'Ganze 7',
            [8] = 'Schwarze  8',
            [9] = 'Halbe 9',
            [10] = 'Halbe 10',
            [11] = 'Halbe 11',
            [12] = 'Halbe 12',
            [13] = 'Halbe 13',
            [14] = 'Halbe 14',
            [15] = 'Halbe 15',
         }
    },
}

if Config.UseFrameworkNotification then
    for idx, text in pairs(Config.Text.BALL_LABELS) do
        Config.Text.BALL_LABELS[idx] = text:gsub('~.~', '')
    end
end

if Config.UseQTarget then
	Config.TargetResourceName = 'qtarget'
end
if Config.UseBTTarget then
	Config.TargetResourceName = 'bt-target'
end
if Config.UseQBTarget then
	Config.TargetResourceName = 'qb-target'
end
if Config.UseOXTarget then
	Config.TargetResourceName = 'ox_target'
end