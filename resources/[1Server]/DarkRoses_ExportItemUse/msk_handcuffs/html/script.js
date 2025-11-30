$(document).ready(function(){
    window.addEventListener('message', function(event) {
        const data = event.data

        if (data.action == 'playSound') {
            playSound(data.sound, data.volume)
        } else if (data.action == 'blackscreen') {
            if (data.toggle == 'On') {
                $('.blackscreen').fadeIn();
            } else {
                $('.blackscreen').fadeOut();
            }
        }
    });
});

function playSound(sound, volume){
    var audio = new Audio(`./sounds/${sound}`);
    audio.volume = volume;
    audio.play();
}