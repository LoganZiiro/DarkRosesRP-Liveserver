
const sqz_duty = new Vue({
    el: "#dutyApp",
    data: {
        employesList: []
    }
});


$(function() {
    window.addEventListener('message', function(event) {
        if(event.data.type === "employesList") {
            sqz_duty.employesList = event.data.employes;
            $('.cont-content').css('opacity', '1.0')
        }
    });
});

$(".resetTime").click(function() {


})

$("#mainTable").on("click", ".resetTime", function() {
    var id = $(this).closest("tr")
                        .find("#identifier")
                        .text();
    $('.cont-content').css('opacity', '0.0')
    $.post('https://sqz_duty/FireEmployee', JSON.stringify({
        identifier: id
    }));

});

document.onkeyup = function(data){
    if (data.which == 27){
        $('.cont-content').css('opacity', '0.0')
        $.post('https://sqz_duty/CloseMenu', JSON.stringify({}));
    }
}