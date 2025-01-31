// vars //
const mysqldump = require('mysqldump');
const config = require('./config.json');
const { Webhook, MessageBuilder } = require('discord-webhook-node');
const root = GetResourcePath(GetCurrentResourceName());
let num = 0;


// loop // 
setInterval(async () => {
    num = num + 1;
    let filename = `${root}/sql/${config.database_info.database}-${num}-${Date.now()}.sql`;
    console.log(filename);
    mysqldump({
        connection: {
            host: config.database_info.host,
            user: config.database_info.user,
            password: config.database_info.password,
            database: config.database_info.database,
        },
        dumpToFile: filename,
    });
    await Delay(60000);
    if (config.discord.savetodiscord) {
        let webhook = config.discord.webhook;
        if (!webhook) return;
        const hook = new Webhook(webhook);
        let embed = new MessageBuilder()
            .setAuthor('Datenbank Backup Bot')
            .setTimestamp()
            .setColor(config.discord.color)
            .addField(`Dateipfad`, `\`${filename}\``)
            .addField(`Datenbank`, config.database_info.database)
            .addField(`Datum`, `${new Date()}`)
            .setFooter(config.discord.footer);
        hook.send(embed);
        hook.sendFile(`${filename}`);
    }
    await Delay(60000);
    // Lösche die Datei nach dem Senden
    fs.unlinkSync(filename); // Hier wird die Datei gelöscht
}, config.interval.time * 1000 * 60);



// functions // 
function Delay(ms) {
    return new Promise((res) => {
        setTimeout(res, ms)
    })
}
