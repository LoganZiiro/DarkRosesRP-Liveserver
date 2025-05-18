Config = {}

Config.Locale = 'de' -- your language, this script comes with: en, de
Config.UseSounds = true -- requires: interact-sound (xsound coming soon!)

Config.PanicButton = 'PAGEDOWN' -- standard key for keymapping
Config.PositionButton = 'PAGEUP' -- standard key for keymapping

Config.PanicButtonLayout = {

    Title = 'Justiz System', -- title of the notification
    SubTitle = '~r~PANIC BUTTON', -- subtitle of the notification

    Content = 'Officer ~r~%s~s~ drückt den Panic Button!', -- "%s" is the officer name
    Icon = 'CHAR_CALL911' -- icons can be found here: https://wiki.rage.mp/index.php?title=Notification_Pictures

}

Config.PositionButtonLayout = {

    Title = 'Justiz System',
    SubTitle = '~b~Position',

    Content = 'Officer ~b~%s~s~ sendet einen Standort!',
    Icon = 'CHAR_CALL911'

}
