Config = {}

Config.Locale = 'de' -- Translation en, de you can add more

Config.InteractDistance = 5 -- Maximale Distanz zum Fahrzeug für Sitzplatzauswahl

Config.Notify = function(msg)
    SetNotificationTextEntry('STRING')
    AddTextComponentString(msg)
    DrawNotification(false, true)
end

Translation = {
    ['de'] = {
        ['no_vehicle'] = '~r~Es ist kein Fahrzeug in der Nähe!',
        ['in_vehicle'] = '~r~Steige aus um das nutzen zu können!',
        ['not_enough_seats'] = '~r~Das Fahrzeug hat nicht Genug Plätze',
    },
    ['en'] = {
        ['no_vehicle'] = '~r~There is no vehicle nearby!',
        ['in_vehicle'] = '~r~Get out to take advantage of this!',  
        ['not_enough_seats'] = '~r~The vehicle does not have enough seats',
    },
}