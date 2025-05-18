$(document).ready(function () {
    var stars = 0
    $('body').hide();
    window.addEventListener('message', (event) => {
        const v = event.data
        switch (v.type) {
            case "open":
                $('body').show();
                break;
            case "close":
                $('body').hide();
                break;
            case "updateStars":
                // console.log(stars, v.stars);
                if (stars > v.stars) {
                    for (let index = 5; index > v.stars; index--) {
                        $('.s' + index).attr("src", "./img/blank.png");
                    }
                    stars = v.stars
                } else if (stars < v.stars) {
                    for (let index = 1; index <= v.stars; index++) {
                        $('.s' + index).attr("src", "./img/full.png");
                    }
                    stars = v.stars
                }
                break;

            default:
                console.log("This event doesn't exist");
                break;
        }
    })
});