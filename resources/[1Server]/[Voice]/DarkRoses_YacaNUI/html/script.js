var discordURL = 'https://discord.gg/devine'
var textsSet = false
$('body').hide();

$(function(){
    window.addEventListener('message', function(event){
        if (event.data.action == 'show') {
            if(!textsSet) {
                $('.discordLabel').text(event.data.values.discordLabel);
                $('.discordLink').text(event.data.values.discordLinkClean);
                $('.ts3Label').text(event.data.values.ts3Label);
                $('.ts3').text(event.data.values.ts3);
                $('.subText').text(event.data.values.subText);
                $('.errorMsg').text(event.data.values.errorMsg);
                $('.errorLabel').text(event.data.values.errorLabel);
                textsSet = true;
            }
            $('body').fadeIn(500);
        } else if (event.data.action == 'updateReason') {
            if ($('.errorMsg').text() !== event.data.reason) {
                $('.errorMsg').text(event.data.reason);   
            }
        } else if (event.data.action == 'hide') {
            $('body').fadeOut(500);
        }
    });
});

function openDiscord() {
    window.invokeNative('openUrl', discordURL);
}