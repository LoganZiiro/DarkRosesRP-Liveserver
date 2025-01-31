Webhook = {
    WebhookURL =
    "",                                         -- insert your webhook link here if you want to disable it leave it blank
    WebhookName = "MyMultichar V3 Server Logs", -- insert the name of the webhook here
    avatar_url = "https://cdn.discordapp.com/attachments/774394000000000000/774394000000000000/unknown.png",
    Color = 16711680,                           -- https://www.spycolor.com/
    types = {
        ["relog"] = true,
        ["loggedin"] = true,
        ["loggedout"] = true,
        ["deleted"] = true,
        ["registered"] = true,
        ["changed"] = true,
        ["ped"] = true,
        ["newspawn"] = true,
        ["certainpeople"] = true,
        ["adminchanged"] = true,
        ["Locationswitch"] = true,
    },
    PingRoles = { -- insert the role id's here
        "1197124282615070774",
        "1179715148370432051",
    },

    CertainPeople = { "Lauterbach", } -- add firstnames and lastnames here you want to be pinged on when they spawn! (enable certainpeople in the types table above to use this feature)
}


Webhook.Locale = {
    ["en"] = {
        ["relog"] = "%s has relogged",
        ["loggedin"] = "%s has logged in",
        ["loggedout"] = "%s has logged out",
        ["deleted"] = "%s has deleted his character with the id %s (identifier: %s) (name:  %s)",
        ["registered"] =
        "%s has registered a character with the data: [charid: %s, identifier: %s firstname: %s, lastname: %s, dateofbirth: %s, Gender: %s, Height: %s ]",
        ["ped"] = "%s has changed their ped to %s",
        ["newspawn"] = "%s has spawned at %s",
        ["certainpeople"] = "%s has spawned (certain people)",
        ["adminchanged"] = "%s has changed the status of %s from %s to %s",
        ["locationswitch"] = "%s has switched their location to %s",
    },
    ["de"] = {
        ["relog"] = "%s hat sich neu eingeloggt",
        ["loggedin"] = "%s hat sich eingeloggt",
        ["loggedout"] = "%s hat sich ausgeloggt",
        ["deleted"] = "%s hat seinen Charakter mit der ID %s gelöscht (identifier: %s) (name:  %s)",
        ["registered"] =
        "%s hat einen Charakter mit den Daten: [charid: %s, identifier: %s Vorname: %s, Nachname: %s, Geburtsdatum: %s, Geschlecht: %s, Höhe: %s ]",
        ["ped"] = "%s hat seinen Ped zu %s geändert",
        ["newspawn"] = "%s ist gespawnt",
        ["certainpeople"] = "%s ist gespawnt (bestimmte Personen)",
        ["adminchanged"] = "%s hat den Status von %s von %s zu %s geändert",
        ["locationswitch"] = "%s hat seinen Standort zu %s geändert",
    }
}
