
function Anruf_Weiterleiten(elem)
{
	if (document.getElementById("leitstelle_anruf_ui_weiterleiten").style.background != "rgb(51, 51, 51)")
	{
		$.post("https://emergencydispatch/leitstelle_anruf_weiterleiten", JSON.stringify({
			unit: elem.getAttribute("job"),
			type: elem.getAttribute("number")
		}));
	}
}
	
$(function () {							  
	var DepartmentList = [];
	
	var PZCList = [];
	
	var POIList = [];
	var PostalList = [];

	var AdminNewHospital = false;
	var HospitalList = [];
	var HospitalMonitorTimer = null;
	var VehTypeList = [];
	var AAO_ID = 1;
	
	var DispatchListInfo = true;
	var DispatchListOffen = true;
	var DispatchListArbeit = true;
	var DispatchListErledigt = true;
	
	var AdminVehicleID = 0;
	var Wachenfilter_Auswahl = "";
	
	var NotificationTimer = null;
	
	const synth = window.speechSynthesis;
	const voices = synth.getVoices();
	
	var SDSOffen = false;
	var SDSListe = false;
	
	var Dispatches = []
	
	var EinsatzlisteLaden = false
	var speakstatus = null
	var speakstatus2 = null
	
	var shifted = false
	var Lage = false;
		
	
	var ZoomFunk = 100;
	var ZoomLST = 100;
	
	var StatusSendenTimer = null;
	var StatusErrorTimer = null;
	
	var LeitstelleFunkOpen = "block";
	var DispatcherStatusOpen = "block";
	var AnrufleitungenOpen = "block";
	var OffeneNotrufeOpen = "block";
	var InBearbeitungOpen = "block";
	var AbgeschlossenOpen = "block";
	var DienstListeOpen = "block";
	var LeitstelleListeOpen = "block";
	
	var EinsatzCoords = null;
	
	var Status_aendern_Fahrzeug = '';
	var dispatch_number = '';
	var dispatch_status = '';
	var disptach_postal = '';
	var dispatch_location = '';
	var MitBlaulicht = true;
	
	var Neuer_Einsatz = false;
	
	var DispatchVehicles = [];
	var AvaibleVehicles = [];
	var StatusFinish = "";
	var StatusText = [];
	var StatusFarbe = [];
	
	var AdminDepartments = [];
	var AdminVehicleTypes = [];
	var AdminFunkkanal = [];
		
	var PosY = 30;
	var VehPos = 0;
	
	var EmPos = 1;
	var EmPosY = 60;
	var EmPosX = "20%";
	
	var issueText = "Your issue:";
	
	var EmergencyPlayer = null;
	var AlarmPlayer = null;
	let AlarmBlink = null;
	
	var AnrufPlayer = null;
	var StateIntern = false;
	var StateEmergency = false;
	
	var NotrufBlink = null;
	
	var DMEAlarmPlayer = null;
	let DMEAlarmBlink = null;
	
	var SDSNachricht = "Message:";
	var SDSFahrzeug = "Message:";
	var sdslist = null;
	
	var AvaibleList = null;	
	var AlarmcodeList = null;	
	
	var DMEAktiv = false;
	var DMEHeader = "";
	var DMEValue = "";
	
	var mousePosition;
	var offset = [0,0];
	var StatusMouseDown = false;
	var MelderMouseDown = false;
	var DMEMouseDown = false;
	var LeitstelleHauptMouseDown = false;
	var IvenaMonitorMouseDown = false;
	var LeitstelleMouseDown = false;
	var LeitstelleFunkMouseDown = false;
	var TabletMouseDown = false;
	
	var PagerConfigBestaetigen = false;
	var PagerConfigOff = false;
	var PagerConfigMute = false;
	var PagerConfigHide = false;
	var PagerConfigText = false;
	
	var CCIconsNotruf = false;
	var CCIconsAnruf = false;
	var CCIconsChat = false;
	
	var NoAccess = null;
	var HasRadio = false;
	var AccessControl = false;
	var AccessVehicle = false;
	var AccessAdmin = false;
	var AccessManager = false;
	var IsControl = false;
	var IsVehicle = false;
	
	var MyGrade = 0;
	var MyJob = null;
	
	var AdminRechte = [];
	
	var DMEAlarmAktiv = false;
	var DMEBackground = "transparent";
	var DMEBackgroundAlarm = "orangered";
	
	var AdminNewPager = false;
	var AdminNewChannel = false;
	var AdminNewDepartment = false;
	var AdminNewVolunteering = false;
	var AdminNewVehicle = false;
	var AdminNewJob = false;
	var AdminNewPOI = false;
	var AdminNewCode = false;
	
	var SettingsControlCenterIcons = false;
	
	var Bildschirmschoner = null;
		
    var AnnounceID = 1
    var TimerTimer = null;
    var HideTimer = null;
    var maxWidth = window.screen.availWidth;
    document.getElementById("announcements").style.left = (maxWidth - 490)
		
    function TimerAnnounce() {
        const Announce = document.getElementById("announcements");
        for (const child of Announce.children) {
            if (parseInt(child.getAttribute("data-wait")) > 0) {
                child.setAttribute("data-wait", parseInt(child.getAttribute("data-wait")) - 1)
            }
        }
        //getAttribute
    }

    function HideAnnounce() {
        const Announce = document.getElementById("announcements");
        for (const child of Announce.children) {
            var opacity = child.getAttribute("data-opacity")

            if (opacity == 0) {
                child.remove()

                if (document.getElementById("announcements").children.length == 0) {
                    clearInterval(TimerTimer);
                    TimerTimer = null;
                    clearInterval(HideTimer)
                    HideTimer = null;
                }
            } else if (parseFloat(child.getAttribute("data-wait")) == 0) {
                opacity -= 1
                child.setAttribute("data-opacity", opacity);
                child.style.opacity = opacity / 10
            }
        }
    }
	
	function Hospital_Monitor_SK()
	{
		var today = new Date();
		var h = today.getHours();
		var m = today.getMinutes();
		var actual = h * 60 + m;
		
		var tr = document.getElementById("ivena_monitor_overview_tabelle").getElementsByTagName("tr");
				
		for (var i = 0; i < tr.length; i++)
		{
			var td = tr[i].getElementsByTagName("td");
			
			var eintreff = td[2].innerHTML.split(":");
			var eintreffzeit = parseInt(eintreff[0]) * 60 + parseInt(eintreff[1]) + 3
			var hide_zeit = parseInt(eintreff[0]) * 60 + parseInt(eintreff[1]) + 10
				
			if (actual >= eintreffzeit)
			{ td[0].innerHTML = '<img src="img/hospital/aus.png" />'; }
		
			if (actual >= hide_zeit)
			{ tr[i].remove(); }
		}
	}
	
	function Leitstelle_Einsatz_speichern(refresh)
	{
		let blaulicht = "yes";					
		if (MitBlaulicht == false) { blaulicht="no";}
		
		$.post("https://emergencydispatch/einsatz_speichern", JSON.stringify({
			einsatznummer: dispatch_number,
			stichwort: document.getElementById("dispatch_code").value,
			alarmmeldung: document.getElementById("dispatch_issue").value,
			interne_notizen: document.getElementById("interne_notizen").value,
			zusatzinfo: document.getElementById("dispatch_local_input").value,
			postal: document.getElementById("dispatch_postal_code").value,
			koordinaten: dispatch_location,
			status: dispatch_status,
			blaulicht: blaulicht,
			finish_firstname: document.getElementById("dispatch_finish_firstname").value,
			finish_lastname: document.getElementById("dispatch_finish_lastname").value,
			finish_dateofbirth: document.getElementById("dispatch_finish_dateofbirth").value,
			finish_place: document.getElementById("dispatch_finish_place").value,
			caller_name: document.getElementById("dispatch_caller_name").value,
			caller_phonenumber: document.getElementById("dispatch_caller_phonenumber").value,
			local_city: document.getElementById("dispatch_local_city").value,
			refresh: refresh
		}));
		return
	}
	
	function Leitstelle_Einsatz_Meldestapel(refresh)
	{
		let blaulicht = "yes";					
		if (MitBlaulicht == false) { blaulicht="no";}
		
		$.post("https://emergencydispatch/einsatz_meldestapel", JSON.stringify({
			einsatznummer: dispatch_number,
			refresh: refresh
		}));
		return
	}
		
	function HideNotification()
	{
		document.getElementById("admin_notification").style.animation = "fadeout 1s";	
		setTimeout(function() {document.getElementById("admin_notification").style.display = "none";}, 1000)		
		clearTimeout(NotificationTimer)
		NotificationTimer = null
	}
	
	async function VPCSendPosition(item)
	{
		const response = await fetch("https://api.ucp.li/", {
			method: "POST",
			body: item,
			headers: {
				"Content-Type": "application/json"
			}
		});
				
		return await response.text();
	}
		
	$( document ).ready(function() {		
		document.getElementById("leitstelle_main").style.left = (screen.width / 2 - 800) + "px";
		document.getElementById("leitstelle_main").style.top = (screen.height / 2 - 450) + "px";
		
		const LSTIcons = document.querySelectorAll(".lst_icon");
		for (let i = 0; i < LSTIcons.length; i++) {
			LSTIcons[i].addEventListener("mouseenter", (e) => {
				LSTIcons[i].style.background = "#285170"
				document.getElementById("leitstelle_icon_tooltip").style.display = "";
				document.getElementById("leitstelle_icon_tooltip").innerHTML = LSTIcons[i].getAttribute("tooltip");		
				document.getElementById("leitstelle_icon_tooltip").style.left = e.clientX
				document.getElementById("leitstelle_icon_tooltip").style.top = e.clientY
			});
			LSTIcons[i].addEventListener("mouseleave", (e) => {
				LSTIcons[i].style.background = "#333"
				document.getElementById("leitstelle_icon_tooltip").style.display = "none";
			});
		}
	});
	
	$(document).keypress(function(e) {
        shifted = e.shiftKey;
    });

    $(document).keyup(function(e) {
        shifted = false;
    });
	
	function Durchsage(language, ttsvoice, durchsagetext, volume) {
		var msg = new SpeechSynthesisUtterance();
		msg.lang = language;
		speechSynthesis.getVoices().forEach(voice => {
			if(voice.name == ttsvoice)
			{
				msg.voice = voice;
			}
		})
		
		msg.text = durchsagetext;
		msg.volume = volume
		window.speechSynthesis.speak(msg);
    }
	
	// Close the dropdown menu if the user clicks outside of it
	window.onclick = function(event) {
		if (!event.target.matches('.dropbtn')) {
			var dropdowns = document.getElementsByClassName("dropdown-content");
			var i;
			for (i = 0; i < dropdowns.length; i++) {
				var openDropdown = dropdowns[i];
				if (openDropdown.classList.contains('show')) {
					openDropdown.classList.remove('show');
				}
			}
		}
	}
	
	function nl2br (str, is_xhtml) {
		if (typeof str === 'undefined' || str === null) {
			return '';
		}
		var breakTag = (is_xhtml || typeof is_xhtml === 'undefined') ? '<br />' : '<br>';
		return (str + '').replace(/([^>\r\n]?)(\r\n|\n\r|\r|\n)/g, '$1' + breakTag + '$2');
	}
	
	function BildschirmschonerDeaktivieren()
	{
		document.getElementById("sepura_bildschirmschoner").style.display = "none";
		if (Bildschirmschoner != null) { clearTimeout(Bildschirmschoner) }
		Bildschirmschoner = null;
		
		Bildschirmschoner = setTimeout(BildschirmschonerAktivieren, 75000)
	}
	
	function BildschirmschonerStop()
	{
		document.getElementById("sepura_bildschirmschoner").style.display = "none";
		if (Bildschirmschoner != null) { clearTimeout(Bildschirmschoner) }
		Bildschirmschoner = null;
	}
	
	function BildschirmschonerAktivieren()
	{
		if (SDSOffen == false) { document.getElementById("sepura_bildschirmschoner").style.display = "block"; }
		if (Bildschirmschoner != null) { clearTimeout(Bildschirmschoner) }
		Bildschirmschoner = null;
	}
	
	document.addEventListener('mouseup', function() {
		if (MelderMouseDown == true)
		{
			$.post("https://emergencydispatch/save_position", JSON.stringify({
				part: "melder",
				top: document.getElementById("melder").style.top,
				left: document.getElementById("melder").style.left,
			}));
		}
		if (StatusMouseDown == true)
		{
			$.post("https://emergencydispatch/save_position", JSON.stringify({
				part: "statusgeber",
				top: document.getElementById("statusgeber").style.top,
				left: document.getElementById("statusgeber").style.left,
			}));
		}
		if (LeitstelleFunkMouseDown == true)
		{
			$.post("https://emergencydispatch/save_position", JSON.stringify({
				part: "leitstellefunk",
				top: document.getElementById("leitstelle_funk").style.top,
				left: document.getElementById("leitstelle_funk").style.left,
			}));
		}
		if (LeitstelleMouseDown == true)
		{
			$.post("https://emergencydispatch/save_position", JSON.stringify({
				part: "leitstelle",
				top: document.getElementById("leitstelle").style.top,
				left: document.getElementById("leitstelle").style.left,
			}));
		}
		if (DMEMouseDown == true)
		{
			$.post("https://emergencydispatch/save_position", JSON.stringify({
				part: "dme",
				top: document.getElementById("dme").style.top,
				left: document.getElementById("dme").style.left,
			}));
		}
		MelderMouseDown = false;
		StatusMouseDown = false;
		LeitstelleMouseDown = false;
		LeitstelleHauptMouseDown = false;
		IvenaMonitorMouseDown = false;
		LeitstelleFunkMouseDown = false;
		TabletMouseDown = false;
		DMEMouseDown = false;
		PagerConfigBestaetigen = false;
		CCIconsChat = false;
		CCIconsNotruf = false;
		CCIconsAnruf = false;
		PagerConfigOff = false;
		PagerConfigHide = false;
		PagerConfigMute = false;
		PagerConfigText = false;
	}, true);

	document.addEventListener('mousemove', function(event) {
		event.preventDefault();
		if (PagerConfigText) {
			mousePosition = {
				x : event.clientX,
				y : event.clientY
			};

			document.getElementById("admin_pager_configurator_text").style.left = (mousePosition.x + offset[0]) + 'px';
			document.getElementById("admin_pager_configurator_text").style.top  = (mousePosition.y + offset[1]) + 'px';
			document.getElementById("admin_pager_configurator_text_left_change").value  = (mousePosition.x + offset[0]);
			document.getElementById("admin_pager_configurator_text_top_change").value  = (mousePosition.y + offset[1]);
		}
		if (PagerConfigOff) {
			mousePosition = {
				x : event.clientX,
				y : event.clientY
			};

			document.getElementById("admin_pager_configurator_off").style.left = (mousePosition.x + offset[0]) + 'px';
			document.getElementById("admin_pager_configurator_off").style.top  = (mousePosition.y + offset[1]) + 'px';
			document.getElementById("admin_pager_configurator_off_left_change").value  = (mousePosition.x + offset[0]);
			document.getElementById("admin_pager_configurator_off_top_change").value  = (mousePosition.y + offset[1]);
		}
		if (PagerConfigHide) {
			mousePosition = {
				x : event.clientX,
				y : event.clientY
			};

			document.getElementById("admin_pager_configurator_hide").style.left = (mousePosition.x + offset[0]) + 'px';
			document.getElementById("admin_pager_configurator_hide").style.top  = (mousePosition.y + offset[1]) + 'px';
			document.getElementById("admin_pager_configurator_hide_left_change").value  = (mousePosition.x + offset[0]);
			document.getElementById("admin_pager_configurator_hide_top_change").value  = (mousePosition.y + offset[1]);
		}
		if (PagerConfigMute) {
			mousePosition = {
				x : event.clientX,
				y : event.clientY
			};

			document.getElementById("admin_pager_configurator_mute").style.left = (mousePosition.x + offset[0]) + 'px';
			document.getElementById("admin_pager_configurator_mute").style.top  = (mousePosition.y + offset[1]) + 'px';
			document.getElementById("admin_pager_configurator_mute_left_change").value  = (mousePosition.x + offset[0]);
			document.getElementById("admin_pager_configurator_mute_top_change").value  = (mousePosition.y + offset[1]);
		}
		if (PagerConfigBestaetigen) {
			mousePosition = {
				x : event.clientX,
				y : event.clientY
			};

			document.getElementById("admin_pager_configurator_bestaetigen").style.left = (mousePosition.x + offset[0]) + 'px';
			document.getElementById("admin_pager_configurator_bestaetigen").style.top  = (mousePosition.y + offset[1]) + 'px';
			document.getElementById("admin_pager_configurator_bestaetigen_left_change").value  = (mousePosition.x + offset[0]);
			document.getElementById("admin_pager_configurator_bestaetigen_top_change").value  = (mousePosition.y + offset[1]);
		}
		if (CCIconsNotruf) {
			mousePosition = {
				x : event.clientX,
				y : event.clientY
			};
			
			
			var maxWidth = window.screen.availWidth;
			var maxHeight = window.screen.availHeight;
			
			var ActualWidth = mousePosition.x + offset[0];
			var ActualHeight = mousePosition.y + offset[1];
			
			var newLeft = parseFloat((ActualWidth / maxWidth) * 100).toFixed(2);
			var newTop = parseFloat((ActualHeight / maxHeight) * 100).toFixed(2);

			document.getElementById("admin_neuer_notruf").style.left = newLeft + '%';
			document.getElementById("admin_neuer_notruf").style.top  = newTop + '%';
			document.getElementById("admin_control_center_icons_notruf_left").value  = newLeft;
			document.getElementById("admin_control_center_icons_notruf_top").value  = newTop;
		}
		if (CCIconsAnruf) {
			mousePosition = {
				x : event.clientX,
				y : event.clientY
			};
			
			
			var maxWidth = window.screen.availWidth;
			var maxHeight = window.screen.availHeight;
			
			var ActualWidth = mousePosition.x + offset[0];
			var ActualHeight = mousePosition.y + offset[1];
			
			var newLeft = parseFloat((ActualWidth / maxWidth) * 100).toFixed(2);
			var newTop = parseFloat((ActualHeight / maxHeight) * 100).toFixed(2);

			document.getElementById("admin_neuer_anruf").style.left = newLeft + '%';
			document.getElementById("admin_neuer_anruf").style.top  = newTop + '%';
			document.getElementById("admin_control_center_icons_call_left").value  = newLeft;
			document.getElementById("admin_control_center_icons_call_top").value  = newTop;
		}
		if (CCIconsChat) {
			mousePosition = {
				x : event.clientX,
				y : event.clientY
			};
			
			var maxWidth = window.screen.availWidth;
			var maxHeight = window.screen.availHeight;
			
			var ActualWidth = mousePosition.x + offset[0];
			var ActualHeight = mousePosition.y + offset[1];
			
			var newLeft = parseFloat((ActualWidth / maxWidth) * 100).toFixed(2);
			var newTop = parseFloat((ActualHeight / maxHeight) * 100).toFixed(2);

			document.getElementById("admin_neue_chat_nachricht").style.left = newLeft + '%';
			document.getElementById("admin_neue_chat_nachricht").style.top  = newTop + '%';
			document.getElementById("admin_control_center_icons_chat_left").value  = newLeft;
			document.getElementById("admin_control_center_icons_chat_top").value  = newTop;
		}
		if (StatusMouseDown) {
			mousePosition = {
				x : event.clientX,
				y : event.clientY
			};

			document.getElementById("statusgeber").style.left = (mousePosition.x + offset[0]) + 'px';
			document.getElementById("statusgeber").style.top  = (mousePosition.y + offset[1]) + 'px';
		}
		if (MelderMouseDown) {
			mousePosition = {
				x : event.clientX,
				y : event.clientY
			};

			document.getElementById("melder").style.left = (mousePosition.x + offset[0]) + 'px';
			document.getElementById("melder").style.top  = (mousePosition.y + offset[1]) + 'px';
		}
		if (DMEMouseDown) {
			mousePosition = {
				x : event.clientX,
				y : event.clientY
			};

			document.getElementById("dme").style.left = (mousePosition.x + offset[0]) + 'px';
			document.getElementById("dme").style.top  = (mousePosition.y + offset[1]) + 'px';
		}
		if (LeitstelleMouseDown) {
			mousePosition = {

				x : event.clientX,
				y : event.clientY
			};

			document.getElementById("leitstelle").style.left = (mousePosition.x + offset[0]) + 'px';
			document.getElementById("leitstelle").style.top  = (mousePosition.y + offset[1]) + 'px';	
		}
		if (LeitstelleHauptMouseDown) {
			mousePosition = {

				x : event.clientX,
				y : event.clientY
			};

			document.getElementById("leitstelle_main").style.left = (mousePosition.x + offset[0]) + 'px';
			document.getElementById("leitstelle_main").style.top  = (mousePosition.y + offset[1]) + 'px';
		}
		if (IvenaMonitorMouseDown) {
			mousePosition = {

				x : event.clientX,
				y : event.clientY
			};

			document.getElementById("ivena_monitor_overview_div").style.left = (mousePosition.x + offset[0]) + 'px';
			document.getElementById("ivena_monitor_overview_div").style.top  = (mousePosition.y + offset[1]) + 'px';
		}
		if (TabletMouseDown) {
			mousePosition = {

				x : event.clientX,
				y : event.clientY
			};
			document.getElementById("tablet_main").style.transform = "none";
			document.getElementById("tablet_main").style.left = (mousePosition.x + offset[0]) + 'px';
			document.getElementById("tablet_main").style.top  = (mousePosition.y + offset[1]) + 'px';
		}
		if (LeitstelleFunkMouseDown) {
			mousePosition = {

				x : event.clientX,
				y : event.clientY
			};

			document.getElementById("leitstelle_funk").style.left = (mousePosition.x + offset[0]) + 'px';
			document.getElementById("leitstelle_funk").style.top  = (mousePosition.y + offset[1]) + 'px';
		}
	}, true);
	
    function zeigeDME(bool, header, value, aktiv, dmeconfig) {
        if (bool)
		{
			DMEHeader = header;
			DMEValue = value;
			DMEAktiv = aktiv;
            $("#dme").show();
			$("#dme_text").empty().append(DMEHeader + "<br /><br />" + DMEValue);			
			document.getElementById("dme_text_avaible").style.display = "none";
			
			
			document.getElementById("dme_verschieben").addEventListener('mousedown', function(e) {
				DMEMouseDown = true;
				offset = [
					$('#dme_verschieben').offset().left - e.clientX,
					$('#dme_verschieben').offset().top - e.clientY
				];
			}, true);
			
			if(DMEAktiv == false)
			{
				$("#dme_text").empty().append("Melder ausgeschalten");
				
				if (DMEAlarmBlink != null)
				{
					clearInterval(DMEAlarmBlink);
					DMEAlarmAktiv = false;
					document.getElementById("dme_text").style.background = DMEBackground			
					DMEAlarmBlink = null;
				}
			}
			
			if (dmeconfig != null)
			{
				document.getElementById('dme').style.background = "url(img/pager/" + dmeconfig.picture + ".png)";
				//document.getElementById('dme').style.backgroundSize = "cover";
				document.getElementById('dme').style.width = dmeconfig.width + "px";
				document.getElementById('dme').style.height = dmeconfig.height + "px";
				document.getElementById('dme').style.borderRadius = dmeconfig.radius + "px";
				
				document.getElementById('dme_bestaetigen').style.width = dmeconfig.bestaetigenwidth + "px";
				document.getElementById('dme_bestaetigen').style.height = dmeconfig.bestaetigenheight + "px";
				document.getElementById('dme_bestaetigen').style.borderRadius = dmeconfig.bestaetigenradius + "px";
				document.getElementById('dme_bestaetigen').style.top = dmeconfig.bestaetigentop + "px";
				document.getElementById('dme_bestaetigen').style.left = dmeconfig.bestaetigenleft + "px";
				
				document.getElementById('dme_hide').style.width = dmeconfig.hidewidth + "px";
				document.getElementById('dme_hide').style.height = dmeconfig.hideheight + "px";
				document.getElementById('dme_hide').style.borderRadius = dmeconfig.hideradius + "px";
				document.getElementById('dme_hide').style.top = dmeconfig.hidetop + "px";
				document.getElementById('dme_hide').style.left = dmeconfig.hideleft + "px";
				
				document.getElementById('dme_aus').style.width = dmeconfig.offwidth + "px";
				document.getElementById('dme_aus').style.height = dmeconfig.offheight + "px";
				document.getElementById('dme_aus').style.borderRadius = dmeconfig.offradius + "px";
				document.getElementById('dme_aus').style.top = dmeconfig.offtop + "px";
				document.getElementById('dme_aus').style.left = dmeconfig.offleft + "px";
				
				document.getElementById('dme_mute').style.width = dmeconfig.mutewidth + "px";
				document.getElementById('dme_mute').style.height = dmeconfig.muteheight + "px";
				document.getElementById('dme_mute').style.borderRadius = dmeconfig.muteradius + "px";
				document.getElementById('dme_mute').style.top = dmeconfig.mutetop + "px";
				document.getElementById('dme_mute').style.left = dmeconfig.muteleft + "px";
				
				document.getElementById('dme_text').style.width = (parseInt(dmeconfig.textwidth) - 10) + "px";
				document.getElementById('dme_text').style.height = (parseInt(dmeconfig.textheight) - 10) + "px";
				document.getElementById('dme_text').style.maxHeight = (parseInt(dmeconfig.textheight) - 10) + "px";
				document.getElementById('dme_text').style.borderRadius = dmeconfig.textradius + "px";
				document.getElementById('dme_text').style.top = dmeconfig.texttop + "px";
				document.getElementById('dme_text').style.left = dmeconfig.textleft + "px";
				document.getElementById('dme_text').style.background = dmeconfig.textbackgroundnormal;
				
				var mutetop = parseInt(dmeconfig.texttop) + parseInt(dmeconfig.textheight) - 17
				var muteleft = parseInt(dmeconfig.textleft) + parseInt(dmeconfig.textwidth) - 17
								
				document.getElementById('dme_muted').style.top =  mutetop;
				document.getElementById('dme_muted').style.left = muteleft;
				
				var avaibletop = parseInt(dmeconfig.texttop) + parseInt(dmeconfig.textheight) - 31
								
				document.getElementById('dme_text_avaible').style.top =  avaibletop;
				document.getElementById('dme_text_avaible').style.left = dmeconfig.textleft;
				document.getElementById('dme_text_avaible').style.width = dmeconfig.textwidth;
				
				DMEBackground = dmeconfig.textbackgroundnormal;
				DMEBackgroundAlarm = dmeconfig.textbackgroundalarm;				
			}
        }
		else
		{
            $("#dme").hide();
        }
    }
    function dmerefresh(dmeconfig) {
		document.getElementById('dme').style.background = "url(img/pager/" + dmeconfig.picture + ".png)";
		//document.getElementById('dme').style.backgroundSize = "cover";
		document.getElementById('dme').style.width = dmeconfig.width + "px";
		document.getElementById('dme').style.height = dmeconfig.height + "px";
		document.getElementById('dme').style.borderRadius = dmeconfig.radius + "px";
				
		document.getElementById('dme_bestaetigen').style.width = dmeconfig.bestaetigenwidth + "px";
		document.getElementById('dme_bestaetigen').style.height = dmeconfig.bestaetigenheight + "px";
		document.getElementById('dme_bestaetigen').style.borderRadius = dmeconfig.bestaetigenradius + "px";
		document.getElementById('dme_bestaetigen').style.top = dmeconfig.bestaetigentop + "px";
		document.getElementById('dme_bestaetigen').style.left = dmeconfig.bestaetigenleft + "px";
				
		document.getElementById('dme_hide').style.width = dmeconfig.hidewidth + "px";
		document.getElementById('dme_hide').style.height = dmeconfig.hideheight + "px";
		document.getElementById('dme_hide').style.borderRadius = dmeconfig.hideradius + "px";
		document.getElementById('dme_hide').style.top = dmeconfig.hidetop + "px";
		document.getElementById('dme_hide').style.left = dmeconfig.hideleft + "px";
				
		document.getElementById('dme_aus').style.width = dmeconfig.offwidth + "px";
		document.getElementById('dme_aus').style.height = dmeconfig.offheight + "px";
		document.getElementById('dme_aus').style.borderRadius = dmeconfig.offradius + "px";
		document.getElementById('dme_aus').style.top = dmeconfig.offtop + "px";
		document.getElementById('dme_aus').style.left = dmeconfig.offleft + "px";
				
		document.getElementById('dme_mute').style.width = dmeconfig.mutewidth + "px";
		document.getElementById('dme_mute').style.height = dmeconfig.muteheight + "px";
		document.getElementById('dme_mute').style.borderRadius = dmeconfig.muteradius + "px";
		document.getElementById('dme_mute').style.top = dmeconfig.mutetop + "px";
		document.getElementById('dme_mute').style.left = dmeconfig.muteleft + "px";
				
		document.getElementById('dme_text').style.width = (parseInt(dmeconfig.textwidth) - 10) + "px";
		document.getElementById('dme_text').style.height = (parseInt(dmeconfig.textheight) - 10) + "px";
		document.getElementById('dme_text').style.maxHeight = (parseInt(dmeconfig.textheight) - 10) + "px";
		document.getElementById('dme_text').style.borderRadius = dmeconfig.textradius + "px";
		document.getElementById('dme_text').style.top = dmeconfig.texttop + "px";
		document.getElementById('dme_text').style.left = dmeconfig.textleft + "px";
		document.getElementById('dme_text').style.background = dmeconfig.textbackgroundnormal;
				
		DMEBackground = dmeconfig.textbackgroundnormal;
		DMEBackgroundAlarm = dmeconfig.textbackgroundalarm;
		
		var mutetop = parseInt(dmeconfig.texttop) + parseInt(dmeconfig.textheight) - 17
		var muteleft = parseInt(dmeconfig.textleft) + parseInt(dmeconfig.textwidth) - 17
								
		document.getElementById('dme_muted').style.top =  mutetop;
		document.getElementById('dme_muted').style.left = muteleft;
		
		var avaibletop = parseInt(dmeconfig.texttop) + parseInt(dmeconfig.textheight) - 31
								
		document.getElementById('dme_text_avaible').style.top =  avaibletop;
		document.getElementById('dme_text_avaible').style.left = dmeconfig.textleft;
		document.getElementById('dme_text_avaible').style.width = dmeconfig.textwidth;
	}
	
	function DMEAlarm()
	{
		if (DMEAlarmAktiv == true)
		{
			DMEAlarmAktiv = false;
			document.getElementById("melder_text").style.background = DMEBackground
		}
		else
		{
			DMEAlarmAktiv = true;
			document.getElementById("melder_text").style.background = DMEBackgroundAlarm
		}
	}
	
	function FFDMEAlarm()
	{
		if (DMEAlarmAktiv == true)
		{
			DMEAlarmAktiv = false;
			document.getElementById("dme_text").style.background = DMEBackground
		}
		else
		{
			DMEAlarmAktiv = true;
			document.getElementById("dme_text").style.background = DMEBackgroundAlarm
		}
	}
	
    function statusgeber(bool, setstatus, dmeconfig, dme) { 
        if (bool) {
            $("#statusgeber").show();
           
			if (dme == true) { $("#melder").show(); }
			BildschirmschonerDeaktivieren(); 
			
			document.getElementById("statusgeber_verschieben").addEventListener('mousedown', function(e) {
				StatusMouseDown = true;
				offset = [
					$('#statusgeber_verschieben').offset().left - e.clientX,
					$('#statusgeber_verschieben').offset().top - e.clientY
				];
			}, true);
			
			document.getElementById("melder_verschieben").addEventListener('mousedown', function(e) {
				MelderMouseDown = true;
				offset = [
					$('#melder_verschieben').offset().left - e.clientX,
					$('#melder_verschieben').offset().top - e.clientY
				];
			}, true);
			
			if(setstatus != false){
			document.getElementById('statusanzeige').style.background = "green";
			document.getElementById('statuslst').style.background = "transparent";
			$('#statuslst').empty().append('');
			status(parseInt(setstatus))
			}
						
			if (dmeconfig != null)
			{
				document.getElementById('melder').style.background = "url(img/pager/" + dmeconfig.picture + ".png)";
				//document.getElementById('melder').style.backgroundSize = "cover";
				document.getElementById('melder').style.width = dmeconfig.width + "px";
				document.getElementById('melder').style.height = dmeconfig.height + "px";
				document.getElementById('melder').style.borderRadius = dmeconfig.radius + "px";
				
				document.getElementById('melder_bestaetigen').style.width = dmeconfig.bestaetigenwidth + "px";
				document.getElementById('melder_bestaetigen').style.height = dmeconfig.bestaetigenheight + "px";
				document.getElementById('melder_bestaetigen').style.borderRadius = dmeconfig.bestaetigenradius + "px";
				document.getElementById('melder_bestaetigen').style.top = dmeconfig.bestaetigentop + "px";
				document.getElementById('melder_bestaetigen').style.left = dmeconfig.bestaetigenleft + "px";
				
				document.getElementById('melder_hide').style.width = dmeconfig.hidewidth + "px";
				document.getElementById('melder_hide').style.height = dmeconfig.hideheight + "px";
				document.getElementById('melder_hide').style.borderRadius = dmeconfig.hideradius + "px";
				document.getElementById('melder_hide').style.top = dmeconfig.hidetop + "px";
				document.getElementById('melder_hide').style.left = dmeconfig.hideleft + "px";
				
				document.getElementById('melder_mute').style.width = dmeconfig.mutewidth + "px";
				document.getElementById('melder_mute').style.height = dmeconfig.muteheight + "px";
				document.getElementById('melder_mute').style.borderRadius = dmeconfig.muteradius + "px";
				document.getElementById('melder_mute').style.top = dmeconfig.mutetop + "px";
				document.getElementById('melder_mute').style.left = dmeconfig.muteleft + "px";
				
				document.getElementById('melder_text').style.width = (parseInt(dmeconfig.textwidth) - 10) + "px";
				document.getElementById('melder_text').style.height = (parseInt(dmeconfig.textheight) - 10) + "px";
				document.getElementById('melder_text').style.maxHeight = (parseInt(dmeconfig.textheight) - 10) + "px";
				document.getElementById('melder_text').style.borderRadius = dmeconfig.textradius + "px";
				document.getElementById('melder_text').style.top = dmeconfig.texttop + "px";
				document.getElementById('melder_text').style.left = dmeconfig.textleft + "px";
				document.getElementById('melder_text').style.background = dmeconfig.textbackgroundnormal;
								
				
				var mutetop = parseInt(dmeconfig.texttop) + parseInt(dmeconfig.textheight) - 17
				var muteleft = parseInt(dmeconfig.textleft) + parseInt(dmeconfig.textwidth) - 17
								
				document.getElementById('melder_muted').style.top =  mutetop;
				document.getElementById('melder_muted').style.left = muteleft;	
						
				DMEBackground = dmeconfig.textbackgroundnormal;
				DMEBackgroundAlarm = dmeconfig.textbackgroundalarm;
			}
        } else {
            $("#statusgeber").hide();
            $("#melder").hide();
        }
    }
	
    function melderrefresh(dmeconfig)
	{ 
		document.getElementById('melder').style.background = "url(img/pager/" + dmeconfig.picture + ".png)";
		//document.getElementById('melder').style.backgroundSize = "cover";
		document.getElementById('melder').style.width = dmeconfig.width + "px";
		document.getElementById('melder').style.height = dmeconfig.height + "px";
		document.getElementById('melder').style.borderRadius = dmeconfig.radius + "px";
				
		document.getElementById('melder_bestaetigen').style.width = dmeconfig.bestaetigenwidth + "px";
		document.getElementById('melder_bestaetigen').style.height = dmeconfig.bestaetigenheight + "px";
		document.getElementById('melder_bestaetigen').style.borderRadius = dmeconfig.bestaetigenradius + "px";
		document.getElementById('melder_bestaetigen').style.top = dmeconfig.bestaetigentop + "px";
		document.getElementById('melder_bestaetigen').style.left = dmeconfig.bestaetigenleft + "px";
				
		document.getElementById('melder_hide').style.width = dmeconfig.hidewidth + "px";
		document.getElementById('melder_hide').style.height = dmeconfig.hideheight + "px";
		document.getElementById('melder_hide').style.borderRadius = dmeconfig.hideradius + "px";
		document.getElementById('melder_hide').style.top = dmeconfig.hidetop + "px";
		document.getElementById('melder_hide').style.left = dmeconfig.hideleft + "px";
				
		document.getElementById('melder_mute').style.width = dmeconfig.mutewidth + "px";
		document.getElementById('melder_mute').style.height = dmeconfig.muteheight + "px";
		document.getElementById('melder_mute').style.borderRadius = dmeconfig.muteradius + "px";
		document.getElementById('melder_mute').style.top = dmeconfig.mutetop + "px";
		document.getElementById('melder_mute').style.left = dmeconfig.muteleft + "px";
				
		document.getElementById('melder_text').style.width = (parseInt(dmeconfig.textwidth) - 10) + "px";
		document.getElementById('melder_text').style.height = (parseInt(dmeconfig.textheight) - 10) + "px";
		document.getElementById('melder_text').style.maxHeight = (parseInt(dmeconfig.textheight) - 10) + "px";
		document.getElementById('melder_text').style.borderRadius = dmeconfig.textradius + "px";
		document.getElementById('melder_text').style.top = dmeconfig.texttop + "px";
		document.getElementById('melder_text').style.left = dmeconfig.textleft + "px";
		document.getElementById('melder_text').style.background = dmeconfig.textbackgroundnormal;
				
		DMEBackground = dmeconfig.textbackgroundnormal;
		DMEBackgroundAlarm = dmeconfig.textbackgroundalarm;
				
		var mutetop = parseInt(dmeconfig.texttop) + parseInt(dmeconfig.textheight) - 17
		var muteleft = parseInt(dmeconfig.textleft) + parseInt(dmeconfig.textwidth) - 17
												
		document.getElementById('melder_muted').style.top =  mutetop;
		document.getElementById('melder_muted').style.left = muteleft;
	}
	
    function EmergencyCall(jobs, voicesystem) {
		$("#emergencycall_form").show();
        $("#vehicle_form").hide();
		$("#control_form").hide();
		$("#tablet_gefwarn_menu").hide();
		$("#tablet_form").hide();
		$("#tablet_main").show();
		
		var insertEmergency = ''
		var insertQuestion = ''
		for (var i = 0; i < jobs.length; i ++)
		{
			if (jobs[i].emc_number != "" && jobs[i].emc_number != "000")
			{
				insertEmergency += '<div style="display:inline-block;">';
					insertEmergency += '<button id="emergencycall_' + jobs[i].job + '" style="background: url(img/jobs/' + jobs[i].emc_number + '.png);background-size:cover;cursor: pointer; width:67px;height:67px;border-radius:10px;" type="submit"></button>';
				insertEmergency += '</div>';				
			}
			if (jobs[i].emc_number != "" && jobs[i].control == true)
			{
				insertQuestion += '<div style="display:inline-block;text-align:center">';
				insertQuestion += '<button id="questioncall_' + jobs[i].job + '" style="background: url(img/jobs/' + jobs[i].image + '.png);background-size:cover;cursor: pointer; width:67px;height:67px;border-radius:10px;" type="submit"></button><br />';
				insertQuestion += jobs[i].value + '</div>';
			}
		}
		
		//InsertText += '</div>';
		//InsertText += '<div style="width:643px;height:20px">';
		//InsertText += '</div>';
		//InsertText += '<div id="emergencycall_send" style="width:643px;font-size:14px;font-family:Arial;color:white;text-align:center;">';
		//InsertText += '</div>';
		
		document.getElementById('tablet_call_emergency_jobs').innerHTML = insertEmergency;
		document.getElementById('tablet_call_question_jobs').innerHTML = insertQuestion;
		document.getElementById('emergencycall_send').innerHTML = "";
		
		for (var i = 0; i < jobs.length; i ++)
		{
			$("#emergencycall_" + jobs[i].job).click(function (e) {
				e.preventDefault(); // Prevent form from submitting	
				document.getElementById('emergencycall_send').innerHTML = "";	
				
				var EmergencyCallSend = "";
				for (var j = 0; j < jobs.length; j ++)
				{
					if (jobs[j].job == e.target.id.replace("emergencycall_",""))
					{
						if (jobs[j].control == true && voicesystem != null && voicesystem != "")
						{
							EmergencyCallSend = '<center><div style="border-radius:10px;font-size:16px;font-family:Arial;color:white;width:90%;background:darkgreen;text-align:center;padding: 10px 0px;">Notruf ' + jobs[j].emc_number + ' ist telefonisch erreichbar!</div><br /><br />';
							
							EmergencyCallSend += '<button id="emergencycall_call_' + jobs[j].job + '" number="' + jobs[j].emc_number + '" style="border: thin solid white;cursor:pointer;width:90%;background:darkgreen;color:white;font-size:14px;font-family:Arial;height:30px;border-radius:10px">Notruf ' + jobs[j].emc_number + ' wählen</button>';
							EmergencyCallSend += '</center>';
							
							document.getElementById('emergencycall_send').innerHTML = EmergencyCallSend;
							
							$("#emergencycall_call_" + jobs[j].job).click(function (e) {
								e.preventDefault(); // Prevent form from submitting
								
								$.post("https://emergencydispatch/emergency_call", JSON.stringify({
									unit: e.target.id.replace('emergencycall_call_', ''),
									type: e.target.getAttribute("number")
								}));
								
								return
							})
						}
						else if (jobs[j].vehicle == true || (jobs[j].control == true && (voicesystem != null || voicesystem != "")))
						{
							EmergencyCallSend = '<center><div style="border-radius:10px;font-size:16px;font-family:Arial;color:white;width:90%;background:darkgreen;text-align:center;padding: 10px 0px;">Notruf ' + jobs[j].emc_number + ' ist nur schriftlich erreichbar!</div><br /><br />';
							
							EmergencyCallSend += '<input id="emergencycall_text" placeholder="Bitte teile dein Anliegen mit" type="text" style="width:90%;font-size:14px;margin-bottom:5px;" /><br />';
							EmergencyCallSend += '<button id="emergencycall_send_' + jobs[j].job + '" style="border: thin solid white;cursor:pointer;width:90%;background:darkgreen;color:white;font-size:14px;font-family:Arial;height:30px;border-radius:10px">Notruf senden</button>';
							EmergencyCallSend += '</center>';
							
							document.getElementById('emergencycall_send').innerHTML = EmergencyCallSend;
							
							$("#emergencycall_send_" + jobs[j].job).click(function (e) {
								e.preventDefault(); // Prevent form from submitting
								
								if (document.getElementById('emergencycall_text').value != "")
								{
									document.getElementById(e.target.id).style.display = "none";
									$.post("https://emergencydispatch/new_call", JSON.stringify({
										unit: e.target.id.replace('emergencycall_send_', ''),
										call: document.getElementById('emergencycall_text').value
									}));
									
									
									EmergencyCallSend = '<center><div style="border-radius:10px;font-size:16px;font-family:Arial;color:white;width:90%;background:darkgreen;text-align:center;padding: 10px 0px;">Notruf abgesendet!</div></center>';
									document.getElementById('emergencycall_send').innerHTML = EmergencyCallSend;
								}
								
								return
							})
						}
						else
						{
							EmergencyCallSend = '<center><div style="border-radius:10px;font-size:16px;font-family:Arial;color:white;width:90%;background:darkred;text-align:center;padding: 10px 0px;">Notruf ' + jobs[j].emc_number + ' ist aktuell nicht erreichbar!</div></center>';
							document.getElementById('emergencycall_send').innerHTML = EmergencyCallSend;
						}
					}
				}
				
				return
			})
			$("#questioncall_" + jobs[i].job).click(function (e) {
				e.preventDefault(); // Prevent form from submitting	
				
				$.post("https://emergencydispatch/emergency_call", JSON.stringify({
					unit: e.target.id.replace('questioncall_', ''),
					type: "Amtsanruf"
				}));
								
				return
			})
		}
    }
	
    function TabletSettings(settings, pager, dmename, background)
	{
		var volume = 20;
		var zoom = 100
				
		if (settings.length > 0)
		{
			volume = settings[0].volume * 100;
			
			if (settings[0].zoom != "" && settings[0].zoom != null)
			{
				zoom = settings[0].zoom;
			}
		}
		
		var insertText = '<center><div style="height:100%;overflow-y:scroll;width:90%;text-align:left">';
		
		insertText += '<div style="width:100%;height:10px;"></div>';
		insertText += '<div style="height: 50px; width: 100%;text-align:right;"><button id="settings_back" style="float:right; cursor:pointer;height:50px; width: 50px; background: url(img/back.png); background-size:cover;"></button><button id="settings_reset" style="float:right; cursor:pointer;height:50px; width: 100px; color:white; background: #222; border-radius:5px;margin-right:10px">Reset</button> </div>';
		
		insertText += '<div style="width:90%;font-size:18px;font-family:Arial;color:white;border-bottom: thin solid white">Gesamtlautstärke:</div><br />';
			insertText += '<input id="settings_volume" style="width:99%" type="range" min="0" max="100" step="1.0" value="' + volume + '"><br />';
			insertText += '<div style="width:99%;position:relative">';
				insertText += '<div style="position:absolute;left:0%;text-align:center">0%</div>';
				insertText += '<div style="position:absolute;left:25%;text-align:center">25%</div>';
				insertText += '<div style="position:absolute;left:50%;text-align:center">50%</div>';
				insertText += '<div style="position:absolute;left:75%;text-align:center">75%</div>';
				insertText += '<div style="position:absolute;right:0%;text-align:right">100%</div>';
			insertText += '</div>';
			
		insertText += '<br /><br />';
		
		insertText += '<div style="width:90%;font-size:18px;font-family:Arial;color:white;border-bottom: thin solid white">Zoom (Leitstelle, Funk, Melder):</div><br />';
			insertText += '<input id="settings_zoom" style="width:99%" type="range" min="70" max="100" step="1.0" value="' + zoom + '"><br />';
			insertText += '<div style="width:99%;position:relative">';
				insertText += '<div style="position:absolute;left:0%;text-align:center">70%</div>';
				insertText += '<div style="position:absolute;left:33%;text-align:center">80%</div>';
				insertText += '<div style="position:absolute;left:66%;text-align:center">90%</div>';
				insertText += '<div style="position:absolute;right:0%;text-align:right">100%</div>';
			insertText += '</div>';
			
		insertText += '<br /><br />';
		insertText += '<div style="width:90%;font-size:18px;font-family:Arial;color:white;border-bottom: thin solid white">Hintergrundbild Tablet:</div><br />';
		insertText += '<div style="width:100%;float:left">';
			for (var i = 0; i < background.length; i ++)
			{
				insertText += '<div id="settings_select_background_' + i + '" style="margin-right: 5px;float:left;cursor:pointer;border: thin solid white;border-radius: 5px; width:150px;height:85px;text-align:center;background:url(img/tablet/' + background[i] + '.png);background-size: cover;"></div>';
			}
		insertText += '</div>';
		insertText += '<div style="float:left;width:99%;height:20px;"></div>';
		insertText += '<div style="width:90%;font-size:18px;font-family:Arial;color:white;border-bottom: thin solid white">Melderauswahl:</div><br />';
				
		insertText += '<div style="width:99%;float:left">';
		for (var i = 0; i < pager.length; i ++)
		{
			var Rahmen = "none";
			
			if (pager[i].name == dmename)
			{
				Rahmen = "thin solid white";
			}
			
			//
			insertText += '<div style="float:left; width:170px;height:200px;text-align:center">';			
				insertText += '<div id="settings_select_pager_' + i + '" style="cursor:pointer;float:left;border: ' + Rahmen + ';border-radius: 5px; width:150px;height:150px;text-align:center;background:url(img/pager/' + pager[i].config.picture + '.png);background-size: contain;background-repeat: no-repeat;background-position: center; "></div><br />';
				insertText += '<div style="float:left;width:150px;text-align:center;font-size:14px;font-family:Arial;color:white">' + pager[i].name + '</div>';
			insertText += '</div>';
		}
		insertText += '</div>';
		
		insertText += '<div style="float:left;width:99%;height:20px;"></div>';
		insertText += '<div style="width:90%;font-size:18px;font-family:Arial;color:white;border-bottom: thin solid white">Funkgerät Auswahl:</div><br />';
				
		insertText += '<div style="width:99%;float:left">';
			insertText += '<div style="float:left; width:170px;height:200px;text-align:center">';			
				insertText += '<div id="settings_select_sepura_Standard" style="cursor:pointer;float:left;border-radius: 5px; width:150px;height:150px;text-align:center;background:url(img/sepura/sepura1.png);background-size: contain;background-repeat: no-repeat;background-position: center; "></div>';
			insertText += '</div>';
			
			insertText += '<div style="float:left; width:170px;height:200px;text-align:center">';
				insertText += '<div id="settings_select_sepura_HBC3" style="cursor:pointer;float:left;border-radius: 5px; width:150px;height:150px;text-align:center;background:url(img/sepura/sepura_hbc3.png);background-size: contain;background-repeat: no-repeat;background-position: center; "></div>';
			insertText += '</div>';
		insertText += '</div>';
		
		insertText += '</div></center>';
			
        document.getElementById("settings_form").innerHTML = insertText;
		$('#tablet_form').hide();
		$('#settings_form').show();
    
		$("#settings_reset").click(function (e) {
			e.preventDefault(); // Prevent form from submitting
			$.post("https://emergencydispatch/settings_reset", JSON.stringify({
			}));
			return			
		})
		$("#settings_back").click(function (e) {
			e.preventDefault(); // Prevent form from submitting
			$("#vehicle_form").hide();
            $("#control_form").hide();
            $("#settings_form").hide();
            $("#vehicle_einsatz_details").hide();
            $("#tablet_form").show();
            $("#tablet_main").show();
            $("#emergencycall_form").hide();
			$("#tablet_gefwarn_menu").hide();
            $("#ivena_monitor_form").hide();
            $("#ivena_anmeldung_form").hide();
			return
		})	
	
		document.getElementById("settings_volume").addEventListener("change", SaveSettingsVolume);
		document.getElementById("settings_zoom").addEventListener("change", SaveSettingsZoom);
	
		$("#settings_select_sepura_HBC3").click(function (e)
		{				
			e.preventDefault(); // Prevent form from submitting
			$.post("https://emergencydispatch/settings_select_sepura", JSON.stringify({
				sepura: e.target.id.replace('settings_select_sepura_', '')
			}));
			return
		})
		
		$("#settings_select_sepura_Standard").click(function (e)
		{				
			e.preventDefault(); // Prevent form from submitting
			$.post("https://emergencydispatch/settings_select_sepura", JSON.stringify({
				sepura: e.target.id.replace('settings_select_sepura_', '')
			}));
			return
		})
	
		for (var i = 0; i < pager.length; i ++)
		{
			$("#settings_select_pager_" + i).click(function (e)
			{				
				e.preventDefault(); // Prevent form from submitting
				$.post("https://emergencydispatch/settings_select_pager", JSON.stringify({
					id: e.target.id.replace('settings_select_pager_', '')
				}));
				return
			})
		}
		
		for (var i = 0; i < background.length; i ++)
		{
			$("#settings_select_background_" + i).click(function (e)
			{				
				e.preventDefault(); // Prevent form from submitting
				$.post("https://emergencydispatch/settings_select_background", JSON.stringify({
					id: e.target.id.replace('settings_select_background_', '')
				}));
				return
			})
		}
	}
	
	function SaveSettingsVolume()
	{
		$.post("https://emergencydispatch/settings_save_volume", JSON.stringify({
			volume: document.getElementById("settings_volume").value / 100
		}));		
		
		playAudio("sepura/Sepura_Klick", document.getElementById("settings_volume").value / 100)
	}
	
	function SaveSettingsZoom()
	{
		$.post("https://emergencydispatch/settings_save_zoom", JSON.stringify({
			zoom: document.getElementById("settings_zoom").value
		}));		
	}
	
    function EinsatzWeiterleitenMenu_Laden()
	{
		var InsertText = '<div style="margin-top:10px;width:100%;font-weight:bold;font-size:24px;color:#818181;text-align:center;padding-bottom:5px;border-bottom:thin solid #818181;border-width:2px;margin-bottom:20px;">Einsatz weiterleiten</div><table id="ctl_dispatch_weiterleiten" class="tabelle" style="width:70%;margin-left:15%;text-align:center"></table>';
		
		document.getElementById("leitstelle_middle").innerHTML = InsertText
	}
	
    function EinsatzMergeMenu_Laden()
	{
		var InsertText = '<div style="margin-top:10px;width:100%;font-weight:bold;font-size:24px;color:#818181;text-align:center;padding-bottom:5px;border-bottom:thin solid #818181;border-width:2px;margin-bottom:20px;">Einsatz zusammenführen</div><table id="ctl_dispatch_merge" class="tabelle" style="border-spacing: 5px;width:90%;margin-left:5%;text-align:center;font-size:14px"></table>';
		
		document.getElementById("leitstelle_middle").innerHTML = InsertText
	}
	
	function EinsatzMergeMenu(list)
	{
		var table = document.getElementById("ctl_dispatch_merge");
		
		var row = table.insertRow();
		var cell_number = row.insertCell(0);
		var cell_postal = row.insertCell(1);
		var cell_issue = row.insertCell(2);	
		var cell_action = row.insertCell(3);
		
		cell_number.style = "font-weight:bold;font-size:16px;"
		cell_postal.style = "font-weight:bold;font-size:16px;"
		cell_issue.style = "font-weight:bold;font-size:16px;"
		
		cell_number.innerHTML = "Einsatznummer"
		cell_postal.innerHTML = "Postleitzahl"
		cell_issue.innerHTML = "Einsatzbeschreibung"
		
		
		for (var i = 0; i < list.length; i++)
		{
			if (list[i].number != dispatch_number)
			{
				var row = table.insertRow();
				var cell_number = row.insertCell(0);
				var cell_postal = row.insertCell(1);
				var cell_issue = row.insertCell(2);	
				var cell_action = row.insertCell(3);

				cell_number.style = "font-weight:bold;padding:7px 8px;background:#222;border-radius:5px;"
				cell_postal.style = "padding:7px 8px;background:#222;border-radius:5px;"
				cell_issue.style = "padding:7px 8px;background:#222;border-radius:5px;"
				cell_action.style = "padding:7px 8px;background:#222;border-radius:5px;"
			
				cell_number.innerHTML = list[i].number	
				cell_postal.innerHTML = list[i].postal

				if (list[i].dispatch_issue == "" || list[i].dispatch_code == "")
				{ cell_issue.innerHTML = list[i].issue }
				else
				{ cell_issue.innerHTML = "[" + list[i].dispatch_code + "] " + list[i].dispatch_issue }
				
				cell_action.innerHTML = '<i id="dispatch_merge_' + list[i].number + '" class="fa-solid fa-arrow-right" style="padding:5px;border-radius:5px;font-size:24px;background:orange;color:white;cursor:pointer"></i>'				
			
				$("#dispatch_merge_" + list[i].number).click(function (e) {				
					e.preventDefault(); // Prevent form from submitting
					
					$.post("https://emergencydispatch/dispatch_merge_mit", JSON.stringify({
					  old_nr: dispatch_number,
					  new_nr: e.target.id.replace('dispatch_merge_', ''),
					}));
					return
				})
			}
		}
	}
	
	function EinsatzWeiterleitenMenu(bool, picture, value, call) {
        if (bool)
		{
			var table = document.getElementById("ctl_dispatch_weiterleiten");
			var row = table.insertRow();
			var cell_image = row.insertCell(0);
			var cell_name = row.insertCell(1);
			var cell_avaible = row.insertCell(2);
			
			cell_image.style = "padding:7px 8px;background:#222;border-radius:5px;"
			cell_image.innerHTML = '<img src="img/jobs/' + picture + '.png" style="height:67px;border-radius:5px" />';
			
			cell_name.style = "padding:7px 8px;background:#222;border-radius:5px;"
			cell_name.innerHTML = call;
									
			if (document.getElementById("ctl_control_verfuegbar_" + value).style.background == "orange")
			{
				cell_avaible.innerHTML = '<i id="weiterleiten_an_' + value + '" class="fa-solid fa-message" style="cursor:pointer;font-size:24px;padding:7px 7px; color:white; background:orange; border-radius:5px;"></i>'
			
				$("#weiterleiten_an_" + value).click(function (e) {				
					e.preventDefault(); // Prevent form from submitting
					
					$.post("https://emergencydispatch/weiterleiten_an", JSON.stringify({
					  unit: e.target.id.replace('weiterleiten_an_', ''),
					  call: false,
					  dispatch: dispatch_number,
					}));
					return
				})
			}
			else if (document.getElementById("ctl_control_verfuegbar_" + value).style.background == "darkgreen")
			{
				cell_avaible.innerHTML = '<i id="weiterleiten_an_' + value + '" class="fa-solid fa-phone" style="cursor:pointer;font-size:24px;padding:7px 7px; color:white; background:darkgreen; border-radius:5px;"></i>'
				
				$("#weiterleiten_an_" + value).click(function (e) {				
					e.preventDefault(); // Prevent form from submitting
					
					$.post("https://emergencydispatch/weiterleiten_an", JSON.stringify({
					  unit: e.target.id.replace('weiterleiten_an_', ''),
					  call: true,
					  dispatch: dispatch_number,
					}));
					return
				})
			}
			else
			{ cell_avaible.innerHTML = '<i class="fa-solid fa-x" style="font-size:24px;padding:7px 7px; color:white; background:darkred; border-radius:5px;"></i>' }
        } else {
            $("#emergencycall_form").hide();
        }
    }
	
    function tablet_main(bool, isleitstelle, isfahrzeug, leitstelleallowed, fahrzeugallowed, value_issue, isadmin, ismanager, hasradio, bg, ivena_anmeldung, ivena_monitor, enummer, pzc_category, pzc)
	{
		if (bool) {					
			PZCList = pzc
			document.getElementById("tablet_verschieben").addEventListener('mousedown', function(e) {
				TabletMouseDown = true;
				offset = [
					$('#tablet_verschieben').offset().left - e.clientX,
					$('#tablet_verschieben').offset().top - e.clientY
				];
			}, true);
		
			document.getElementById("tablet_vehicle_overview").innerHTML = "&emsp;";
            $("#vehicle_form").hide();
            $("#control_form").hide();
            $("#tablet_form").show();
			$('#settings_form').hide();
            $("#tablet_main").fadeIn();
            $("#emergencycall_form").hide();
			$("#tablet_gefwarn_menu").hide();
			
            document.getElementById("ivena_anmeldung_form").style.display = "none";
            document.getElementById("ivena_monitor_form").style.display = "none";
			
			if (bg == null || bg == "")
			{
				bg = "standard";
			}
			
			document.getElementById("vehicle_form").style.background = "url(img/tablet/" + bg + ".png)";
			document.getElementById("tablet_form").style.background = "url(img/tablet/" + bg + ".png)";
			document.getElementById("settings_form").style.background = "url(img/tablet/" + bg + ".png)";
			document.getElementById("vehicle_einsatz_details").style.background = "url(img/tablet/" + bg + ".png)";
			document.getElementById("emergencycall_form").style.background = "url(img/tablet/" + bg + ".png)";
			document.getElementById("tablet_gefwarn_menu").style.background = "url(img/tablet/" + bg + ".png)";
			document.getElementById("ivena_anmeldung_form").style.background = "url(img/tablet/" + bg + ".png)";
			document.getElementById("ivena_monitor_form").style.background = "url(img/tablet/" + bg + ".png)";
			
			AccessAdmin = isadmin;
			AccessManager = ismanager;
			AccessControl = leitstelleallowed;
			AccessVehicle = fahrzeugallowed;
			IsControl = isleitstelle;
			IsVehicle = isfahrzeug;
			HasRadio = hasradio;
									
			issueText = value_issue;
						
			if (isadmin == false)
			{
				document.getElementById("tablet_admin").style.background = "url(img/tablet_admin_not.png)";
			}
			else
			{
				document.getElementById("tablet_admin").style.background = "url(img/tablet_admin.png)";
			}
			
			if (ismanager == false)
			{
				//document.getElementById("tablet_managment").style.background = "url(img/tablet_managment_not.png)";
			}
			else
			{
				//document.getElementById("tablet_managment").style.background = "url(img/tablet_managment.png)";
			}
			
            document.getElementById("tablet_ivena_anmeldung").style.display = "none";
            document.getElementById("tablet_ivena_monitor").style.display = "none";
			document.getElementById("tablet_entervehicle").style.display = "";			
			document.getElementById("tablet_entercontrol").style.display = "";
			
			document.getElementById("ivena_anmeldung_form_einsatznummer").value = enummer
			
			if (enummer == "" || enummer == null)
			{ document.getElementById("ivena_anmeldung_form_einsatznummer").value = "0" }
			
			if (ivena_anmeldung == true)
			{ document.getElementById("tablet_ivena_anmeldung").style.display = ""; }
			if (ivena_monitor == true)
			{ document.getElementById("tablet_ivena_monitor").style.display = ""; }
			
			if(isleitstelle == true)
			{
				document.getElementById("entercontrol").style.background = "url(img/tablet_control.png)";
				document.getElementById("text_control").innerHTML = "Leitstelle verlassen";
				document.getElementById("tablet_entervehicle").style.display = "none";
			}
			else
			{
				document.getElementById("text_control").innerHTML = "Leitstelle besetzen";
				if(leitstelleallowed === false || hasradio == false)
				{
					document.getElementById("entercontrol").style.background = "url(img/tablet_control_not.png)";
				}
				else
				{
					document.getElementById("entercontrol").style.background = "url(img/tablet_control.png)";
				}
			}
				
			if(isfahrzeug == true)
			{
				document.getElementById("entervehicle").style.background = "url(img/tablet_vehicle.png)";
				document.getElementById("text_vehicle").innerHTML = "Fahrzeug verlassen";
				document.getElementById("tablet_entercontrol").style.display = "none";
			}
			else
			{
				document.getElementById("text_vehicle").innerHTML = "Fahrzeug besetzen";
				if(fahrzeugallowed === false || hasradio == false)
				{
					document.getElementById("entervehicle").style.background = "url(img/tablet_vehicle_not.png)";
				}
				else
				{
					document.getElementById("entervehicle").style.background = "url(img/tablet_vehicle.png)";
				}	
			}
			
			document.getElementById("ivena_diagnose_auswahl_main").innerHTML = '';
			document.getElementById("ivena_diagnose_auswahl_sub").innerHTML = '';
			document.getElementById("ivena_diagnose_auswahl_diagnose").innerHTML = '';
			
			for (var i = 0; i < pzc_category.length; i++)
			{
				var main_exist = false;
				
				var elem = document.getElementById("ivena_diagnose_auswahl_main").children;
				for(var a = 0; a < elem.length; a++)
				{ if (elem[a].innerHTML == pzc_category[i].main_category) { main_exist = true; break; } }		
				
				if (main_exist == false)
				{
					$("#ivena_diagnose_auswahl_main").append('<button id="ivena_diagnose_auswahl_main_' + i + '" class="ivena_diagnose_button">' + pzc_category[i].main_category + '</button>')
					$("#ivena_diagnose_auswahl_main_" + i).click(function (e) {						
						e.preventDefault(); // Prevent form from submitting
												
						var elem = document.getElementById("ivena_diagnose_auswahl_main").children;
						for(var a = 0; a < elem.length; a++)
						{ if (elem[a].classList.contains('ivena_diagnose_button_selected')) { elem[a].classList.remove("ivena_diagnose_button_selected"); } }		
						
						e.target.classList.add("ivena_diagnose_button_selected");
												
						elem = document.getElementById("ivena_diagnose_auswahl_sub").children;
						for(var a = 0; a < elem.length; a++)						
						{
							if (elem[a].getAttribute("main") == e.target.innerHTML)
							{ elem[a].style.display = ""; }
							else
							{ elem[a].style.display = "none"; }
						}
												
						elem = document.getElementById("ivena_diagnose_auswahl_diagnose").children;
						for(var a = 0; a < elem.length; a++)						
						{ elem[a].style.display = "none"; }
					
						return
					})
				}
				$("#ivena_diagnose_auswahl_sub").append('<button id="ivena_diagnose_auswahl_sub_' + i + '" class="ivena_diagnose_button" main="' + pzc_category[i].main_category + '" style="display:none">' + pzc_category[i].sub_category + '</button>')
			
				$("#ivena_diagnose_auswahl_sub_" + i).click(function (e) {						
					e.preventDefault(); // Prevent form from submitting
												
					var elem = document.getElementById("ivena_diagnose_auswahl_sub").children;
					for(var a = 0; a < elem.length; a++)
					{ if (elem[a].classList.contains('ivena_diagnose_button_selected')) { elem[a].classList.remove("ivena_diagnose_button_selected"); } }		
						
					e.target.classList.add("ivena_diagnose_button_selected");
												
					elem = document.getElementById("ivena_diagnose_auswahl_diagnose").children;
					for(var a = 0; a < elem.length; a++)						
					{
						if (elem[a].getAttribute("sub") == e.target.innerHTML)
						{ elem[a].style.display = ""; }
						else
						{ elem[a].style.display = "none"; }
					}
				
					return
				})
			}
			
			for (var i = 0; i < pzc.length; i++)
			{
				$("#ivena_diagnose_auswahl_diagnose").append('<button id="ivena_diagnose_auswahl_diagnose_' + i + '" class="ivena_diagnose_button" pzc="' + pzc[i].pzc + '" sk1="' + pzc[i].sk1 + '" sk2="' + pzc[i].sk2 + '" sk3="' + pzc[i].sk3 + '" sub="' + pzc[i].sub_category + '" style="display:none">' + pzc[i].diagnose + '</button>')
			
				$("#ivena_diagnose_auswahl_diagnose_" + i).click(function (e) {						
					e.preventDefault(); // Prevent form from submitting
												
					document.getElementById("ivena_anmeldung_form_diagnose").value = e.target.getAttribute("pzc");
					document.getElementById("ivena_anmeldung_form_dringlichkeit").innerHTML = '';
					document.getElementById("ivena_anmeldung_form_sk1_optionen").style.visibility = "hidden"
					
					if (e.target.getAttribute("sk3") == "true")
					{ $("#ivena_anmeldung_form_dringlichkeit").append('<option value="3">SK 3 - ambulante Behandlung</option>'); }
					if (e.target.getAttribute("sk2") == "true")
					{ $("#ivena_anmeldung_form_dringlichkeit").append('<option value="2">SK 2 - stationäre Aufnahme wahrscheinlich</option>'); }
					if (e.target.getAttribute("sk1") == "true")
					{ $("#ivena_anmeldung_form_dringlichkeit").append('<option value="1">SK 1 - sofortige Behandlung</option>'); }
				
					if (document.getElementById("ivena_anmeldung_form_dringlichkeit").value == "1")
					{ document.getElementById("ivena_anmeldung_form_sk1_optionen").style.visibility = "visible"; }
				
					var elem = document.getElementById("ivena_diagnose_auswahl_diagnose").children;
					for(var a = 0; a < elem.length; a++)
					{ if (elem[a].classList.contains('ivena_diagnose_button_selected')) { elem[a].classList.remove("ivena_diagnose_button_selected"); } }		
						
					e.target.classList.add("ivena_diagnose_button_selected");
					
					$('#ivena_anmeldung_form_anmeldung').fadeIn();
					$('#ivena_anmeldung_form_anmeldung2').fadeIn();
					$('#ivena_anmeldung_form_diagnose_auswahl').fadeOut();
					
					return
				})
			}
		}
		else
		{
			$("#tablet_main").fadeOut();
            $("#leitstelle_main").hide();
        }
    }
    function LeitstellenChat(chatmessages)
	{
		var InsertText = '<div id="trennlinie" style="width: 100%; height: 3px; background: dimgray; "></div><br />';
		//sender, time, message, forme, unit
		if (chatmessages.length > 0)
		{
			chatmessages.reverse()
			for (var i = 0; i < chatmessages.length; i ++)
			{
				var style= "background: #222222; color:white";
			
				if (chatmessages[i].forme == true)
				{
					style="background: khaki; color: black; font-style: italic";
				}
				
				InsertText += '<div style="padding: 5px 5px;border-radius: 5px; font-size: 14px;text-align: left;width: 100%, margin: auto auto; ' + style + '">' + chatmessages[i].sender + ' (' + chatmessages[i].unit + ')<br /><span style="font-size: 10px">gesendet um ' + chatmessages[i].time + ' Uhr</span><br /><br />' + nl2br(chatmessages[i].message) + '</div><br />';
			}
		}
		
		$("#ctl_chat_messages").empty().append(InsertText);		
	}
	
	function Initialize_Dropdown()
	{
		var dropdown = document.getElementsByClassName("dropdown-btn");
		var i;

		for (i = 0; i < dropdown.length; i++) {
		  dropdown[i].addEventListener("click", function() {
			this.classList.toggle("active");
			var dropdownContent = this.nextElementSibling;
			var displaynew = "block";
			
			if (dropdownContent.style.display === "block") {
			  dropdownContent.style.display = "none";
			  displaynew = "none";
			} else {
			  dropdownContent.style.display = "block";
			  displaynew = "block";
			}
			
			if (displaynew == "block")
			{
				$("#" + this.id + "_icon").removeClass("fa fa-caret-left");
				$("#" + this.id + "_icon").addClass("fa fa-caret-down");
			}
			else
			{
				$("#" + this.id + "_icon").removeClass("fa fa-caret-down");
				$("#" + this.id + "_icon").addClass("fa fa-caret-left");
			}
		  });
		}
	}
	
	function AdminVoicechannel(voice, jobs, notification)
	{
		var cannew = false
		var canedit = false;
		var candelete = false;
		
		for(var r = 0; r < AdminRechte.length; r++)
		{
			if (AdminRechte[r] == "*")
			{
				cannew = true;
				canedit = true;
				candelete = true;
			}
			
			if (AdminRechte[r] == "admin_voice_channel_new")
			{
				cannew = true;				
			}
			
			if (AdminRechte[r] == "admin_voice_channel_edit")
			{
				canedit = true;				
			}
			
			if (AdminRechte[r] == "admin_voice_channel_delete")
			{
				candelete = true;				
			}
		}
		
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Übersicht Funk</h2>';
		
		if (notification != "")
		{
			if (NotificationTimer != null)
			{ clearTimeout(NotificationTimer); NotificationTimer = null; }
			else
			{
				document.getElementById("admin_notification").style.display = "";
				document.getElementById("admin_notification").style.animation = "fadein 1s";						
			}
						
			document.getElementById("admin_notification").style.background = "darkgreen";
			document.getElementById("admin_notification").innerHTML = notification;
						
			NotificationTimer = setTimeout(HideNotification, 4500);
		}
		
		if (cannew == true)
		{
			InsertText += '<div style="width:100%;text-align:right"><i id = "admin_voice_channel_new" class="fa-solid fa-plus" style="cursor:pointer;font-size:36px;padding:10px 10px;background:limegreen;color:white;border-radius:5px"></i></div><br />';
		}
		
		if (voice.length > 0)
		{
			InsertText += '<table id="tabelle"><tr><th>Nummer</th><th>Name</th><th>Job Zugriff</th><th>Aktionen</th></tr>';
			for(var i = 0; i < voice.length; i++)
			{
				var Aktionen = '';
				
				if (canedit == true)
				{
					Aktionen += '<i id="admin_voice_channel_edit_' + i + '" class="fa-solid fa-pen" style="cursor:pointer;font-size:24px;color:white;background:#1154A2;border-radius:5px;padding:7px 7px;margin-right:20px"></i>'
				}
				if (candelete == true)
				{
					Aktionen += '<i id="admin_voice_channel_delete_question_' + i + '" class="fa-solid fa-trash" style="cursor:pointer;font-size:24px;color:white;background:indianred;border-radius:5px;padding:7px 7px;"></i>'
				}
				
				var jobname = "";
				var onlyjob = JSON.parse(voice[i].onlyforjob)
				var standardjob = voice[i].job.split(",")
				
				for (var j = 0; j < jobs.length; j++)
				{
					var Standard = false;
					for (var s = 0; s < standardjob.length; s++)
					{
						if (jobs[j].job == standardjob[s])
						{
							jobname = jobname + '<img src="img/stern.png" style="width: 16px" /> <label style="font-weight:bold">' + jobs[j].value + '</label><br /><br />';
							Standard = true;
						}						
					}
					
					if (Standard == false)
					{
						if (onlyjob.length > 0)
						{
							var zugriff = '<img src="img/kreuz.png" style="width: 16px" />';
							
							for (var a = 0; a < onlyjob.length; a++)
							{
								if (onlyjob[a] == jobs[j].job)
								{
									zugriff = '<img src="img/haken.png" style="width: 16px" />';
								}
							}
							
							jobname = jobname + zugriff + ' ' + jobs[j].value + '<br /><br />';
						}
						else
						{
							jobname = jobname + '<img src="img/haken.png" style="width: 16px" /> ' + jobs[j].value + '<br /><br />';
						}
					}
				}
				
				InsertText += '<tr><td style="font-weight:bold">' + voice[i].voiceid + '</td><td>' + voice[i].voicename + '</td><td style="text-align:left">' + jobname + '</td><td style="white-space: nowrap;">' + Aktionen + '</td></tr>';		
			}
			InsertText += '</table>';
		}
		
		InsertText += '<br /><br />';
		InsertText += '<div style="width:100%;text-align:left;font-size: 14px;">';
			InsertText += '<img src="img/stern.png" style="width: 16px" /> Zugriff auf Funkkanal + Standard Kanal<br /><br />';
			InsertText += '<img src="img/haken.png" style="width: 16px" /> Zugriff auf Funkkanal<br /><br />';
			InsertText += '<img src="img/kreuz.png" style="width: 16px" /> kein Zugriff auf Funkkanal<br />';
		InsertText += '</div">';
		
		
		InsertText += '</center>';
		
		document.getElementById("admin_middle").innerHTML = InsertText;
		
		$("#admin_voice_channel_new").click(function (e) {
			AdminNewChannel = true;			

			AdminVoiceChannelForm(jobs, null, null, null, null);
			
			e.preventDefault(); // Prevent form from submitting
			return
		})
		
		for(var i = 0; i < voice.length; i++)
		{
			$("#admin_voice_channel_edit_" + i).click(function (e) {
				AdminNewChannel = false;
				
				for(var i = 0; i < voice.length; i++)
				{
					if (i == e.target.id.replace("admin_voice_channel_edit_", ""))
					{							
						AdminVoiceChannelForm(jobs, voice[i].voiceid, voice[i].voicename,JSON.parse(voice[i].onlyforjob),voice[i].job);
					}
				}
				
				e.preventDefault(); // Prevent form from submitting
				return
			})
			$("#admin_voice_channel_delete_question_" + i).click(function (e)
			{				
				e.preventDefault(); // Prevent form from submitting
				$.post("https://emergencydispatch/admin_voice_delete_question", JSON.stringify({
					id: e.target.id.replace("admin_voice_channel_delete_question_", "")
				}));
				return
			})
		}
	}
	
	function AdminDepartmentsList(jobs, departments, vehicles, notification)
	{
		var cannew = false
		var canedit = false;
		var candelete = false;
		
		for(var r = 0; r < AdminRechte.length; r++)
		{
			if (AdminRechte[r] == "*")
			{
				cannew = true;
				canedit = true;
				candelete = true;
			}
			
			if (AdminRechte[r] == "admin_departments_new")
			{
				cannew = true;				
			}
			
			if (AdminRechte[r] == "admin_departments_edit")
			{
				canedit = true;				
			}
			
			if (AdminRechte[r] == "admin_departments_delete")
			{
				candelete = true;				
			}
		}
		
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Übersicht Wachen</h2>';
		
		if (notification != "")
		{
			if (NotificationTimer != null)
			{ clearTimeout(NotificationTimer); NotificationTimer = null; }
			else
			{
				document.getElementById("admin_notification").style.display = "";
				document.getElementById("admin_notification").style.animation = "fadein 1s";						
			}
						
			document.getElementById("admin_notification").style.background = "darkgreen";
			document.getElementById("admin_notification").innerHTML = notification;
						
			NotificationTimer = setTimeout(HideNotification, 4500);
		}
		
		if (cannew == true)
		{
			InsertText += '<div style="width:100%;text-align:right"><i id = "admin_departments_new" class="fa-solid fa-plus" style="cursor:pointer;font-size:36px;padding:10px 10px;background:limegreen;color:white;border-radius:5px"></i></div><br />';
		}
		
		if (departments.length > 0)
		{
			InsertText += '<table id="tabelle"><tr><th>Wache</th><th>Job</th><th>zugeordnete Fahrzeuge</th><th style="width:90px">Aktionen</th></tr>';
			for(var i = 0; i < departments.length; i++)
			{
				var Aktionen = '';
				
				if (canedit == true)
				{
					Aktionen += '<i id="admin_departments_edit_' + i + '" class="fa-solid fa-pen" style="cursor:pointer;font-size:24px;color:white;background:#1154A2;border-radius:5px;padding:7px 7px;margin-right:20px"></i>'
				}
				if (candelete == true)
				{
					Aktionen += '<i id="admin_departments_delete_question_' + i + '" class="fa-solid fa-trash" style="cursor:pointer;font-size:24px;color:white;background:indianred;border-radius:5px;padding:7px 7px;"></i>'
				}
				
				var jobname = "";
				var vehcount = 0;
				
				for (var j = 0; j < jobs.length; j++)
				{
					if (jobs[j].job == departments[i].job)
					{
						jobname = jobs[j].value
					}
				}
				
				for (var j = 0; j < vehicles.length; j++)
				{
					if (vehicles[j].job == departments[i].job && vehicles[j].department == departments[i].department)
					{
						vehcount += 1;
					}
				}
				
				InsertText += '<tr><td style="font-weight:bold">' + departments[i].department + '</td><td>' + jobname + '</td><td>' + vehcount + '</td><td style="white-space: nowrap;">' + Aktionen + '</td></tr>';		
			}
			InsertText += '</table>';
		}
		InsertText += '</center>';
		
		document.getElementById("admin_middle").innerHTML = InsertText;
		
		$("#admin_departments_new").click(function (e) {
			AdminNewDepartment = true;			

			AdminDepartmentForm(jobs, null, null, null, null, null, null);
			
			e.preventDefault(); // Prevent form from submitting
			return
		})
		
		for(var i = 0; i < departments.length; i++)
		{
			$("#admin_departments_edit_" + i).click(function (e) {
				AdminNewDepartment = false;
				
				for(var i = 0; i < departments.length; i++)
				{
					if (i == e.target.id.replace("admin_departments_edit_", ""))
					{							
						AdminDepartmentForm(jobs, departments[i].department, departments[i].job, vehicles, departments[i].coords, departments[i].radius, departments[i].announcements);
					}
				}
				
				e.preventDefault(); // Prevent form from submitting
				return
			})
			$("#admin_departments_delete_question_" + i).click(function (e)
			{				
				e.preventDefault(); // Prevent form from submitting
				$.post("https://emergencydispatch/admin_departments_delete_question", JSON.stringify({
					id: e.target.id.replace("admin_departments_delete_question_", "")
				}));
				return
			})
		}
	}
	
	function AdminVolunteeringList(jobs, volunteering, items, notification)
	{
		var cannew = false
		var canedit = false;
		var candelete = false;
		
		for(var r = 0; r < AdminRechte.length; r++)
		{
			if (AdminRechte[r] == "*")
			{
				cannew = true;
				canedit = true;
				candelete = true;
			}
			
			if (AdminRechte[r] == "admin_volunteering_new")
			{
				cannew = true;				
			}
			
			if (AdminRechte[r] == "admin_volunteering_edit")
			{
				canedit = true;				
			}
			
			if (AdminRechte[r] == "admin_volunteering_delete")
			{
				candelete = true;				
			}
		}
		
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Übersicht Ehrenamt</h2>';
		
		if (notification != "")
		{
			if (NotificationTimer != null)
			{ clearTimeout(NotificationTimer); NotificationTimer = null; }
			else
			{
				document.getElementById("admin_notification").style.display = "";
				document.getElementById("admin_notification").style.animation = "fadein 1s";						
			}
						
			document.getElementById("admin_notification").style.background = "darkgreen";
			document.getElementById("admin_notification").innerHTML = notification;
						
			NotificationTimer = setTimeout(HideNotification, 4500);
		}
		
		if (cannew == true)
		{
			InsertText += '<div style="width:100%;text-align:right"><i id = "admin_volunteering_new" class="fa-solid fa-plus" style="cursor:pointer;font-size:36px;padding:10px 10px;background:limegreen;color:white;border-radius:5px"></i></div><br />';
		}
		
		if (volunteering.length > 0)
		{
			InsertText += '<table id="tabelle"><tr><th>Name Ehrenamt</th><th>Job</th><th>benötigtes Item</th><th style="width:90px">Aktionen</th></tr>';
			for(var i = 0; i < volunteering.length; i++)
			{
				var Aktionen = '';
				
				if (canedit == true)
				{
					Aktionen += '<i id="admin_volunteering_edit_' + i + '" class="fa-solid fa-pen" style="cursor:pointer;font-size:24px;color:white;background:#1154A2;border-radius:5px;padding:7px 7px;margin-right:20px"></i>'
				}
				if (candelete == true)
				{
					Aktionen += '<i id="admin_volunteering_delete_question_' + i + '" class="fa-solid fa-trash" style="cursor:pointer;font-size:24px;color:white;background:indianred;border-radius:5px;padding:7px 7px;"></i>'
				}
				
				var jobname = '<label style="color:orange">' + volunteering[i].job + '</label>';
				var itemname = '<label style="color:orange">' + volunteering[i].item + '</label>';
				
				for (var j = 0; j < jobs.length; j++)
				{
					if (jobs[j].job == volunteering[i].job)
					{
						jobname = jobs[j].value
					}
				}
				
				for (var j = 0; j < items.length; j++)
				{
					if (items[j].name == volunteering[i].item)
					{
						itemname = items[j].label
					}
				}
				
				InsertText += '<tr><td style="font-weight:bold">' + volunteering[i].value + '</td><td>' + jobname + '</td><td>' + itemname + '</td><td style="white-space: nowrap;">' + Aktionen + '</td></tr>';		
			}
			InsertText += '</table>';
		}
		InsertText += '</center>';
		
		document.getElementById("admin_middle").innerHTML = InsertText;
		
		$("#admin_volunteering_new").click(function (e) {
			AdminNewVolunteering = true;			

			AdminVolunteeringForm(jobs, items, volunteering, null, null, null, null, null);
			
			e.preventDefault(); // Prevent form from submitting
			return
		})
		
		for(var i = 0; i < volunteering.length; i++)
		{
			$("#admin_volunteering_edit_" + i).click(function (e) {
				AdminNewVolunteering = false;
				
				for(var i = 0; i < volunteering.length; i++)
				{
					if (i == e.target.id.replace("admin_volunteering_edit_", ""))
					{							
						AdminVolunteeringForm(jobs, items, volunteering, volunteering[i].job, volunteering[i].value, volunteering[i].item, volunteering[i].discord_webhook, volunteering[i].discord_ping);
					}
				}
				
				e.preventDefault(); // Prevent form from submitting
				return
			})
			$("#admin_volunteering_delete_question_" + i).click(function (e)
			{				
				e.preventDefault(); // Prevent form from submitting
				$.post("https://emergencydispatch/admin_volunteering_delete_question", JSON.stringify({
					id: e.target.id.replace("admin_volunteering_delete_question_", "")
				}));
				return
			})
		}
	}
	
	function AdminLogList(log, statuslog, jobs, notification)
	{
		var canstatus = false;
		var candelete = false;
		
		for(var r = 0; r < AdminRechte.length; r++)
		{
			if (AdminRechte[r] == "*")
			{
				candelete = true;
				canstatus = true;
			}
			
			if (AdminRechte[r] == "admin_statuslog")
			{
				canstatus = true;				
			}
			
			if (AdminRechte[r] == "admin_logs_delete")
			{
				candelete = true;				
			}
		}
		
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Übersicht Logs</h2>';
		
		if (notification != "")
		{
			if (NotificationTimer != null)
			{ clearTimeout(NotificationTimer); NotificationTimer = null; }
			else
			{
				document.getElementById("admin_notification").style.display = "";
				document.getElementById("admin_notification").style.animation = "fadein 1s";						
			}
						
			document.getElementById("admin_notification").style.background = "darkgreen";
			document.getElementById("admin_notification").innerHTML = notification;
						
			NotificationTimer = setTimeout(HideNotification, 4500);
		}
		
		if (candelete == true)
		{
			InsertText += '<div style="width:100%;text-align:right"><i id="admin_log_delete_question" class="fa-solid fa-trash" style="cursor:pointer;font-size:36px;color:white;background:indianred;border-radius:5px;padding:7px 7px;"></i></div>'
		}
		
		if (log.length > 0)
		{
			log.reverse()
			InsertText += '<table id="tabelle" style="font-size:12px"><tr style="font-size:12px"><th>Datum<br />Uhrzeit</th><th>Name</th><th>Nickname</th><th>Art d. Log</th><th>Beschreibung</th></tr>';
			for(var i = 0; i < log.length; i++)
			{			
				var LogArt = "Fahrzeug";
				
				if (log[i].type == "vehicle")
				{
					LogArt = "Fahrzeug<br /><br />" + log[i].part
				}
				else if (log[i].type == "admin")
				{
					LogArt = "Administration<br /><br />" + log[i].part
				}
				else if (log[i].type == "control")
				{
					LogArt = "Leitstelle<br /><br />" + log[i].part
				}
				else
				{
					LogArt = log[i].type + "<br /><br />" + log[i].part
				}
				
				InsertText += '<tr style="font-size:12px"><td>' + log[i].date + '<br />' + log[i].time + '</td><td>' + log[i].name + '</td><td>' + log[i].nickname + '</td><td>' + LogArt + '</td><td>' + log[i].description + '</td></tr>';		
			}
			InsertText += '</table>';
		}
		InsertText += '</center>';
		
		document.getElementById("admin_middle").innerHTML = InsertText;
		
		$("#admin_log_delete_question").click(function (e)
		{				
			e.preventDefault(); // Prevent form from submitting
			$.post("https://emergencydispatch/admin_log_delete_question", JSON.stringify({
				
			}));
			return
		})
	}
	
	function AdminJobsList(jobs, avaible, pictures, notification)
	{
		var cannew = false
		var canedit = false;
		var candelete = false;
		
		for(var r = 0; r < AdminRechte.length; r++)
		{
			if (AdminRechte[r] == "*")
			{
				cannew = true;
				canedit = true;
				candelete = true;
			}
			
			if (AdminRechte[r] == "admin_jobs_new")
			{
				cannew = true;				
			}
			
			if (AdminRechte[r] == "admin_jobs_edit")
			{
				canedit = true;				
			}
			
			if (AdminRechte[r] == "admin_jobs_delete")
			{
				candelete = true;				
			}
		}
		
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Übersicht Jobs</h2>';
		
		if (notification != "")
		{
			if (NotificationTimer != null)
			{ clearTimeout(NotificationTimer); NotificationTimer = null; }
			else
			{
				document.getElementById("admin_notification").style.display = "";
				document.getElementById("admin_notification").style.animation = "fadein 1s";						
			}
						
			document.getElementById("admin_notification").style.background = "darkgreen";
			document.getElementById("admin_notification").innerHTML = notification;
						
			NotificationTimer = setTimeout(HideNotification, 4500);
		}
		
		if (cannew == true)
		{
			InsertText += '<div style="width:100%;text-align:right"><i id = "admin_jobs_new" class="fa-solid fa-plus" style="cursor:pointer;font-size:36px;padding:10px 10px;background:limegreen;color:white;border-radius:5px"></i></div><br />';
		}
		
		if (jobs.length > 0)
		{
			InsertText += '<table id="tabelle"><tr><th>Name</th><th>Bild</th><th>Leitstelle</th><th>Notruf</th><th>Aktionen</th></tr>';
			for(var i = 0; i < jobs.length; i++)
			{
				var Aktionen = '';
				
				if (canedit == true)
				{
					Aktionen += '<i id="admin_jobs_edit_' + i + '" class="fa-solid fa-pen" style="cursor:pointer;font-size:24px;color:white;background:#1154A2;border-radius:5px;padding:7px 7px;margin-right:20px"></i>'
				}
				if (candelete == true)
				{
					Aktionen += '<i id="admin_jobs_delete_question_' + i + '" class="fa-solid fa-trash" style="cursor:pointer;font-size:24px;color:white;background:indianred;border-radius:5px;padding:7px 7px;"></i>'
				}
				
				var notruf = "";
				
				if (jobs[i].emc_number != "")
				{ notruf = '<span style="padding:5px 5px;border-radius:5px;background:' + jobs[i].emc_background + ';color:' + jobs[i].emc_color + '">' + jobs[i].emc_number + '</span>'; }
			
				InsertText += '<tr><td style="font-weight:bold">' + jobs[i].value + '<br />(' + jobs[i].job + ')</td><td><img src="img/jobs/' + jobs[i].image + '.png" style="width:48px" /></td><td>Rang: ' + jobs[i].grade + '<br />Funk: ' + jobs[i].controlname + '</td><td>' + notruf + '</td><td  style="white-space: nowrap;">' + Aktionen + '</td></tr>';		
			}
			InsertText += '</table>';
		}
		InsertText += '</center>';
		
		document.getElementById("admin_middle").innerHTML = InsertText;
		
		$("#admin_jobs_new").click(function (e) {
			AdminNewJob = true;			

			AdminJobsForm(avaible, pictures, null, jobs);
			
			e.preventDefault(); // Prevent form from submitting
			return
		})
		
		for(var i = 0; i < jobs.length; i++)
		{
			$("#admin_jobs_edit_" + i).click(function (e) {
				AdminNewJob = false;
				
				for(var i = 0; i < jobs.length; i++)
				{
					if (i == e.target.id.replace("admin_jobs_edit_", ""))
					{							
						AdminJobsForm(avaible, pictures, jobs[i], jobs);
					}
				}
				
				e.preventDefault(); // Prevent form from submitting
				return
			})
			$("#admin_jobs_delete_question_" + i).click(function (e)
			{				
				e.preventDefault(); // Prevent form from submitting
				$.post("https://emergencydispatch/admin_job_delete_question", JSON.stringify({
					id: e.target.id.replace("admin_jobs_delete_question_", "")
				}));
				return
			})
		}
	}
	
	function AdminPOIList(list, notification)
	{
		POIList = list;
		
		var cannew = false
		var canedit = false;
		var candelete = false;
		
		for(var r = 0; r < AdminRechte.length; r++)
		{
			if (AdminRechte[r] == "*")
			{
				cannew = true;
				canedit = true;
				candelete = true;
			}
			
			if (AdminRechte[r] == "admin_poi_new")
			{
				cannew = true;				
			}
			
			if (AdminRechte[r] == "admin_poi_edit")
			{
				canedit = true;				
			}
			
			if (AdminRechte[r] == "admin_poi_delete")
			{
				candelete = true;				
			}
		}
		
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Übersicht POI</h2>';
		
		if (notification != "")
		{
			if (NotificationTimer != null)
			{ clearTimeout(NotificationTimer); NotificationTimer = null; }
			else
			{
				document.getElementById("admin_notification").style.display = "";
				document.getElementById("admin_notification").style.animation = "fadein 1s";						
			}
						
			document.getElementById("admin_notification").style.background = "darkgreen";
			document.getElementById("admin_notification").innerHTML = notification;
						
			NotificationTimer = setTimeout(HideNotification, 4500);
		}
		
		if (cannew == true)
		{
			InsertText += '<div style="width:100%;text-align:right"><i id = "admin_poi_new" class="fa-solid fa-plus" style="cursor:pointer;font-size:36px;padding:10px 10px;background:limegreen;color:white;border-radius:5px"></i></div><br />';
		}
		
		if (list.length > 0)
		{
			InsertText += '<table id="tabelle"><tr><th>ID</th><th>Objekt</th><th>PLZ</th><th>Stadt</th><th>Aktionen</th></tr>';
			for(var i = 0; i < list.length; i++)
			{
				var Aktionen = '';
				
				if (canedit == true)
				{
					Aktionen += '<i id="admin_poi_edit_' + list[i].id + '" id="' + i + '" class="fa-solid fa-pen" style="cursor:pointer;font-size:24px;color:white;background:#1154A2;border-radius:5px;padding:7px 7px;margin-right:20px"></i>'
				}
				if (candelete == true)
				{
					Aktionen += '<i id="admin_poi_delete_' + list[i].id + '" class="fa-solid fa-trash" style="cursor:pointer;font-size:24px;color:white;background:indianred;border-radius:5px;padding:7px 7px;"></i>'
				}
				
				InsertText += '<tr>';
					InsertText += '<td>' + list[i].id + '</td>';
					InsertText += '<td style="font-weight:bold">' + list[i].poi + '</td>';
					InsertText += '<td>'
						var postals = list[i].postal
						for (var c = 0; c < postals.length; c ++)
						{
							InsertText += postals[c] + "<br />"
						}
					InsertText += '</td>';
					InsertText += '<td>' + list[i].city + '</td>';
					InsertText += '<td  style="white-space: nowrap;">' + Aktionen + '</td>';
				InsertText += '</tr>';		
			}
			InsertText += '</table>';
		}
		InsertText += '</center>';
		
		document.getElementById("admin_middle").innerHTML = InsertText;
		
		$("#admin_poi_new").click(function (e) {
			AdminNewPOI = true;			

			AdminPOIForm(null);
			
			e.preventDefault(); // Prevent form from submitting
			return
		})
		
		for(var i = 0; i < list.length; i++)
		{
			$("#admin_poi_edit_" + list[i].id).click(function (e) {				
				for(var a = 0; a < POIList.length; a++)
				{
					if (e.target.id.replace("admin_poi_edit_", "") == POIList[a].id)
					{
						AdminNewPOI = false;						
						AdminPOIForm(POIList[a])
						break;
					}
				}
				
				e.preventDefault(); // Prevent form from submitting
				return
			})
			
			$("#admin_poi_delete_" + list[i].id).dblclick(function (e)
			{			
				$.post("https://emergencydispatch/admin_poi_delete", JSON.stringify({
					id: e.target.id.replace("admin_poi_delete_", "")
				}));
				e.preventDefault(); // Prevent form from submitting
				return
			})
		}
	}
	
	function AdminHospitalList(list, notification)
	{
		HospitalList = list
		
		var cannew = false
		var canedit = false;
		var candelete = false;
		
		for(var r = 0; r < AdminRechte.length; r++)
		{
			if (AdminRechte[r] == "*")
			{
				cannew = true;
				canedit = true;
				candelete = true;
			}
			
			if (AdminRechte[r] == "admin_hospital_new")
			{
				cannew = true;				
			}
			
			if (AdminRechte[r] == "admin_hospital_edit")
			{
				canedit = true;				
			}
			
			if (AdminRechte[r] == "admin_hospital_delete")
			{
				candelete = true;				
			}
		}
		
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Übersicht Krankenhäuser</h2>';
		
		if (notification != "")
		{
			if (NotificationTimer != null)
			{ clearTimeout(NotificationTimer); NotificationTimer = null; }
			else
			{
				document.getElementById("admin_notification").style.display = "";
				document.getElementById("admin_notification").style.animation = "fadein 1s";						
			}
						
			document.getElementById("admin_notification").style.background = "darkgreen";
			document.getElementById("admin_notification").innerHTML = notification;
						
			NotificationTimer = setTimeout(HideNotification, 4500);
		}
		
		if (cannew == true)
		{
			InsertText += '<div style="width:100%;text-align:right"><i id = "admin_hospital_new" class="fa-solid fa-plus" style="cursor:pointer;font-size:36px;padding:10px 10px;background:limegreen;color:white;border-radius:5px"></i></div><br />';
		}
		
		if (list.length > 0)
		{
			InsertText += '<table id="tabelle"><tr><th>Krankenhaus</th><th>Fachbereiche</th><th>Aktionen</th></tr>';
			for(var i = 0; i < list.length; i++)
			{
				var Aktionen = '';
				
				if (canedit == true)
				{
					Aktionen += '<i id="admin_hospital_edit_' + list[i].id + '" id="' + i + '" class="fa-solid fa-pen" style="cursor:pointer;font-size:24px;color:white;background:#1154A2;border-radius:5px;padding:7px 7px;margin-right:20px"></i>'
				}
				if (candelete == true)
				{
					Aktionen += '<i id="admin_hospital_delete_' + list[i].id + '" class="fa-solid fa-trash" style="cursor:pointer;font-size:24px;color:white;background:indianred;border-radius:5px;padding:7px 7px;"></i>'
				}
				
				InsertText += '<tr>';
					InsertText += '<td>' + list[i].hospital + '</td>';
					InsertText += '<td style="text-align:left">'						
						const ordered = Object.keys(list[i].fachbereiche).sort().reduce(
						  (obj, key) => { 
							obj[key] = list[i].fachbereiche[key]; 
							return obj;
						  }, 
						  {}
						);
						for (var key in ordered)
						{
							if (list[i].fachbereiche[key] == "1")
							{ InsertText += '<div style="margin-bottom:5px"><i class="fa-solid fa-check" style="padding:5px 5px;border-radius:5px;color:white;background:green;text-align:center;margin-right:5px"></i> ' + key + '</div>'; }
							else
							{ InsertText += '<div style="margin-bottom:5px"><i class="fa-solid fa-x" style="padding:5px 5px;border-radius:5px;color:white;background:darkred;text-align:center;margin-right:5px"></i> ' + key + '</div>'; }
						}
					InsertText += '</td>';
					InsertText += '<td  style="white-space: nowrap;">' + Aktionen + '</td>';
				InsertText += '</tr>';		
			}
			InsertText += '</table>';
		}
		InsertText += '</center>';
		
		document.getElementById("admin_middle").innerHTML = InsertText;
		
		$("#admin_hospital_new").click(function (e) {
			AdminNewHospital = true;			

			AdminHospitalForm(null);
			
			e.preventDefault(); // Prevent form from submitting
			return
		})
		
		for(var i = 0; i < list.length; i++)
		{
			$("#admin_hospital_edit_" + list[i].id).click(function (e) {				
				for(var a = 0; a < HospitalList.length; a++)
				{
					if (e.target.id.replace("admin_hospital_edit_", "") == HospitalList[a].id)
					{
						AdminNewHospital = false;						
						AdminHospitalForm(HospitalList[a])
						break;
					}
				}
				
				e.preventDefault(); // Prevent form from submitting
				return
			})
			
			$("#admin_hospital_delete_" + list[i].id).dblclick(function (e)
			{			
				$.post("https://emergencydispatch/admin_hospital_delete", JSON.stringify({
					id: e.target.id.replace("admin_hospital_delete_", "")
				}));
				e.preventDefault(); // Prevent form from submitting
				return
			})
		}
	}
	
	function AdminAlarmcodesList(jobs, alarmcodes, notification)
	{
		var cannew = false
		var canedit = false;
		var candelete = false;
		
		for(var r = 0; r < AdminRechte.length; r++)
		{
			if (AdminRechte[r] == "*")
			{
				cannew = true;
				canedit = true;
				candelete = true;
			}
			
			if (AdminRechte[r] == "admin_alarmcodes_new")
			{
				cannew = true;				
			}
			
			if (AdminRechte[r] == "admin_alarmcodes_edit")
			{
				canedit = true;				
			}
			
			if (AdminRechte[r] == "admin_alarmcodes_delete")
			{
				candelete = true;				
			}
		}
		
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Übersicht Stichworte</h2>';
		
		if (notification != "")
		{
			if (NotificationTimer != null)
			{ clearTimeout(NotificationTimer); NotificationTimer = null; }
			else
			{
				document.getElementById("admin_notification").style.display = "";
				document.getElementById("admin_notification").style.animation = "fadein 1s";						
			}
						
			document.getElementById("admin_notification").style.background = "darkgreen";
			document.getElementById("admin_notification").innerHTML = notification;
						
			NotificationTimer = setTimeout(HideNotification, 4500);
		}
		
		if (cannew == true)
		{
			InsertText += '<div style="width:100%;text-align:right"><i id = "admin_alarmcodes_new" class="fa-solid fa-plus" style="cursor:pointer;font-size:36px;padding:10px 10px;background:limegreen;color:white;border-radius:5px"></i></div><br />';
		}
		
		if (alarmcodes.length > 0)
		{
			InsertText += '<table id="tabelle"><tr><th>Stichwort</th><th>Job</th><th>AAO</th><th>Blaulicht?</th><th style="width:90px">Aktionen</th></tr>';
			for(var i = 0; i < alarmcodes.length; i++)
			{
				var Aktionen = '';
				var jobname = alarmcodes[i].job
				var aao = alarmcodes[i].vehicles.replaceAll(",", "<br />");
				aao = aao.replaceAll("/", " oder ");
				
				var bluelight = '<img src="img/bluelight_off.png" style="width:24px" />';
				
				for (var j = 0; j < jobs.length; j ++)	
				{
					if (jobs[j].job == alarmcodes[i].job) { jobname = jobs[j].value; }
				}
				
				if (alarmcodes[i].bluelight == 1)
				{
					bluelight = '<img src="img/bluelight_on.png" style="width:24px" />';
				}
				
				if (canedit == true)
				{
					Aktionen += '<i id="admin_alarmcodes_edit_' + i + '" class="fa-solid fa-pen" style="cursor:pointer;font-size:24px;color:white;background:#1154A2;border-radius:5px;padding:7px 7px;margin-right:20px"></i>'
				}
				if (candelete == true)
				{
					Aktionen += '<i id="admin_alarmcodes_delete_question_' + i + '" class="fa-solid fa-trash" style="cursor:pointer;font-size:24px;color:white;background:indianred;border-radius:5px;padding:7px 7px;"></i>'
				}
				
				InsertText += '<tr><td style="font-weight:bold">' + alarmcodes[i].code + '</td><td>' + jobname + '</td><td>' + aao + '</td><td>' + bluelight + '</td><td style="white-space: nowrap;">' + Aktionen + '</td></tr>';		
			}
			InsertText += '</table>';
		}
		InsertText += '</center>';
		
		document.getElementById("admin_middle").innerHTML = InsertText;
		
		$("#admin_alarmcodes_new").click(function (e) {
			AdminNewCode = true;			

			AdminAlarmcodesForm(jobs, null);
			
			e.preventDefault(); // Prevent form from submitting
			return
		})
		
		for(var i = 0; i < alarmcodes.length; i++)
		{
			$("#admin_alarmcodes_edit_" + i).click(function (e) {
				AdminNewCode = false;
				
				for(var i = 0; i < alarmcodes.length; i++)
				{
					if (i == e.target.id.replace("admin_alarmcodes_edit_", ""))
					{							
						AdminAlarmcodesForm(jobs, alarmcodes[i]);
					}
				}
				
				e.preventDefault(); // Prevent form from submitting
				return
			})
			$("#admin_alarmcodes_delete_question_" + i).click(function (e)
			{				
				e.preventDefault(); // Prevent form from submitting
				$.post("https://emergencydispatch/admin_alarmcode_delete_question", JSON.stringify({
					id: e.target.id.replace("admin_alarmcodes_delete_question_", "")
				}));
				return
			})
		}
	}
	
	function AdminDispatchesList(jobs, dispatches, notification)
	{
		var canread = false
		var candelete = false;
		
		for(var r = 0; r < AdminRechte.length; r++)
		{
			if (AdminRechte[r] == "*")
			{
				canread = true;
				candelete = true;
			}
			
			if (AdminRechte[r] == "admin_dispatches_read")
			{
				canread = true;				
			}
			
			if (AdminRechte[r] == "admin_alarmcodes_delete")
			{
				candelete = true;				
			}
		}
		
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Übersicht Einsätze</h2>';
		
		if (notification != "")
		{
			if (NotificationTimer != null)
			{ clearTimeout(NotificationTimer); NotificationTimer = null; }
			else
			{
				document.getElementById("admin_notification").style.display = "";
				document.getElementById("admin_notification").style.animation = "fadein 1s";						
			}
						
			document.getElementById("admin_notification").style.background = "darkgreen";
			document.getElementById("admin_notification").innerHTML = notification;
						
			NotificationTimer = setTimeout(HideNotification, 4500);
		}
		
		if (candelete == true)
		{
			InsertText += '<div style="width:100%;text-align:right"><i id="admin_dispatches_delete" class="fa-solid fa-trash" style="cursor:pointer;font-size:36px;color:white;background:indianred;border-radius:5px;padding:7px 7px;"></i></div>'		
		}
		
		if (dispatches.length > 0)
		{
			dispatches.reverse()
			InsertText += '<table id="tabelle"><tr><th>E-Nr.</th><th>Datum<br />Uhrzeit</th><th>Leitstelle</th><th>Status</th><th>Einsatzdaten</th><th>Anrufer</th></tr>';
			for(var i = 0; i < dispatches.length; i++)
			{				
				var jobname = '<label >' + dispatches[i].unit + '</label>';
				var Status = '';				
				
				if (dispatches[i].status == 2) { Status = '<label style="color: lightgreen">bearbeitet</label>' }
				else if (dispatches[i].status == 1) { Status = '<label style="color: yellow">in Arbeit</label>' }
				else { Status = '<label style="color: skyblue"><b>archiviert</b></label>' }
			
				var Einsatzdaten = 'Stichwort: ' + dispatches[i].dispatch_code + '<br /><br />PLZ: ' + dispatches[i].postal + '<br /><br />'
				
				if(dispatches[i].bluelight == "yes")
					{
						Einsatzdaten = Einsatzdaten + '<img src="img/bluelight_on.png" style="height:20px" />';
					}
					else
					{
						Einsatzdaten = Einsatzdaten + '<img src="img/bluelight_off.png" style="height:20px" />';
					}
				
				Anrufer = dispatches[i].caller_name + "<br /><br />Tel. " + dispatches[i].caller_phonenumber
			
				for (var j = 0; j < jobs.length; j++)
				{
					if (jobs[j].job == dispatches[i].unit)
					{
						jobname = jobs[j].value
					}
				}
				
				InsertText += '<tr><td style="font-weight:bold">' + dispatches[i].number + '</td><td>' + dispatches[i].date + '<br />' + dispatches[i].time + ' Uhr</td><td style="font-size:12px">' + jobname + '</td><td>' + Status + '</td><td>' + Einsatzdaten + '</td><td>' + Anrufer + '</td></tr>';		
			}
			InsertText += '</table>';
		}
		
		document.getElementById("admin_middle").innerHTML = InsertText;
		
		$("#admin_dispatches_delete").click(function (e) {		
			AdminDispatchesDeleteForm()
			
			e.preventDefault(); // Prevent form from submitting
			return
		})
	}
	
	function AdminDispatchesDeleteForm()
	{
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Übersicht Einsätze</h2>';
		
		InsertText += '<div style="width: 100%;text-align:center;font-size:20px;font-family:Arial;color:white">'
		InsertText += 'Alle Einsätze löschen?</div>';
		InsertText += '<br /><br />';
		InsertText += '<div style="margin-bottom:40px;width: 60%;float:left;text-align:center;font-size:20px;font-family:Arial;color:white">';
			InsertText += '<label style="font-size:20px">Einsatznummer zurücksetzen</label>';
		InsertText += '</div>';
		InsertText += '<div style="margin-bottom:40px;width: 35%;float:left;text-align:center;font-size:20px;font-family:Arial;color:white">';
			InsertText += '<label class="switch"><input id="admin_dispatches_delete_reset" checked=true type="checkbox"><span class="slider round"></span></label>';
		InsertText += '</div>';
			
		InsertText += '<div style="float:left;width: 40%;text-align:left;font-size:16px;font-family:Arial;color:white"><button id="admin_dispatches_delete_yes" type="submit" style="color:white;cursor:pointer;width:100%;height:30px;background:darkgreen;border:thin solid white;border-radius:5px;">ja</button></div>';
		InsertText += '<div style="float:right;width: 40%;text-align:right;font-size:16px;font-family:Arial;color:white"><button id="admin_dispatches_delete_no" type="submit" style="color:white;cursor:pointer;width:100%;height:30px;background:darkred;border:thin solid white;border-radius:5px;">nein</button></div>';
		InsertText += '</center>';
		document.getElementById("admin_middle").innerHTML = InsertText;		
		
		$("#admin_dispatches_delete_yes").click(function (e)
		{			
			$.post("https://emergencydispatch/admin_dispatches_delete", JSON.stringify({
				reset: document.getElementById("admin_dispatches_delete_reset").checked
			}));
			e.preventDefault(); // Prevent form from submitting
			return
		})		
		
		$("#admin_dispatches_delete_no").click(function (e)
		{			
			$.post("https://emergencydispatch/admin_overview_dispatches_load", JSON.stringify({
				
			}));
			e.preventDefault(); // Prevent form from submitting
			return
		})
	}
	
	function AdminAlarmcodesForm(jobs, codeinfo)
	{
		var InsertText = '<center><div style="width: 100%; height: 5px"></div>';
		
		if (AdminNewCode == true) { InsertText += '<h2>Stichwort erstellen</h2>'; }
		else { InsertText += '<h2>Stichwort bearbeiten</h2>'; }
		
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Job:</label>';
			InsertText += '<select class="dispatch_textbox" style="width:90%" id = "admin_code_form_job">';
				for (var i = 0; i < jobs.length; i ++)		
				{
					InsertText += '<option value="' + jobs[i].job + '">' + jobs[i].value + '</option>';
				}
			InsertText += '</select>';
		InsertText += '</div>';
		
		InsertText += '<div style="float:right;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Stichwort:</label>';
			InsertText += '<input class="dispatch_textbox" type="text" style="width:90%" id="admin_code_form_code" />';
		InsertText += '</div>';
		
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Wachdurchsage:</label><br />';
			InsertText += '<input class="dispatch_textbox" type="text" style="width:90%" id="admin_code_form_speech" />';
		InsertText += '</div>';
		
		InsertText += '<div style="float:right;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Blaulicht?</label><br />';
			InsertText += '<label class="switch"><input id="admin_code_form_bluelight" type="checkbox"><span class="slider round"></span></label>';
		InsertText += '</div>';
		
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Sound Wachengong:</label><br />';
			InsertText += '<input class="dispatch_textbox" type="text" style="width:90%" id="admin_code_form_gong" />';
		InsertText += '</div>';
			
		InsertText += '<center><div  style="float:left;width:100%;margin-bottom:10px;font-size:16px;font-family:Arial;color:white"><label style="font-size:20px">Alarm- und Ausrückeordnung:</label>';
				InsertText += '<table class="tabelle" id="admin_code_form_aao" style="width:100%;"></table>';
				InsertText += '<table class="tabelle" style="text-align:center;width:100%;margin-top:20px;">';
					InsertText += '<tr>';
						InsertText += '<th style="width:100px">Anzahl</th>';
						InsertText += '<th>Fahrzeugtyp</th>';
						InsertText += '<th>Alternative 1</th>';
						InsertText += '<th>Alternative 2</th>';
						InsertText += '<th>Alternative 3</th>';
						InsertText += '<th style="width:100px"></th>';
					InsertText += '<tr>';
					InsertText += '<tr>';
						InsertText += '<td><input class="dispatch_textbox" id="admin_code_form_aao_count" type="number" min="1" value="1" /></td>';
						InsertText += '<td><select class="dispatch_textbox" id="admin_code_form_aao_vehtype1"></select></td>';
						InsertText += '<td><select class="dispatch_textbox" id="admin_code_form_aao_vehtype2"></select></td>';
						InsertText += '<td><select class="dispatch_textbox" id="admin_code_form_aao_vehtype3"></select></td>';
						InsertText += '<td><select class="dispatch_textbox" id="admin_code_form_aao_vehtype4"></select></td>';
						InsertText += '<td><i id="admin_code_form_aao_save" class="fa-solid fa-floppy-disk" style="font-size:16px;padding:7px 7px;background:green;border-radius:5px;cursor:pointer;"></i></td>';
					InsertText += '<tr>';
				InsertText += '</table>';
		InsertText += '</div>';
		
		InsertText += '<div  style="float:left;width:100%;margin-bottom:10px;font-size:16px;margin-top:20px;font-family:Arial;color:white">';
			if (AdminNewCode == true) { InsertText += '<button id="admin_code_form_save" style="border: thin solid white;border-radius: 5px; color:white; width:90%;height:30px;background:darkgreen;cursor:pointer;"><i class="fa-solid fa-floppy-disk"></i> Stichwort erstellen</div>'; }
			else { InsertText += '<button id="admin_code_form_save" style="border: thin solid white;border-radius: 5px; color:white; width:90%;height:30px;background:darkgreen;cursor:pointer;"><i class="fa-solid fa-floppy-disk"></i> Stichwort bearbeiten</div>'; }
		InsertText += '</div>';
		
		
		document.getElementById("admin_middle").innerHTML = InsertText;
		
		$("#admin_code_form_aao_vehtype1").append('<option></option>');
		$("#admin_code_form_aao_vehtype2").append('<option></option>');
		$("#admin_code_form_aao_vehtype3").append('<option></option>');
		$("#admin_code_form_aao_vehtype4").append('<option></option>');
			
		for (var i = 0; i < VehTypeList.length; i++)
		{
			$("#admin_code_form_aao_vehtype1").append('<option>' + VehTypeList[i].vehtype + '</option>');
			$("#admin_code_form_aao_vehtype2").append('<option>' + VehTypeList[i].vehtype + '</option>');
			$("#admin_code_form_aao_vehtype3").append('<option>' + VehTypeList[i].vehtype + '</option>');
			$("#admin_code_form_aao_vehtype4").append('<option>' + VehTypeList[i].vehtype + '</option>');
		}
		
		if (AdminNewCode == false)
		{
			document.getElementById("admin_code_form_job").value = codeinfo.job;
			document.getElementById("admin_code_form_job").disabled = true;
			document.getElementById("admin_code_form_code").value = codeinfo.code;
			document.getElementById("admin_code_form_code").disabled = true;
			document.getElementById("admin_code_form_bluelight").checked = codeinfo.bluelight;
			document.getElementById("admin_code_form_gong").value = codeinfo.custom_gong;
			
			var stichwort_aao = codeinfo.vehicles.split(",")
			var table = document.getElementById("admin_code_form_aao");
			
			for (var s = 0; s < stichwort_aao.length; s++)
			{			
				var aao_text = stichwort_aao[s]
				aao_text = aao_text.replaceAll("/", " oder ")
				
				var row = table.insertRow();
				var cell_aao = row.insertCell(0);	
				var cell_remove = row.insertCell(1);	
				cell_aao.style = "padding:7px 8px;background:#222;border-radius:5px;"
				cell_aao.innerHTML = aao_text;	
				cell_aao.setAttribute("aao", stichwort_aao[s])
				
				cell_remove.style = "text-align:center;width:100px;padding:7px 8px;background:#222;border-radius:5px;"
				cell_remove.innerHTML = '<i id="admin_code_form_aao_remove_' + AAO_ID + '" class="fa-solid fa-trash" style="cursor:pointer;font-size:16px;color:white;background:indianred;border-radius:5px;padding:7px 7px;"></i>'		
				$("#admin_code_form_aao_remove_" + AAO_ID).dblclick(function(e){
					e.preventDefault();										
					e.target.closest('tr').remove();
				})
				
				AAO_ID += 1;
			}		
			if (codeinfo.speech != null)
			{
				document.getElementById("admin_code_form_speech").value = codeinfo.speech;				
			}
		}
		else
		{
			document.getElementById("admin_code_form_gong").value = "wachengong";
		}
				
		$("#admin_code_form_aao_save").click(function (e) {
			if (document.getElementById("admin_code_form_aao_vehtype1").value != "")
			{	
				var aao = document.getElementById("admin_code_form_aao_vehtype1").value
				
				if (document.getElementById("admin_code_form_aao_count").value < 1)
				{ document.getElementById("admin_code_form_aao_count").value = 1 }
			
				if (document.getElementById("admin_code_form_aao_vehtype2").value != "")
				{ aao = aao + "/" + document.getElementById("admin_code_form_aao_vehtype2").value }			
				if (document.getElementById("admin_code_form_aao_vehtype3").value != "")
				{ aao = aao + "/" + document.getElementById("admin_code_form_aao_vehtype3").value }			
				if (document.getElementById("admin_code_form_aao_vehtype4").value != "")
				{ aao = aao + "/" + document.getElementById("admin_code_form_aao_vehtype4").value }
			
				var table = document.getElementById("admin_code_form_aao");
				for (var s = 0; s < document.getElementById("admin_code_form_aao_count").value; s++)
				{
					aao_text = aao.replaceAll("/", " oder ")
					
					var row = table.insertRow();
					var cell_aao = row.insertCell(0);	
					var cell_remove = row.insertCell(1);	
					cell_aao.style = "padding:7px 8px;background:#222;border-radius:5px;"
					cell_aao.innerHTML = aao_text;	
					cell_aao.setAttribute("aao", aao)
					
					cell_remove.style = "text-align:center;width:100px;padding:7px 8px;background:#222;border-radius:5px;"
					cell_remove.innerHTML = '<i id="admin_code_form_aao_remove_' + AAO_ID + '" class="fa-solid fa-trash" style="cursor:pointer;font-size:16px;color:white;background:indianred;border-radius:5px;padding:7px 7px;"></i>'		
					$("#admin_code_form_aao_remove_" + AAO_ID).dblclick(function(e){
						e.preventDefault();										
						e.target.closest('tr').remove();
					})
					
					AAO_ID += 1;
				}	
				
				document.getElementById("admin_code_form_aao_count").value = 1;
				document.getElementById("admin_code_form_aao_vehtype1").value = "";
				document.getElementById("admin_code_form_aao_vehtype2").value = "";
				document.getElementById("admin_code_form_aao_vehtype3").value = "";
				document.getElementById("admin_code_form_aao_vehtype4").value = "";
			}
		})
				
		$("#admin_code_form_save").click(function (e) {
			if (document.getElementById("admin_code_form_job").value != "" && document.getElementById("admin_code_form_code").value != "")
			{	
				var aao = ""
				
				var tr = document.getElementById("admin_code_form_aao").getElementsByTagName("tr");
				
				for (var i = 0; i < tr.length; i++)
				{
					var td = tr[i].getElementsByTagName("td");
					if (aao == "") { aao = td[0].getAttribute("aao") }
					else { aao = aao + "," + td[0].getAttribute("aao") }
				}
				
				if (aao == "") { return }
				
				$.post("https://emergencydispatch/admin_code_save", JSON.stringify({
					new: AdminNewCode,
					job: document.getElementById("admin_code_form_job").value,
					code: document.getElementById("admin_code_form_code").value,
					speech: document.getElementById("admin_code_form_speech").value,
					custom_gong: document.getElementById("admin_code_form_gong").value,
					vehicles: aao,
					bluelight: document.getElementById("admin_code_form_bluelight").checked
				}));
			}
		})
	}
	
	function AdminJobsForm(avaible, pictures, jobinfo, jobs)
	{
		var InsertText = '<center><div style="width: 100%; height: 5px"></div>';
		
		if (AdminNewVehicle == true) { InsertText += '<h2>Job erstellen</h2>'; }
		else { InsertText += '<h2>Job bearbeiten</h2>'; }
		
		if (AdminNewJob == false)
		{
			InsertText += '<div  style="float:left;width:100%;margin-bottom:10px;font-size:16px;font-family:Arial;color:white;text-align:right">';
				InsertText += '<button id="admin_job_form_status_text_color" style="cursor:pointer;border: thin solid white;border-radius: 5px; color:white; width:45%;height:30px;background:darkgreen;">Statustexte und -farben</div>';
			InsertText += '</div>';
		}
		
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Job:</label>';
			InsertText += '<select class="dispatch_textbox" style="width:90%" id = "admin_job_form_job">';
				for (var i = 0; i < avaible.length; i ++)		
				{
					if(AdminNewJob == true)
					{
						var vorhanden = false;
						for (var j = 0; j < jobs.length; j ++)		
						{
							if (jobs[j].job == avaible[i].name) { vorhanden = true; }
						}
						
						if (vorhanden == false) { InsertText += '<option value="' + avaible[i].name + '">' + avaible[i].label + '</option>'; }
					}
					else { InsertText += '<option value="' + avaible[i].name + '">' + avaible[i].label + '</option>'; }
				}
			InsertText += '</select>';
		InsertText += '</div>';
		
		InsertText += '<div style="float:right;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">angezeigter Name:</label>';
			InsertText += '<input class="dispatch_textbox" type="text" style="width:90%" id="admin_job_form_name" />';
		InsertText += '</div>';
		
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;height:60px;font-family:Arial;color:white"><label style="font-size:20px">Job Bild:</label>';
			InsertText += '<select class="dispatch_textbox" style="width:90%" id = "admin_job_form_picture">';
				for (var i = 0; i < pictures.length; i ++)		
				{
					InsertText += '<option value="' + pictures[i] + '">' + pictures[i] + '</option>';
				}
			InsertText += '</select>';
		InsertText += '</div>';
		
		InsertText += '<div id="admin_job_form_picture_div" style="float:right;width:45%;height:60px;margin-bottom:20px;font-size:14px;font-family:Arial;color:white">';
			
		InsertText += '</div>';
		
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Mindestrang Leitstelle:</label>';
			InsertText += '<select class="dispatch_textbox" style="width:90%" id = "admin_job_form_controlgrade">';
				for (var i = 0; i < 31; i ++)		
				{
					InsertText += '<option value="' + i + '">' + i + '</option>';
				}
			InsertText += '</select>';
		InsertText += '</div>';
		
		InsertText += '<div style="float:right;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Funkname Leitstelle:</label>';
			InsertText += '<input class="dispatch_textbox" type="text" style="width:90%" id="admin_job_form_controlname" />';
		InsertText += '</div>';
		
		InsertText += '<br />';
		
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">VPC Computer ID:</label>';
			InsertText += '<input class="dispatch_textbox" type="number" value="0" style="width:90%" id="admin_job_form_vpcid" />';
		InsertText += '</div>';
		
		InsertText += '<div style="float:right;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Arbeitsplätze Leitstelle:</label>';
			InsertText += '<br /><label style="font-size:10px">Jede Position mit Komma trennen!</label>';
			InsertText += '<input class="dispatch_textbox" type="text" style="width:90%" id="admin_job_form_ctl_pos" />';
		InsertText += '</div>';
		
		InsertText += '<br />';
		
		InsertText += '<center><div  style="text-align:left;float:left;width:90%;margin-bottom:10px;font-size:16px;font-family:Arial;color:white"><label style="font-size:20px">Discord WebHook (optional):</label><br /><br />';
			InsertText += 'Statusmeldungen:<br /><input class="dispatch_textbox" type="text" style="width:100%" id="admin_job_form_discord_status" /><br /><br />';
			InsertText += 'Notrufe:<br /><input class="dispatch_textbox" type="text" style="width:100%" id="admin_job_form_discord_emergency" /><br /><br />';
			InsertText += 'Alarmierungen:<br /><input class="dispatch_textbox" type="text" style="width:100%" id="admin_job_form_discord_alarm" />';
		InsertText += '</div>';
		
		InsertText += '<br />';
		
		InsertText += '<center><br />';
		
		InsertText += '<div id="admin_job_form_cooperation" style="text-align:left;float:left;width:90%;margin-bottom:10px;font-size:16px;font-family:Arial;color:white"><label style="font-size:20px">Zugriff auf externe Leitstellen:</label><br /><br />';
			for (var i = 0; i < jobs.length; i ++)		
			{
				if (AdminNewJob == false)
				{
					if (jobs[i].job != jobinfo.job)
					{
						InsertText += '<label class="switch" style="float:left"><input id="admin_job_form_cooperation_' + jobs[i].job + '" type="checkbox"><span class="slider round"></span></label><div style="width:20px;height:5px;float:left"></div><label style="float:left;font-size:16px;color:white;margin-top:5px">' + jobs[i].value + '</label>';
						InsertText += '<br /><br />';
					}
				}
				else
				{
					InsertText += '<label class="switch" style="float:left"><input id="admin_job_form_cooperation_' + jobs[i].job + '" type="checkbox"><span class="slider round"></span></label><div style="width:20px;height:5px;float:left"></div><label style="float:left;font-size:16px;color:white;margin-top:5px">' + jobs[i].value + '</label>';
					InsertText += '<br /><br />';
				}
			}
		InsertText += '</div>';
		
		InsertText += '<br />';
		
		InsertText += '<div id="admin_job_form_leitungen" style="text-align:left;float:left;width:90%;margin-bottom:10px;font-size:16px;font-family:Arial;color:white"><label style="font-size:20px">Notrufleitung:</label><br /><br />';
			InsertText += 'Telefonnummer:<br /><input class="dispatch_textbox" type="text" style="width:100%" id="admin_job_form_call_number" />';
			InsertText += '<br /><br />';
			InsertText += 'Hintergrundfarbe Leitstelle:<br /><input class="dispatch_textbox" type="color" style="width:100%" id="admin_job_form_call_background" />';
			InsertText += '<br /><br />';
			InsertText += 'Schriftfarbe Leitstelle:<br /><input class="dispatch_textbox" type="color" style="width:100%" id="admin_job_form_call_color" />';
		InsertText += '</div>';
		
		InsertText += '<div  style="float:left;width:100%;margin-bottom:10px;font-size:16px;font-family:Arial;color:white">';
			if (AdminNewJob == true) { InsertText += '<button id="admin_job_form_save" style="border: thin solid white;border-radius: 5px; color:white; width:90%;height:30px;background:darkgreen;cursor:pointer;"><i class="fa-solid fa-floppy-disk"></i> Job erstellen</div>'; }
			else { InsertText += '<button id="admin_job_form_save" style="border: thin solid white;border-radius: 5px; color:white; width:90%;height:30px;background:darkgreen;cursor:pointer;"><i class="fa-solid fa-floppy-disk"></i> Job bearbeiten</div>'; }
		InsertText += '</div></center>';
		InsertText += '<div style="float:left;height:20px;width:100%"> </div>';
		document.getElementById("admin_middle").innerHTML = InsertText;			

		document.getElementById("admin_job_form_picture").addEventListener("change", AdminJobsFormLoadPic);
		
		if (AdminNewJob == false)
		{
			document.getElementById("admin_job_form_job").value = jobinfo.job;
			document.getElementById("admin_job_form_job").disabled = true;
			document.getElementById("admin_job_form_name").value = jobinfo.value;
			document.getElementById("admin_job_form_picture").value = jobinfo.image;
			document.getElementById("admin_job_form_controlgrade").value = jobinfo.grade;
			document.getElementById("admin_job_form_controlname").value = jobinfo.controlname;
			document.getElementById("admin_job_form_vpcid").value = jobinfo.vpcid;
			document.getElementById("admin_job_form_discord_status").value = jobinfo.discordstatus;
			document.getElementById("admin_job_form_discord_emergency").value = jobinfo.discordemergency;
			document.getElementById("admin_job_form_discord_alarm").value = jobinfo.discordalarm;
			document.getElementById("admin_job_form_ctl_pos").value = jobinfo.ctl_pos;
			document.getElementById("admin_job_form_call_number").value = jobinfo.emc_number;
			document.getElementById("admin_job_form_call_background").value = jobinfo.emc_background;
			document.getElementById("admin_job_form_call_color").value = jobinfo.emc_color;				
		
			if (jobinfo.cooperation != null && jobinfo.cooperation != "")
			{
				var coop = jobinfo.cooperation;
				if(coop.length > 0)
				{
					for (var i = 0; i < coop.length; i ++)		
					{
						var acElem = document.getElementById("admin_job_form_cooperation_" + coop[i]);
				
						if (acElem)
						{
							acElem.checked = true;
						}
					}
				}
			}
		}
		
		AdminJobsFormLoadPic()
		
		$("#admin_job_form_save").click(function (e) {
			if (document.getElementById("admin_job_form_job").value != "" && document.getElementById("admin_job_form_name").value != "" && document.getElementById("admin_job_form_picture").value != "" && document.getElementById("admin_job_form_controlname").value != "")
			{				
				var coopnew = []
								
				for (var i = 0; i < jobs.length; i ++)		
				{
					if (jobs[i].job != document.getElementById("admin_job_form_job").value)
					{
						var searchEles = document.getElementById("admin_job_form_cooperation_" + jobs[i].job);
						
						if (searchEles.checked == true)
						{
							coopnew.push(jobs[i].job)							
						}
					}
				}
								
				$.post("https://emergencydispatch/admin_job_save", JSON.stringify({
					new: AdminNewJob,
					job: document.getElementById("admin_job_form_job").value, // jobinfo.job;
					value: document.getElementById("admin_job_form_name").value, // jobinfo.value;
					image: document.getElementById("admin_job_form_picture").value, // jobinfo.image;
					grade: document.getElementById("admin_job_form_controlgrade").value, // jobinfo.grade;
					controlname: document.getElementById("admin_job_form_controlname").value, // jobinfo.controlname;
					vpcid: document.getElementById("admin_job_form_vpcid").value, // jobinfo.controlname;
					discordstatus: document.getElementById("admin_job_form_discord_status").value, // jobinfo.discordstatus;
					discordemergency: document.getElementById("admin_job_form_discord_emergency").value, // jobinfo.discordemergency;
					discordalarm: document.getElementById("admin_job_form_discord_alarm").value, // jobinfo.discordalarm;
					ctl_pos: document.getElementById("admin_job_form_ctl_pos").value, // jobinfo.ctl_pos;
					emc_number: document.getElementById("admin_job_form_call_number").value, // jobinfo.emc_number;
					emc_background: document.getElementById("admin_job_form_call_background").value, // jobinfo.emc_background;
					emc_color: document.getElementById("admin_job_form_call_color").value, // jobinfo.emc_color;
					cooperation: coopnew
				}));
			}
		})
		
		$("#admin_job_form_status_text_color").click(function (e) {
			AdministrationStatusTextColor(jobinfo.value, JSON.parse(jobinfo.statustext), JSON.parse(jobinfo.statuscolor), null);
		})
	}
	
	function AdminPOIForm(poi)
	{
		var InsertText = ''
		
		if (AdminNewPOI == true) { InsertText = '<h2>POI erstellen</h2>'; }
		else { InsertText = '<h2>POI bearbeiten</h2>'; }
		
		InsertText += '<div style="float:left;width:100%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">ID des POI:</label>';
			InsertText += '<input class="dispatch_textbox" type="text" style="width:90%" readonly id="admin_poi_form_id" />';
		InsertText += '</div>';
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Name des POI:</label>';
			InsertText += '<input class="dispatch_textbox" type="text" style="width:90%" id="admin_poi_form_name" />';
		InsertText += '</div>';
		InsertText += '<div style="float:right;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Stadt / Ort:</label>';
			InsertText += '<input class="dispatch_textbox" type="text" style="width:90%" id="admin_poi_form_city" />';
		InsertText += '</div>';
		
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;height:60px;font-family:Arial;color:white"><label style="font-size:20px">PLZ zuweisen:</label>';
			InsertText += '<select class="dispatch_textbox" style="width:90%" id = "admin_poi_form_postal">';
				
			InsertText += '</select>';
			InsertText += '<br /><br /><i id = "admin_poi_form_postal_save" class="fa-solid fa-plus" style="cursor:pointer;font-size:20px;color:white;padding:10px 10px;background:limegreen;border-radius:5px;"></i>';		
		InsertText += '</div>';
		
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Zugewiesene PLZ:</label>';
			InsertText += '<table class="tabelle" style="text-align:center;width:100%;float:left" id="admin_poi_form_postal_list">';
				
			InsertText += '</table>';
		InsertText += '</div>';
				
		InsertText += '<div  style="float:left;width:100%;margin-top:20px;margin-bottom:30px;font-size:16px;font-family:Arial;color:white">';
			if (AdminNewPOI == true) { InsertText += '<button id="admin_poi_form_save" style="border: thin solid white;border-radius: 5px; color:white; width:90%;height:30px;background:darkgreen;cursor:pointer;"><i class="fa-solid fa-floppy-disk"></i> POI erstellen</div>'; }
			else { InsertText += '<button id="admin_poi_form_save" style="border: thin solid white;border-radius: 5px; color:white; width:90%;height:30px;background:darkgreen;cursor:pointer;"><i class="fa-solid fa-floppy-disk"></i> POI bearbeiten</div>'; }
		InsertText += '</div>';
		
		document.getElementById("admin_middle").innerHTML = InsertText;			
		
		POI_PLZ_Load()
		
		if (AdminNewPOI == false)
		{
			document.getElementById("admin_poi_form_id").value = poi.id;
			document.getElementById("admin_poi_form_name").value = poi.poi;
			document.getElementById("admin_poi_form_city").value = poi.city;
			
			for (var i = 0; i < poi.postal.length; i ++)
			{
				var table = document.getElementById("admin_poi_form_postal_list");
				var row = table.insertRow();
				var cell_postal = row.insertCell(0);		
				var cell_action = row.insertCell(1);		
				cell_postal.style = "padding:7px 8px;background:#222;border-radius:5px;"
				cell_postal.innerHTML = poi.postal[i];	

				cell_action.setAttribute("plz", poi.postal[i])
				cell_action.innerHTML = '<i id="admin_poi_form_postal_list_delete_' + poi.postal[i] + '" class="fa-solid fa-trash" style="cursor:pointer;font-size:24px;color:white;background:indianred;border-radius:5px;padding:7px 7px;"></i>'		
				
				$("#admin_poi_form_postal_list_delete_" + poi.postal[i]).dblclick(function(e){
					e.preventDefault();
										
					var plz = e.target.closest('td').getAttribute("plz")
					
					if (document.getElementById("admin_poi_form_postal_" + plz))
					{ document.getElementById("admin_poi_form_postal_" + plz).style.display = "" }

					e.target.closest('tr').remove();
				})
			}
		}
				
		$("#admin_poi_form_postal_save").click(function (e) {
			if (document.getElementById("admin_poi_form_postal").value != "")
			{	
				var plz = document.getElementById("admin_poi_form_postal").value;
				var table = document.getElementById("admin_poi_form_postal_list");
				var row = table.insertRow();
				var cell_postal = row.insertCell(0);		
				var cell_action = row.insertCell(1);		
				cell_postal.style = "padding:7px 8px;background:#222;border-radius:5px;"
				cell_postal.innerHTML = plz

				cell_action.setAttribute("plz", plz)
				cell_action.innerHTML = '<i id="admin_poi_form_postal_list_delete_' + plz + '" class="fa-solid fa-trash" style="cursor:pointer;font-size:24px;color:white;background:indianred;border-radius:5px;padding:7px 7px;"></i>'		
				
				if (document.getElementById("admin_poi_form_postal_" + plz))
				{ document.getElementById("admin_poi_form_postal_" + plz).style.display = "none" }
				
				$("#admin_poi_form_postal_list_delete_" + plz).dblclick(function(e){
					e.preventDefault();
										
					var plz = e.target.closest('td').getAttribute("plz")
					
					if (document.getElementById("admin_poi_form_postal_" + plz))
					{ document.getElementById("admin_poi_form_postal_" + plz).style.display = "" }

					e.target.closest('tr').remove();
				})
			}
		})
				
		$("#admin_poi_form_save").click(function (e) {
			if (document.getElementById("admin_poi_form_name").value != "" && document.getElementById("admin_poi_form_city").value != "")
			{				
				var poi_postals = []
				
				var tr = document.getElementById("admin_poi_form_postal_list").getElementsByTagName("tr");
				
				for (var i = 0; i < tr.length; i++)
				{
					var td = tr[i].getElementsByTagName("td");
					
					poi_postals.push(parseInt(td[0].innerHTML));
				}
				
				if (poi_postals.length == 0)
				{ return }
								
				$.post("https://emergencydispatch/admin_poi_save", JSON.stringify({
					new: AdminNewPOI,
					id: document.getElementById("admin_poi_form_id").value,
					poi: document.getElementById("admin_poi_form_name").value,
					city: document.getElementById("admin_poi_form_city").value,
					postal: poi_postals
				}));
			}
		})
		
		$("#admin_job_form_status_text_color").click(function (e) {
			AdministrationStatusTextColor(jobinfo.value, JSON.parse(jobinfo.statustext), JSON.parse(jobinfo.statuscolor), null);
		})
	}
	
	function AdminHospitalForm(hospital)
	{
		var InsertText = ''
		
		if (AdminNewHospital == true) { InsertText = '<h2>Krankenhaus erstellen</h2>'; }
		else { InsertText = '<h2>Krankenhaus bearbeiten</h2>'; }
		
		InsertText += '<div style="display:none;float:left;width:100%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">ID des POI:</label>';
			InsertText += '<input type="text" style="width:90%" readonly id="admin_hospital_form_id" />';
		InsertText += '</div>';
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Name des Krankenhauses:</label>';
			InsertText += '<input class="dispatch_textbox" type="text" style="width:90%" id="admin_hospital_form_name" />';
			InsertText += '<br /><br />';
			InsertText += '<label style="font-size:20px">Discord Webhook:</label><br />';
			InsertText += '<input class="dispatch_textbox" type="text" style="width:90%" id="admin_hospital_form_webhook" />';
			InsertText += '<br /><br />';
			InsertText += '<label style="font-size:20px">Koordinaten:</label><br />';
			InsertText += 'x: <input class="dispatch_textbox" type="number" style="width:50%" id="admin_hospital_form_coords_x" /><br />';
			InsertText += 'y: <input class="dispatch_textbox" type="number" style="width:50%" id="admin_hospital_form_coords_y" /><br />';
			InsertText += 'z: <input class="dispatch_textbox" type="number" style="width:50%" id="admin_hospital_form_coords_z" />';
			InsertText += '<br /><br /><i id = "admin_hospital_form_coords_get" class="fa-solid fa-location-dot" style="cursor:pointer;font-size:20px;color:white;padding:10px 10px;background:#444;border-radius:5px;"></i>';
		InsertText += '</div>';
				
		InsertText += '<div style="float:right;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Fachbereiche:</label>';
			InsertText += '<table class="tabelle" style="text-align:left;width:100%;float:left" id="admin_hospital_form_fachbereiche">';
				InsertText += '<tr>';
					InsertText += '<td id="admin_hospital_form_fachbereiche_augenheilkunde" fachbereich="Augenheilkunde"><label class="switch"><input id="admin_hospital_form_fachbereiche_augenheilkunde_slider" checked=false type="checkbox"><span class="slider round"></span></label></td>';
					InsertText += '<td>Augenheilkunde</td>';
				InsertText += '</tr>';
				InsertText += '<tr>';
					InsertText += '<td id="admin_hospital_form_fachbereiche_chirurgie" fachbereich="Chirurgie"><label class="switch"><input id="admin_hospital_form_fachbereiche_chirurgie_slider" checked=false type="checkbox"><span class="slider round"></span></label></td>';
					InsertText += '<td>Chirurgie</td>';
				InsertText += '</tr>';
				InsertText += '<tr>';
					InsertText += '<td id="admin_hospital_form_fachbereiche_hno" fachbereich="HNO"><label class="switch"><input id="admin_hospital_form_fachbereiche_hno_slider" checked=false type="checkbox"><span class="slider round"></span></label></td>';
					InsertText += '<td>HNO</td>';
				InsertText += '</tr>';
				InsertText += '<tr>';
					InsertText += '<td id="admin_hospital_form_fachbereiche_innere" fachbereich="Innere Medizin"><label class="switch"><input id="admin_hospital_form_fachbereiche_innere_slider" checked=false type="checkbox"><span class="slider round"></span></label></td>';
					InsertText += '<td>Innere Medizin</td>';
				InsertText += '</tr>';
				InsertText += '<tr>';
					InsertText += '<td id="admin_hospital_form_fachbereiche_kardiologie" fachbereich="Kardiologie"><label class="switch"><input id="admin_hospital_form_fachbereiche_kardiologie_slider" checked=false type="checkbox"><span class="slider round"></span></label></td>';
					InsertText += '<td>Kardiologie</td>';
				InsertText += '</tr>';
				InsertText += '<tr>';
					InsertText += '<td id="admin_hospital_form_fachbereiche_neurologie" fachbereich="Neurologie"><label class="switch"><input id="admin_hospital_form_fachbereiche_neurologie_slider" checked=false type="checkbox"><span class="slider round"></span></label></td>';
					InsertText += '<td>Neurologie</td>';
				InsertText += '</tr>';
				InsertText += '<tr>';
					InsertText += '<td id="admin_hospital_form_fachbereiche_psychiatrie" fachbereich="Psychatrie"><label class="switch"><input id="admin_hospital_form_fachbereiche_psychiatrie_slider" checked=false type="checkbox"><span class="slider round"></span></label></td>';
					InsertText += '<td>Psychatrie</td>';
				InsertText += '</tr>';
				InsertText += '<tr>';
					InsertText += '<td id="admin_hospital_form_fachbereiche_urologie" fachbereich="Urologie"><label class="switch"><input id="admin_hospital_form_fachbereiche_urologie_slider" checked=false type="checkbox"><span class="slider round"></span></label></td>';
					InsertText += '<td>Urologie</td>';
				InsertText += '</tr>';
			InsertText += '</table>';
		InsertText += '</div>';
				
		InsertText += '<div  style="float:left;width:100%;margin-top:20px;margin-bottom:30px;font-size:16px;font-family:Arial;color:white">';
			if (AdminNewHospital == true) { InsertText += '<button id="admin_hospital_form_save" style="border: thin solid white;border-radius: 5px; color:white; width:90%;height:30px;background:darkgreen;cursor:pointer"><i class="fa-solid fa-floppy-disk"></i> Krankenhaus erstellen</div>'; }
			else { InsertText += '<button id="admin_hospital_form_save" style="cursor:pointer;border: thin solid white;border-radius: 5px; color:white; width:90%;height:30px;background:darkgreen;"><i class="fa-solid fa-floppy-disk"></i> Krankenhaus bearbeiten</div>'; }
		InsertText += '</div>';
		
		document.getElementById("admin_middle").innerHTML = InsertText;			
				
		var tr = document.getElementById("admin_hospital_form_fachbereiche").getElementsByTagName("tr");
		for (var i = 0; i < tr.length; i++)
		{
			var td = tr[i].getElementsByTagName("td");				
			document.getElementById(td[0].id + "_slider").checked = false
		}
				
		if (AdminNewHospital == false)
		{
			document.getElementById("admin_hospital_form_id").value = hospital.id;
			document.getElementById("admin_hospital_form_name").value = hospital.hospital;
			document.getElementById("admin_hospital_form_webhook").value = hospital.webhook;
			document.getElementById("admin_hospital_form_coords_x").value = hospital.coords.x;
			document.getElementById("admin_hospital_form_coords_y").value = hospital.coords.y;
			document.getElementById("admin_hospital_form_coords_z").value = hospital.coords.z;
			
			for (var key in hospital.fachbereiche)
			{
				if (hospital.fachbereiche[key] == 1)
				{
					for (var i = 0; i < tr.length; i++)
					{
						var td = tr[i].getElementsByTagName("td");	

						if (td[0].getAttribute("fachbereich") == key)
						{ document.getElementById(td[0].id + "_slider").checked = true; break; }
					}
				}
			}
		}
						
		$("#admin_hospital_form_coords_get").click(function (e) {
			$.post("https://emergencydispatch/admin_hospital_form_standort", JSON.stringify({
			}));
		})
		
		$("#admin_hospital_form_save").click(function (e) {
			if (document.getElementById("admin_hospital_form_name").value != "" && document.getElementById("admin_hospital_form_coords_x").value != ""
			&& document.getElementById("admin_hospital_form_coords_y").value != "" && document.getElementById("admin_hospital_form_coords_z").value != "")
			{				
				var fachbereiche = {};
				
				var tr = document.getElementById("admin_hospital_form_fachbereiche").getElementsByTagName("tr");
				
				for (var i = 0; i < tr.length; i++)
				{
					var td = tr[i].getElementsByTagName("td");
					var vorhanden = 0;
					
					if (document.getElementById(td[0].id + "_slider").checked == true)
					{ vorhanden = 1 }
					
					//var obj = {}
					fachbereiche[td[0].getAttribute("fachbereich")] = vorhanden;
					//fachbereiche.push(obj)
				}
								
				var coords = {x: parseFloat(document.getElementById("admin_hospital_form_coords_x").value), y: parseFloat(document.getElementById("admin_hospital_form_coords_y").value), z: parseFloat(document.getElementById("admin_hospital_form_coords_z").value)}
										
				$.post("https://emergencydispatch/admin_hospital_save", JSON.stringify({
					new: AdminNewHospital,
					id: document.getElementById("admin_hospital_form_id").value,
					hospital: document.getElementById("admin_hospital_form_name").value,
					webhook: document.getElementById("admin_hospital_form_webhook").value,
					coords: coords,
					fachbereiche: fachbereiche
				}));
			}
		})
		
		$("#admin_job_form_status_text_color").click(function (e) {
			AdministrationStatusTextColor(jobinfo.value, JSON.parse(jobinfo.statustext), JSON.parse(jobinfo.statuscolor), null);
		})
	}
	
	function POI_PLZ_Load()
	{
		PostalList.sort(dynamicSort("code"))
		
		var insertText = ''
		
		for (var i = 0; i < PostalList.length; i ++)
		{
			insertText += '<option id="admin_poi_form_postal_' + PostalList[i].code + '" value="' + PostalList[i].code + '">' + PostalList[i].code + '</option>';
		}
		
		document.getElementById("admin_poi_form_postal").innerHTML = insertText;
		POI_PLZ_Sort()
	}
	
	function POI_PLZ_Sort()
	{
		var plz = document.getElementById("admin_poi_form_postal").children;
		for(var i = 0; i < plz.length; i++)
		{ plz[i].style.display = ""; }			
	
		for (var i = 0; i < POIList.length; i ++)
		{
			var postals = POIList[i].postal
			for (var c = 0; c < postals.length; c ++)
			{
				if (document.getElementById("admin_poi_form_postal_" + postals[c]))
				{ document.getElementById("admin_poi_form_postal_" + postals[c]).style.display = "none" }
			}
		}
	}
	
	function AdminJobsFormLoadPic()
	{
		if (document.getElementById("admin_job_form_picture").value != "")
		{
			document.getElementById("admin_job_form_picture_div").innerHTML = '<img style="width:48px" src="img/jobs/' + document.getElementById("admin_job_form_picture").value + '.png" />';
		}
		else
		{
			document.getElementById("admin_job_form_picture_div").innerHTML = "";
		}
	}
	
	function AdminVehicleTypeList(jobs, notification)
	{		
		var cannew = false
		var candelete = false;
		
		for(var r = 0; r < AdminRechte.length; r++)
		{
			if (AdminRechte[r] == "*")
			{
				cannew = true;
				candelete = true;
			}
			
			if (AdminRechte[r] == "admin_vehicletypes_new")
			{
				cannew = true;				
			}
			
			if (AdminRechte[r] == "admin_vehicletypes_delete")
			{
				candelete = true;				
			}
		}
		
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Übersicht Fahrzeugtypen</h2>';
		
		if (notification != "")
		{
			if (NotificationTimer != null)
			{ clearTimeout(NotificationTimer); NotificationTimer = null; }
			else
			{
				document.getElementById("admin_notification").style.display = "";
				document.getElementById("admin_notification").style.animation = "fadein 1s";						
			}
						
			document.getElementById("admin_notification").style.background = "darkgreen";
			document.getElementById("admin_notification").innerHTML = notification;
						
			NotificationTimer = setTimeout(HideNotification, 4500);
		}
		
		if (cannew == true)
		{
			InsertText += '<div style="width:100%;text-align:right"><i id = "admin_vehicletypes_new" class="fa-solid fa-plus" style="cursor:pointer;font-size:36px;padding:10px 10px;background:limegreen;color:white;border-radius:5px"></i></div><br />';
		}
		
		if (AdminVehicleTypes.length > 0)
		{
			InsertText += '<table id="tabelle"><tr><th>Fahrzeugtyp</th><th>Job</th><th style="width:90px">Aktionen</th></tr>';
			for(var i = 0; i < AdminVehicleTypes.length; i++)
			{
				var Aktionen = '';
				
				if (candelete == true)
				{
					Aktionen += '<i id="admin_vehicletypes_delete_question_' + i + '" class="fa-solid fa-trash" style="cursor:pointer;font-size:24px;color:white;background:indianred;border-radius:5px;padding:7px 7px;"></i>'
				}
				
				var jobname = '<label style="color:orange">' + AdminVehicleTypes[i].job + '</label>';
				
				for (var j = 0; j < jobs.length; j++)
				{
					if (jobs[j].job == AdminVehicleTypes[i].job)
					{
						jobname = jobs[j].value
					}
				}
				
				InsertText += '<tr><td style="font-weight:bold">' + AdminVehicleTypes[i].vehtype + '</td><td>' + jobname + '</td><td style="white-space: nowrap;">' + Aktionen + '</td></tr>';		
			}
			InsertText += '</table>';
		}
		InsertText += '</center>';
		
		document.getElementById("admin_middle").innerHTML = InsertText;
		
		$("#admin_vehicletypes_new").click(function (e) {
			AdminVehicleTypeForm(jobs);
			
			e.preventDefault(); // Prevent form from submitting
			return
		})
		
		for(var i = 0; i < AdminVehicleTypes.length; i++)
		{
			$("#admin_vehicletypes_delete_question_" + i).click(function (e)
			{				
				e.preventDefault(); // Prevent form from submitting
				$.post("https://emergencydispatch/admin_vehicletype_delete_question", JSON.stringify({
					id: e.target.id.replace("admin_vehicletypes_delete_question_", "")
				}));
				return
			})
		}
	}
	
	function AdminVehicleTypeForm(jobs)
	{				
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Fahrzeugtyp erstellen</h2>';
		
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Fahrzeugtyp:</label>';
			InsertText += '<input class="dispatch_textbox" type="text" style="width:90%" id="admin_vehicletype_form_name" />';
		InsertText += '</div>';
		
		InsertText += '<div style="float:right;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">zugehöriger Job:</label>';
			InsertText += '<select class="dispatch_textbox" style="width:90%" id = "admin_vehicletype_form_job">';
				for (var i = 0; i < jobs.length; i ++)		
				{
					InsertText += '<option value="' + jobs[i].job + '">' + jobs[i].value + '</option>';
				}
			InsertText += '</select>';
		InsertText += '</div>';
		
		InsertText += '<div  style="float:left;width:100%;margin-bottom:10px;font-size:16px;font-family:Arial;color:white">';
			InsertText += '<button id="admin_vehicletype_form_save" style="border: thin solid white;border-radius: 5px; color:white; width:90%;height:30px;background:darkgreen;cursor:pointer;"><i class="fa-solid fa-floppy-disk"></i> Fahrzeugtyp erstellen</div>';
		InsertText += '</div>';
		
		document.getElementById("admin_middle").innerHTML = InsertText;			
				
		$("#admin_vehicletype_form_save").click(function (e) {
			if (document.getElementById("admin_vehicletype_form_name").value != "" && document.getElementById("admin_vehicletype_form_job").value != "")
			{				
				$.post("https://emergencydispatch/admin_vehicletype_save", JSON.stringify({					
					job: document.getElementById("admin_vehicletype_form_job").value,
					vehtype: document.getElementById("admin_vehicletype_form_name").value
				}));
			}
		})
	}
	
	function AdminVehiclesList(jobs, vehicles, departments, pictures, vehicletypes, notification, funkkanal)
	{		
		if (departments.length > 0) { departments.sort(dynamicSort("department")); }
		if (vehicletypes.length > 0) { vehicletypes.sort(dynamicSort("vehtype")); }
		if (vehicles.length > 0) { vehicles.sort(dynamicSort("value")); }
		
		AdminDepartments = departments;
		AdminVehicleTypes = vehicletypes;
		AdminFunkkanal = funkkanal;
		
		var cannew = false
		var canedit = false;
		var candelete = false;
		
		for(var r = 0; r < AdminRechte.length; r++)
		{
			if (AdminRechte[r] == "*")
			{
				cannew = true;
				canedit = true;
				candelete = true;
			}
			
			if (AdminRechte[r] == "admin_vehicles_new")
			{
				cannew = true;				
			}
			
			if (AdminRechte[r] == "admin_vehicles_edit")
			{
				canedit = true;				
			}
			
			if (AdminRechte[r] == "admin_vehicles_delete")
			{
				candelete = true;				
			}
		}
		
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Übersicht Fahrzeuge</h2>';
	
		if (notification != "")
		{
			if (NotificationTimer != null)
			{ clearTimeout(NotificationTimer); NotificationTimer = null; }
			else
			{
				document.getElementById("admin_notification").style.display = "";
				document.getElementById("admin_notification").style.animation = "fadein 1s";						
			}
						
			document.getElementById("admin_notification").style.background = "darkgreen";
			document.getElementById("admin_notification").innerHTML = notification;
						
			NotificationTimer = setTimeout(HideNotification, 4500);
		}
		
		if (cannew == true)
		{
			InsertText += '<div style="width:100%;text-align:right"><i id = "admin_vehicles_new" class="fa-solid fa-plus" style="cursor:pointer;font-size:36px;padding:10px 10px;background:limegreen;color:white;border-radius:5px"></i></div><br />';
		}
		
		InsertText += '<div style="width:100%;text-align:left;">Filter:</div>';

		InsertText += '<select class="dispatch_textbox" style="width:100%" id = "admin_vehicle_form_filter">';
			InsertText += '<option value=""></option>';
			InsertText += '<option value="">---[ JOBS ]---</option>';
			for (var i = 0; i < jobs.length; i ++)		
			{
				InsertText += '<option value="' + jobs[i].value + '">' + jobs[i].value + '</option>';
			}
			InsertText += '<option value=""></option>';
			InsertText += '<option value="">---[ WACHEN ]---</option>';
			for (var i = 0; i < departments.length; i ++)		
			{
				InsertText += '<option value="' + departments[i].department + '">' + departments[i].department + '</option>';
			}
		InsertText += '</select>';
		
		InsertText += '<div style="width:90%;height:10px;"></div>';
	
		if (vehicles.length > 0)
		{
			InsertText += '<table id="admin_vehicle_form_list" class="tabelle"><tr><th>ID</th><th>Funkrufname</th><th>Typ</th><th>Job & Wache</th><th style="width:90px">Aktionen</th></tr>';
			for(var i = 0; i < vehicles.length; i++)
			{
				var Aktionen = '';
				
				if (canedit == true)
				{
					Aktionen += '<i id="admin_vehicles_edit_' + vehicles[i].id + '" class="fa-solid fa-pen" style="cursor:pointer;font-size:24px;color:white;background:#1154A2;border-radius:5px;padding:7px 7px;margin-right:20px"></i>'
				}
				if (candelete == true)
				{
					Aktionen += '<i id="admin_vehicles_delete_question_' + vehicles[i].id + '" class="fa-solid fa-trash" style="cursor:pointer;font-size:24px;color:white;background:indianred;border-radius:5px;padding:7px 7px;"></i>'
				}
				
				var jobname = '<label style="color:orange">' + vehicles[i].job + '</label>';
				
				for (var j = 0; j < jobs.length; j++)
				{
					if (jobs[j].job == vehicles[i].job)
					{
						jobname = jobs[j].value
					}
				}
				
				InsertText += '<tr>';
					InsertText += '<td style="padding:7px 7px;text-align:center;background:#222;border-radius:5px;">' + vehicles[i].id + '</td>';
					InsertText += '<td style="font-weight:bold;padding:7px 7px;text-align:center;background:#222;border-radius:5px;">' + vehicles[i].value + '<br /><img src="img/vehicles/' + vehicles[i].image + '.png" style="width:64px;border-radius:5px" /></td>';
					InsertText += '<td style="padding:7px 7px;text-align:center;background:#222;border-radius:5px;">' + vehicles[i].type + '</td>';
					InsertText += '<td style="padding:7px 7px;text-align:center;background:#222;border-radius:5px;">' + jobname + '<br /><br />' + vehicles[i].department + '</td>';
					InsertText += '<td style="padding:7px 7px;text-align:center;background:#222;border-radius:5px;white-space: nowrap;">' + Aktionen + '</td>';
				InsertText += '</tr>';		
			}
			InsertText += '</table>';
		}
		InsertText += '</center>';
		
		document.getElementById("admin_middle").innerHTML = InsertText;
		
		if (Wachenfilter_Auswahl != "")
		{
			document.getElementById("admin_vehicle_form_filter").value = Wachenfilter_Auswahl;
			
			if (document.getElementById("admin_vehicle_form_filter").value != "") { Wachenfilter(); }
		}
		
		document.getElementById("admin_vehicle_form_filter").addEventListener("change", Wachenfilter);
		$("#admin_vehicles_new").click(function (e) {
			AdminNewVehicle = true;			

			AdminVehicleID = 0;
			AdminVehicleForm(jobs, pictures, null, funkkanal);
			
			e.preventDefault(); // Prevent form from submitting
			return
		})
		
		for(var i = 0; i < vehicles.length; i++)
		{
			$("#admin_vehicles_edit_" + vehicles[i].id).click(function (e) {
				AdminNewVehicle = false;
				
				for(var j = 0; j < vehicles.length; j++)
				{
					if (vehicles[j].id == e.target.id.replace("admin_vehicles_edit_", ""))
					{							
						AdminVehicleID = vehicles[j].id;
						AdminVehicleForm(jobs, pictures, vehicles[j], funkkanal);
					}
				}
				
				e.preventDefault(); // Prevent form from submitting
				return
			})
			$("#admin_vehicles_delete_question_" + vehicles[i].id).click(function (e)
			{				
				e.preventDefault(); // Prevent form from submitting
				$.post("https://emergencydispatch/admin_vehicle_delete_question", JSON.stringify({
					id: e.target.id.replace("admin_vehicles_delete_question_", "")
				}));
				return
			})
		}
	}
	
	function DispatchListFilter()
	{
		var filter = document.getElementById("dispatch_list_filter").value.toLowerCase();
		var tr = document.getElementById("dispatch_list").getElementsByTagName("tr");
		
		for (var i = 0; i < tr.length; i++)
		{
			tr[i].style.display = "";
			
			if (tr[i].getAttribute("meldestapel") == "0")
			{
				if (tr[i].getAttribute("info") == "1")
				{
					if (DispatchListInfo == false)
					{ tr[i].style.display = "none"; }
				}
				else
				{
					if (tr[i].getAttribute("status") == "0" && DispatchListOffen == false ||
					tr[i].getAttribute("status") == "1" && DispatchListArbeit == false ||
					tr[i].getAttribute("status") == "2" && DispatchListErledigt == false)
					{
						tr[i].style.display = "none";
					}
				}
			}
		}
		
		if (filter != "")
		{
			for (var i = 0; i < tr.length; i++)
			{
				if (tr[i].style.display != "none")
				{
					var td = tr[i].getElementsByTagName("td");
					var display="none";
					
					for (t = 0; t < tr[i].getElementsByTagName("td").length; t++) {
						var txtValue = td[t].textContent || td[t].innerText;
						
						if (txtValue.toLowerCase().indexOf(filter) > -1)
						{
							display = "";
						}
					}
								
					tr[i].style.display = display;
				}
			}
		}
	}
	
	function Wachenfilter()
	{
		// Declare variables
		var input, filter, table, tr, td, i, txtValue;
		input = document.getElementById("admin_vehicle_form_filter");
		filter = input.value.toLowerCase();
		table = document.getElementById("admin_vehicle_form_list");
		tr = table.getElementsByTagName("tr");
		
		// Loop through all table rows, and hide those who don't match the search query
		for (i = 0; i < tr.length; i++)
		{
			td = tr[i].getElementsByTagName("td")[3];
			if (td)
			{
				txtValue = td.textContent || td.innerText;
				
				if (txtValue.toLowerCase().indexOf(filter) > -1)
				{
					tr[i].style.display = "";
				}
				else
				{
					tr[i].style.display = "none";
				}
			}
		}
		
		Wachenfilter_Auswahl = document.getElementById("admin_vehicle_form_filter").value;
	}
	
	function AdminVehicleForm(jobs, pictures, vehicleinfo, funkkanal)
	{
		var InsertText = '<center><div style="width: 100%; height: 5px"></div>';
		
		if (AdminNewVehicle == true) { InsertText += '<h2>Fahrzeug erstellen</h2>'; }
		else { InsertText += '<h2>Fahrzeug bearbeiten</h2>'; }
		
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Funkrufname (kurz):</label>';
			InsertText += '<input class="dispatch_textbox" type="text" style="width:90%" id="admin_vehicle_form_name" />';
		InsertText += '</div>';
		
		InsertText += '<div style="float:right;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Funkrufname (lang):</label>';
			InsertText += '<input class="dispatch_textbox" type="text" style="width:90%" id="admin_vehicle_form_valuelong" />';
		InsertText += '</div>';
		
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Fahrzeugbild:</label>';
			InsertText += '<select class="dispatch_textbox" style="width:90%" id = "admin_vehicle_form_picture">';
				for (var i = 0; i < pictures.length; i ++)		
				{
					InsertText += '<option value="' + pictures[i] + '">' + pictures[i] + '</option>';
				}
			InsertText += '</select>';
		InsertText += '</div>';
		
		InsertText += '<div id="admin_vehicle_form_picture_div" style="float:right;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white">';
			
		InsertText += '</div>';
		
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">zugehöriger Job:</label>';
			InsertText += '<select class="dispatch_textbox" style="width:90%" id = "admin_vehicle_form_job">';
				for (var i = 0; i < jobs.length; i ++)		
				{
					InsertText += '<option value="' + jobs[i].job + '">' + jobs[i].value + '</option>';
				}
			InsertText += '</select>';
		InsertText += '</div>';
		
		InsertText += '<div style="float:right;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">benötigter Rang:</label>';
			InsertText += '<select class="dispatch_textbox" style="width:90%" id = "admin_vehicle_form_jobgrade">';
				for (var i = 0; i < 31; i ++)		
				{
					InsertText += '<option value="' + i + '">' + i + '</option>';
				}
			InsertText += '</select>';
		InsertText += '</div>';
		
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Wache:</label>';
			InsertText += '<select class="dispatch_textbox" style="width:90%" id = "admin_vehicle_form_department">';
			
			InsertText += '</select>';
		InsertText += '</div>';
		
		InsertText += '<div style="float:right;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Fahrzeugtyp:</label>';
			InsertText += '<select class="dispatch_textbox" style="width:90%" id = "admin_vehicle_form_type">';
				
			InsertText += '</select>';
		InsertText += '</div>';
		
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Funkkanal:</label>';
			InsertText += '<select class="dispatch_textbox" style="width:90%" id = "admin_vehicle_form_funkkanal">';
				
			InsertText += '</select>';
		InsertText += '</div>';
		
		InsertText += '<div style="float:left;width:100%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white">';
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Kann Patienten in Krankenhaus anmelden:</div>';
			InsertText += '<div style="text-align:center;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<label class="switch"><input id="admin_vehicle_form_ivena_anmeldung" checked="true" type="checkbox"><span class="slider round"></span></label>';
			InsertText += '</div>';
						
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Kann Monitor für Anmeldungen öffnen:</div>';
			InsertText += '<div style="text-align:center;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<label class="switch"><input id="admin_vehicle_form_ivena_monitor" checked="true" type="checkbox"><span class="slider round"></span></label>';
			InsertText += '</div>';
		InsertText += '</div>';
		
		InsertText += '<div  style="float:left;width:100%;margin-bottom:10px;font-size:16px;font-family:Arial;color:white">';
			if (AdminNewVehicle == true) { InsertText += '<button id="admin_vehicle_form_save" style="cursor:pointer;border: thin solid white;border-radius: 5px; color:white; width:90%;height:30px;background:darkgreen;"><i class="fa-solid fa-floppy-disk"></i> Fahrzeug erstellen</div>'; }
			else { InsertText += '<button id="admin_vehicle_form_save" style="cursor:pointer;border: thin solid white;border-radius: 5px; color:white; width:90%;height:30px;background:darkgreen;"><i class="fa-solid fa-floppy-disk"></i> Fahrzeug bearbeiten</div>'; }
		InsertText += '</div>';
		
		document.getElementById("admin_middle").innerHTML = InsertText;			
		
		document.getElementById("admin_vehicle_form_job").addEventListener("change", AdminVehicleFormRefresh);
		document.getElementById("admin_vehicle_form_picture").addEventListener("change", AdminVehicleFormLoadPic);
		
		if (AdminNewVehicle == true)
		{
			document.getElementById("admin_vehicle_form_ivena_monitor").checked = false
			document.getElementById("admin_vehicle_form_ivena_anmeldung").checked = false
			AdminVehicleFormRefresh();
			AdminVehicleFormLoadPic();
		}
		else
		{
			document.getElementById("admin_vehicle_form_ivena_monitor").checked = vehicleinfo.ivena_monitor
			document.getElementById("admin_vehicle_form_ivena_anmeldung").checked = vehicleinfo.ivena_anmeldung
			document.getElementById("admin_vehicle_form_name").value = vehicleinfo.value;
			if (vehicleinfo.valuelong != null && vehicleinfo.valuelong != "") { document.getElementById("admin_vehicle_form_valuelong").value = vehicleinfo.valuelong; }
			document.getElementById("admin_vehicle_form_job").value = vehicleinfo.job;
			
			document.getElementById("admin_vehicle_form_picture").value = vehicleinfo.image;
			AdminVehicleFormRefresh();
			AdminVehicleFormLoadPic();
			
			document.getElementById("admin_vehicle_form_type").value = vehicleinfo.type;
			document.getElementById("admin_vehicle_form_department").value = vehicleinfo.department;
			document.getElementById("admin_vehicle_form_jobgrade").value = vehicleinfo.grade;
			
			if (vehicleinfo.funkkanal != null && vehicleinfo.funkkanal != "")
			{
				document.getElementById("admin_vehicle_form_funkkanal").value = vehicleinfo.funkkanal;
			}
			else
			{
				document.getElementById("admin_vehicle_form_funkkanal").selectedIndex = 0;
			}
		}
		
		$("#admin_vehicle_form_save").click(function (e) {
			if (document.getElementById("admin_vehicle_form_name").value != "" && document.getElementById("admin_vehicle_form_job").value != "" && document.getElementById("admin_vehicle_form_type").value != "" && document.getElementById("admin_vehicle_form_department").value != "")
			{				
				$.post("https://emergencydispatch/admin_vehicle_save", JSON.stringify({
					new: AdminNewVehicle,
					id: AdminVehicleID,
					job: document.getElementById("admin_vehicle_form_job").value,
					value: document.getElementById("admin_vehicle_form_name").value,
					valuelong: document.getElementById("admin_vehicle_form_valuelong").value,
					type: document.getElementById("admin_vehicle_form_type").value,
					image: document.getElementById("admin_vehicle_form_picture").value,
					grade: document.getElementById("admin_vehicle_form_jobgrade").value,
					department: document.getElementById("admin_vehicle_form_department").value,
					funkkanal: document.getElementById("admin_vehicle_form_funkkanal").value,
					ivena_anmeldung: document.getElementById("admin_vehicle_form_ivena_anmeldung").checked,
					ivena_monitor: document.getElementById("admin_vehicle_form_ivena_monitor").checked
				}));
			}
		})
	}
	
	function ControlNewTempVehicle(pictures, vehtypes, departments, job, funkkanal)
	{
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Temporäres Fahrzeug erstellen</h2>';
		
		InsertText += '<div id="ctl_temp_veh_notification" style="margin-bottom:20px;border: thin solid white;border-radius:10px;display:none;float:left;width:90%;text-align:center;background:darkred;color:white;padding: 5px 0px"></div>';
		
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Funkrufname (kurz):</label>';
			InsertText += '<input type="text" style="width:90%" id="ctl_temp_veh_name" />';
		InsertText += '</div>';
		
		InsertText += '<div style="float:right;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Funkrufname (lang):</label>';
			InsertText += '<input type="text" style="width:90%" id="ctl_temp_veh_valuelong" />';
		InsertText += '</div>';
		
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Fahrzeugbild:</label>';
			InsertText += '<select style="width:90%" id = "ctl_temp_veh_picture">';
				for (var i = 0; i < pictures.length; i ++)		
				{
					InsertText += '<option value="' + pictures[i] + '">' + pictures[i] + '</option>';
				}
			InsertText += '</select>';
		InsertText += '</div>';
		
		InsertText += '<div id="ctl_temp_veh_picture_div" style="float:right;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white">';
			
		InsertText += '</div>';
				
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">benötigter Rang:</label>';
			InsertText += '<select style="width:90%" id = "ctl_temp_veh_jobgrade">';
				for (var i = 0; i < 31; i ++)		
				{
					InsertText += '<option value="' + i + '">' + i + '</option>';
				}
			InsertText += '</select>';
		InsertText += '</div>';
		
		InsertText += '<div style="float:right;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Wache:</label>';
			InsertText += '<select style="width:90%" id = "ctl_temp_veh_department">';
				for (var i = 0; i < departments.length; i ++)		
				{
					InsertText += '<option value="' + departments[i] + '">' + departments[i] + '</option>';
				}
			InsertText += '</select>';
		InsertText += '</div>';
		
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Fahrzeugtyp:</label>';
			InsertText += '<select style="width:90%" id = "ctl_temp_veh_type">';
				for (var i = 0; i < vehtypes.length; i ++)		
				{
					InsertText += '<option value="' + vehtypes[i] + '">' + vehtypes[i] + '</option>';
				}
			InsertText += '</select>';
		InsertText += '</div>';
		
		InsertText += '<div style="float:right;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Funkkanal:</label>';
			InsertText += '<select style="width:90%" id = "ctl_temp_veh_funkkanal">';
				InsertText += '<option value="Standard">Standard Funkkanal</option>';
				for (var i = 0; i < funkkanal.length; i ++)		
				{
					var onlyjob = JSON.parse(funkkanal[i].onlyforjob)	
					
					if (onlyjob.length == 0)
					{
						InsertText += '<option value="' + funkkanal[i].voiceid + '">[' + funkkanal[i].voiceid + '] ' + funkkanal[i].voicename + '</option>';
					}
					else
					{
						for (var a = 0; a < onlyjob.length; a++)
						{
							if (onlyjob[a] == job)
							{
								InsertText += '<option value="' + funkkanal[i].voiceid + '">[' + funkkanal[i].voiceid + '] ' + funkkanal[i].voicename + '</option>';
								break;
							}
						}
					}			
				}
			InsertText += '</select>';
		InsertText += '</div>';
		
		InsertText += '<div  style="float:left;width:100%;margin-bottom:10px;font-size:16px;font-family:Arial;color:white">';
			InsertText += '<button id="ctl_temp_veh_save" style="border: thin solid white;border-radius: 5px; color:white; width:90%;height:30px;background:darkgreen;">Temporäres Fahrzeug erstellen</div>';
		InsertText += '</div>';
				
		document.getElementById("leitstelle_middle").innerHTML = InsertText;
		
		document.getElementById("ctl_temp_veh_picture").addEventListener("change", ControlNewTempVehiclePicture);
		document.getElementById("ctl_temp_veh_funkkanal").selectedIndex = 0;
		
		ControlNewTempVehiclePicture();
		
		$("#ctl_temp_veh_save").click(function (e) {
			if (document.getElementById("ctl_temp_veh_name").value != "" && document.getElementById("ctl_temp_veh_department").value != "" && document.getElementById("ctl_temp_veh_type").value != "")
			{				
				$.post("https://emergencydispatch/leitstelle_temp_veh_save", JSON.stringify({
					value: document.getElementById("ctl_temp_veh_name").value,
					valuelong: document.getElementById("ctl_temp_veh_valuelong").value,
					type: document.getElementById("ctl_temp_veh_type").value,
					image: document.getElementById("ctl_temp_veh_picture").value,
					grade: document.getElementById("ctl_temp_veh_jobgrade").value,
					department: document.getElementById("ctl_temp_veh_department").value,
					funkkanal: document.getElementById("ctl_temp_veh_funkkanal").value
				}));
			}
		})
	}
	
	function ControlNewTempVehiclePicture()
	{
		if (document.getElementById("ctl_temp_veh_picture").value != "")
		{
			document.getElementById("ctl_temp_veh_picture_div").innerHTML = '<img style="width:48px" src="img/vehicles/' + document.getElementById("ctl_temp_veh_picture").value + '.png" />';
		}
		else
		{
			document.getElementById("ctl_temp_veh_picture_div").innerHTML = "";
		}
	}
		
	function AdminVehicleFormLoadPic()
	{
		if (document.getElementById("admin_vehicle_form_picture").value != "")
		{
			document.getElementById("admin_vehicle_form_picture_div").innerHTML = '<img style="width:48px" src="img/vehicles/' + document.getElementById("admin_vehicle_form_picture").value + '.png" />';
		}
		else
		{
			document.getElementById("admin_vehicle_form_picture_div").innerHTML = "";
		}
	}
	
	function AdminVehicleFormRefresh()
	{		
		document.getElementById("admin_vehicle_form_department").innerHTML = "";
		document.getElementById("admin_vehicle_form_type").innerHTML = "";
		
		if(document.getElementById("admin_vehicle_form_job").value != "")
		{
			var departmentInsert = "";
			var typeInsert = "";
			var funkkanalInsert = "";
			
			for (var i = 0; i < AdminDepartments.length; i ++)
			{
				if (AdminDepartments[i].job == document.getElementById("admin_vehicle_form_job").value)
				{
					departmentInsert += '<option value="' + AdminDepartments[i].department + '">' + AdminDepartments[i].department + '</option>';
				}
			}
			
			for (var i = 0; i < AdminVehicleTypes.length; i ++)
			{
				if (AdminVehicleTypes[i].job == document.getElementById("admin_vehicle_form_job").value)
				{
					typeInsert += '<option value="' + AdminVehicleTypes[i].vehtype + '">' + AdminVehicleTypes[i].vehtype + '</option>';
				}
			}
			
			funkkanalInsert += '<option value="Standard">Standard Kanal</option>';
						
			for (var i = 0; i < AdminFunkkanal.length; i ++)
			{			
				var onlyjob = JSON.parse(AdminFunkkanal[i].onlyforjob)	
				if (onlyjob == 0)
				{
					funkkanalInsert += '<option value="' + AdminFunkkanal[i].voiceid + '">[' + AdminFunkkanal[i].voiceid + '] ' + AdminFunkkanal[i].voicename + '</option>';
				}
				else
				{
					CheckFunkkanal: for (var a = 0; a < onlyjob.length; a ++)
					{
						if (onlyjob[a] == document.getElementById("admin_vehicle_form_job").value)
						{
							funkkanalInsert += '<option value="' + AdminFunkkanal[i].voiceid + '">[' + AdminFunkkanal[i].voiceid + '] ' + AdminFunkkanal[i].voicename + '</option>';
							break CheckFunkkanal;
						}
					}
				}
			}
			
			document.getElementById("admin_vehicle_form_department").innerHTML = departmentInsert;
			document.getElementById("admin_vehicle_form_type").innerHTML = typeInsert;
			document.getElementById("admin_vehicle_form_funkkanal").innerHTML = funkkanalInsert;
			document.getElementById("admin_vehicle_form_funkkanal").selectedIndex = 0;
		}
	}
	
	function AdminVolunteeringForm(jobs, items, volunteering, voljob, volvalue, volitem, volwebhook, volping)
	{
		if (items.length > 0) { items.sort(dynamicSort("label")); }
		
		var InsertText = '<center><div style="width: 100%; height: 5px"></div>';
		
		if (AdminNewVolunteering == true) { InsertText += '<h2>Ehrenamt erstellen</h2>'; }
		else { InsertText += '<h2>Ehrenamt bearbeiten</h2>'; }
		
		InsertText += '<div style="float:left;width:100%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Name des Ehrenamts:</label>';
			InsertText += '<input class="dispatch_textbox" type="text" style="width:90%" id="admin_volunteering_form_name" />';
		InsertText += '</div>';
		
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">zugehöriger Job:</label>';
			InsertText += '<select class="dispatch_textbox" style="width:90%" id = "admin_volunteering_form_job">';
				for (var i = 0; i < jobs.length; i ++)		
				{
					InsertText += '<option value="' + jobs[i].job + '">' + jobs[i].value + '</option>';
				}
			InsertText += '</select>';
		InsertText += '</div>';
		
		InsertText += '<div style="float:right;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">benötigtes Item:</label>';
			InsertText += '<select class="dispatch_textbox" style="width:90%" id = "admin_volunteering_form_item">';
				for (var i = 0; i < items.length; i ++)		
				{
					if (AdminNewVolunteering == true)
					{
						var belegt = false;
						for (var v = 0; v < volunteering.length; v ++)	
						{
							if (volunteering[v].item == items[i].name) { belegt = true; }
						}
						
						if (belegt == false) { InsertText += '<option value="' + items[i].name + '">' + items[i].label + '</option>'; }
					}
					else { InsertText += '<option value="' + items[i].name + '">' + items[i].label + '</option>'; }
				}
			InsertText += '</select>';
		InsertText += '</div>';
		
		InsertText += '<div style="float:left;width:100%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Alarmierung:<br />Discord Webhook:</label>';
			InsertText += '<input class="dispatch_textbox" type="text" style="width:90%" id = "admin_volunteering_form_discord_webhook" />';
			InsertText += '<br /><br /><label style="font-size:20px">Discord Ping Rollen (ID):</label>';
			InsertText += '<br /><label style="font-size:14px">(Mehrere Ping Rollen sind mit Komma zu trennen)</label>';
			InsertText += '<input class="dispatch_textbox" type="text" style="width:90%" id = "admin_volunteering_form_discord_ping" />';
				
		InsertText += '</div>';
		
		InsertText += '<div  style="float:left;width:100%;margin-bottom:10px;font-size:16px;font-family:Arial;color:white">';
			if (AdminNewVolunteering == true) { InsertText += '<button id="admin_volunteering_form_save" style="border: thin solid white;border-radius: 5px; color:white; width:90%;height:30px;background:darkgreen;cursor:pointer;"><i class="fa-solid fa-floppy-disk"></i> Ehrenamt erstellen</div>'; }
			else { InsertText += '<button id="admin_volunteering_form_save" style="border: thin solid white;border-radius: 5px; color:white; width:90%;height:30px;background:darkgreen;cursor:pointer;"><i class="fa-solid fa-floppy-disk"></i> Ehrenamt bearbeiten</div>'; }
		InsertText += '</div>';
		
		document.getElementById("admin_middle").innerHTML = InsertText;	
		
		if (AdminNewVolunteering == false)
		{		
			document.getElementById("admin_volunteering_form_name").value = volvalue
			document.getElementById("admin_volunteering_form_job").value = voljob
			document.getElementById("admin_volunteering_form_item").value = volitem
			document.getElementById("admin_volunteering_form_discord_webhook").value = volwebhook
			document.getElementById("admin_volunteering_form_discord_ping").value = volping
			document.getElementById("admin_volunteering_form_item").disabled = true;
		}
		
		$("#admin_volunteering_form_save").click(function (e) {
			if (document.getElementById("admin_volunteering_form_name").value != "" && document.getElementById("admin_volunteering_form_item").value != "" && document.getElementById("admin_volunteering_form_job").value != "")
			{				
				$.post("https://emergencydispatch/admin_volunteering_save", JSON.stringify({
					new: AdminNewVolunteering,
					job: document.getElementById("admin_volunteering_form_job").value,
					value: document.getElementById("admin_volunteering_form_name").value,
					item: document.getElementById("admin_volunteering_form_item").value,
					discord_webhook: document.getElementById("admin_volunteering_form_discord_webhook").value,
					discord_ping: document.getElementById("admin_volunteering_form_discord_ping").value
				}));
			}
		})
	}	
	
	function AdminDepartmentForm(jobs, department, jobname, vehicles, coords, radius, announcements)
	{
		var InsertText = '<center><div style="width: 100%; height: 5px"></div>';
		
		if (AdminNewDepartment == true) { InsertText += '<h2>Wache erstellen</h2>'; }
		else { InsertText += '<h2>Wache bearbeiten</h2>'; }
		
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Name der Wache:</label>';
			InsertText += '<input class="dispatch_textbox" type="text" style="width:100%" id="admin_departments_form_name" />';
		InsertText += '</div>';
		
		InsertText += '<div style="float:right;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">zugehöriger Job:</label>';
			InsertText += '<select class="dispatch_textbox" style="width:100%" id = "admin_departments_form_job">';
				for (var i = 0; i < jobs.length; i ++)		
				{
					InsertText += '<option value="' + jobs[i].job + '">' + jobs[i].value + '</option>';
				}
			InsertText += '</select>';
		InsertText += '</div>';
				
		InsertText += '<div style="float:left;width:100%;margin-bottom:10px;font-size:14px;font-family:Arial;color:white"></div>';
		
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Wachgong:</label><br />';
			InsertText += 'x: <input class="dispatch_textbox" type="number" style="width:90%" id="admin_departments_form_coords_x" /><br />';
			InsertText += 'y: <input class="dispatch_textbox" type="number" style="width:90%" id="admin_departments_form_coords_y" /><br />';
			InsertText += 'z: <input class="dispatch_textbox" type="number" style="width:90%" id="admin_departments_form_coords_z" /><br /><br />';
			InsertText += '<i id="admin_departments_form_standort" class="fa-solid fa-location-dot" style="font-size:20px;background:#333;padding:7px 7px;border-radius:5px;cursor:pointer"></i>';
		InsertText += '</div>';
		
		InsertText += '<div style="float:right;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Wachgong Radius:</label>';
			InsertText += '<input class="dispatch_textbox" type="number" style="width:100%" id="admin_departments_form_radius" />';
		InsertText += '</div>';
		
		InsertText += '<div style="float:left;width:90%;margin-left:5%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">vordefinierte Wachdurchsagen:</label>';
			InsertText += '<textarea class="dispatch_textbox" style="width:100%" rows=5 id="admin_departments_form_announcements"></textarea><br />';
			InsertText += '<label style="font-size:14px">Jede Durchsage auf eine Zeile!</label>';
		InsertText += '</div>';
		
		InsertText += '<div  style="float:left;width:100%;margin-bottom:10px;font-size:16px;font-family:Arial;color:white">';
			if (AdminNewDepartment == true) { InsertText += '<button id="admin_departments_form_save" style="border: thin solid white;border-radius: 5px; color:white; width:90%;height:30px;background:darkgreen;cursor:pointer;"><i class="fa-solid fa-floppy-disk"></i> Wache erstellen</div>'; }
			else { InsertText += '<button id="admin_departments_form_save" style="border: thin solid white;border-radius: 5px; color:white; width:90%;height:30px;background:darkgreen;cursor:pointer;"><i class="fa-solid fa-floppy-disk"></i> Wache bearbeiten</div>'; }
		InsertText += '</div>';
		
		document.getElementById("admin_middle").innerHTML = InsertText;		
		
		if (AdminNewDepartment == false)
		{		
			document.getElementById("admin_departments_form_name").value = department
			document.getElementById("admin_departments_form_job").value = jobname
			document.getElementById("admin_departments_form_job").disabled = true;
			document.getElementById("admin_departments_form_radius").value = radius
			
			if (announcements != "" && announcements != null)
			{
				announcements = JSON.parse(announcements);
				for (var i = 0; i < announcements.length; i ++)
				{
					if (document.getElementById("admin_departments_form_announcements").value == "")
					{ document.getElementById("admin_departments_form_announcements").value = announcements[i]; }
					else
					{ document.getElementById("admin_departments_form_announcements").value = document.getElementById("admin_departments_form_announcements").value + "\n" + announcements[i]; }
				}
			}
			
			if (coords != null)
			{
				coords = JSON.parse(coords);
				document.getElementById("admin_departments_form_coords_x").value = coords.x
				document.getElementById("admin_departments_form_coords_y").value = coords.y
				document.getElementById("admin_departments_form_coords_z").value = coords.z
			}
		}
		
		$("#admin_departments_form_standort").click(function (e) {
			e.preventDefault();
			$.post("https://emergencydispatch/admin_departments_form_standort", JSON.stringify({
				
			}));
			
			return;
		})
		
		$("#admin_departments_form_save").click(function (e) {
			if (document.getElementById("admin_departments_form_name").value != "" && document.getElementById("admin_departments_form_job").value != "")
			{				
				var coords = null;
				var announcements = [];
				if (document.getElementById("admin_departments_form_announcements").value != "")
				{
					var str = document.getElementById("admin_departments_form_announcements").value.replace(/(?:\r|\n|\r\n)/g, '|');					
					str = str.split("|");
					
					for (var i = 0; i < str.length; i ++)
					{
						if (str[i] != "")
						{
							announcements.push(str[i])
						}
					}
				}
				if (document.getElementById("admin_departments_form_radius").value == null || document.getElementById("admin_departments_form_radius").value == "")
				{
					document.getElementById("admin_departments_form_radius").value = 30
				}
				
				if (document.getElementById("admin_departments_form_coords_x").value != null && document.getElementById("admin_departments_form_coords_x").value != "" &&
				document.getElementById("admin_departments_form_coords_y").value != null && document.getElementById("admin_departments_form_coords_y").value != "" &&
				document.getElementById("admin_departments_form_coords_z").value != null && document.getElementById("admin_departments_form_coords_z").value != "" &&
				document.getElementById("admin_departments_form_radius").value != null && document.getElementById("admin_departments_form_radius").value != "")
				{
					coords = {x: parseFloat(document.getElementById("admin_departments_form_coords_x").value), y: parseFloat(document.getElementById("admin_departments_form_coords_y").value), z: parseFloat(document.getElementById("admin_departments_form_coords_z").value)}
				}
				
				$.post("https://emergencydispatch/admin_departments_save", JSON.stringify({
					new: AdminNewDepartment,
					job: document.getElementById("admin_departments_form_job").value,
					department: document.getElementById("admin_departments_form_name").value,
					coords: coords,
					radius: parseFloat(document.getElementById("admin_departments_form_radius").value),
					announcements: announcements,
					old: department
				}));
			}
		})
	}
	
	function AdminVoiceChannelForm(jobs, voiceid, voicename, secjobs, standard)
	{
		var InsertText = '<center><div style="width: 100%; height: 5px"></div>';
		
		if (AdminNewChannel == true) { InsertText += '<h2>Funkkanal erstellen</h2>'; }
		else { InsertText += '<h2>Funkkanal bearbeiten</h2>'; }
		
		InsertText += '<div style="float:left;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Nummer (1000 - 9999):</label>';
			InsertText += '<input class="dispatch_textbox" type="number" style="width:90%" id="admin_voice_channel_form_number" value="1000" min="1000" max="9999" />';
		InsertText += '</div>';
		
		InsertText += '<div style="float:right;width:45%;margin-bottom:20px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">angezeigter Name:</label>';
			InsertText += '<input class="dispatch_textbox" type="text" style="width:90%" id="admin_voice_channel_form_name" />';		
		InsertText += '</div>';
		
		InsertText += '<div  style="float:left;width:100%;margin-bottom:10px;font-size:14px;font-family:Arial;color:white"><label style="font-size:20px">Berechtigte Jobs:</label><br /><br />';
			InsertText += '<div style="float:left;width:25%;height:60px;font-size:18px;font-family:Arial;color:white">Berechtigt?</div>';
			InsertText += '<div style="float:left;width:25%;height:60px;font-size:18px;font-family:Arial;color:white">Standard Kanal?</div>';
			InsertText += '<div style="float:left;width:50%;height:60px;font-size:18px;font-family:Arial;color:white">Name des Jobs</div>';
		
			for(var i = 0; i < jobs.length; i++)
			{
				InsertText += '<div style="float:left;width:25%;height:40px;font-size:14px;font-family:Arial;color:white"><label class="switch"><input id="admin_voice_channel_job_success_' + jobs[i].job + '" type="checkbox"><span class="slider round"></span></label></div>';
				InsertText += '<div style="float:left;width:25%;height:40px;font-size:14px;font-family:Arial;color:white"><label class="switch"><input id="admin_voice_channel_job_standard_' + jobs[i].job + '" type="checkbox"><span class="slider round"></span></label></div>';
				InsertText += '<div style="float:left;width:50%;height:40px;font-size:16px;font-family:Arial;color:white">' + jobs[i].value + '</div>';
			}
		InsertText += '</div>';
		
		InsertText += '<div  style="border: thin solid white;border-radius: 5px; float:left;width:100%;margin-bottom:10px;font-size:14px;font-family:Arial;color:white"><u>Info:</u><br />';
			InsertText += 'Wenn kein Job berechtigt ist, ist der Kanal für alle Jobs freigegeben.<br />';
			InsertText += 'Der Job, dessen Standard Kanal es ist, ist IMMER berechtigt.<br />';
		InsertText += '</div>';
		
		InsertText += '<div  style="float:left;width:100%;margin-bottom:10px;font-size:16px;font-family:Arial;color:white">';
			if (AdminNewChannel == true) { InsertText += '<button id="admin_voice_channel_save" style="border: thin solid white;border-radius: 5px; color:white; width:90%;height:30px;background:darkgreen;cursor:pointer;"><i class="fa-solid fa-floppy-disk"></i> Funkkanal erstellen</div>'; }
			else { InsertText += '<button id="admin_voice_channel_save" style="border: thin solid white;border-radius: 5px; color:white; width:90%;height:30px;background:darkgreen;cursor:pointer;"><i class="fa-solid fa-floppy-disk"></i> Funkkanal bearbeiten</div>'; }
			
		InsertText += '</div>';
		
		document.getElementById("admin_middle").innerHTML = InsertText;		
		
		if (AdminNewChannel == false)
		{		
			document.getElementById("admin_voice_channel_form_number").value = voiceid
			document.getElementById("admin_voice_channel_form_name").value = voicename
			document.getElementById("admin_voice_channel_form_number").readOnly = true;
			
			if (standard != "")
			{
				var standardjob = standard.split(",")
				
				for (var s = 0; s < standardjob.length; s++)
				{
					document.getElementById("admin_voice_channel_job_standard_" + standardjob[s]).checked = true
				}
			}
			if (secjobs.length > 0)
			{
				for(var i = 0; i < secjobs.length; i++)
				{
					document.getElementById("admin_voice_channel_job_success_" + secjobs[i]).checked = true
				}
			}
		}
				
		$("#admin_voice_channel_save").click(function (e) {
			if (document.getElementById("admin_voice_channel_form_name").value != "" && document.getElementById("admin_voice_channel_form_number").value != "")
			{
				var SuccessedJobs = "";
				var StandardJob = "";
				
				for(var i = 0; i < jobs.length; i++)
				{
					if (document.getElementById("admin_voice_channel_job_standard_" + jobs[i].job).checked == true)
					{
						if (StandardJob != "") { StandardJob = StandardJob + "," + jobs[i].job }
						else { StandardJob = jobs[i].job }
					}
					if (document.getElementById("admin_voice_channel_job_success_" + jobs[i].job).checked == true)
					{
						if (SuccessedJobs != "") { SuccessedJobs = SuccessedJobs + "," + jobs[i].job }
						else { SuccessedJobs = jobs[i].job }
					}
				}
				
				if (SuccessedJobs != "" && StandardJob != "")
				{
					if (!SuccessedJobs.includes(StandardJob))
					{
						SuccessedJobs = SuccessedJobs + "," + StandardJob;
					}
				}
				
				$.post("https://emergencydispatch/admin_voice_channel_save", JSON.stringify({
					new: AdminNewChannel,
					voiceid: document.getElementById("admin_voice_channel_form_number").value,
					voicename: document.getElementById("admin_voice_channel_form_name").value,
					job: StandardJob,
					onlyforjob: SuccessedJobs
				}));
			}
		})
	}
	
	function AdminPagerConfigList(pagerlist, notification)
	{
		AdminNewPager = false;
		var cannew = false
		var canedit = false;
		var candelete = false;
		
		for(var r = 0; r < AdminRechte.length; r++)
		{
			if (AdminRechte[r] == "*")
			{
				cannew = true;
				canedit = true;
				candelete = true;
			}
			
			if (AdminRechte[r] == "admin_pager_configurator_new")
			{
				cannew = true;				
			}
			
			if (AdminRechte[r] == "admin_pager_configurator_edit")
			{
				canedit = true;				
			}
			
			if (AdminRechte[r] == "admin_pager_configurator_delete")
			{
				candelete = true;				
			}
		}
		
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Melder Konfigurator</h2>';
		
		if (notification != "")
		{
			if (NotificationTimer != null)
			{ clearTimeout(NotificationTimer); NotificationTimer = null; }
			else
			{
				document.getElementById("admin_notification").style.display = "";
				document.getElementById("admin_notification").style.animation = "fadein 1s";						
			}
						
			document.getElementById("admin_notification").style.background = "darkgreen";
			document.getElementById("admin_notification").innerHTML = notification;
						
			NotificationTimer = setTimeout(HideNotification, 4500);
		}
		
		if (cannew == true)
		{
			InsertText += '<div style="width:100%;text-align:right"><i id = "admin_pager_configurator_new" class="fa-solid fa-plus" style="cursor:pointer;font-size:36px;padding:10px 10px;background:limegreen;color:white;border-radius:5px"></i></div><br />';
		}		
		
		if (pagerlist.length > 0)
		{
			InsertText += '<table id="tabelle"><tr><th>Meldername</th><th>Bild</th><th>Aktionen</th></tr>';
			for(var i = 0; i < pagerlist.length; i++)
			{
				var Aktionen = '';
				
				if (pagerlist[i].standard == 0)
				{
					if (canedit == true)
					{
						Aktionen += '<i id="admin_pager_configurator_edit_' + i + '" class="fa-solid fa-pen" style="cursor:pointer;font-size:24px;color:white;background:#1154A2;border-radius:5px;padding:7px 7px;margin-right:20px"></i>'
					}
					if (candelete == true)
					{
						Aktionen += '<i id="admin_pager_configurator_delete_question_' + i + '" class="fa-solid fa-trash" style="cursor:pointer;font-size:24px;color:white;background:indianred;border-radius:5px;padding:7px 7px;"></i>'
					}
				}
				
				InsertText += '<tr><td>' + pagerlist[i].name + '</td><td><img src="img/pager/' + pagerlist[i].config.picture + '.png" style="height:100px" /></td><td style="white-space: nowrap;">' + Aktionen + '</td></tr>';		
			}
			InsertText += '</table>';
		}
		InsertText += '</center>';
		
		document.getElementById("admin_middle").innerHTML = InsertText;
		
		if (pagerlist.length > 0)
		{
			for(var i = 0; i < pagerlist.length; i++)
			{			
				if (pagerlist[i].standard == 0)
				{
					$("#admin_pager_configurator_edit_" + i).click(function (e)
					{				
						e.preventDefault(); // Prevent form from submitting
						$.post("https://emergencydispatch/admin_pager_get_pager_files", JSON.stringify({
							id: e.target.id.replace("admin_pager_configurator_edit_", ""),
							load: "yes",
						}));
						return
					})
					$("#admin_pager_configurator_delete_question_" + i).click(function (e)
					{				
						e.preventDefault(); // Prevent form from submitting
						$.post("https://emergencydispatch/admin_pager_delete_question", JSON.stringify({
							id: e.target.id.replace("admin_pager_configurator_delete_question_", "")
						}));
						return
					})
				}
			}
		}
		
		$("#admin_pager_configurator_new").click(function (e) {
			AdminNewPager = true;			
			$.post("https://emergencydispatch/admin_pager_get_pager_files", JSON.stringify({
				load: "no",
				id: 0
			}));
			
			e.preventDefault(); // Prevent form from submitting
			return
		})
	}
	
	function AdminPagerLoadConfig(dmename, config)
	{
		document.getElementById("admin_pager_configurator_melder_name").readOnly = true;
		document.getElementById("admin_pager_configurator_melder_name").value = dmename;
		
		document.querySelector("#admin_pager_configurator_picture_change").value = config.picture;
		document.querySelector("#admin_pager_configurator_sound_alarm").value = config.soundalarm;
		document.querySelector("#admin_pager_configurator_sound_message").value = config.soundmessage;
		
		document.getElementById("admin_pager_configurator_text_width_change").value = config.textwidth;
		document.getElementById("admin_pager_configurator_text_height_change").value = config.textheight;
		document.getElementById("admin_pager_configurator_text_top_change").value = config.texttop;
		document.getElementById("admin_pager_configurator_text_left_change").value = config.textleft;
		document.getElementById("admin_pager_configurator_text_radius_change").value = config.textradius;
		
		if (config.textbackgroundalarm != "transparent") { document.getElementById("admin_pager_configurator_text_bg_alarm_change").value = config.textbackgroundalarm; }
		else { document.getElementById("admin_pager_configurator_text_bg_alarm_change").value = "#000000"; }
		
		if (config.textbackgroundnormal != "transparent") { document.getElementById("admin_pager_configurator_text_bg_normal_change").value = config.textbackgroundnormal; }
		else { document.getElementById("admin_pager_configurator_text_bg_normal_change").value = "#000000"; }
		
		document.getElementById("admin_pager_configurator_off_width_change").value = config.offwidth;
		document.getElementById("admin_pager_configurator_off_height_change").value = config.offheight;
		document.getElementById("admin_pager_configurator_off_top_change").value = config.offtop;
		document.getElementById("admin_pager_configurator_off_left_change").value = config.offleft;
		document.getElementById("admin_pager_configurator_off_radius_change").value = config.offradius;
		
		document.getElementById("admin_pager_configurator_bestaetigen_width_change").value = config.bestaetigenwidth;
		document.getElementById("admin_pager_configurator_bestaetigen_height_change").value = config.bestaetigenheight;
		document.getElementById("admin_pager_configurator_bestaetigen_top_change").value = config.bestaetigentop;
		document.getElementById("admin_pager_configurator_bestaetigen_left_change").value = config.bestaetigenleft;
		document.getElementById("admin_pager_configurator_bestaetigen_radius_change").value = config.bestaetigenradius;
		
		document.getElementById("admin_pager_configurator_mute_width_change").value = config.mutewidth;
		document.getElementById("admin_pager_configurator_mute_height_change").value = config.muteheight;
		document.getElementById("admin_pager_configurator_mute_top_change").value = config.mutetop;
		document.getElementById("admin_pager_configurator_mute_left_change").value = config.muteleft;
		document.getElementById("admin_pager_configurator_mute_radius_change").value = config.muteradius;
		
		document.getElementById("admin_pager_configurator_hide_width_change").value = config.hidewidth;
		document.getElementById("admin_pager_configurator_hide_height_change").value = config.hideheight;
		document.getElementById("admin_pager_configurator_hide_top_change").value = config.hidetop;
		document.getElementById("admin_pager_configurator_hide_left_change").value = config.hideleft;
		document.getElementById("admin_pager_configurator_hide_radius_change").value = config.hideradius;
		
		AdminPagerConfiguratorNewRefresh();
	}
	
	function AdminPagerDeleteQuestion(name, id)
	{
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Melder Konfigurator</h2>';
		
		InsertText += '<div style="width: 100%;text-align:center;font-size:20px;font-family:Arial;color:white">'
		InsertText += 'Melder löschen?<br />' + name + '</div>';
		InsertText += '<br /><br />';
		InsertText += '<div style="float:left;width: 40%;text-align:left;font-size:16px;font-family:Arial;color:white"><button id="admin_pager_delete_' + id + '" type="submit" style="color:white;cursor:pointer;width:100%;height:30px;background:darkgreen;border:thin solid white;border-radius:5px;">ja</button></div>';
		InsertText += '<div style="float:right;width: 40%;text-align:right;font-size:16px;font-family:Arial;color:white"><button id="admin_pager_delete_back_' + id + '" type="submit" style="color:white;cursor:pointer;width:100%;height:30px;background:darkred;border:thin solid white;border-radius:5px;">nein</button></div>';
		InsertText += '</center>';
		document.getElementById("admin_middle").innerHTML = InsertText;		
		
		$("#admin_pager_delete_" + id).click(function (e)
		{			
			$.post("https://emergencydispatch/admin_pager_delete", JSON.stringify({
				id: e.target.id.replace("admin_pager_delete_", "")
			}));
			e.preventDefault(); // Prevent form from submitting
			return
		})		
		
		$("#admin_pager_delete_back_" + id).click(function (e)
		{			
			$.post("https://emergencydispatch/admin_pager_configurator", JSON.stringify({
				
			}));
			e.preventDefault(); // Prevent form from submitting
			return
		})
	}
	
	function AdminLogDeleteQuestion()
	{
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Übersicht Logs</h2>';
		
		InsertText += '<div style="width: 100%;text-align:center;font-size:20px;font-family:Arial;color:white">'
		InsertText += 'Logs löschen?</div>';
		InsertText += '<br /><br />';
		InsertText += '<div style="float:left;width: 40%;text-align:left;font-size:16px;font-family:Arial;color:white"><button id="admin_log_delete" type="submit" style="color:white;cursor:pointer;width:100%;height:30px;background:darkgreen;border:thin solid white;border-radius:5px;">ja</button></div>';
		InsertText += '<div style="float:right;width: 40%;text-align:right;font-size:16px;font-family:Arial;color:white"><button id="admin_log_delete_back" type="submit" style="color:white;cursor:pointer;width:100%;height:30px;background:darkred;border:thin solid white;border-radius:5px;">nein</button></div>';
		InsertText += '</center>';
		document.getElementById("admin_middle").innerHTML = InsertText;		
		
		$("#admin_log_delete").click(function (e)
		{			
			$.post("https://emergencydispatch/admin_log_delete", JSON.stringify({
			
			}));
			e.preventDefault(); // Prevent form from submitting
			return
		})		
		
		$("#admin_log_delete_back").click(function (e)
		{			
			$.post("https://emergencydispatch/admin_overview_logs_load", JSON.stringify({
			
			}));
			e.preventDefault(); // Prevent form from submitting
			return
		})
	}
	
	function AdminVoiceDeleteQuestion(voiceid, voicename)
	{
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Funkkanal löschen</h2>';
		
		InsertText += '<div style="width: 100%;text-align:center;font-size:20px;font-family:Arial;color:white">'
		InsertText += 'Funkkanal löschen?<br />Nummer: ' + voiceid + ', Name: ' + voicename + '</div>';
		InsertText += '<br /><br />';
		InsertText += '<div style="float:left;width: 40%;text-align:left;font-size:16px;font-family:Arial;color:white"><button id="admin_voice_delete_' + voiceid + '" type="submit" style="color:white;cursor:pointer;width:100%;height:30px;background:darkgreen;border:thin solid white;border-radius:5px;">ja</button></div>';
		InsertText += '<div style="float:right;width: 40%;text-align:right;font-size:16px;font-family:Arial;color:white"><button id="admin_voice_delete_back" type="submit" style="color:white;cursor:pointer;width:100%;height:30px;background:darkred;border:thin solid white;border-radius:5px;">nein</button></div>';
		InsertText += '</center>';
		document.getElementById("admin_middle").innerHTML = InsertText;		
		
		$("#admin_voice_delete_" + voiceid).click(function (e)
		{			
			$.post("https://emergencydispatch/admin_voice_delete", JSON.stringify({
				id: e.target.id.replace("admin_voice_delete_", "")
			}));
			e.preventDefault(); // Prevent form from submitting
			return
		})		
		
		$("#admin_voice_delete_back").click(function (e)
		{			
			$.post("https://emergencydispatch/admin_overview_voice_load", JSON.stringify({
				
			}));
			e.preventDefault(); // Prevent form from submitting
			return
		})
	}
		
	function AdminVehicleDeleteQuestion(id, vehicle, job)
	{
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Fahrzeug löschen</h2>';
		
		InsertText += '<div style="width: 100%;text-align:center;font-size:20px;font-family:Arial;color:white">'
		InsertText += 'Fahrzeug löschen?<br />Funkrufname: ' + vehicle + '<br />Job: ' + job + '</div>';
		InsertText += '<br /><br />';
		InsertText += '<div style="float:left;width: 40%;text-align:left;font-size:16px;font-family:Arial;color:white"><button id="admin_vehicle_delete_' + id + '" type="submit" style="color:white;cursor:pointer;width:100%;height:30px;background:darkgreen;border:thin solid white;border-radius:5px;">ja</button></div>';
		InsertText += '<div style="float:right;width: 40%;text-align:right;font-size:16px;font-family:Arial;color:white"><button id="admin_vehicle_delete_back" type="submit" style="color:white;cursor:pointer;width:100%;height:30px;background:darkred;border:thin solid white;border-radius:5px;">nein</button></div>';
		InsertText += '</center>';
		document.getElementById("admin_middle").innerHTML = InsertText;		
		
		$("#admin_vehicle_delete_" + id).click(function (e)
		{			
			$.post("https://emergencydispatch/admin_vehicle_delete", JSON.stringify({
				id: e.target.id.replace("admin_vehicle_delete_", "")
			}));
			e.preventDefault(); // Prevent form from submitting
			return
		})		
		
		$("#admin_vehicle_delete_back").click(function (e)
		{			
			$.post("https://emergencydispatch/admin_overview_vehicles_load", JSON.stringify({
				
			}));
			e.preventDefault(); // Prevent form from submitting
			return
		})
	}
	
	function AdminVolunteeringDeleteQuestion(id, value, job)
	{
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Ehrenamt löschen</h2>';
		
		InsertText += '<div style="width: 100%;text-align:center;font-size:20px;font-family:Arial;color:white">'
		InsertText += 'Ehrenamt löschen?<br />Melder: ' + value + ', Job: ' + job + '</div>';
		InsertText += '<br /><br />';
		InsertText += '<div style="float:left;width: 40%;text-align:left;font-size:16px;font-family:Arial;color:white"><button id="admin_volunteering_delete_' + id + '" type="submit" style="color:white;cursor:pointer;width:100%;height:30px;background:darkgreen;border:thin solid white;border-radius:5px;">ja</button></div>';
		InsertText += '<div style="float:right;width: 40%;text-align:right;font-size:16px;font-family:Arial;color:white"><button id="admin_volunteering_delete_back" type="submit" style="color:white;cursor:pointer;width:100%;height:30px;background:darkred;border:thin solid white;border-radius:5px;">nein</button></div>';
		InsertText += '</center>';
		document.getElementById("admin_middle").innerHTML = InsertText;		
		
		$("#admin_volunteering_delete_" + id).click(function (e)
		{			
			$.post("https://emergencydispatch/admin_volunteering_delete", JSON.stringify({
				id: e.target.id.replace("admin_volunteering_delete_", "")
			}));
			e.preventDefault(); // Prevent form from submitting
			return
		})		
		
		$("#admin_volunteering_delete_back").click(function (e)
		{			
			$.post("https://emergencydispatch/admin_overview_volunteering_load", JSON.stringify({
				
			}));
			e.preventDefault(); // Prevent form from submitting
			return
		})
	}
	
	function AdminAlarmcodeDeleteQuestion(id, code, job)
	{
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Stichwort löschen</h2>';
		
		InsertText += '<div style="width: 100%;text-align:center;font-size:20px;font-family:Arial;color:white">'
		InsertText += 'Stichwort löschen?<br />Stichwort: ' + code + ', Job: ' + job + '</div>';
		InsertText += '<br /><br />';
		InsertText += '<div style="float:left;width: 40%;text-align:left;font-size:16px;font-family:Arial;color:white"><button id="admin_alarmcode_delete_' + id + '" type="submit" style="color:white;cursor:pointer;width:100%;height:30px;background:darkgreen;border:thin solid white;border-radius:5px;">ja</button></div>';
		InsertText += '<div style="float:right;width: 40%;text-align:right;font-size:16px;font-family:Arial;color:white"><button id="admin_alarmcode_delete_back" type="submit" style="color:white;cursor:pointer;width:100%;height:30px;background:darkred;border:thin solid white;border-radius:5px;">nein</button></div>';
		InsertText += '</center>';
		document.getElementById("admin_middle").innerHTML = InsertText;		
		
		$("#admin_alarmcode_delete_" + id).click(function (e)
		{			
			$.post("https://emergencydispatch/admin_alarmcode_delete", JSON.stringify({
				id: e.target.id.replace("admin_alarmcode_delete_", "")
			}));
			e.preventDefault(); // Prevent form from submitting
			return
		})		
		
		$("#admin_alarmcode_delete_back").click(function (e)
		{			
			$.post("https://emergencydispatch/admin_overview_alarmcodes_load", JSON.stringify({
				
			}));
			e.preventDefault(); // Prevent form from submitting
			return
		})
	}
	
	function AdminJobDeleteQuestion(id, value, job)
	{
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Job löschen</h2>';
		
		InsertText += '<div style="width: 100%;text-align:center;font-size:20px;font-family:Arial;color:white">'
		InsertText += 'Job löschen?<br />Job: ' + value + ' (' + job + ')</div>';
		InsertText += '<br /><br />';
		InsertText += '<div style="border: thin solid white;border-radius: 10px;width: 100%;text-align:center;font-size:20px;font-family:Arial;color:white">'
		InsertText += 'Mit Löschen des Jobs werden ALLE zum Job gehörigen Wachen, Fahrzeuge, Stichworte, Funkkanäle etc. entfernt!';
		InsertText += '</div>'
		InsertText += '<br /><br />';
		InsertText += '<div style="float:left;width: 40%;text-align:left;font-size:16px;font-family:Arial;color:white"><button id="admin_job_delete_' + id + '" type="submit" style="color:white;cursor:pointer;width:100%;height:30px;background:darkgreen;border:thin solid white;border-radius:5px;">ja</button></div>';
		InsertText += '<div style="float:right;width: 40%;text-align:right;font-size:16px;font-family:Arial;color:white"><button id="admin_job_delete_back" type="submit" style="color:white;cursor:pointer;width:100%;height:30px;background:darkred;border:thin solid white;border-radius:5px;">nein</button></div>';
		InsertText += '</center>';
		document.getElementById("admin_middle").innerHTML = InsertText;		
		
		$("#admin_job_delete_" + id).click(function (e)
		{			
			$.post("https://emergencydispatch/admin_job_delete", JSON.stringify({
				id: e.target.id.replace("admin_job_delete_", "")
			}));
			e.preventDefault(); // Prevent form from submitting
			return
		})		
		
		$("#admin_job_delete_back").click(function (e)
		{			
			$.post("https://emergencydispatch/admin_overview_jobs_load", JSON.stringify({
				
			}));
			e.preventDefault(); // Prevent form from submitting
			return
		})
	}
	
	function AdminDepartmentDeleteQuestion(id, dep, vehcount, job, joblist, departments)
	{
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Wache löschen</h2>';
		
		var jobname = ""
		
		for (var i = 0; i < joblist.length; i++)
		{
			if (joblist[i].job == job)
			{
				jobname = joblist[i].value
			}
		}
		
		InsertText += '<div style="width: 100%;text-align:center;font-size:20px;font-family:Arial;color:white">'
		InsertText += 'Wache löschen?<br />Name: ' + dep + ', Job: ' + jobname + ', Fahrzeuge: ' + vehcount + '</div>';
		InsertText += '<br /><br />';
		
		InsertText += '<div id="admin_departments_delete_veh_question" style="width: 100%;text-align:center;font-size:16px;font-family:Arial;color:white">'
			InsertText += 'Was soll mit den Fahrzeugen passieren?';
			InsertText += '<select style="width:90%" id = "admin_departments_delete_veh_select" name = "admin_departments_delete_veh_select">';
				InsertText += '<option value="delete">löschen</option>';
				for (var i = 0; i < departments.length; i ++)		
				{
					if (departments[i].job == job && departments[i].department != dep)
					{
						InsertText += '<option value="' + departments[i].department + '">Übertragen an: ' + departments[i].department + '</option>';
					}
				}
			InsertText += '</select>';
			InsertText += '<br /><br />';
		InsertText += '</div>';
		
		InsertText += '<div style="float:left;width: 40%;text-align:left;font-size:16px;font-family:Arial;color:white"><button id="admin_departments_delete_' + id + '" type="submit" style="color:white;cursor:pointer;width:100%;height:30px;background:darkgreen;border:thin solid white;border-radius:5px;">ja</button></div>';
		InsertText += '<div style="float:right;width: 40%;text-align:right;font-size:16px;font-family:Arial;color:white"><button id="admin_departments_delete_back" type="submit" style="color:white;cursor:pointer;width:100%;height:30px;background:darkred;border:thin solid white;border-radius:5px;">nein</button></div>';
		InsertText += '</center>';
		document.getElementById("admin_middle").innerHTML = InsertText;		
		
		if (vehcount == 0)
		{
			document.getElementById("admin_departments_delete_veh_question").style.display = "none";
		}
		
		$("#admin_departments_delete_" + id).click(function (e)
		{			
			$.post("https://emergencydispatch/admin_departments_delete", JSON.stringify({
				id: e.target.id.replace("admin_departments_delete_", ""),
				vehcount: vehcount,
				veh: document.getElementById("admin_departments_delete_veh_select").value
			}));
			e.preventDefault(); // Prevent form from submitting
			return
		})		
		
		$("#admin_departments_delete_back").click(function (e)
		{			
			$.post("https://emergencydispatch/admin_overview_departments_load", JSON.stringify({
				
			}));
			e.preventDefault(); // Prevent form from submitting
			return
		})		
	}
	
	function AdminVehicleTypeDeleteQuestion(id, vehtype, job, jobs)
	{
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Fahrzeugtyp löschen</h2>';
				
		InsertText += '<div style="width: 100%;text-align:center;font-size:20px;font-family:Arial;color:white">'
		InsertText += 'Fahrzeugtyp löschen?<br />Typ: ' + vehtype + ', Job: ' + job + '</div>';
		InsertText += '<br /><br />';
		InsertText += '<div style="border: thin solid white; border-radius: 5px; width: 100%;text-align:center;font-size:20px;font-family:Arial;color:white">';
			InsertText += 'Stichworte und Fahrzeuge müssen manuell angepasst werden!';
		InsertText += '</div>';		
		InsertText += '<br /><br />';
				
		InsertText += '<div style="float:left;width: 40%;text-align:left;font-size:16px;font-family:Arial;color:white"><button id="admin_vehicletype_delete_' + id + '" type="submit" style="color:white;cursor:pointer;width:100%;height:30px;background:darkgreen;border:thin solid white;border-radius:5px;">ja</button></div>';
		InsertText += '<div style="float:right;width: 40%;text-align:right;font-size:16px;font-family:Arial;color:white"><button id="admin_vehicletype_delete_back" type="submit" style="color:white;cursor:pointer;width:100%;height:30px;background:darkred;border:thin solid white;border-radius:5px;">nein</button></div>';
		InsertText += '</center>';
		document.getElementById("admin_middle").innerHTML = InsertText;		
		
		$("#admin_vehicletype_delete_" + id).click(function (e)
		{			
			$.post("https://emergencydispatch/admin_vehicletype_delete", JSON.stringify({
				id: e.target.id.replace("admin_vehicletype_delete_", ""),
			}));
			e.preventDefault(); // Prevent form from submitting
			return
		})		
		
		$("#admin_vehicletype_delete_back").click(function (e)
		{			
			AdminVehicleTypeList(jobs, "");
			
			e.preventDefault(); // Prevent form from submitting
			return
		})		
	}
	
	function AdminPagerConfiguratorNew(pics, audio)
	{		
		var InsertText = '<center><div style="width: 100%; height: 5px"></div><h2>Melder konfigurieren</h2>';
		
		InsertText += '<div style="width:100%;">';
				InsertText += '<div id="admin_pager_configurator_picture" style="background:url(img/pager/dme.png);position:relative;width:286px;height:400px;border: thin solid white;">';
					InsertText += '<div id="admin_pager_configurator_text" style="cursor:pointer;position:absolute;top:74px;left:54px;width:160px;height:110px;border: thin solid white"></div>';		
					InsertText += '<div id="admin_pager_configurator_bestaetigen" style="cursor:pointer;position:absolute;top:240px;left:69px;width:61px;height:61px;background:green;border-radius:50%"></div>';		
					InsertText += '<div id="admin_pager_configurator_hide" style="cursor:pointer;position:absolute;top:327px;left:160px;width:29px;height:29px;background:blue;border-radius:50%"></div>';		
					InsertText += '<div id="admin_pager_configurator_off" style="cursor:pointer;position:absolute;top:265px;left:185px;width:29px;height:29px;background:red;border-radius:50%"></div>';		
					InsertText += '<div id="admin_pager_configurator_mute" style="cursor:pointer;position:absolute;top:65px;left:224px;width:29px;height:29px;background:orange;border-radius:50%"></div>';		
				InsertText += '</div>';			
		InsertText += '</div>';
		InsertText += '<hr>';
		InsertText += '<div id="admin_pager_configurator_main" style="width:100%;overflow-y: scroll;text-align:center">';
		
			InsertText += '<div style="float:left;width:45%;text-align:left">';
				InsertText += '<div style="width:80%;border-bottom: thin solid white;">Melder Name:</div>';
				InsertText += '<br />';
				InsertText += '<input type="text" style="width: 90%" id="admin_pager_configurator_melder_name">';
				InsertText += '<br /><br />';
				
				InsertText += '<div style="width:80%;border-bottom: thin solid white;">Melder Bild:</div>';
				InsertText += '<br />';
				InsertText += '<select style="width:90%" id = "admin_pager_configurator_picture_change" name = "admin_pager_configurator_picture_change">';
					for (var i = 0; i < pics.length; i ++)		
					{
						InsertText += '<option>' + pics[i] + '</option>';
					}
				InsertText += '</select>';
				InsertText += '<br /><br />';
						
				InsertText += '<div style="width:80%;border-bottom: thin solid white;">Breite & Höhe:</div>';
				InsertText += '<br />';
				InsertText += '<input type="number" style="width: 45%" value="286" min="10" max="600" id="admin_pager_configurator_picture_width_change" readonly>';
				InsertText += '<input type="number" style="width: 45%" value="400" min="10" max="600" id="admin_pager_configurator_picture_height_change" readonly>';
				
				InsertText += '<br /><br />';
				InsertText += '<div style="width:80%;border-bottom: thin solid white">Sound Alarm: <button id="admin_pager_configurator_sound_alarm_check" style="cursor:pointer;width:20px;height:20px;background:transparent;border:none;color:white"><i class="fa-solid fa-headphones"></i></button></div>';
				InsertText += '<br />';
				InsertText += '<select style="width:90%" id = "admin_pager_configurator_sound_alarm" name = "admin_pager_configurator_sound_alarm">';
					for (var i = 0; i < audio.length; i ++)		
					{
						InsertText += '<option>' + audio[i] + '</option>';
					}
				InsertText += '</select>';
				InsertText += '<br /><br />';
				
				InsertText += '<div style="width:80%;border-bottom: thin solid white;">Sound Nachricht: <button id="admin_pager_configurator_sound_message_check" style="cursor:pointer;width:20px;height:20px;background:transparent;border:none;color:white"><i class="fa-solid fa-headphones"></i></button></div>';
				InsertText += '<br />';
				InsertText += '<select style="width:90%" id = "admin_pager_configurator_sound_message" name = "admin_pager_configurator_sound_message">';
					for (var i = 0; i < audio.length; i ++)		
					{
						InsertText += '<option>' + audio[i] + '</option>';
					}
				InsertText += '</select>';
			InsertText += '</div>';
				
			InsertText += '<div style="float:left;width:45%;text-align:left">';
				InsertText += '<div style="width:90%;border-bottom: thin solid white;"><label style="width:20px;height:20px;background:green;border-radius:50%">&emsp;</label> Button "bestätigen":</div>';
				InsertText += '<br />';
				InsertText += '<div style="width:50%;float:left">Breite:</div><input type="number" style="width: 50%" value="61" min="10" max="600" id="admin_pager_configurator_bestaetigen_width_change"><br />';
				InsertText += '<div style="width:50%;float:left">Höhe:</div><input type="number" style="width: 50%" value="61" min="10" max="600" id="admin_pager_configurator_bestaetigen_height_change"><br />';
				InsertText += '<div style="width:50%;float:left">Position x:</div><input type="number" style="width: 50%" value="69" min="10" max="600" id="admin_pager_configurator_bestaetigen_left_change"><br />';
				InsertText += '<div style="width:50%;float:left">Position y:</div><input type="number" style="width: 50%" value="40" min="10" max="600" id="admin_pager_configurator_bestaetigen_top_change"><br />';
				InsertText += '<div style="width:50%;float:left">Rundung:</div><input type="number" style="width: 50%" value="50" min="0" max="50" id="admin_pager_configurator_bestaetigen_radius_change"><br />';
				
				InsertText += '<br /><br />';
				InsertText += '<div style="width:90%;border-bottom: thin solid white;"><label style="width:20px;height:20px;background:blue;border-radius:50%">&emsp;</label> Button "minimieren":</div>';
				InsertText += '<br />';
				InsertText += '<div style="width:50%;float:left">Breite:</div><input type="number" style="width: 50%" value="29" min="10" max="600" id="admin_pager_configurator_hide_width_change"><br />';
				InsertText += '<div style="width:50%;float:left">Höhe:</div><input type="number" style="width: 50%" value="29" min="10" max="600" id="admin_pager_configurator_hide_height_change"><br />';
				InsertText += '<div style="width:50%;float:left">Position x:</div><input type="number" style="width: 50%" value="160" min="10" max="600" id="admin_pager_configurator_hide_left_change"><br />';
				InsertText += '<div style="width:50%;float:left">Position y:</div><input type="number" style="width: 50%" value="27" min="10" max="600" id="admin_pager_configurator_hide_top_change"><br />';
				InsertText += '<div style="width:50%;float:left">Rundung:</div><input type="number" style="width: 50%" value="50" min="0" max="50" id="admin_pager_configurator_hide_radius_change"><br />';
				
				InsertText += '<br /><br />';
				InsertText += '<div style="width:90%;border-bottom: thin solid white;"><label style="width:20px;height:20px;background:red;border-radius:50%">&emsp;</label> Button "ausschalten":</div>';
				InsertText += '<br />';
				InsertText += '<div style="width:50%;float:left">Breite:</div><input type="number" style="width: 50%" value="29" min="10" max="600" id="admin_pager_configurator_off_width_change"><br />';
				InsertText += '<div style="width:50%;float:left">Höhe:</div><input type="number" style="width: 50%" value="29" min="10" max="600" id="admin_pager_configurator_off_height_change"><br />';
				InsertText += '<div style="width:50%;float:left">Position x:</div><input type="number" style="width: 50%" value="265" min="10" max="600" id="admin_pager_configurator_off_left_change"><br />';
				InsertText += '<div style="width:50%;float:left">Position y:</div><input type="number" style="width: 50%" value="85" min="10" max="600" id="admin_pager_configurator_off_top_change"><br />';
				InsertText += '<div style="width:50%;float:left">Rundung:</div><input type="number" style="width: 50%" value="50" min="0" max="50" id="admin_pager_configurator_off_radius_change"><br />';
				
				InsertText += '<br /><br />';
				InsertText += '<div style="width:90%;border-bottom: thin solid white;"><label style="width:20px;height:20px;background:orange;border-radius:50%">&emsp;</label> Button "stummschalten":</div>';
				InsertText += '<br />';
				InsertText += '<div style="width:50%;float:left">Breite:</div><input type="number" style="width: 50%" value="29" min="10" max="600" id="admin_pager_configurator_mute_width_change"><br />';
				InsertText += '<div style="width:50%;float:left">Höhe:</div><input type="number" style="width: 50%" value="29" min="10" max="600" id="admin_pager_configurator_mute_height_change"><br />';
				InsertText += '<div style="width:50%;float:left">Position x:</div><input type="number" style="width: 50%" value="69" min="10" max="600" id="admin_pager_configurator_mute_left_change"><br />';
				InsertText += '<div style="width:50%;float:left">Position y:</div><input type="number" style="width: 50%" value="40" min="10" max="600" id="admin_pager_configurator_mute_top_change"><br />';
				InsertText += '<div style="width:50%;float:left">Rundung:</div><input type="number" style="width: 50%" value="50" min="0" max="50" id="admin_pager_configurator_mute_radius_change"><br />';
				
				InsertText += '<br /><br />';
				InsertText += '<div style="width:90%;border-bottom: thin solid white;">Textfeld:</div>';
				InsertText += '<br />';
				InsertText += '<div style="width:50%;float:left">Breite:</div><input type="number" style="width: 50%" value="180" min="10" max="600" id="admin_pager_configurator_text_width_change"><br />';
				InsertText += '<div style="width:50%;float:left">Höhe:</div><input type="number" style="width: 50%" value="110" min="10" max="600" id="admin_pager_configurator_text_height_change"><br />';
				InsertText += '<div style="width:50%;float:left">Position x:</div><input type="number" style="width: 50%" value="54" min="10" max="600" id="admin_pager_configurator_text_left_change"><br />';
				InsertText += '<div style="width:50%;float:left">Position y:</div><input type="number" style="width: 50%" value="44" min="10" max="600" id="admin_pager_configurator_text_top_change"><br />';
				InsertText += '<div style="width:50%;float:left">Rundung:</div><input type="number" style="width: 50%" value="0" min="0" max="50" id="admin_pager_configurator_text_radius_change"><br />';
				InsertText += '<div style="width:100%;float:left">Hintergrund normal:</div><input type="color" style="width: 100%" value="#000000" id="admin_pager_configurator_text_bg_normal_change"><br />';
				InsertText += '<div style="width:100%;float:left">Hintergrund Alarm:</div><input type="color" style="width: 100%" value="#FF4500" id="admin_pager_configurator_text_bg_alarm_change"><br />';
				InsertText += '<br /><div style="width:100%;border-radius:5px;float:left;border: thin solid white;text-align:center;font-size:14px;">Farbe schwarz (RBG 0,0,0) = transparent</div>';
			
			InsertText += '</div>';
			
			InsertText += '<br /><br />';
			InsertText += '<div style="float:left;width:100%;text-align:center">';
				InsertText += '<button id="admin_pager_configurator_save" style="cursor:pointer;width:90%;border-radius:5px;background:darkgreen;color:white;font-size:14px;font-family:Arial;height:30px"> Melder speichern</button>';
			InsertText += '</div>';
		InsertText += '</div>';
		document.getElementById("admin_middle").innerHTML = InsertText;	
		
		$("#admin_pager_configurator_sound_message_check").click(function (e) {			
			
			if (document.querySelector("#admin_pager_configurator_sound_message").value != "")
			{
				playAudio("pager/" + document.querySelector("#admin_pager_configurator_sound_message").value, 0.7);
			}
			
			e.preventDefault(); // Prevent form from submitting
			return
		})		
		
		$("#admin_pager_configurator_save").click(function (e) {			
			
			if (document.getElementById("admin_pager_configurator_melder_name").value != "")
			{
				var bg_normal = "transparent";
				var bg_alarm = "transparent";
				
				if (document.getElementById("admin_pager_configurator_text_bg_normal_change").value != "#000000")
				{
					bg_normal = document.getElementById("admin_pager_configurator_text_bg_normal_change").value;
				}
								
				if (document.getElementById("admin_pager_configurator_text_bg_alarm_change").value != "#000000")
				{
					bg_alarm = document.getElementById("admin_pager_configurator_text_bg_alarm_change").value;
				}
								
				$.post("https://emergencydispatch/admin_pager_configurator_save", JSON.stringify({
					new: AdminNewPager,
					name: document.getElementById("admin_pager_configurator_melder_name").value,
					picture: document.querySelector("#admin_pager_configurator_picture_change").value,
					soundalarm: document.querySelector("#admin_pager_configurator_sound_alarm").value,
					soundmessage: document.querySelector("#admin_pager_configurator_sound_message").value,
					
					width: document.getElementById("admin_pager_configurator_picture_width_change").value,
					height: document.getElementById("admin_pager_configurator_picture_height_change").value,
					textwidth: document.getElementById("admin_pager_configurator_text_width_change").value,
					textheight: document.getElementById("admin_pager_configurator_text_height_change").value,
					texttop: document.getElementById("admin_pager_configurator_text_top_change").value,
					textleft: document.getElementById("admin_pager_configurator_text_left_change").value,
					textradius: document.getElementById("admin_pager_configurator_text_radius_change").value,
					textbackgroundnormal: bg_normal,
					textbackgroundalarm: bg_alarm,
					offwidth: document.getElementById("admin_pager_configurator_off_width_change").value,
					offheight: document.getElementById("admin_pager_configurator_off_height_change").value,
					offtop: document.getElementById("admin_pager_configurator_off_top_change").value,
					offleft: document.getElementById("admin_pager_configurator_off_left_change").value,
					offradius: document.getElementById("admin_pager_configurator_off_radius_change").value,
					mutewidth: document.getElementById("admin_pager_configurator_mute_width_change").value,
					muteheight: document.getElementById("admin_pager_configurator_mute_height_change").value,
					mutetop: document.getElementById("admin_pager_configurator_mute_top_change").value,
					muteleft: document.getElementById("admin_pager_configurator_mute_left_change").value,
					muteradius: document.getElementById("admin_pager_configurator_mute_radius_change").value,
					hidewidth: document.getElementById("admin_pager_configurator_hide_width_change").value,
					hideheight: document.getElementById("admin_pager_configurator_hide_height_change").value,
					hidetop: document.getElementById("admin_pager_configurator_hide_top_change").value,
					hideleft: document.getElementById("admin_pager_configurator_hide_left_change").value,
					hideradius: document.getElementById("admin_pager_configurator_hide_radius_change").value,
					bestaetigenwidth: document.getElementById("admin_pager_configurator_bestaetigen_width_change").value,
					bestaetigenheight: document.getElementById("admin_pager_configurator_bestaetigen_height_change").value,
					bestaetigentop: document.getElementById("admin_pager_configurator_bestaetigen_top_change").value,
					bestaetigenleft: document.getElementById("admin_pager_configurator_bestaetigen_left_change").value,
					bestaetigenradius: document.getElementById("admin_pager_configurator_bestaetigen_radius_change").value,
				}));
			}
			
			e.preventDefault(); // Prevent form from submitting
			return
		})	
		
		$("#admin_pager_configurator_sound_alarm_check").click(function (e) {			
			
			if (document.querySelector("#admin_pager_configurator_sound_alarm").value != "")
			{
				playAudio("pager/" + document.querySelector("#admin_pager_configurator_sound_alarm").value, 0.7);
			}
			
			e.preventDefault(); // Prevent form from submitting
			return
		})
		
		document.getElementById("admin_pager_configurator_picture_change").addEventListener("change", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_hide_width_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_hide_height_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_hide_left_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_hide_top_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_hide_radius_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_off_width_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_off_height_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_off_left_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_off_top_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_off_radius_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_mute_width_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_mute_height_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_mute_left_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_mute_top_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_mute_radius_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_text_width_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_text_height_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_text_left_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_text_top_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_text_radius_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_bestaetigen_width_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_bestaetigen_height_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_bestaetigen_left_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_bestaetigen_top_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_bestaetigen_radius_change").addEventListener("keyup", AdminPagerConfiguratorNewRefresh);
		document.getElementById("admin_pager_configurator_text_bg_normal_change").addEventListener("input", AdminPagerConfiguratorNewRefresh);
		
		document.getElementById("admin_pager_configurator_bestaetigen").addEventListener('mousedown', function(e) {
			PagerConfigBestaetigen = true;
			offset = [
			//admin_pager_configurator_picture
				$('#admin_pager_configurator_bestaetigen').offset().left - $('#admin_pager_configurator_picture').offset().left - e.clientX,
				$('#admin_pager_configurator_bestaetigen').offset().top - $('#admin_pager_configurator_picture').offset().top - e.clientY
			];
		}, true);
		
		document.getElementById("admin_pager_configurator_hide").addEventListener('mousedown', function(e) {
			PagerConfigHide = true;
			offset = [
			//admin_pager_configurator_picture
				$('#admin_pager_configurator_hide').offset().left - $('#admin_pager_configurator_picture').offset().left - e.clientX,
				$('#admin_pager_configurator_hide').offset().top - $('#admin_pager_configurator_picture').offset().top - e.clientY
			];
		}, true);
		
		document.getElementById("admin_pager_configurator_mute").addEventListener('mousedown', function(e) {
			PagerConfigMute = true;
			offset = [
			//admin_pager_configurator_picture
				$('#admin_pager_configurator_mute').offset().left - $('#admin_pager_configurator_picture').offset().left - e.clientX,
				$('#admin_pager_configurator_mute').offset().top - $('#admin_pager_configurator_picture').offset().top - e.clientY
			];
		}, true);
		
		document.getElementById("admin_pager_configurator_off").addEventListener('mousedown', function(e) {
			PagerConfigOff = true;
			offset = [
			//admin_pager_configurator_picture
				$('#admin_pager_configurator_off').offset().left - $('#admin_pager_configurator_picture').offset().left - e.clientX,
				$('#admin_pager_configurator_off').offset().top - $('#admin_pager_configurator_picture').offset().top - e.clientY
			];
		}, true);
		
		document.getElementById("admin_pager_configurator_text").addEventListener('mousedown', function(e) {
			PagerConfigText = true;
			offset = [
			//admin_pager_configurator_picture
				$('#admin_pager_configurator_text').offset().left - $('#admin_pager_configurator_picture').offset().left - e.clientX,
				$('#admin_pager_configurator_text').offset().top - $('#admin_pager_configurator_picture').offset().top - e.clientY
			];
		}, true);
		
		AdminPagerConfiguratorNewRefresh();
	}
	
	function AdminPagerConfiguratorNewRefresh()
	{
		if (document.querySelector("#admin_pager_configurator_picture_change").value != "" && PagerConfigBestaetigen == false && PagerConfigMute == false && PagerConfigOff == false && PagerConfigHide == false && PagerConfigText == false)
		{
			document.getElementById("admin_pager_configurator_picture").style.background = "url(img/pager/" + document.querySelector("#admin_pager_configurator_picture_change").value + ".png)";
			document.getElementById("admin_pager_configurator_picture").style.backgroundSize = "cover";
			
			var imageSrc = document
				.getElementById('admin_pager_configurator_picture')
				.style.backgroundImage.replace(/url\((['"])?(.*?)\1\)/gi, '$2')
				.split(',')[0];

			// I just broke it up on newlines for readability

			var image = new Image();
			image.src = imageSrc;

			image.onload = function () {
				document.getElementById("admin_pager_configurator_picture").style.width = image.width;
				document.getElementById("admin_pager_configurator_picture").style.height = image.height;
			
				document.getElementById("admin_pager_configurator_picture_height_change").value = image.height;
				document.getElementById("admin_pager_configurator_picture_width_change").value = image.width;
				
				document.getElementById("admin_pager_configurator_main").style.height = 590 - image.height;
			};
									
			document.getElementById("admin_pager_configurator_hide").style.width = document.getElementById("admin_pager_configurator_hide_width_change").value + "px";
			document.getElementById("admin_pager_configurator_hide").style.height = document.getElementById("admin_pager_configurator_hide_height_change").value + "px";
			document.getElementById("admin_pager_configurator_hide").style.top = document.getElementById("admin_pager_configurator_hide_top_change").value + "px";
			document.getElementById("admin_pager_configurator_hide").style.left = document.getElementById("admin_pager_configurator_hide_left_change").value + "px";
			document.getElementById("admin_pager_configurator_hide").style.borderRadius = document.getElementById("admin_pager_configurator_hide_radius_change").value + "%";
			
			document.getElementById("admin_pager_configurator_off").style.width = document.getElementById("admin_pager_configurator_off_width_change").value + "px";
			document.getElementById("admin_pager_configurator_off").style.height = document.getElementById("admin_pager_configurator_off_height_change").value + "px";
			document.getElementById("admin_pager_configurator_off").style.top = document.getElementById("admin_pager_configurator_off_top_change").value + "px";
			document.getElementById("admin_pager_configurator_off").style.left = document.getElementById("admin_pager_configurator_off_left_change").value + "px";
			document.getElementById("admin_pager_configurator_off").style.borderRadius = document.getElementById("admin_pager_configurator_off_radius_change").value + "%";
			
			document.getElementById("admin_pager_configurator_mute").style.width = document.getElementById("admin_pager_configurator_mute_width_change").value + "px";
			document.getElementById("admin_pager_configurator_mute").style.height = document.getElementById("admin_pager_configurator_mute_height_change").value + "px";
			document.getElementById("admin_pager_configurator_mute").style.top = document.getElementById("admin_pager_configurator_mute_top_change").value + "px";
			document.getElementById("admin_pager_configurator_mute").style.left = document.getElementById("admin_pager_configurator_mute_left_change").value + "px";
			document.getElementById("admin_pager_configurator_mute").style.borderRadius = document.getElementById("admin_pager_configurator_mute_radius_change").value + "%";
			
			document.getElementById("admin_pager_configurator_bestaetigen").style.width = document.getElementById("admin_pager_configurator_bestaetigen_width_change").value + "px";
			document.getElementById("admin_pager_configurator_bestaetigen").style.height = document.getElementById("admin_pager_configurator_bestaetigen_height_change").value + "px";
			document.getElementById("admin_pager_configurator_bestaetigen").style.top = document.getElementById("admin_pager_configurator_bestaetigen_top_change").value + "px";
			document.getElementById("admin_pager_configurator_bestaetigen").style.left = document.getElementById("admin_pager_configurator_bestaetigen_left_change").value + "px";
			document.getElementById("admin_pager_configurator_bestaetigen").style.borderRadius = document.getElementById("admin_pager_configurator_bestaetigen_radius_change").value + "%";
			
			document.getElementById("admin_pager_configurator_text").style.width = document.getElementById("admin_pager_configurator_text_width_change").value + "px";
			document.getElementById("admin_pager_configurator_text").style.height = document.getElementById("admin_pager_configurator_text_height_change").value + "px";
			document.getElementById("admin_pager_configurator_text").style.top = document.getElementById("admin_pager_configurator_text_top_change").value + "px";
			document.getElementById("admin_pager_configurator_text").style.left = document.getElementById("admin_pager_configurator_text_left_change").value + "px";
			document.getElementById("admin_pager_configurator_text").style.borderRadius = document.getElementById("admin_pager_configurator_text_radius_change").value + "%";
			
			if (document.getElementById("admin_pager_configurator_text_bg_normal_change").value == "#000000")
			{
				document.getElementById("admin_pager_configurator_text").style.background = "transparent";
			}
			else
			{
				document.getElementById("admin_pager_configurator_text").style.background = document.getElementById("admin_pager_configurator_text_bg_normal_change").value;
			}
		}
		else
		{
			document.getElementById("admin_pager_configurator_picture").style.background = "transparent";
		}
	}
	
	function dynamicSort(property) 
	{
		var sortOrder = 1;
		if(property[0] === "-")
		{
			sortOrder = -1;
			property = property.substr(1);
		}
		return function (a,b)
		{
			/* next line works with strings and numbers, 
			 * and you may want to customize it to your needs
			 */
			var result = (a[property] < b[property]) ? -1 : (a[property] > b[property]) ? 1 : 0;
			return result * sortOrder;
		}
	}
	
	function AdminGeneralSettingsControlCenterIcons(settings)
	{
		SettingsControlCenterIcons = true;
		var ControlNewDispatch = JSON.parse(settings.ControlNewDispatch);
		var ControlNewChat = JSON.parse(settings.ControlNewChat);
		var ControlNewCall = JSON.parse(settings.ControlNewCall);
		
		if (ControlNewChat.background == "transparent") { ControlNewChat.background = "#000000"; }
		if (ControlNewDispatch.background == "transparent") { ControlNewDispatch.background = "#000000"; }
		if (ControlNewCall.background == "transparent") { ControlNewCall.background = "#000000"; }
		
		var InsertText = '<div style="width: 96%; height: 50px;text-align:center"><h2>Leitstellen Icons</h2></div>';
		
		InsertText += '<div style="border-right:thin solid white;height:530px;text-align:left;width:30%;float:left;font-size:14px;font-family:Arial;color:white;"><label style="font-size:18px;font-weight:bold">"Neuer Notruf" Icon</label><br /><br />';
			
			InsertText += 'Breite: <br /><input class="dispatch_textbox" id="admin_control_center_icons_notruf_width" type="number" min:"0" max:"500" value="' + ControlNewDispatch.width + '" style="width:90%" /><br /><br />';
			InsertText += 'Höhe: <br /><input class="dispatch_textbox" id="admin_control_center_icons_notruf_height" type="number" min:"0" max:"500" value="' + ControlNewDispatch.height + '" style="width:90%" /><br /><br />';
			InsertText += 'Rundung: <br /><input class="dispatch_textbox" id="admin_control_center_icons_notruf_radius" type="number" min:"0" max:"50" value="' + ControlNewDispatch.radius + '" style="width:90%" /><br /><br />';
			InsertText += 'Rahmendicke: <br /><input class="dispatch_textbox" id="admin_control_center_icons_notruf_borderwidth" type="number" min:"0" max:"100" value="' + ControlNewDispatch.borderwidth + '" style="width:90%" /><br /><br />';
			InsertText += 'Position x: <br /><input class="dispatch_textbox" id="admin_control_center_icons_notruf_left" type="number" min:"0" max:"100" value="' + ControlNewDispatch.left + '" style="width:90%" /><br /><br />';
			InsertText += 'Position y: <br /><input class="dispatch_textbox" id="admin_control_center_icons_notruf_top" type="number" min:"0" max:"100" value="' + ControlNewDispatch.top + '" style="width:90%" /><br /><br />';
			InsertText += 'Hintergrundfarbe: <br /><input type="color" style="width: 90%" value="' + ControlNewDispatch.background + '" id="admin_control_center_icons_notruf_bg"><br /><br />';
			InsertText += 'Rahmenfarbe: <br /><input type="color" style="width: 90%" value="' + ControlNewDispatch.bordercolor + '" id="admin_control_center_icons_notruf_border"><br /><br />';
		InsertText += '</div>';
		InsertText += '<div style="text-align:left;width:3%;height:530px;float:left;font-size:14px;font-family:Arial;color:white"></div>';	
		InsertText += '<div style="border-right:thin solid white;text-align:left;width:30%;height:530px;float:left;font-size:14px;font-family:Arial;color:white"><label style="font-size:18px;font-weight:bold">"Neuer Anruf" Icon</label><br /><br />';
			InsertText += 'Breite: <br /><input class="dispatch_textbox" id="admin_control_center_icons_call_width" type="number" min:"0" max:"500" value="' + ControlNewCall.width + '" style="width:90%" /><br /><br />';
			InsertText += 'Höhe: <br /><input class="dispatch_textbox" id="admin_control_center_icons_call_height" type="number" min:"0" max:"500" value="' + ControlNewCall.height + '" style="width:90%" /><br /><br />';
			InsertText += 'Rundung: <br /><input class="dispatch_textbox" id="admin_control_center_icons_call_radius" type="number" min:"0" max:"50" value="' + ControlNewCall.radius + '" style="width:90%" /><br /><br />';
			InsertText += 'Rahmendicke: <br /><input class="dispatch_textbox" id="admin_control_center_icons_call_borderwidth" type="number" min:"0" max:"100" value="' + ControlNewCall.borderwidth + '" style="width:90%" /><br /><br />';
			InsertText += 'Position x: <br /><input class="dispatch_textbox" id="admin_control_center_icons_call_left" type="number" min:"0" max:"100" value="' + ControlNewCall.left + '" style="width:90%" /><br /><br />';
			InsertText += 'Position y: <br /><input class="dispatch_textbox" id="admin_control_center_icons_call_top" type="number" min:"0" max:"100" value="' + ControlNewCall.top + '" style="width:90%" /><br /><br />';
			InsertText += 'Hintergrundfarbe: <br /><input type="color" style="width: 90%" value="' + ControlNewCall.background + '" id="admin_control_center_icons_call_bg"><br /><br />';
			InsertText += 'Rahmenfarbe: <br /><input type="color" style="width: 90%" value="' + ControlNewCall.bordercolor + '" id="admin_control_center_icons_call_border"><br /><br />';
			
		InsertText += '</div>';
		InsertText += '<div style="text-align:left;width:3%;height:530px;float:left;font-size:14px;font-family:Arial;color:white"></div>';
		InsertText += '<div style="text-align:left;width:30%;height:530px;float:left;font-size:14px;font-family:Arial;color:white"><label style="font-size:18px;font-weight:bold">"Chat Nachricht" Icon</label><br /><br />';
			InsertText += 'Breite: <br /><input class="dispatch_textbox" id="admin_control_center_icons_chat_width" type="number" min:"0" max:"500" value="' + ControlNewChat.width + '" style="width:90%" /><br /><br />';
			InsertText += 'Höhe: <br /><input class="dispatch_textbox" id="admin_control_center_icons_chat_height" type="number" min:"0" max:"500" value="' + ControlNewChat.height + '" style="width:90%" /><br /><br />';
			InsertText += 'Rundung: <br /><input class="dispatch_textbox" id="admin_control_center_icons_chat_radius" type="number" min:"0" max:"50" value="' + ControlNewChat.radius + '" style="width:90%" /><br /><br />';
			InsertText += 'Rahmendicke: <br /><input class="dispatch_textbox" id="admin_control_center_icons_chat_borderwidth" type="number" min:"0" max:"100" value="' + ControlNewChat.borderwidth + '" style="width:90%" /><br /><br />';
			InsertText += 'Position x: <br /><input class="dispatch_textbox" id="admin_control_center_icons_chat_left" type="number" min:"0" max:"100" value="' + ControlNewChat.left + '" style="width:90%" /><br /><br />';
			InsertText += 'Position y: <br /><input class="dispatch_textbox" id="admin_control_center_icons_chat_top" type="number" min:"0" max:"100" value="' + ControlNewChat.top + '" style="width:90%" /><br /><br />';
			InsertText += 'Hintergrundfarbe: <br /><input type="color" style="width: 90%" value="' + ControlNewChat.background + '" id="admin_control_center_icons_chat_bg"><br /><br />';
			InsertText += 'Rahmenfarbe: <br /><input type="color" style="width: 90%" value="' + ControlNewChat.bordercolor + '" id="admin_control_center_icons_chat_border"><br /><br />';	
		InsertText += '</div>';
		
		InsertText += '<div style="float:center;margin-top:10px;margin-bottom:10px;padding:10px 0px;width:98%;border-radius:5px;float:left;border: thin solid white;text-align:center;font-size:14px;">RBG 0,0,0 (schwarz) = transparent</div>';
		
		InsertText += '<button id="admin_cc_icons_save" style="width:98%;text-align:center;color:white;height:30px;background:darkgreen;border-radius:5px;border: thin solid white;cursor:pointer;"><i class="fa-solid fa-floppy-disk"></i> Leitstellen Icons speichern</button>';
		
		document.getElementById("admin_middle").innerHTML = InsertText;
		
		document.getElementById("admin_control_center_icons_notruf_bg").addEventListener("input", AdminCCIconsRefresh);
		document.getElementById("admin_control_center_icons_notruf_border").addEventListener("input", AdminCCIconsRefresh);
		document.getElementById("admin_control_center_icons_notruf_top").addEventListener("keyup", AdminCCIconsRefresh);
		document.getElementById("admin_control_center_icons_notruf_left").addEventListener("keyup", AdminCCIconsRefresh);
		document.getElementById("admin_control_center_icons_notruf_width").addEventListener("keyup", AdminCCIconsRefresh);
		document.getElementById("admin_control_center_icons_notruf_height").addEventListener("keyup", AdminCCIconsRefresh);
		document.getElementById("admin_control_center_icons_notruf_radius").addEventListener("keyup", AdminCCIconsRefresh);
		document.getElementById("admin_control_center_icons_notruf_borderwidth").addEventListener("keyup", AdminCCIconsRefresh);
		
		document.getElementById("admin_control_center_icons_chat_bg").addEventListener("input", AdminCCIconsRefresh);
		document.getElementById("admin_control_center_icons_chat_border").addEventListener("input", AdminCCIconsRefresh);
		document.getElementById("admin_control_center_icons_chat_top").addEventListener("keyup", AdminCCIconsRefresh);
		document.getElementById("admin_control_center_icons_chat_left").addEventListener("keyup", AdminCCIconsRefresh);
		document.getElementById("admin_control_center_icons_chat_width").addEventListener("keyup", AdminCCIconsRefresh);
		document.getElementById("admin_control_center_icons_chat_height").addEventListener("keyup", AdminCCIconsRefresh);
		document.getElementById("admin_control_center_icons_chat_radius").addEventListener("keyup", AdminCCIconsRefresh);
		document.getElementById("admin_control_center_icons_chat_borderwidth").addEventListener("keyup", AdminCCIconsRefresh);
		
		document.getElementById("admin_control_center_icons_call_bg").addEventListener("input", AdminCCIconsRefresh);
		document.getElementById("admin_control_center_icons_call_border").addEventListener("input", AdminCCIconsRefresh);
		document.getElementById("admin_control_center_icons_call_top").addEventListener("keyup", AdminCCIconsRefresh);
		document.getElementById("admin_control_center_icons_call_left").addEventListener("keyup", AdminCCIconsRefresh);
		document.getElementById("admin_control_center_icons_call_width").addEventListener("keyup", AdminCCIconsRefresh);
		document.getElementById("admin_control_center_icons_call_height").addEventListener("keyup", AdminCCIconsRefresh);
		document.getElementById("admin_control_center_icons_call_radius").addEventListener("keyup", AdminCCIconsRefresh);
		document.getElementById("admin_control_center_icons_call_borderwidth").addEventListener("keyup", AdminCCIconsRefresh);
		
		document.getElementById("admin_neuer_notruf").addEventListener('mousedown', function(e) {
			CCIconsNotruf = true;
			offset = [
			//admin_pager_configurator_picture
				$('#admin_neuer_notruf').offset().left - e.clientX,
				$('#admin_neuer_notruf').offset().top - e.clientY
			];
		}, true);
		
		document.getElementById("admin_neuer_anruf").addEventListener('mousedown', function(e) {
			CCIconsAnruf = true;
			offset = [
			//admin_pager_configurator_picture
				$('#admin_neuer_anruf').offset().left - e.clientX,
				$('#admin_neuer_anruf').offset().top - e.clientY
			];
		}, true);
		
		document.getElementById("admin_neue_chat_nachricht").addEventListener('mousedown', function(e) {
			CCIconsChat = true;
			offset = [
			//admin_pager_configurator_picture
				$('#admin_neue_chat_nachricht').offset().left - e.clientX,
				$('#admin_neue_chat_nachricht').offset().top - e.clientY
			];
		}, true);
		
		$("#admin_cc_icons_save").click(function (e) {		
			var BGNotruf = "transparent";
			var BONotruf = "transparent";
			var BGChat = "transparent";
			var BOChat = "transparent";
			var BGCall = "transparent";
			var BOCall = "transparent";
		
			if (document.getElementById("admin_control_center_icons_notruf_bg").value != "#000000") { BGNotruf = document.getElementById("admin_control_center_icons_notruf_bg").value; }
			if (document.getElementById("admin_control_center_icons_notruf_border").value != "#000000") { BONotruf = document.getElementById("admin_control_center_icons_notruf_border").value; }
			if (document.getElementById("admin_control_center_icons_chat_bg").value != "#000000") { BGChat = document.getElementById("admin_control_center_icons_chat_bg").value; }
			if (document.getElementById("admin_control_center_icons_chat_border").value != "#000000") { BOChat = document.getElementById("admin_control_center_icons_chat_border").value; }
			if (document.getElementById("admin_control_center_icons_call_bg").value != "#000000") { BGCall = document.getElementById("admin_control_center_icons_call_bg").value; }
			if (document.getElementById("admin_control_center_icons_call_border").value != "#000000") { BOCall = document.getElementById("admin_control_center_icons_call_border").value; }
			
			ControlNewDispatch.background = BGNotruf;
			ControlNewDispatch.top = document.getElementById("admin_control_center_icons_notruf_top").value;
			ControlNewDispatch.left = document.getElementById("admin_control_center_icons_notruf_left").value;
			ControlNewDispatch.width = document.getElementById("admin_control_center_icons_notruf_width").value;
			ControlNewDispatch.height = document.getElementById("admin_control_center_icons_notruf_height").value;
			ControlNewDispatch.bordercolor = BONotruf;
			ControlNewDispatch.radius = document.getElementById("admin_control_center_icons_notruf_radius").value;
			ControlNewDispatch.borderwidth = document.getElementById("admin_control_center_icons_notruf_borderwidth").value;
			
			ControlNewChat.background = BGChat;
			ControlNewChat.top = document.getElementById("admin_control_center_icons_chat_top").value;
			ControlNewChat.left = document.getElementById("admin_control_center_icons_chat_left").value;
			ControlNewChat.width = document.getElementById("admin_control_center_icons_chat_width").value;
			ControlNewChat.height = document.getElementById("admin_control_center_icons_chat_height").value;
			ControlNewChat.bordercolor = BOChat;
			ControlNewChat.radius = document.getElementById("admin_control_center_icons_chat_radius").value;
			ControlNewChat.borderwidth = document.getElementById("admin_control_center_icons_chat_borderwidth").value;
			
			ControlNewCall.background = BGCall;
			ControlNewCall.top = document.getElementById("admin_control_center_icons_call_top").value;
			ControlNewCall.left = document.getElementById("admin_control_center_icons_call_left").value;
			ControlNewCall.width = document.getElementById("admin_control_center_icons_call_width").value;
			ControlNewCall.height = document.getElementById("admin_control_center_icons_call_height").value;
			ControlNewCall.bordercolor = BOCall;
			ControlNewCall.radius = document.getElementById("admin_control_center_icons_call_radius").value;
			ControlNewCall.borderwidth = document.getElementById("admin_control_center_icons_call_borderwidth").value;
		
			$.post("https://emergencydispatch/admin_cc_icons_save", JSON.stringify({
				ControlNewDispatch: ControlNewDispatch,
				ControlNewChat: ControlNewChat,
				ControlNewCall: ControlNewCall
			}));
			e.preventDefault(); // Prevent form from submitting		
			return
		})
		
		
		AdminCCIconsRefresh();
	}
	
	function AdminCCIconsRefresh()
	{
		$("#admin_neuer_notruf").show();
		
		var BGNotruf = "transparent";
		var BONotruf = "transparent";
		var BGChat = "transparent";
		var BOChat = "transparent";
		var BGCall = "transparent";
		var BOCall = "transparent";
		
		if (document.getElementById("admin_control_center_icons_notruf_bg").value != "#000000") { BGNotruf = document.getElementById("admin_control_center_icons_notruf_bg").value; }
		if (document.getElementById("admin_control_center_icons_notruf_border").value != "#000000") { BONotruf = document.getElementById("admin_control_center_icons_notruf_border").value; }
		if (document.getElementById("admin_control_center_icons_chat_bg").value != "#000000") { BGChat = document.getElementById("admin_control_center_icons_chat_bg").value; }
		if (document.getElementById("admin_control_center_icons_chat_border").value != "#000000") { BOChat = document.getElementById("admin_control_center_icons_chat_border").value; }
		if (document.getElementById("admin_control_center_icons_call_bg").value != "#000000") { BGCall = document.getElementById("admin_control_center_icons_call_bg").value; }
		if (document.getElementById("admin_control_center_icons_call_border").value != "#000000") { BOCall = document.getElementById("admin_control_center_icons_call_border").value; }
		
		document.getElementById('admin_neuer_notruf').style.background = BGNotruf;
		document.getElementById('admin_neuer_notruf').style.top = document.getElementById("admin_control_center_icons_notruf_top").value + "%";
		document.getElementById('admin_neuer_notruf').style.left = document.getElementById("admin_control_center_icons_notruf_left").value + "%";
		document.getElementById('admin_neuer_notruf').style.width = document.getElementById("admin_control_center_icons_notruf_width").value + "px";
		document.getElementById('admin_neuer_notruf').style.height = document.getElementById("admin_control_center_icons_notruf_height").value + "px";
		document.getElementById('admin_neuer_notruf').style.borderColor = BONotruf;
		document.getElementById('admin_neuer_notruf').style.borderRadius = document.getElementById("admin_control_center_icons_notruf_radius").value + "%";
		document.getElementById('admin_neuer_notruf').style.borderWidth = document.getElementById("admin_control_center_icons_notruf_borderwidth").value + "px";
		var height = document.getElementById("admin_control_center_icons_notruf_width").value * 0.75; document.getElementById('admin_neuer_notruf').innerHTML = '<img src="img/ctl_new_dispatch.png" style="height:' + height + 'px" />';
		
		$("#admin_neue_chat_nachricht").show();
		document.getElementById('admin_neue_chat_nachricht').style.background = BGChat;	
		document.getElementById('admin_neue_chat_nachricht').style.top = document.getElementById("admin_control_center_icons_chat_top").value + "%";
		document.getElementById('admin_neue_chat_nachricht').style.left = document.getElementById("admin_control_center_icons_chat_left").value + "%";
		document.getElementById('admin_neue_chat_nachricht').style.width = document.getElementById("admin_control_center_icons_chat_width").value + "px";
		document.getElementById('admin_neue_chat_nachricht').style.height = document.getElementById("admin_control_center_icons_chat_height").value + "px";
		document.getElementById('admin_neue_chat_nachricht').style.borderColor = BOChat;	
		document.getElementById('admin_neue_chat_nachricht').style.borderRadius = document.getElementById("admin_control_center_icons_chat_radius").value + "%";	
		document.getElementById('admin_neue_chat_nachricht').style.borderWidth = document.getElementById("admin_control_center_icons_chat_borderwidth").value + "px";
				
		var height = document.getElementById("admin_control_center_icons_chat_width").value * 0.65; document.getElementById('admin_neue_chat_nachricht').innerHTML = '<img src="img/ctl_new_chat.png" style="height:' + height + 'px" />';
		
		$("#admin_neuer_anruf").show();
		document.getElementById('admin_neuer_anruf').style.background = BGCall;	
		document.getElementById('admin_neuer_anruf').style.top = document.getElementById("admin_control_center_icons_call_top").value + "%";
		document.getElementById('admin_neuer_anruf').style.left = document.getElementById("admin_control_center_icons_call_left").value + "%";
		document.getElementById('admin_neuer_anruf').style.width = document.getElementById("admin_control_center_icons_call_width").value + "px";
		document.getElementById('admin_neuer_anruf').style.height = document.getElementById("admin_control_center_icons_call_height").value + "px";
		document.getElementById('admin_neuer_anruf').style.borderColor = BOCall;	
		document.getElementById('admin_neuer_anruf').style.borderRadius = document.getElementById("admin_control_center_icons_call_radius").value + "%";	
		document.getElementById('admin_neuer_anruf').style.borderWidth = document.getElementById("admin_control_center_icons_call_borderwidth").value + "px";
				
		var height = document.getElementById("admin_control_center_icons_call_width").value * 0.65; document.getElementById('admin_neuer_anruf').innerHTML = '<img src="img/ctl_new_call.png" style="height:' + height + 'px" />';
	}
	
	function AdminGeneralSettings(settings, items, dme, status, lststatus)
	{
		var InsertText = '<center><div style="width: 95%; height: 5px"></div><h2>Allgemeine Einstellungen</h2>';
		
		if (items.length > 0) { items.sort(dynamicSort("label")); }
		
		InsertText += '<div style="width:95%;float:left;text-align:right">';
			InsertText += '<button id="admin_settings_control_center_icons" style="cursor:pointer;width:45%;text-align:center;color:white;height:20px;background:#111;border-radius:5px;border: thin solid white">Leitstellen Icons</button><br /><br />';
			InsertText += '<button id="admin_settings_status_text_color" style="cursor:pointer;width:45%;text-align:center;color:white;height:20px;background:#111;border-radius:5px;border: thin solid white">Statustexte und -farben</button>';
		InsertText += '</div">';
		
		
		// --- Abstandshalter ---
		InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
		// --- Überschrift ---
		InsertText += '<button class="dropdown-btn" style="width:99%;float:left;color:white;border-bottom: thin solid white;text-align:left;font-size:18px">Befehle und Tasten:';
			InsertText += '<i class="fa fa-caret-down"></i>';
		InsertText += '</button>';
		InsertText += '<div class="dropdown-container" style="display:block">';	
			InsertText += '<div style="width:95%;float:left;height:5px"></div>';				
			// --- EmergencyCommand ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold;">Befehl Tablet: ';
				InsertText += '<span class="hovertext" data-hover="Mit welchem Befehl soll das Tablet geöffnet werden können?"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<input class="dispatch_textbox" id="EmergencyCommand" type="text" style="width:100%" />';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- EmergencyKey ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold;">Standard Taste Tablet: ';
				InsertText += '<span class="hovertext" data-hover="Mit welcher Taste soll das Tablet geöffnet werden können? Die Taste kann jeder individuell unter Einstellungen -> Tastaturbelegung -> FiveM festlegen!"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<input class="dispatch_textbox" id="EmergencyKey" type="text" style="width:100%" />';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- ControlCommand ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold;">Befehl Leitstelle: ';
				InsertText += '<span class="hovertext" data-hover="Mit welchem Befehl soll die Leitstelle geöffnet werden können?"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<input class="dispatch_textbox" id="ControlCommand" type="text" style="width:100%" />';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- ControlKey ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold;">Standard Taste Leitstelle: ';
				InsertText += '<span class="hovertext" data-hover="Mit welcher Taste soll die Leitstelle geöffnet werden können? Die Taste kann jeder individuell unter Einstellungen -> Tastaturbelegung -> FiveM festlegen!"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<input class="dispatch_textbox" id="ControlKey" type="text" style="width:100%" />';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- FocusKey ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold;">Standard Taste Maus: ';
				InsertText += '<span class="hovertext" data-hover="Mit welcher Taste soll die Maus aktiviert/deaktiviert werden können? Die Taste kann jeder individuell unter Einstellungen -> Tastaturbelegung -> FiveM festlegen!"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<input class="dispatch_textbox" id="FocusKey" type="text" style="width:100%" />';
			InsertText += '</div>';
		InsertText += '</div>';
		
		// --- Abstandshalter ---
		InsertText += '<div style="width:95%;float:left;height:20px"></div>';
		
		// --- Überschrift ---
		InsertText += '<button class="dropdown-btn" style="width:99%;float:left;color:white;border-bottom: thin solid white;text-align:left;font-size:18px">Voice System:';
			InsertText += '<i class="fa fa-caret-down"></i>';
		InsertText += '</button>';
		InsertText += '<div class="dropdown-container" style="display:block">';	
			InsertText += '<div style="width:95%;float:left;height:5px"></div>';
			// --- VoiceSystem ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Voice System: ';
				InsertText += '<span class="hovertext" data-hover="Welches Voice System soll verwendet werden? Bei keiner Auswahl ist das Funk- und Anrufsystem deaktiviert!"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<select class="dispatch_textbox" style="width:100%;" id="VoiceSystem" name = "VoiceSystem">';
					InsertText += '<option value=""></option>';
					InsertText += '<option value="SaltyChat2">SaltyChat 2</option>';
					InsertText += '<option value="SaltyChat3">SaltyChat 3</option>';
					InsertText += '<option value="PMAVoice">PMA Voice</option>';
					InsertText += '<option value="MumbleVoice">Mumble Voice</option>';
					InsertText += '<option value="YacaVoice">Yaca Voice</option>';
				InsertText += '</select>';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- MumbleRadioKey ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Mumble Voice Funk Taste: ';
				InsertText += '<span class="hovertext" data-hover="Taste, die bei Mumble Voice als Funktaste eingestellt ist. Der Wert ist in der config.lua (controls - radio - key) zu finden."><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<input class="dispatch_textbox" id="MumbleRadioKey" type="text" style="width:100%" />';
			InsertText += '</div>';
		InsertText += '</div>';
		
		// --- Abstandshalter ---
		InsertText += '<div style="width:95%;float:left;height:20px"></div>';
				
		// --- Überschrift ---
		InsertText += '<button class="dropdown-btn" style="width:99%;float:left;color:white;border-bottom: thin solid white;text-align:left;font-size:18px">Wachdurchsage:';
			InsertText += '<i class="fa fa-caret-down"></i>';
		InsertText += '</button>';
		InsertText += '<div class="dropdown-container" style="display:block">';	
			InsertText += '<div style="width:95%;float:left;height:5px"></div>';
			// --- TTSLanguage ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Sprache: ';
				InsertText += '<span class="hovertext" data-hover="Welches Sprache soll für die Durchsage beim Wachengong genutzt werden?"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<select class="dispatch_textbox" style="width:100%;" id="TTSLanguage" name = "TTSLanguage">';
					
				InsertText += '</select>';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- TTSVoice ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Stimme: ';
				InsertText += '<span class="hovertext" data-hover="Welches Stimme soll für die Durchsage beim Wachengong genutzt werden?"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<select class="dispatch_textbox" style="width:100%;" id="TTSVoice" name = "TTSVoice">';
					
				InsertText += '</select>';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- AlarmgongEmergency ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Zeit Alarmgong Alarmierung: ';
				InsertText += '<span class="hovertext" data-hover="Stelle hier die Verzögerung für den Alarmgong bei einer Alarmierung ein (in Millisekunden). 1 Sekunde => 1000"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<input class="dispatch_textbox" type="number" min="0" style="width:100%;" id="AlarmgongEmergency" name = "AlarmgongEmergency" />';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- AlarmgongManual ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Zeit Alarmgong Wachdurchsage: ';
				InsertText += '<span class="hovertext" data-hover="Stelle hier die Verzögerung für den Alarmgong bei einer manuellen Wachdurchsage ein (in Millisekunden). 1 Sekunde => 1000"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<input class="dispatch_textbox" type="number" min="0" style="width:100%;" id="AlarmgongManual" name = "AlarmgongManual" />';
			InsertText += '</div>';
			
		// --- Abstandshalter ---
		InsertText += '<div style="width:95%;float:left;height:20px"></div>';
		
		// --- Überschrift ---
		InsertText += '<button class="dropdown-btn" style="width:99%;float:left;color:white;border-bottom: thin solid white;text-align:left;font-size:18px">Formatierungen:';
			InsertText += '<i class="fa fa-caret-down"></i>';
		InsertText += '</button>';
		InsertText += '<div class="dropdown-container" style="display:block">';	
			InsertText += '<div style="width:95%;float:left;height:5px"></div>';				
			// --- FormatDate ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Format Datum: ';
				InsertText += '<span class="hovertext" data-hover="Welches Format soll das Datum haben? %d = Tag, %m = Monat, %Y = Jahr"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<input class="dispatch_textbox" id="FormatDate" type="text" style="width:100%" />';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- PostalData ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">PLZ System: ';
				InsertText += '<span class="hovertext" data-hover="Welches PLZ System soll verwendet werden?"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<select class="dispatch_textbox" style="width:100%;" id="PostalData" name = "PostalData">';
					InsertText += '<option value="postals">postals</option>';
					InsertText += '<option value="old-postals">old-postals</option>';
					InsertText += '<option value="ocrp-postals">ocrp-postals</option>';
				InsertText += '</select>';
			InsertText += '</div>';
		InsertText += '</div>';
		
		// --- Abstandshalter ---
		InsertText += '<div style="width:95%;float:left;height:20px"></div>';
		
		// --- Überschrift ---
		InsertText += '<button class="dropdown-btn" style="width:99%;float:left;color:white;border-bottom: thin solid white;text-align:left;font-size:18px">Items:';
			InsertText += '<i class="fa fa-caret-down"></i>';
		InsertText += '</button>';
		InsertText += '<div class="dropdown-container" style="display:block">';	
			InsertText += '<div style="width:95%;float:left;height:5px"></div>';			
			// --- NeedItemForTablet ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold;">Benötigtes Item für Tablet: ';
				InsertText += '<span class="hovertext" data-hover="Welches Item wird benötigt, um das Tablet öffnen? Wenn nichts ausgewählt ist, kann es immer geöffnet werden"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<select class="dispatch_textbox" style="width:100%;" id="NeedItemForTablet" name = "NeedItemForTablet">';
					InsertText += '<option value=""></option>';
					for (var i = 0; i < items.length; i ++)	 { InsertText += '<option value="' + items[i].name + '">' + items[i].label + '</option>'; }
				InsertText += '</select>';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- NeedItemForRadio ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Benötigtes Item für Funk: ';
				InsertText += '<span class="hovertext" data-hover="Welches Item wird benötigt, um das Funkgerät zu öffnen? Wenn nichts ausgewählt ist, kann es immer geöffnet werden"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<select class="dispatch_textbox" style="width:100%;" id="NeedItemForRadio" name = "NeedItemForRadio">';
					InsertText += '<option value=""></option>';
					for (var i = 0; i < items.length; i ++)	 { InsertText += '<option value="' + items[i].name + '">' + items[i].label + '</option>'; }
				InsertText += '</select>';
			InsertText += '</div>';
		InsertText += '</div>';
		
		// --- Abstandshalter ---
		InsertText += '<div style="width:95%;float:left;height:20px"></div>';
		
		// --- Überschrift ---
		InsertText += '<button class="dropdown-btn" style="width:99%;float:left;color:white;border-bottom: thin solid white;text-align:left;font-size:18px">Props:';
			InsertText += '<i class="fa fa-caret-down"></i>';
		InsertText += '</button>';
		InsertText += '<div class="dropdown-container" style="display:block">';	
			InsertText += '<div style="width:95%;float:left;height:5px"></div>';			
			// --- PhoneProp ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold;">Handy Prop: ';
				InsertText += '<span class="hovertext" data-hover="Prop Name für das Handy (beim Öffnen des Tablets und Notrufgesprächs)"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<input class="dispatch_textbox" id="PhoneProp" type="text" style="width:100%" />';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
						
			// --- RadioProp ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold;">Funkgerät Prop: ';
				InsertText += '<span class="hovertext" data-hover="Prop Name für das Funkgerät (für Einzelruf Gespräche)"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<input class="dispatch_textbox" id="RadioProp" type="text" style="width:100%" />';
			InsertText += '</div>';
		InsertText += '</div>';
		
		// --- Abstandshalter ---
		InsertText += '<div style="width:95%;float:left;height:20px"></div>';
		
		// --- Überschrift ---
		InsertText += '<button class="dropdown-btn" style="width:99%;float:left;color:white;border-bottom: thin solid white;text-align:left;font-size:18px">Leitstelle und Status:';
			InsertText += '<i class="fa fa-caret-down"></i>';
		InsertText += '</button>';
		InsertText += '<div class="dropdown-container" style="display:block">';	
			InsertText += '<div style="width:95%;float:left;height:5px"></div>';			
			// --- StandardStatus ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Standard Status: ';
				InsertText += '<span class="hovertext" data-hover="Welchen Status sollen Fahrzeuge haben, die nicht besetzt sind?"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<select class="dispatch_textbox" style="width:100%;" id="StandardStatus" name = "StandardStatus">';
					for (var i = 0; i < status.length; i ++)	 { InsertText += '<option value="' + status[i].name + '">' + status[i].label + '</option>'; }
				InsertText += '</select>';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- StatusOnEnter ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Status bei Besetzen: ';
				InsertText += '<span class="hovertext" data-hover="Welchen Status soll das Fahrzeug haben, wenn es besetzt wird?"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<select class="dispatch_textbox" style="width:100%;" id="StatusOnEnter" name = "StatusOnEnter">';
					for (var i = 0; i < status.length; i ++)	 { InsertText += '<option value="' + status[i].name + '">' + status[i].label + '</option>'; }
				InsertText += '</select>';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- StatusOutOfOrder ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Status nicht einsatzbereit: ';
				InsertText += '<span class="hovertext" data-hover="Welcher Status steht für nicht einsatzbereit? Das Fahrzeug ist dann unter keinen Umständen nicht alarmierbar."><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<select class="dispatch_textbox" style="width:100%;" id="StatusOutOfOrder" name = "StatusOutOfOrder">';
					for (var i = 0; i < status.length; i ++)	 { InsertText += '<option value="' + status[i].name + '">' + status[i].label + '</option>'; }
				InsertText += '</select>';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- StatusSpeakRequest ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Status Sprechwunsch: ';
				InsertText += '<span class="hovertext" data-hover="Welcher Status steht für Sprechwunsch?"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<select class="dispatch_textbox" style="width:100%;" id="StatusSpeakRequest" name = "StatusSpeakRequest">';
					for (var i = 0; i < status.length; i ++)	 { InsertText += '<option value="' + status[i].name + '">' + status[i].label + '</option>'; }
				InsertText += '</select>';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- StatusSpeakRequestPrio ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Status priorisierter Sprechwunsch: ';
				InsertText += '<span class="hovertext" data-hover="Welcher Status steht für priorisierter Sprechwunsch?"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<select class="dispatch_textbox" style="width:100%;" id="StatusSpeakRequestPrio" name = "StatusSpeakRequestPrio">';
					for (var i = 0; i < status.length; i ++)	 { InsertText += '<option value="' + status[i].name + '">' + status[i].label + '</option>'; }
				InsertText += '</select>';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- StatusFinish ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Status am Ziel: ';
				InsertText += '<span class="hovertext" data-hover="Welcher Status steht für am Zielort? Das Fahrzeug ist dann trotz Einsatzbindung bereits alarmierbar."><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<select class="dispatch_textbox" style="width:100%;" id="StatusFinish" name = "StatusFinish">';
					for (var i = 0; i < status.length; i ++)	 { InsertText += '<option value="' + status[i].name + '">' + status[i].label + '</option>'; }
				InsertText += '</select>';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- StatusReport ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Leitstellenstatus bei Einsatzübernahme: ';
				InsertText += '<span class="hovertext" data-hover="Welcher Leitstellenstatus soll bei Alarmierung gesendet werden? Wenn nichts ausgewählt ist, wird kein Leitstellenstatus gesendet."><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<select class="dispatch_textbox" style="width:100%;" id="StatusReport" name = "StatusReport">';
					InsertText += '<option value=""></option>';
					for (var i = 0; i < lststatus.length; i ++)	 { InsertText += '<option value="' + lststatus[i].name + '">' + lststatus[i].label + '</option>'; }
				InsertText += '</select>';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- StatusRelease ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Leitstellenstatus bei Einsatzabbruch: ';
				InsertText += '<span class="hovertext" data-hover="Welcher Leitstellenstatus soll bei Einsatzabbruch gesendet werden? Wenn nichts ausgewählt ist, wird kein Leitstellenstatus gesendet."><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<select class="dispatch_textbox" style="width:100%;" id="StatusRelease" name = "StatusRelease">';
					InsertText += '<option value=""></option>';
					for (var i = 0; i < lststatus.length; i ++)	 { InsertText += '<option value="' + lststatus[i].name + '">' + lststatus[i].label + '</option>'; }
				InsertText += '</select>';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- StatusVoicePrompt ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Leitstellenstatus Sprechaufforderung: ';
				InsertText += '<span class="hovertext" data-hover="Welcher Leitstellenstatus soll bei Annahme des Sprechwunsches gesendet werden? Wenn nichts ausgewählt ist, wird kein Leitstellenstatus gesendet."><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<select class="dispatch_textbox" style="width:100%;" id="StatusVoicePrompt" name = "StatusVoicePrompt">';
					InsertText += '<option value=""></option>';
					for (var i = 0; i < lststatus.length; i ++)	 { InsertText += '<option value="' + lststatus[i].name + '">' + lststatus[i].label + '</option>'; }
				InsertText += '</select>';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- OverwriteCCStatus ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Leitstellenstatus löschen: ';
				InsertText += '<span class="hovertext" data-hover="Soll der Leitstellenstatus gelöscht werden, sobald ein Fahrzeug seinen Status ändert?"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:center;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<label class="switch"><input id="OverwriteCCStatus" checked="true" type="checkbox"><span class="slider round"></span></label>';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- ControlTempVehicle ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Temporäre Fahrzeuge: ';
				InsertText += '<span class="hovertext" data-hover="Soll der Leitstellendisponent temporäre Fahrzeuge erstellen können?"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:center;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<label class="switch"><input id="ControlTempVehicle" checked="true" type="checkbox"><span class="slider round"></span></label>';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- RangePanicButton ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Reichweite Notruf Button Sound: ';
				InsertText += '<span class="hovertext" data-hover="In welchem Radius soll die Auslösung des Notrufes hörbar sein? 0 = keine Reichweite"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:center;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<input class="dispatch_textbox" id="RangePanicButton" type="number" style="width:100%" min="0" max="40" />';
			InsertText += '</div>';
		InsertText += '</div>';
		
		// --- Abstandshalter ---
		InsertText += '<div style="width:95%;float:left;height:20px"></div>';
		
		// --- Überschrift ---
		InsertText += '<button class="dropdown-btn" style="width:99%;float:left;color:white;border-bottom: thin solid white;text-align:left;font-size:18px">JobCreator Integration:';
			InsertText += '<i class="fa fa-caret-down"></i>';
		InsertText += '</button>';
		InsertText += '<div class="dropdown-container" style="display:block">';	
			InsertText += '<div style="width:95%;float:left;height:5px"></div>';	
			// --- JobCreator ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Duty Status: ';
				InsertText += '<span class="hovertext" data-hover="Soll der Duty Status geändert werden, wenn ein Fahrzeug/Leitstelle besetzt (OnDuty) bzw. verlassen (OffDuty) wird?"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:center;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<label class="switch"><input id="JobCreator" checked="true" type="checkbox"><span class="slider round"></span></label>';
			InsertText += '</div>';
		InsertText += '</div>';

		// --- Abstandshalter ---
		InsertText += '<div style="width:95%;float:left;height:20px"></div>';
		
		// --- Überschrift ---
		InsertText += '<button class="dropdown-btn" style="width:99%;float:left;color:white;border-bottom: thin solid white;text-align:left;font-size:18px">Melder:';
			InsertText += '<i class="fa fa-caret-down"></i>';
		InsertText += '</button>';
		InsertText += '<div class="dropdown-container" style="display:block">';	
			InsertText += '<div style="width:95%;float:left;height:5px"></div>';
			// --- StandardText ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold;">Standard Text DME: ';
				InsertText += '<span class="hovertext" data-hover="Welcher Text soll im Hauptmenü des Melder - neben dem Funkrufnamen - angezeigt werden?"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<input class="dispatch_textbox" id="StandardText" type="text" style="width:100%" />';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- PagerAlarmRange ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Reichweite DME Alarm: ';
				InsertText += '<span class="hovertext" data-hover="In welchem Radius soll die DME Alarmierung hörbar sein? 0 = keine Reichweite"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:center;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<input class="dispatch_textbox" id="PagerAlarmRange" type="number" style="width:100%" min="0" max="40" />';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- StandardDME ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold">Standard DME: ';
				InsertText += '<span class="hovertext" data-hover="Welcher DME soll standardmäßig verwendet werden? Individuelle Spielereinstellungen werden davon nicht beeinflusst!"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:center;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<select class="dispatch_textbox" style="width:100%;" id="StandardDME" name = "StandardDME">';
					for (var i = 0; i < dme.length; i ++)	 { InsertText += '<option value="' + dme[i] + '">' + dme[i] + '</option>'; }
				InsertText += '</select>';
			InsertText += '</div>';
		InsertText += '</div>';
			
		// --- Abstandshalter ---
		InsertText += '<div style="width:95%;float:left;height:20px"></div>';
		
		// --- Überschrift ---
		InsertText += '<button class="dropdown-btn" style="width:9*%;float:left;color:white;border-bottom: thin solid white;text-align:left;font-size:18px">Discord Integration:';
			InsertText += '<i class="fa fa-caret-down"></i>';
			InsertText += '</button>';
			InsertText += '<div class="dropdown-container" style="display:block">';	
				InsertText += '<div style="width:95%;float:left;height:5px"></div>';
			// --- DiscordHookName ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold;">Discord Bot Name: ';
				InsertText += '<span class="hovertext" data-hover="Name des Discord Bots, der in den Logs angezeigt wird"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<input class="dispatch_textbox" id="DiscordHookName" type="text" style="width:100%" />';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- DiscordAvatar ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold;">Discord Bot Avatar: ';
				InsertText += '<span class="hovertext" data-hover="Link zu einem Bild für das Profilbild des Discord Bots"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<input class="dispatch_textbox" id="DiscordAvatar" type="text" style="width:100%" />';
			InsertText += '</div>';
		InsertText += '</div>';
		
		// --- Abstandshalter ---
		InsertText += '<div style="width:95%;float:left;height:20px"></div>';
		
		// --- Überschrift ---
		InsertText += '<button class="dropdown-btn" style="width:9*%;float:left;color:white;border-bottom: thin solid white;text-align:left;font-size:18px">EmergencyDispatch API:';
			InsertText += '<i class="fa fa-caret-down"></i>';
			InsertText += '</button>';
			InsertText += '<div class="dropdown-container" style="display:block">';	
				InsertText += '<div style="width:95%;float:left;height:5px"></div>';
			
			// --- APIKey ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold;">API Key: ';
				InsertText += '<span class="hovertext" data-hover="Gib hier den API Key ein, welcher unter https://emergencydispatch.de/admin während der Einrichtung angezeigt wird."><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<input class="dispatch_textbox" id="APIKey" type="text" style="width:100%" />';
				InsertText += '<button id="emd_api_resend" style="cursor:pointer;width:95%;text-align:center;color:white;height:30px;background:#444;margin-top:15px;border-radius:5px;border: thin solid white"><i class="fa-solid fa-share"></i> Daten erneut an API senden</button>';
			InsertText += '</div>';
		InsertText += '</div>';
			
		// --- Abstandshalter ---
		InsertText += '<div style="width:95%;float:left;height:20px"></div>';
		
		// --- Überschrift ---
		InsertText += '<button class="dropdown-btn" style="width:9*%;float:left;color:white;border-bottom: thin solid white;text-align:left;font-size:18px">VPC Integration:';
			InsertText += '<i class="fa fa-caret-down"></i>';
			InsertText += '</button>';
			InsertText += '<div class="dropdown-container" style="display:block">';	
				InsertText += '<div style="width:95%;float:left;height:5px"></div>';
			
			// --- VPC ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold;">API Key: ';
				InsertText += '<span class="hovertext" data-hover="Bei Verwendung vom VPC CopNet/MedicNet/CarNet/FireNet kann unter https://ucp.li ein API Key generiert und hier eingetragen werden. Dann sind beide Systeme miteinander gekoppelt."><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<input class="dispatch_textbox" id="VPC" type="text" style="width:100%" />';
			InsertText += '</div>';
			
			// --- Abstandshalter ---
			InsertText += '<div style="width:95%;float:left;height:20px"></div>';
			
			// --- VPCPlayerIdentifier ---
			InsertText += '<div style="text-align:left;width:50%;float:left;font-size:16px;font-family:Arial;color:white;font-weight:bold;">Player Identifier: ';
				InsertText += '<span class="hovertext" data-hover="Welcher Identifier soll bei VPC genutzt werden?"><i class="fa-solid fa-circle-info"></i></span>';
			InsertText += '</div>';
			InsertText += '<div style="text-align:left;width:45%;float:right;font-size:16px;font-family:Arial;color:white">';
				InsertText += '<select class="dispatch_textbox" style="width:100%;" id="VPCPlayerIdentifier" name = "VPCPlayerIdentifier">';
					InsertText += '<option value="license">License</option>';
					InsertText += '<option value="steam">Steam</option>';
				InsertText += '</select>';
			InsertText += '</div>';
		InsertText += '</div>';
		
		// --- Abstandshalter ---
		InsertText += '<div style="width:95%;float:left;height:20px"></div>';
		
		InsertText += '<button id="admin_general_settings_save" style="cursor:pointer;width:95%;text-align:center;color:white;height:30px;background:darkgreen;border-radius:5px;border: thin solid white"><i class="fa-solid fa-floppy-disk"></i> Einstellungen speichern</button>';
		
		document.getElementById("admin_middle").innerHTML = InsertText;	
		
		Initialize_Dropdown()
		
		document.getElementById("DiscordHookName").value = settings.DiscordHookName
		document.getElementById("DiscordAvatar").value = settings.DiscordAvatar
		document.getElementById("VPC").value = settings.VPC
		document.getElementById("VPCPlayerIdentifier").value = settings.VPCPlayerIdentifier
		document.getElementById("APIKey").value = settings.APIKey
		document.getElementById("EmergencyCommand").value = settings.EmergencyCommand
		document.getElementById("ControlCommand").value = settings.ControlCommand
		document.getElementById("EmergencyKey").value = settings.EmergencyKey
		document.getElementById("ControlKey").value = settings.ControlKey
		document.getElementById("FocusKey").value = settings.FocusKey
		document.getElementById("FormatDate").value = settings.FormatDate
		document.getElementById("PostalData").value = settings.PostalData
		document.getElementById("StandardText").value = settings.StandardText
		document.getElementById("VoiceSystem").value = settings.VoiceSystem
		document.getElementById("MumbleRadioKey").value = settings.MumbleRadioKey
		document.getElementById("StatusOutOfOrder").value = settings.StatusOutOfOrder
		document.getElementById("StatusSpeakRequest").value = settings.StatusSpeakRequest
		document.getElementById("StatusSpeakRequestPrio").value = settings.StatusSpeakRequestPrio
		document.getElementById("StatusReport").value = settings.StatusReport
		document.getElementById("StatusRelease").value = settings.StatusRelease
		document.getElementById("StatusVoicePrompt").value = settings.StatusVoicePrompt
		document.getElementById("ControlTempVehicle").checked = settings.ControlTempVehicle
		document.getElementById("OverwriteCCStatus").checked = settings.OverwriteCCStatus
		document.getElementById("JobCreator").checked = settings.JobCreator
		document.getElementById("StandardStatus").value = settings.StandardStatus
		document.getElementById("StatusOnEnter").value = settings.StatusOnEnter
		document.getElementById("RadioProp").value = settings.RadioProp
		document.getElementById("PhoneProp").value = settings.PhoneProp
		document.getElementById("StatusFinish").value = settings.StatusFinish
		document.getElementById("PagerAlarmRange").value = settings.PagerAlarmRange
		document.getElementById("RangePanicButton").value = settings.RangePanicButton		
		document.getElementById("NeedItemForRadio").value = settings.NeedItemForRadio
		document.getElementById("NeedItemForTablet").value = settings.NeedItemForTablet
		document.getElementById("StandardDME").value = settings.StandardDME
		
		document.getElementById("TTSLanguage").innerHTML = "";
		speechSynthesis.getVoices().forEach(voice => {
			if(!document.getElementById(voice.lang))
			{
				$("#TTSLanguage").append('<option id="' + voice.lang + '" value="' + voice.lang + '">' + voice.lang + '</option>');
			}
		})
		if (settings.TTSLanguage != null)
		{ document.getElementById("TTSLanguage").value = settings.TTSLanguage }
		else { document.getElementById("TTSLanguage").selectedIndex = 0; }
					
		var insertLang = '';
			speechSynthesis.getVoices().forEach(voice => {
			if (voice.lang == document.getElementById("TTSLanguage").value)
			{
				insertLang += '<option value="' + voice.name + '">' + voice.name + '</option>';
			}
		})
					
		document.getElementById("TTSVoice").innerHTML = insertLang;
		
		if (settings.TTSVoice != null)
		{ document.getElementById("TTSVoice").value = settings.TTSVoice; }
		else { document.getElementById("TTSVoice").selectedIndex = 0; }
		
		document.getElementById("TTSLanguage").addEventListener("change", function()
		{
			var insertLang = '';
			speechSynthesis.getVoices().forEach(voice => {
				if (voice.lang == document.getElementById("TTSLanguage").value)
				{
					insertLang += '<option value="' + voice.name + '">' + voice.name + '</option>';
				}
			})
			
			document.getElementById("TTSVoice").innerHTML = insertLang;
		});	
		
		document.getElementById("AlarmgongEmergency").value = settings.AlarmgongEmergency;
		document.getElementById("AlarmgongManual").value = settings.AlarmgongManual;
		
		$("#emd_api_resend").click(function (e) {		
			$.post("https://emergencydispatch/emd_api_resend", JSON.stringify({
			
			}));
			e.preventDefault(); // Prevent form from submitting
			return
		})
		
		$("#admin_general_settings_save").click(function (e) {		
			$.post("https://emergencydispatch/admin_general_settings_save", JSON.stringify({
				DiscordHookName: document.getElementById("DiscordHookName").value, // settings.DiscordHookName
				DiscordAvatar: document.getElementById("DiscordAvatar").value, // settings.DiscordAvatar
				VPC: document.getElementById("VPC").value, // settings.VPC
				VPCPlayerIdentifier: document.getElementById("VPCPlayerIdentifier").value, // settings.VPCPlayerIdentifier
				APIKey: document.getElementById("APIKey").value, // settings.APIKey
				EmergencyCommand: document.getElementById("EmergencyCommand").value, // settings.EmergencyCommand
				ControlCommand: document.getElementById("ControlCommand").value, // settings.ControlCommand
				EmergencyKey: document.getElementById("EmergencyKey").value, // settings.EmergencyKey
				ControlKey: document.getElementById("ControlKey").value, // settings.ControlKey
				FocusKey: document.getElementById("FocusKey").value, // settings.FocusKey
				FormatDate: document.getElementById("FormatDate").value, // settings.FormatDate
				PostalData: document.getElementById("PostalData").value, // settings.PostalData
				StandardText: document.getElementById("StandardText").value, // settings.StandardText
				VoiceSystem: document.getElementById("VoiceSystem").value, // settings.VoiceSystem
				MumbleRadioKey: document.getElementById("MumbleRadioKey").value, // settings.MumbleRadioKey
				StatusOutOfOrder: document.getElementById("StatusOutOfOrder").value, // settings.StatusOutOfOrder
				StatusSpeakRequest: document.getElementById("StatusSpeakRequest").value, // settings.StatusOutOfOrder
				StatusSpeakRequestPrio: document.getElementById("StatusSpeakRequestPrio").value, // settings.StatusOutOfOrder
				StatusReport: document.getElementById("StatusReport").value, // settings.StatusReport
				StatusRelease: document.getElementById("StatusRelease").value, // settings.StatusRelease
				StatusVoicePrompt: document.getElementById("StatusVoicePrompt").value, // settings.StatusVoicePrompt
				ControlTempVehicle: document.getElementById("ControlTempVehicle").checked,  // settings.ControlTempVehicle
				OverwriteCCStatus: document.getElementById("OverwriteCCStatus").checked,  // settings.OverwriteCCStatus
				JobCreator: document.getElementById("JobCreator").checked,  // settings.JobCreator
				StandardStatus: document.getElementById("StandardStatus").value, // settings.StandardStatus
				StatusOnEnter: document.getElementById("StatusOnEnter").value, // settings.StatusOnEnter
				StatusFinish: document.getElementById("StatusFinish").value, // settings.StatusFinish
				PagerAlarmRange: document.getElementById("PagerAlarmRange").value, // settings.PagerAlarmRange
				RangePanicButton: document.getElementById("RangePanicButton").value, // settings.RangePanicButton
				NeedItemForRadio: document.getElementById("NeedItemForRadio").value, // settings.NeedItemForRadio
				NeedItemForTablet: document.getElementById("NeedItemForTablet").value, // settings.NeedItemForTablet
				StandardDME: document.getElementById("StandardDME").value, // settings.StandardDME
				RadioProp: document.getElementById("RadioProp").value, // settings.RadioProp
				PhoneProp: document.getElementById("PhoneProp").value, // settings.PhoneProp
				TTSLanguage: document.getElementById("TTSLanguage").value, // settings.TTSLanguage
				TTSVoice: document.getElementById("TTSVoice").value, // settings.TTSVoice
				AlarmgongManual: document.getElementById("AlarmgongManual").value, // settings.AlarmgongManual
				AlarmgongEmergency: document.getElementById("AlarmgongEmergency").value, // settings.AlarmgongEmergency
			}));
				
			e.preventDefault(); // Prevent form from submitting
			return
		})
		
		$("#admin_settings_control_center_icons").click(function (e) {		
			AdminGeneralSettingsControlCenterIcons(settings);
				
			e.preventDefault(); // Prevent form from submitting
			return
		})
		
		$("#admin_settings_status_text_color").click(function (e) {		
			AdministrationStatusTextColor("general", JSON.parse(settings.StatusText), JSON.parse(settings.StatusFarbe), settings.StatusFree);
				
			e.preventDefault(); // Prevent form from submitting
			return
		})
	}
	
	function AdministrationStatusTextColor(job, statustext, statuscolor, StatusFree)
	{
		var InsertText = '<center><div style="width: 95%; height: 5px"></div><h2>Statustexte und -farben ändern</h2>';
		
		if (job == "general")
		{
			InsertText += '<h3>(Allgemeine Einstellungen)</h3>';
		}
		else
		{
			InsertText += '<div style="margin-bottom: 20px;float:left;width:100%;font-size:14px;font-family:Arial;color:white;text-align:center">';
				InsertText += '<label style="font-size:20px;color:white;font-family:Arial;font-weight:900">(Job: ' + job + ')</label>';
			InsertText += '</div>';
		}
		
		InsertText += '<div style="margin-bottom:10px;float:left;width:24%;font-size:16px;font-family:Arial;color:white;font-weight:bold;text-align:center">';
			InsertText += 'Status';
		InsertText += '</div>';
		InsertText += '<div style="margin-bottom:10px;float:left;width:30%;font-size:16px;font-family:Arial;color:white;font-weight:bold;text-align:center">';
			InsertText += 'Hintergrundfarbe';
		InsertText += '</div>';
		InsertText += '<div style="margin-bottom:10px;float:left;width:30%;font-size:16px;font-family:Arial;color:white;font-weight:bold;text-align:center">';
			InsertText += 'Schriftfarbe';
		InsertText += '</div>';
		InsertText += '<div style="margin-bottom:10px;float:left;width:13%;font-size:16px;font-family:Arial;color:white;font-weight:bold;text-align:center">';
			if (job == "general") { InsertText += 'Bereit?'; }
		InsertText += '</div>';
		
		InsertText += '<br /><br />';
		
		for (var i=0; i < 10; i++)
		{
			InsertText += '<div style="float:left;width:24%;font-size:14px;font-family:Arial;color:white;text-align:center">';
				InsertText += '<span id="admin_settings_status_' + i + '" style="padding: 9px 9px; background: white; border-radius: 5px; font-size: 18px; color: black; font-family: Arial">' + i + '</span>';
				InsertText += '<br /><br />';
				InsertText += '<input class="dispatch_textbox" id="admin_settings_status_text_' + i + '" type="text" style="width:100%" />';
			InsertText += '</div>';
			InsertText += '<div style="float:left;width:30%;font-size:14px;font-family:Arial;color:white;text-align:center">';
				InsertText += '<input id="admin_settings_status_bg_' + i + '" type="color" style="width: 90%" value="#000000" />';
			InsertText += '</div>';
			InsertText += '<div style="float:left;width:30%;font-size:14px;font-family:Arial;color:white;text-align:center">';
				InsertText += '<input id="admin_settings_status_fore_' + i + '" type="color" style="width: 90%" value="#000000" />';
			InsertText += '</div>';
			InsertText += '<div id = "admin_settings_status_div_ready_' + i + '" style="margin-bottom:10px;float:left;width:13%;font-size:14px;font-family:Arial;color:white;font-weight:bold;text-align:center">';
				InsertText += '<label class="switch"><input id="admin_settings_status_ready_' + i + '" type="checkbox"><span class="slider round"></span></label>';
			InsertText += '</div>';
			
			InsertText += '<div style="height:40px;float:left;width:99%;font-size:14px;font-family:Arial;color:white;text-align:center"></div>';
		}
		
		
		InsertText += '<div style="float:left;width:24%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<span id="admin_settings_status_N" style="padding: 9px 9px; background: white; border-radius: 5px; font-size: 18px; color: black; font-family: Arial">N</span>';
			InsertText += '<br /><br />';
			InsertText += '<input class="dispatch_textbox" id="admin_settings_status_text_N" type="text" style="width:100%" />';
		InsertText += '</div>';
		InsertText += '<div style="float:left;width:30%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<input id="admin_settings_status_bg_N" type="color" style="width: 90%" value="#000000" />';
		InsertText += '</div>';
		InsertText += '<div style="float:left;width:30%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<input id="admin_settings_status_fore_N" type="color" style="width: 90%" value="#000000" />';
		InsertText += '</div>';
		InsertText += '<div style="margin-bottom:10px;float:left;width:13%;font-size:14px;font-family:Arial;color:white;font-weight:bold;text-align:center">';
		
		InsertText += '</div>';
		
		InsertText += '<div style="height:40px;float:left;width:99%;font-size:14px;font-family:Arial;color:white;text-align:center"></div>';
		
		InsertText += '<div style="float:left;width:24%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<span id="admin_settings_status_R" style="padding: 9px 9px; background: white; border-radius: 5px; font-size: 18px; color: black; font-family: Arial">#</span>';
			InsertText += '<br /><br />';
			InsertText += '<input class="dispatch_textbox" id="admin_settings_status_text_R" type="text" style="width:100%" />';
		InsertText += '</div>';
		InsertText += '<div style="float:left;width:30%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<input id="admin_settings_status_bg_R" type="color" style="width: 90%" value="#000000" />';
		InsertText += '</div>';
		InsertText += '<div style="float:left;width:30%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<input id="admin_settings_status_fore_R" type="color" style="width: 90%" value="#000000" />';
		InsertText += '</div>';
		InsertText += '<div style="margin-bottom:10px;float:left;width:13%;font-size:14px;font-family:Arial;color:white;font-weight:bold;text-align:center">';
		
		InsertText += '</div>';
		
		InsertText += '<div style="height:40px;float:left;width:99%;font-size:14px;font-family:Arial;color:white;text-align:center"></div>';
		
		InsertText += '<div style="float:left;width:24%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<span id="admin_settings_status_C" style="padding: 9px 9px; background: white; border-radius: 5px; font-size: 18px; color: black; font-family: Arial">C</span>';
			InsertText += '<br /><br />';
			InsertText += '<input class="dispatch_textbox" id="admin_settings_status_text_C" type="text" style="width:100%" />';
		InsertText += '</div>';
		InsertText += '<div style="float:left;width:30%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<input id="admin_settings_status_bg_C" type="color" style="width: 90%" value="#000000" />';
		InsertText += '</div>';
		InsertText += '<div style="float:left;width:30%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<input id="admin_settings_status_fore_C" type="color" style="width: 90%" value="#000000" />';
		InsertText += '</div>';
		InsertText += '<div style="margin-bottom:10px;float:left;width:13%;font-size:14px;font-family:Arial;color:white;font-weight:bold;text-align:center">';
		
		InsertText += '</div>';
		
		InsertText += '<div style="height:40px;float:left;width:99%;font-size:14px;font-family:Arial;color:white;text-align:center"></div>';
		
		InsertText += '<div style="float:left;width:24%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<span id="admin_settings_status_E" style="padding: 9px 9px; background: white; border-radius: 5px; font-size: 18px; color: black; font-family: Arial">E</span>';
			InsertText += '<br /><br />';
			InsertText += '<input class="dispatch_textbox" id="admin_settings_status_text_E" type="text" style="width:100%" />';
		InsertText += '</div>';
		InsertText += '<div style="float:left;width:30%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<input id="admin_settings_status_bg_E" type="color" style="width: 90%" value="#000000" />';
		InsertText += '</div>';
		InsertText += '<div style="float:left;width:30%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<input id="admin_settings_status_fore_E" type="color" style="width: 90%" value="#000000" />';
		InsertText += '</div>';
		InsertText += '<div style="margin-bottom:10px;float:left;width:13%;font-size:14px;font-family:Arial;color:white;font-weight:bold;text-align:center">';
		
		InsertText += '</div>';
		
		InsertText += '<div style="height:40px;float:left;width:99%;font-size:14px;font-family:Arial;color:white;text-align:center"></div>';
		
		InsertText += '<div style="float:left;width:24%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<span id="admin_settings_status_F" style="padding: 9px 9px; background: white; border-radius: 5px; font-size: 18px; color: black; font-family: Arial">F</span>';
			InsertText += '<br /><br />';
			InsertText += '<input class="dispatch_textbox" id="admin_settings_status_text_F" type="text" style="width:100%" />';
		InsertText += '</div>';
		InsertText += '<div style="float:left;width:30%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<input id="admin_settings_status_bg_F" type="color" style="width: 90%" value="#000000" />';
		InsertText += '</div>';
		InsertText += '<div style="float:left;width:30%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<input id="admin_settings_status_fore_F" type="color" style="width: 90%" value="#000000" />';
		InsertText += '</div>';
		InsertText += '<div style="margin-bottom:10px;float:left;width:13%;font-size:14px;font-family:Arial;color:white;font-weight:bold;text-align:center">';
		
		InsertText += '</div>';
		
		InsertText += '<div style="height:40px;float:left;width:99%;font-size:14px;font-family:Arial;color:white;text-align:center"></div>';
		
		InsertText += '<div style="float:left;width:24%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<span id="admin_settings_status_H" style="padding: 9px 9px; background: white; border-radius: 5px; font-size: 18px; color: black; font-family: Arial">H</span>';
			InsertText += '<br /><br />';
			InsertText += '<input class="dispatch_textbox" id="admin_settings_status_text_H" type="text" style="width:100%" />';
		InsertText += '</div>';
		InsertText += '<div style="float:left;width:30%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<input id="admin_settings_status_bg_H" type="color" style="width: 90%" value="#000000" />';
		InsertText += '</div>';
		InsertText += '<div style="float:left;width:30%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<input id="admin_settings_status_fore_H" type="color" style="width: 90%" value="#000000" />';
		InsertText += '</div>';
		InsertText += '<div style="margin-bottom:10px;float:left;width:13%;font-size:14px;font-family:Arial;color:white;font-weight:bold;text-align:center">';
		
		InsertText += '</div>';
		
		InsertText += '<div style="height:40px;float:left;width:99%;font-size:14px;font-family:Arial;color:white;text-align:center"></div>';
		
		InsertText += '<div style="float:left;width:24%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<span id="admin_settings_status_J" style="padding: 9px 9px; background: white; border-radius: 5px; font-size: 18px; color: black; font-family: Arial">J</span>';
			InsertText += '<br /><br />';
			InsertText += '<input class="dispatch_textbox" id="admin_settings_status_text_J" type="text" style="width:100%" />';
		InsertText += '</div>';
		InsertText += '<div style="float:left;width:30%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<input id="admin_settings_status_bg_J" type="color" style="width: 90%" value="#000000" />';
		InsertText += '</div>';
		InsertText += '<div style="float:left;width:30%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<input id="admin_settings_status_fore_J" type="color" style="width: 90%" value="#000000" />';
		InsertText += '</div>';
		InsertText += '<div style="margin-bottom:10px;float:left;width:13%;font-size:14px;font-family:Arial;color:white;font-weight:bold;text-align:center">';
		
		InsertText += '</div>';
		
		InsertText += '<div style="height:40px;float:left;width:99%;font-size:14px;font-family:Arial;color:white;text-align:center"></div>';
		
		InsertText += '<div style="float:left;width:24%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<span id="admin_settings_status_L" style="padding: 9px 9px; background: white; border-radius: 5px; font-size: 18px; color: black; font-family: Arial">L</span>';
			InsertText += '<br /><br />';
			InsertText += '<input class="dispatch_textbox" id="admin_settings_status_text_L" type="text" style="width:100%" />';
		InsertText += '</div>';
		InsertText += '<div style="float:left;width:30%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<input id="admin_settings_status_bg_L" type="color" style="width: 90%" value="#000000" />';
		InsertText += '</div>';
		InsertText += '<div style="float:left;width:30%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<input id="admin_settings_status_fore_L" type="color" style="width: 90%" value="#000000" />';
		InsertText += '</div>';
		InsertText += '<div style="margin-bottom:10px;float:left;width:13%;font-size:14px;font-family:Arial;color:white;font-weight:bold;text-align:center">';
		
		InsertText += '</div>';
		
		InsertText += '<div style="height:40px;float:left;width:99%;font-size:14px;font-family:Arial;color:white;text-align:center"></div>';
		
		InsertText += '<div style="float:left;width:24%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<span id="admin_settings_status_c" style="padding: 9px 9px; background: white; border-radius: 5px; font-size: 18px; color: black; font-family: Arial">c</span>';
			InsertText += '<br /><br />';
			InsertText += '<input class="dispatch_textbox" id="admin_settings_status_text_c" type="text" style="width:100%" />';
		InsertText += '</div>';
		InsertText += '<div style="float:left;width:30%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<input id="admin_settings_status_bg_c" type="color" style="width: 90%" value="#000000" />';
		InsertText += '</div>';
		InsertText += '<div style="float:left;width:30%;font-size:14px;font-family:Arial;color:white;text-align:center">';
			InsertText += '<input id="admin_settings_status_fore_c" type="color" style="width: 90%" value="#000000" />';
		InsertText += '</div>';
		InsertText += '<div style="margin-bottom:10px;float:left;width:13%;font-size:14px;font-family:Arial;color:white;font-weight:bold;text-align:center">';
		
		InsertText += '</div>';
		
		InsertText += '<div style="height:40px;float:left;width:99%;font-size:14px;font-family:Arial;color:white;text-align:center"></div>';
		
		if (job != "general")
		{
			InsertText += '<div style="margin-bottom:10px;float:left;width:45%;font-size:14px;font-family:Arial;color:white;font-weight:bold;text-align:center">';
				InsertText += '<button id="admin_settings_status_reset" style="cursor:pointer; width:90%;height:30px;border-radius: 5px; background:darkred; border: thin solid white; color:white;font-family:Arial;font-size:16px;"><i class="fa-solid fa-trash"></i> Zurücksetzen</button>';
			InsertText += '</div>';
		}
		
		InsertText += '<div style="margin-bottom:10px;float:right;width:45%;font-size:14px;font-family:Arial;color:white;font-weight:bold;text-align:center">';
			InsertText += '<button id="admin_settings_status_save" style="cursor:pointer; width:90%;height:30px;border-radius: 5px; background:green; border: thin solid white; color:white;font-family:Arial;font-size:16px;"><i class="fa-solid fa-floppy-disk"></i>  Speichern</button>';
		InsertText += '</div>';
		
		document.getElementById("admin_middle").innerHTML = InsertText;
		
		for (var i = 0; i < 10; i ++)
		{
			document.getElementById("admin_settings_status_text_" + i).value = statustext["status" + i]
			document.getElementById("admin_settings_status_bg_" + i).value = statuscolor["status" + i].background
			document.getElementById("admin_settings_status_fore_" + i).value = statuscolor["status" + i].forecolor
			document.getElementById("admin_settings_status_" + i).style.background = statuscolor["status" + i].background
			document.getElementById("admin_settings_status_" + i).style.color = statuscolor["status" + i].forecolor
			document.getElementById("admin_settings_status_bg_" + i).addEventListener("change", AdministrationStatusTextColorRefresh);	
			document.getElementById("admin_settings_status_fore_" + i).addEventListener("change", AdministrationStatusTextColorRefresh);
		}
		
		document.getElementById("admin_settings_status_text_N").value = statustext.statusN
		document.getElementById("admin_settings_status_bg_N").value = statuscolor.statusN.background
		document.getElementById("admin_settings_status_fore_N").value = statuscolor.statusN.forecolor
		document.getElementById("admin_settings_status_N").style.background = statuscolor.statusN.background
		document.getElementById("admin_settings_status_N").style.color = statuscolor.statusN.forecolor
		
		document.getElementById("admin_settings_status_text_R").value = statustext.statusR
		document.getElementById("admin_settings_status_bg_R").value = statuscolor.statusR.background
		document.getElementById("admin_settings_status_fore_R").value = statuscolor.statusR.forecolor
		document.getElementById("admin_settings_status_R").style.background = statuscolor.statusR.background
		document.getElementById("admin_settings_status_R").style.color = statuscolor.statusR.forecolor
		
		document.getElementById("admin_settings_status_text_C").value = statustext.statusC
		document.getElementById("admin_settings_status_bg_C").value = statuscolor.statusC.background
		document.getElementById("admin_settings_status_fore_C").value = statuscolor.statusC.forecolor
		document.getElementById("admin_settings_status_C").style.background = statuscolor.statusC.background
		document.getElementById("admin_settings_status_C").style.color = statuscolor.statusC.forecolor
		
		document.getElementById("admin_settings_status_text_E").value = statustext.statusE
		document.getElementById("admin_settings_status_bg_E").value = statuscolor.statusE.background
		document.getElementById("admin_settings_status_fore_E").value = statuscolor.statusE.forecolor
		document.getElementById("admin_settings_status_E").style.background = statuscolor.statusE.background
		document.getElementById("admin_settings_status_E").style.color = statuscolor.statusE.forecolor
		
		document.getElementById("admin_settings_status_text_F").value = statustext.statusF
		document.getElementById("admin_settings_status_bg_F").value = statuscolor.statusF.background
		document.getElementById("admin_settings_status_fore_F").value = statuscolor.statusF.forecolor
		document.getElementById("admin_settings_status_F").style.background = statuscolor.statusF.background
		document.getElementById("admin_settings_status_F").style.color = statuscolor.statusF.forecolor
		
		document.getElementById("admin_settings_status_text_H").value = statustext.statusH
		document.getElementById("admin_settings_status_bg_H").value = statuscolor.statusH.background
		document.getElementById("admin_settings_status_fore_H").value = statuscolor.statusH.forecolor
		document.getElementById("admin_settings_status_H").style.background = statuscolor.statusH.background
		document.getElementById("admin_settings_status_H").style.color = statuscolor.statusH.forecolor
		
		document.getElementById("admin_settings_status_text_J").value = statustext.statusJ
		document.getElementById("admin_settings_status_bg_J").value = statuscolor.statusJ.background
		document.getElementById("admin_settings_status_fore_J").value = statuscolor.statusJ.forecolor
		document.getElementById("admin_settings_status_J").style.background = statuscolor.statusJ.background
		document.getElementById("admin_settings_status_J").style.color = statuscolor.statusJ.forecolor
		
		document.getElementById("admin_settings_status_text_J").value = statustext.statusJ
		document.getElementById("admin_settings_status_bg_J").value = statuscolor.statusJ.background
		document.getElementById("admin_settings_status_fore_J").value = statuscolor.statusJ.forecolor
		document.getElementById("admin_settings_status_J").style.background = statuscolor.statusJ.background
		document.getElementById("admin_settings_status_J").style.color = statuscolor.statusJ.forecolor
		
		document.getElementById("admin_settings_status_text_L").value = statustext.statusL
		document.getElementById("admin_settings_status_bg_L").value = statuscolor.statusL.background
		document.getElementById("admin_settings_status_fore_L").value = statuscolor.statusL.forecolor
		document.getElementById("admin_settings_status_L").style.background = statuscolor.statusL.background
		document.getElementById("admin_settings_status_L").style.color = statuscolor.statusL.forecolor
		
		document.getElementById("admin_settings_status_text_c").value = statustext.statusc
		document.getElementById("admin_settings_status_bg_c").value = statuscolor.statusc.background
		document.getElementById("admin_settings_status_fore_c").value = statuscolor.statusc.forecolor
		document.getElementById("admin_settings_status_c").style.background = statuscolor.statusc.background
		document.getElementById("admin_settings_status_c").style.color = statuscolor.statusc.forecolor
			
		document.getElementById("admin_settings_status_bg_N").addEventListener("change", AdministrationStatusTextColorRefresh);	
		document.getElementById("admin_settings_status_fore_N").addEventListener("change", AdministrationStatusTextColorRefresh);	
		document.getElementById("admin_settings_status_bg_R").addEventListener("change", AdministrationStatusTextColorRefresh);	
		document.getElementById("admin_settings_status_fore_R").addEventListener("change", AdministrationStatusTextColorRefresh);	
		document.getElementById("admin_settings_status_bg_C").addEventListener("change", AdministrationStatusTextColorRefresh);	
		document.getElementById("admin_settings_status_fore_C").addEventListener("change", AdministrationStatusTextColorRefresh);	
		document.getElementById("admin_settings_status_bg_E").addEventListener("change", AdministrationStatusTextColorRefresh);	
		document.getElementById("admin_settings_status_fore_E").addEventListener("change", AdministrationStatusTextColorRefresh);	
		document.getElementById("admin_settings_status_bg_F").addEventListener("change", AdministrationStatusTextColorRefresh);	
		document.getElementById("admin_settings_status_fore_F").addEventListener("change", AdministrationStatusTextColorRefresh);	
		document.getElementById("admin_settings_status_bg_H").addEventListener("change", AdministrationStatusTextColorRefresh);	
		document.getElementById("admin_settings_status_fore_H").addEventListener("change", AdministrationStatusTextColorRefresh);		
		document.getElementById("admin_settings_status_bg_J").addEventListener("change", AdministrationStatusTextColorRefresh);	
		document.getElementById("admin_settings_status_fore_J").addEventListener("change", AdministrationStatusTextColorRefresh);	
		document.getElementById("admin_settings_status_bg_L").addEventListener("change", AdministrationStatusTextColorRefresh);	
		document.getElementById("admin_settings_status_fore_L").addEventListener("change", AdministrationStatusTextColorRefresh);	
		document.getElementById("admin_settings_status_bg_c").addEventListener("change", AdministrationStatusTextColorRefresh);	
		document.getElementById("admin_settings_status_fore_c").addEventListener("change", AdministrationStatusTextColorRefresh);	
		
		AdministrationStatusTextColorRefresh()
		
		if (job == "general")
		{
			var StatusBereit = StatusFree.split(",");
			
			for (var i=0; i < StatusBereit.length; i++)
			{
				document.getElementById("admin_settings_status_ready_" + StatusBereit[i]).checked=true;
			}	
		}
		else
		{
			for (var i=0; i < 10; i++)
			{
				document.getElementById('admin_settings_status_div_ready_' + i).style.display="none";
			}					
		}	
		
		$("#admin_settings_status_reset").click(function (e)
		{		
			$.post("https://emergencydispatch/admin_settings_status_text_color_reset", JSON.stringify({
			}));
			
			e.preventDefault(); // Prevent form from submitting
			return
		})	
		
		$("#admin_settings_status_save").click(function (e)
		{
			for (var i = 0; i < 10; i ++)
			{
				statustext["status" + i] = document.getElementById("admin_settings_status_text_" + i).value
				statuscolor["status" + i].background = document.getElementById("admin_settings_status_bg_" + i).value
				statuscolor["status" + i].forecolor = document.getElementById("admin_settings_status_fore_" + i).value
			}
			statustext["statusN"] = document.getElementById("admin_settings_status_text_N").value
			statuscolor["statusN"].background = document.getElementById("admin_settings_status_bg_N").value
			statuscolor["statusN"].forecolor = document.getElementById("admin_settings_status_fore_N").value
			statustext["statusR"] = document.getElementById("admin_settings_status_text_R").value
			statuscolor["statusR"].background = document.getElementById("admin_settings_status_bg_R").value
			statuscolor["statusR"].forecolor = document.getElementById("admin_settings_status_fore_R").value
			statustext["statusC"] = document.getElementById("admin_settings_status_text_C").value
			statuscolor["statusC"].background = document.getElementById("admin_settings_status_bg_C").value
			statuscolor["statusC"].forecolor = document.getElementById("admin_settings_status_fore_C").value
			statustext["statusE"] = document.getElementById("admin_settings_status_text_E").value
			statuscolor["statusE"].background = document.getElementById("admin_settings_status_bg_E").value
			statuscolor["statusE"].forecolor = document.getElementById("admin_settings_status_fore_E").value
			statustext["statusF"] = document.getElementById("admin_settings_status_text_F").value
			statuscolor["statusF"].background = document.getElementById("admin_settings_status_bg_F").value
			statuscolor["statusF"].forecolor = document.getElementById("admin_settings_status_fore_F").value
			statustext["statusH"] = document.getElementById("admin_settings_status_text_H").value
			statuscolor["statusH"].background = document.getElementById("admin_settings_status_bg_H").value
			statuscolor["statusH"].forecolor = document.getElementById("admin_settings_status_fore_H").value
			statustext["statusJ"] = document.getElementById("admin_settings_status_text_J").value
			statuscolor["statusJ"].background = document.getElementById("admin_settings_status_bg_J").value
			statuscolor["statusJ"].forecolor = document.getElementById("admin_settings_status_fore_J").value
			statustext["statusL"] = document.getElementById("admin_settings_status_text_L").value
			statuscolor["statusL"].background = document.getElementById("admin_settings_status_bg_L").value
			statuscolor["statusL"].forecolor = document.getElementById("admin_settings_status_fore_L").value
			statustext["statusc"] = document.getElementById("admin_settings_status_text_c").value
			statuscolor["statusc"].background = document.getElementById("admin_settings_status_bg_c").value
			statuscolor["statusc"].forecolor = document.getElementById("admin_settings_status_fore_c").value
				
			var StatusBereit = "";
			
			if (job == "general")
			{
				for (var i=0; i < 10; i++)
				{
					if (document.getElementById("admin_settings_status_ready_" + i).checked == true)
					{
						if (StatusBereit == "")
						{
							StatusBereit = i
						}
						else
						{
							StatusBereit = StatusBereit + "," + i
						}
					}
				}
			}
				
			$.post("https://emergencydispatch/admin_settings_status_text_color_save", JSON.stringify({
				job: job,
				statustext: statustext,
				statuscolor: statuscolor,
				bereit: StatusBereit
			}));
			
			e.preventDefault(); // Prevent form from submitting
			return
		})	
	}
	
	function AdministrationStatusTextColorRefresh()
	{
		for (var i = 0; i < 10; i ++)
		{
		document.getElementById("admin_settings_status_" + i).style.background = document.getElementById("admin_settings_status_bg_" + i).value
		document.getElementById("admin_settings_status_" + i).style.color = document.getElementById("admin_settings_status_fore_" + i).value
		}
		
		document.getElementById("admin_settings_status_N").style.background = document.getElementById("admin_settings_status_bg_N").value
		document.getElementById("admin_settings_status_N").style.color = document.getElementById("admin_settings_status_fore_N").value
		document.getElementById("admin_settings_status_R").style.background = document.getElementById("admin_settings_status_bg_R").value
		document.getElementById("admin_settings_status_R").style.color = document.getElementById("admin_settings_status_fore_R").value
		document.getElementById("admin_settings_status_C").style.background = document.getElementById("admin_settings_status_bg_C").value
		document.getElementById("admin_settings_status_C").style.color = document.getElementById("admin_settings_status_fore_C").value
		document.getElementById("admin_settings_status_E").style.background = document.getElementById("admin_settings_status_bg_E").value
		document.getElementById("admin_settings_status_E").style.color = document.getElementById("admin_settings_status_fore_E").value
		document.getElementById("admin_settings_status_F").style.background = document.getElementById("admin_settings_status_bg_F").value
		document.getElementById("admin_settings_status_F").style.color = document.getElementById("admin_settings_status_fore_F").value
		document.getElementById("admin_settings_status_H").style.background = document.getElementById("admin_settings_status_bg_H").value
		document.getElementById("admin_settings_status_H").style.color = document.getElementById("admin_settings_status_fore_H").value
		document.getElementById("admin_settings_status_J").style.background = document.getElementById("admin_settings_status_bg_J").value
		document.getElementById("admin_settings_status_J").style.color = document.getElementById("admin_settings_status_fore_J").value
		document.getElementById("admin_settings_status_L").style.background = document.getElementById("admin_settings_status_bg_L").value
		document.getElementById("admin_settings_status_L").style.color = document.getElementById("admin_settings_status_fore_L").value
		document.getElementById("admin_settings_status_c").style.background = document.getElementById("admin_settings_status_bg_c").value
		document.getElementById("admin_settings_status_c").style.color = document.getElementById("admin_settings_status_fore_c").value
		
	}
	
	function AdminMain(bool, rechte, log)
	{
		if (bool)
		{
			AdminRechte = rechte;
			
			$("#administration").show();	

			var InsertText = '<center>';
			InsertText += '<div style="width: 100%; height: 5px"></div>';
			InsertText += '<center><img src="img/emergencydispatch.png" style="width: 90%" /><br /><label style="font-size:24px;font-family:Arial;color:white;font-style:italic">Administration</label></center>';
			InsertText += '<hr>';
			InsertText += '<div class="sidenav" style="width:100%">';				
				InsertText += '<button id="admin_start" type="submit">Startseite</button>';				
				InsertText += '<div id="admin_closed_section">';
					//InsertText += '<button class="dropdown-btn">Rechteverwaltung';
					//	InsertText += '<i class="fa fa-caret-down"></i>';
					//InsertText += '</button>';
					//InsertText += '<div class="dropdown-container" style="display:none">';
					//	InsertText += '<button id="admin_admin_managment" type="submit">Admins verwalten</button>';
					//	InsertText += '<button id="admin_job_managment" type="submit">Job-Manager verwalten</button>';
					//InsertText += '</div>';	
					
					InsertText += '<button id="admin_general_settings" type="submit">Allgemeine Einstellungen</button>';
					InsertText += '<button id="admin_overview_jobs" type="submit">Übersicht Jobs</button>';
					InsertText += '<button id="admin_overview_voice" type="submit">Übersicht Funk</button>';
					InsertText += '<button id="admin_overview_departments" type="submit">Übersicht Wachen</button>';
					InsertText += '<button id="admin_overview_vehicletypes" type="submit">Übersicht Fahrzeugtypen</button>';
					InsertText += '<button id="admin_overview_vehicles" type="submit">Übersicht Fahrzeuge</button>';
					InsertText += '<button id="admin_overview_alarmcodes" type="submit">Übersicht Stichworte</button>';
					InsertText += '<button id="admin_overview_volunteering" type="submit">Übersicht Ehrenamt</button>';
					InsertText += '<button id="admin_overview_dispatches" type="submit">Übersicht Einsätze</button>';
					InsertText += '<button id="admin_pager_configurator" type="submit">Melder Konfigurator</button>';
					InsertText += '<button id="admin_overview_poi" type="submit">Übersicht POI</button>';
					InsertText += '<button id="admin_overview_hospital" type="submit">Übersicht Krankenhäuser</button>';
					InsertText += '<button id="admin_overview_logs" type="submit">Übersicht Logs</button>';
					
				InsertText += '</div>';	
			InsertText += '</div>';	
			
			InsertText += '</center>';	
			
			$("#admin_left").empty().append(InsertText);		
			
			var searchEles = document.getElementById("admin_closed_section").children;
			for(var i = 0; i < searchEles.length; i++) {
				if (searchEles[i].className != "dropdown-btn" && searchEles[i].className != "dropdown-container") {
				searchEles[i].style.display = "none"; }
				
				for(var r = 0; r < rechte.length; r++)
				{
					if (rechte[r] == "*" || rechte[r] == searchEles[i].id)
					{
						searchEles[i].style.display = "block";
					}
				}
				
				if (searchEles[i].className == "dropdown-container")
				{
					searchEles[i].style.display = "none";
					
					var searchEles2 = searchEles[i].children;
					for(var i = 0; i < searchEles2.length; i++) {
						if (searchEles2[i].className != "dropdown-btn" && searchEles2[i].className != "dropdown-container") {
						searchEles2[i].style.display = "none"; }
						
						for(var r = 0; r < rechte.length; r++)
						{
							if (rechte[r] == "*" || rechte[r] == searchEles2[i].id)
							{
								searchEles2[i].style.display = "block";
							}
						}
					}
				}
			}
			
			Initialize_Dropdown();
							
			$("#admin_overview_dispatches").click(function (e) {		
				$.post("https://emergencydispatch/admin_overview_dispatches_load", JSON.stringify({
				}));
				
				e.preventDefault(); // Prevent form from submitting
				return
			})		
							
			$("#admin_overview_poi").click(function (e) {		
				$.post("https://emergencydispatch/admin_overview_poi_load", JSON.stringify({
				}));
				
				e.preventDefault(); // Prevent form from submitting
				return
			})	
							
			$("#admin_overview_hospital").click(function (e) {		
				$.post("https://emergencydispatch/admin_overview_hospital_load", JSON.stringify({
				}));
				
				e.preventDefault(); // Prevent form from submitting
				return
			})			
							
			$("#admin_overview_jobs").click(function (e) {		
				$.post("https://emergencydispatch/admin_overview_jobs_load", JSON.stringify({
				}));
				
				e.preventDefault(); // Prevent form from submitting
				return
			})				
							
			$("#admin_overview_logs").click(function (e) {		
				$.post("https://emergencydispatch/admin_overview_logs_load", JSON.stringify({
				}));
				
				e.preventDefault(); // Prevent form from submitting
				return
			})			
			
			$("#admin_overview_vehicles").click(function (e) {		
				$.post("https://emergencydispatch/admin_overview_vehicles_load", JSON.stringify({
				}));
				
				e.preventDefault(); // Prevent form from submitting
				return
			})		
			
			$("#admin_overview_vehicletypes").click(function (e) {		
				$.post("https://emergencydispatch/admin_overview_vehicletypes_load", JSON.stringify({
				}));
				
				e.preventDefault(); // Prevent form from submitting
				return
			})
							
			$("#admin_overview_voice").click(function (e) {		
				$.post("https://emergencydispatch/admin_overview_voice_load", JSON.stringify({
				}));
				
				e.preventDefault(); // Prevent form from submitting
				return
			})
							
			$("#admin_overview_departments").click(function (e) {		
				$.post("https://emergencydispatch/admin_overview_departments_load", JSON.stringify({
				}));
				
				e.preventDefault(); // Prevent form from submitting
				return
			})
							
			$("#admin_overview_volunteering").click(function (e) {		
				$.post("https://emergencydispatch/admin_overview_volunteering_load", JSON.stringify({
				}));
				
				e.preventDefault(); // Prevent form from submitting
				return
			})
							
			$("#admin_overview_alarmcodes").click(function (e) {		
				$.post("https://emergencydispatch/admin_overview_alarmcodes_load", JSON.stringify({
				}));
				
				e.preventDefault(); // Prevent form from submitting
				return
			})
							
			$("#admin_general_settings").click(function (e) {		
				$.post("https://emergencydispatch/admin_general_settings_load", JSON.stringify({
				}));
				
				e.preventDefault(); // Prevent form from submitting
				return
			})
							
			$("#admin_pager_configurator").click(function (e) {		
				$.post("https://emergencydispatch/admin_pager_configurator", JSON.stringify({
				}));
				
				e.preventDefault(); // Prevent form from submitting
				return
			})
			
			document.getElementById("admin_middle").innerHTML = "";	//Admin Startseite!!!!
		}
		else
		{
			$("#administration").hide();	
		}
	}
	
	function LST_Ereignisliste_laden(liste)
	{
		var InsertText = "";
		
		for (var i = 0; i < liste.length; i ++)
		{
			var item_bg = "#888"
			var item_color = "black"
				
			if (liste[i].ereignis == "Prio. Sprechwunsch")
			{ item_bg = "darkred"; item_color = "white"; }
			if (liste[i].ereignis == "Sprechwunsch")
			{ item_bg = "#1154A2"; item_color = "white"; }
			if (liste[i].ereignis == "Einzelruf")
			{ item_bg = "#FFA500"; item_color = "white"; }
			if (liste[i].ereignis == "N O T R U F")
			{ item_bg = "red"; item_color = "white"; }
				
			InsertText += '<div vehicle="' + liste[i].vehicleid + '" ereignis = "' + liste[i].ereignis + '" id="leitstelle_ereignis_' + liste[i].id + '" style="float:left;padding:10px 10px;width:150px;margin:10px 10px;background:' + item_bg + ';color:' + item_color + ';border-radius:5px;cursor:pointer;">'
				InsertText += '<b vehicle="' + liste[i].vehicleid + '" ereignis = "' + liste[i].ereignis + '" id="b_leitstelle_ereignis_' + liste[i].id + '" >' + liste[i].ereignis + '</b><br />'
				InsertText += liste[i].vehicle + '<br />';
				InsertText += "(" + liste[i].time + " Uhr)"
			InsertText += '</div>';	
			
		}
		
		document.getElementById("leitstelle_ereignisliste").innerHTML = InsertText;
		
		for (var i = 0; i < liste.length; i ++)
		{
			$("#leitstelle_ereignis_" + liste[i].id).click(function (e) {				
				e.preventDefault(); // Prevent form from submitting
				
				if (e.target.getAttribute("ereignis") == "Einzelruf")
				{
					$.post("https://emergencydispatch/ctl_einzelruf", JSON.stringify({
						anruftype: "vehicle",
						fahrzeug: e.target.getAttribute("vehicle")
					}));
				}
				else if (e.target.getAttribute("ereignis") == "Pause beendet")
				{
					$.post("https://emergencydispatch/leitstelle_pause_ende", JSON.stringify({
						fahrzeug: e.target.getAttribute("vehicle")
					}));
				}
				else if (e.target.getAttribute("ereignis") == "Meldestapel")
				{
					$.post("https://emergencydispatch/einsatz_laden", JSON.stringify({
						number: e.target.getAttribute("vehicle")
					}));
					$.post("https://emergencydispatch/meldestapel_erledigt", JSON.stringify({
						number: e.target.getAttribute("vehicle")
					}));
				}
				else
				{
					$.post("https://emergencydispatch/ctl_sprechwunsch", JSON.stringify({
						fahrzeug: e.target.getAttribute("vehicle")
					}));
				}
				
				$.post("https://emergencydispatch/leitstelle_ereignis_delete", JSON.stringify({
					id: e.target.getAttribute("vehicle")
				}));
				
				return
			})	
			$("#b_leitstelle_ereignis_" + liste[i].id).click(function (e) {				
				e.preventDefault(); // Prevent form from submitting
				
				if (e.target.getAttribute("ereignis") == "Einzelruf")
				{
					$.post("https://emergencydispatch/ctl_einzelruf", JSON.stringify({
						anruftype: "vehicle",
						fahrzeug: e.target.getAttribute("vehicle")
					}));
				}
				else if (e.target.getAttribute("ereignis") == "Pause beendet")
				{
					$.post("https://emergencydispatch/leitstelle_pause_ende", JSON.stringify({
						fahrzeug: e.target.getAttribute("vehicle")
					}));
				}
				else if (e.target.getAttribute("ereignis") == "Meldestapel")
				{
					$.post("https://emergencydispatch/einsatz_laden", JSON.stringify({
						number: e.target.getAttribute("vehicle")
					}));
					$.post("https://emergencydispatch/meldestapel_erledigt", JSON.stringify({
						number: e.target.getAttribute("vehicle")
					}));
				}
				else
				{
					$.post("https://emergencydispatch/ctl_sprechwunsch", JSON.stringify({
						fahrzeug: e.target.getAttribute("vehicle")
					}));
				}
				
				$.post("https://emergencydispatch/leitstelle_ereignis_delete", JSON.stringify({
					id: e.target.getAttribute("vehicle")
				}));
				
				return
			})	
		}
	}
	
    function LeitstelleMain(bool, statusoverview, newmessage, dispatchlist, sdsfahrzeug, sdsnachricht, tempvehicle) {
        if (bool) {
			document.getElementById("leitstelle_ereignisliste").innerHTML = "";
			
            $("#leitstelle_main").show();
            $("leitstelle_right").empty().append('');	
            $("leitstelle_middle").empty().append('');	
			
			if (tempvehicle == false) { document.getElementById("new_temp_veh").style.display="none"; }
			else{ document.getElementById("new_temp_veh").style.display=""; }
			
			if (IsControl == false) { document.getElementById("leitstelle_anrufleitungen").style.display = "none"; document.getElementById("leitstelle_anruf_ui").style.display = "none"; document.getElementById("ctl_status").style.visibility = "hidden"; document.getElementById("btn_ctl_map").style.display="none"; }
			else{ document.getElementById("leitstelle_anrufleitungen").style.display = ""; document.getElementById("leitstelle_anruf_ui").style.display = ""; document.getElementById("ctl_status").style.visibility = "visible"; document.getElementById("btn_ctl_map").style.display=""; }
			
			SDSFahrzeug = sdsfahrzeug;
			SDSNachricht = sdsnachricht;
			
			EinsatzlisteLaden = true;
			$.post("https://emergencydispatch/einsatzliste_laden", JSON.stringify({
			}));
			
			Initialize_Dropdown();
        } else {            
            $("#leitstelle_main").hide();
        }
    }
	
	function AdminMemberOnline(memberlist, adminlog)
	{
		var InsertText = '<div style="width: 100%; height: 10px"></div><center><h2>Online Liste</h2></center><br />';  
		
		if(memberlist.length > 0)
		{
			InsertText += '<table id="tabelle"><tr><th>Name</th><th>Aktion</th><th>Funkart<br />Funkkanal</th></tr>';
							
			for (var i = 0; i < memberlist.length; i ++)
			{
				InsertText += '<tr><td>' + memberlist[i].name + '</td><td>' + memberlist[i].action + '</td><td>' + memberlist[i].funkart + '<br />' + memberlist[i].funkkanal + '</td></tr>';		
			}
			InsertText += '</table>';
		}
		else
		{
			InsertText += '<span id="error">Niemand online!</span><br />';
		}
		
		if (document.getElementById("admin_overview_logs").style.display == "block")
		{
			InsertText += '<br /><hr><div style="width: 100%; height: 10px"></div><center><h2>Letzte 5 Log Einträge</h2></center><br />';  
		
			var logcount = 5;
			
			if (adminlog.length > 0)
			{
				adminlog.reverse()
				if (adminlog.length < 5)
				{
					logcount = adminlog.length
				}
				
				for (var i=0;i < logcount; i++)
				{
					InsertText += '<div style="height:70px;padding: 5px 5px;border-radius: 5px; border: thin solid white; font-size: 14px;text-align: left;width: 100%, margin: auto auto;"><div style="width:100%;float:left;margin-bottom:20px;"><span style="font-weight:bold">' + adminlog[i].part + ':</span><br />' + adminlog[i].description + '</div><div style="float:left;width:45%">' + adminlog[i].nickname + '</div><div style="float:right;width:45%;text-align:right;font-size: 10px">' + adminlog[i].date + ', ' + adminlog[i].time + ' Uhr</div></div><br />';					
				}
			}
			else
			{
				InsertText += '<span id="error">Keine Einträge gefunden!</span>';
			}
		}
		
		$('#admin_right').empty().append(InsertText);	
	}
	
    function MemberOnline(value, dispatcherlist, memberlist, no_online, member, action, jobs, control, offduty, funk)
	{
		var InsertText = ''
		
		if (funk.length > 0)
		{
			InsertText += '<div id="ctl_funk_dropdown" style="cursor:pointer;float:left;width:100%;margin-top:10px;font-weight:bold;font-size:24px;color:#818181;text-align:center;padding-bottom:5px;border-bottom:thin solid #818181;border-width:2px;">Funk:'
				var Icon = "fa fa-caret-down"
				if (LeitstelleFunkOpen == "none") { Icon = "fa fa-caret-left" }
				InsertText += '<i class="' + Icon + '"></i>';
			InsertText += '</div>'
			
			InsertText += '<div id="ctl_funk" style="float:left;width:100%;margin-top:10px;display:' + LeitstelleFunkOpen + '">';
			
				InsertText += '<div style="float:left;width:100%;height:14px;margin-top:10px;">';
					InsertText += '<div id = "ctl_funk_offen" style="margin-left:5px;float:right;width:14px;height:14px;background:transparent;border-radius:50%"></div>'
					InsertText += '<div id = "ctl_funk_aktiv" style="margin-left:5px;float:right;width:14px;height:14px;background:transparent;border-radius:50%"></div>'
				InsertText += '</div>';
				
				InsertText += '<div style="float:left;width:100%;height:1px;"></div>'
				
				var floatAlign = "right"

				InsertText += '<div id = "funkkanal_anruf" style="margin-top:10px;float:left;width:45%;height:70px;font-size:14px;color:white;border: thin solid white;border-radius: 5px">'
					InsertText += '<div style="float:left;width:80%;height:21px;padding-top:7px;padding-bottom:7px;text-align:center">Anruf</div>';
					InsertText += '<div style="float:left;width:19%;height:21px;padding-top:7px;padding-bottom:7px;border-left: thin solid white;border-bottom: thin solid white;text-align:center"></div>';
					InsertText += '<div id="ctl_funk_anruf_name" style="float:left;width:80%;height:23px;padding-top:4px;padding-bottom:7px;text-align:center"></div>';
					InsertText += '<div style="float:left;width:19%;height:21px;padding-top:7px;padding-bottom:7px;border-left: thin solid white;text-align:center"><img id="ctl_funk_anruf_auflegen" style="cursor:pointer" src="img/ctl_auflegen.png" height="21px" /></div>';
				InsertText += '</div>';

				for (var i = 0; i < funk.length; i ++)
				{
					var funker = "";
					var mikro = "ctl_mikrofon"
					var kopf = "ctl_kopfhoerer"
					var notruf = "transparent"
					if (funk[i].stumm == false) { funk[i].funker }
					if (funk[i].mikro == true) { mikro = "ctl_mikrofon_green" }
					if (funk[i].stumm == true) { mikro = "ctl_kopfhoerer_red" }
					if (funk[i].notruf == true) { notruf = "url(img/lst_notruf.png)" }
					
					InsertText += '<div id = "funkkanal_' + funk[i].id + '" style="margin-top:10px;float:' + floatAlign + ';width:45%;height:70px;font-size:14px;color:white;border: thin solid white;border-radius: 5px;background: ' + notruf + ';">'
						InsertText += '<div style="float:left;width:80%;height:21px;padding-top:7px;padding-bottom:7px;text-align:center">' + funk[i].name + '</div>';
						InsertText += '<div style="float:left;width:19%;height:21px;padding-top:7px;padding-bottom:7px;border-left: thin solid white;border-bottom: thin solid white;text-align:center"><img id="funkkanal_kopfhoerer_' + funk[i].id + '"  src="img/' + kopf + '.png" style="cursor:pointer" height="21px" /></div>';
						InsertText += '<div style="float:left;width:80%;height:30px;text-align:left;font-size:12px;"><img src="img/ctl_pfeil_rechts.png" width="20px" /> <div id="funkkanal_' + funk[i].id + '_funker" style="float:right;width:80%;padding-top:3px;height:30px;">' + funker +'</div></div>';
						InsertText += '<div style="float:left;width:19%;height:21px;padding-top:7px;padding-bottom:7px;border-left: thin solid white;text-align:center"><img id="funkkanal_mikrofon_' + funk[i].id + '"  src="img/' + mikro + '.png" style="cursor:pointer" height="21px" /></div>';
					InsertText += '</div>';
					
					if (floatAlign == "right") { floatAlign = "left"; } else { floatAlign = "right"; }
				}
		
			InsertText += '</div>'	
			InsertText += '<div style="float:left;width:100%;height:30px;"></div>'	
		}
		
		InsertText += '<div id="memberonline_dropdown" style="cursor:pointer;float:left;width:100%;margin-top:10px;font-weight:bold;font-size:24px;color:#818181;text-align:center;padding-bottom:5px;border-bottom:thin solid #818181;border-width:2px;">im Dienst:';
			var Icon = "fa fa-caret-down"
			if (DienstListeOpen == "none") { Icon = "fa fa-caret-left" }
			InsertText += '<i class="' + Icon + '"></i>';
		InsertText += '</div>'
		
		InsertText += '<div id="memberonline" style="float:left;width:100%;display:' + DienstListeOpen + '">';
				
		if(dispatcherlist.length > 0)
		{	
			dispatcherlist.sort(dynamicSort("action"));	
			var FarbID = 2
			var LastVehicle = null
			
			for (var i = 0; i < dispatcherlist.length; i ++)
			{					
				var EinsatzFarbe = dispatcherlist[i].status
				if (LastVehicle != null && LastVehicle != dispatcherlist[i].action)
				{
					if (FarbID == 5) { FarbID = 2 } else { FarbID += 1 }
				}
																		
				InsertText += '<div id="memberonline_' + dispatcherlist[i].src + '" style="float:left;margin-top:10px;width:380px;font-size:12px;color:white;font-family:Arial">'
					InsertText += '<div id="memberonline_status_' + dispatcherlist[i].src + '" style="float:left;margin-right:3px;width:30px;padding-top:8px;height:22px;border-radius:50%;background:' + EinsatzFarbe + '"></div>'
					InsertText += '<div id="memberonline_vehicle_' + dispatcherlist[i].src + '" style="float:left;width:104px;padding:7px 0px;border-radius: 5px;background:#' + (FarbID * 111) + '">' + dispatcherlist[i].action + '</div>'
					InsertText += '<div style="float:left;width:140px;padding:7px 0px;">' + dispatcherlist[i].name + '</div>'
					InsertText += '<div id="dispatcher_call_' + dispatcherlist[i].src + '" style="float:left;margin-right:3px;width:30px;padding-top:8px;height:22px;border-radius:50%;background:url(img/ctl_call.png);background-size:cover;cursor:pointer"></div>'
					InsertText += '<div id="memberonline_funkkanal_' + dispatcherlist[i].src + '" style="float:left;width:70px;padding:7px 0px;height:14px;border-radius: 5px;background:darkgreen">' + dispatcherlist[i].funkkanal + '</div>'
				InsertText += '</div>'				
								
				LastVehicle = dispatcherlist[i].action;
			}			
			InsertText += '<div style="float:left;width:100%height:30px;"></div>'
		}
		
		if(memberlist.length > 0)
		{
			if(dispatcherlist.length > 0)
			{ InsertText += '<div style="float:left;width:100%;height:30px;"></div>' }
			
			memberlist.sort(dynamicSort("action"));
			var LastVehicle = null
			var FarbID = 2
						
			for (var i = 0; i < memberlist.length; i ++)
			{	
				var FunkFarbe = "darkgreen";
				
				var EinsatzFarbe = "darkgreen"
				var Einsatznummer = "";
				
				if (memberlist[i].dispatch > 0) { EinsatzFarbe = "darkred"; Einsatznummer = memberlist[i].dispatch; }
				
				if (parseInt(memberlist[i].status) == parseInt(offduty)) { EinsatzFarbe = "darkred" }
				
				if (memberlist[i].funkart == "DMO") { FunkFarbe = "darkred" }
				
				if (LastVehicle != null && LastVehicle != memberlist[i].action)
				{
					if (FarbID == 5) { FarbID = 2 } else { FarbID += 1 }
				}
				
				InsertText += '<div id="memberonline_' + memberlist[i].src + '" style="float:left;margin-top:10px;width:380px;font-size:12px;color:white;font-family:Arial">'
					InsertText += '<div id="memberonline_einsatz_' + memberlist[i].src + '" style="float:left;margin-right:3px;width:30px;padding-top:8px;height:22px;border-radius:50%;background:' + EinsatzFarbe + '">' + Einsatznummer + '</div>'
					InsertText += '<div id="memberonline_vehicle_' + memberlist[i].veh + '" style="float:left;width:115px;padding:7px 0px;border-radius: 5px;background:#' + (FarbID * 111) + '">' + memberlist[i].action + '</div>'
					//InsertText += '<div style="float:left;width:115px;padding:7px 0px;">' + memberlist[i].name + '</div>'
					
					InsertText += '<div class="dropdown" style="float:left;width:150px;">';
						InsertText += '<div id="memberonline_content_btn_' + memberlist[i].src + '" class="dropbtn" style="padding:7px 0px">' + memberlist[i].name + ' <i class="fa fa-caret-down"></i></div>';
						InsertText += '<div id="memberonline_content_' + memberlist[i].src + '" class="dropdown-content">';
							InsertText += '<a id="memberonline_content_einsatz_' + memberlist[i].src + '">Einsatz am Standort eröffnen</a>';
							InsertText += '<a vehicle="' + memberlist[i].action +'" id="memberonline_content_anruf_' + memberlist[i].src + '">Anruf starten</a>';
						InsertText += '</div>';
					InsertText += '</div>';

					InsertText += '<div id="memberonline_funkkanal_' + memberlist[i].src + '" style="float:left;width:82px;padding:7px 0px;height:14px;border-radius: 5px;background:' + FunkFarbe + '">' + memberlist[i].funkkanal + '</div>'
				InsertText += '</div>'
				
				LastVehicle = memberlist[i].action;
			}			
		}		
		InsertText += '</div>';
		
		InsertText += '<div style="float:left;width:100%;height:30px"></div>';		
		
		InsertText += '<div id = "ctl_leitstellen_dropdown" style="cursor:pointer;float:left;width:100%;margin-top:10px;font-weight:bold;font-size:24px;color:#818181;text-align:center;padding-bottom:5px;border-bottom:thin solid #818181;border-width:2px;">Leitstellen:';
			var Icon = "fa fa-caret-down"
			if (LeitstelleListeOpen == "none") { Icon = "fa fa-caret-left" }
			InsertText += '<i class="' + Icon + '"></i>';
		InsertText += '</div>'
		
		InsertText += '<div id="ctl_leitstellen" style="float:left;width:100%;display:' + LeitstelleListeOpen + '">';
			if (jobs.length > 0)
			{
				jobs.sort(dynamicSort("value"));
				
				for (var i = 0; i < jobs.length; i ++)
				{	
					var Verfuegbar = "darkgreen"
					var phone = "transparent"
					var phonecursor = "normal"
					
					if (control[jobs[i].job].control == false && control[jobs[i].job].veh == false) { Verfuegbar = "darkred" }
					if (control[jobs[i].job].control == false && control[jobs[i].job].veh == true) { Verfuegbar = "orange" }
					
					if (control[jobs[i].job].control == true) {
						phone = "url(img/ctl_call.png);background-size:cover;"
						phonecursor = "pointer"
					}
					
					InsertText += '<div id="ctl_control_' + jobs[i].job + '" style="float:left;margin-top:10px;width:380px;font-size:12px;color:white;font-family:Arial">'
						InsertText += '<div id="ctl_control_verfuegbar_' + jobs[i].job + '" style="float:left;margin-right:3px;margin-right:3px;width:30px;padding-top:8px;height:22px;border-radius:50%;background:' + Verfuegbar + '"></div>'
						InsertText += '<div id="ctl_call_' + jobs[i].job + '" style="float:left;margin-right:3px;margin-right:3px;width:30px;padding-top:8px;height:22px;border-radius:50%;background:' + phone + ';cursor:' + phonecursor + '"></div>'
						InsertText += '<div style="float:left;width:314px;padding:7px 0px;border-radius: 5px;background:#222">' + jobs[i].value + '</div>'				
					InsertText += '</div>'
				}
					
				InsertText += '<div style="float:left;width:100%;height:10px;"></div>'
			}
		InsertText += '</div>'
		
		document.getElementById('leitstelle_right').innerHTML = InsertText;	
		
		document.getElementById("leitstelle_anruf_ui_weiterleiten_menu").innerHTML = "";
		
		$("#leitstelle_anruf_ui_weiterleiten_menu").append('<li>=== Notruf ===</li>')
			
		for (var i = 0; i < jobs.length; i ++)
		{	
			if (control[jobs[i].job].control == true)
			{
				if (jobs[i].emc_number != "" && jobs[i].emc_number != "000")
				{ $("#leitstelle_anruf_ui_weiterleiten_menu").append('<li onclick="Anruf_Weiterleiten(this)" number="' + jobs[i].emc_number + '" job="' + jobs[i].job + '">Notruf ' + jobs[i].emc_number + '</li>') }
			}
		}
		
		$("#leitstelle_anruf_ui_weiterleiten_menu").append('<li>=== Amtsanruf ===</li>')		
		
		for (var i = 0; i < jobs.length; i ++)
		{	
			if (jobs[i].emc_number != "" && control[jobs[i].job].control == true)
			{ $("#leitstelle_anruf_ui_weiterleiten_menu").append('<li onclick="Anruf_Weiterleiten(this)" number="' + jobs[i].value + '" job="' + jobs[i].job + '">' + jobs[i].value + '</li>') }
		}
		
		$("#leitstelle_anruf_ui_weiterleiten_menu").append('<li>=== Intern ===</li>')		
				
		for (var i = 0; i < dispatcherlist.length; i ++)
		{ $("#leitstelle_anruf_ui_weiterleiten_menu").append('<li onclick="Anruf_Weiterleiten(this)" number="intern" job="' + dispatcherlist[i].src + '">' + dispatcherlist[i].name + '</li>')	 }
		
		$("#memberonline_dropdown").click(function (e) {	
			e.preventDefault(); // Prevent form from submitting
			
			var Icon = "fa fa-caret-down"
			if (DienstListeOpen == "none")
			{ DienstListeOpen = "block"; }
			else
			{ DienstListeOpen = "none"; Icon = "fa fa-caret-left"; }
		
			document.getElementById("memberonline").style.display = DienstListeOpen
			document.getElementById("memberonline_dropdown").innerHTML = 'im Dienst: <i class="' + Icon + '"></i>';

			return;
		})
		$("#ctl_leitstellen_dropdown").click(function (e) {	
			e.preventDefault(); // Prevent form from submitting
			
			var Icon = "fa fa-caret-down"
			if (LeitstelleListeOpen == "none")
			{ LeitstelleListeOpen = "block"; }
			else
			{ LeitstelleListeOpen = "none"; Icon = "fa fa-caret-left"; }
		
			document.getElementById("ctl_leitstellen").style.display = LeitstelleListeOpen
			document.getElementById("ctl_leitstellen_dropdown").innerHTML = 'Leitstellen: <i class="' + Icon + '"></i>';

			return;
		})
			
		for (var i = 0; i < memberlist.length; i ++)
		{
			$("#memberonline_content_btn_" + memberlist[i].src).click(function (e) {	
				e.preventDefault(); // Prevent form from submitting
				document.getElementById(e.target.id.replace("memberonline_content_btn_", "memberonline_content_")).classList.toggle("show");
	
				return;
			})
			$("#memberonline_content_einsatz_" + memberlist[i].src).click(function (e) {	
				e.preventDefault(); // Prevent form from submitting
				
				$.post("https://emergencydispatch/leitstelle_einsatz_standort", JSON.stringify({
					type: "ID",
					id: e.target.id.replace("memberonline_content_einsatz_", "")
				}));
				return
			})
			$("#memberonline_content_anruf_" + memberlist[i].src).click(function (e) {	
				e.preventDefault(); // Prevent form from submitting
				
				$.post("https://emergencydispatch/leitstelle_kraft_anrufen", JSON.stringify({
					id: e.target.id.replace("memberonline_content_anruf_", ""),
					veh: e.target.getAttribute("vehicle")
				}));
				return
			})
			
			
		}
	
		if (dispatcherlist.length > 0)
		{
			for (var i = 0; i < dispatcherlist.length; i ++)
			{
				$("#dispatcher_call_" + dispatcherlist[i].src).click(function (e) {	
					e.preventDefault(); // Prevent form from submitting
					$.post("https://emergencydispatch/ctl_einzelruf_dispatcher", JSON.stringify({
						id: e.target.id.replace("dispatcher_call_","")
					}));
					return
				})
			}
		}
	
		if (jobs.length > 0)
		{
			for (var i = 0; i < jobs.length; i ++)
			{
				$("#ctl_call_" + jobs[i].job).click(function (e) {	
					e.preventDefault(); // Prevent form from submitting
					if (e.target.style.background == "transparent") { return; }
					$.post("https://emergencydispatch/ctl_einzelruf_lst", JSON.stringify({
						job: e.target.id.replace("ctl_call_","")
					}));
					return
				})
			}
		}
		
		if (funk.length > 0)
		{
			$("#ctl_funk_dropdown").click(function (e) {	
				e.preventDefault(); // Prevent form from submitting
				
				var Icon = "fa fa-caret-down"
				if (LeitstelleFunkOpen == "none")
				{ LeitstelleFunkOpen = "block"; }
				else
				{ LeitstelleFunkOpen = "none"; Icon = "fa fa-caret-left"; }
			
				document.getElementById("ctl_funk").style.display = LeitstelleFunkOpen
				document.getElementById("ctl_funk_dropdown").innerHTML = 'Funk: <i class="' + Icon + '"></i>';

				return;
			})
			$("#ctl_funk_anruf_auflegen").click(function (e) {	
				e.preventDefault(); // Prevent form from submitting
				$.post("https://emergencydispatch/einzelruf_stop", JSON.stringify({	
				}));
				return
			})	
			
			for (var i = 0; i < funk.length; i ++)
			{			
				$("#funkkanal_mikrofon_" + funk[i].id).click(function (e) {	
					e.preventDefault(); // Prevent form from submitting
					$.post("https://emergencydispatch/lst_funkkanal_mikrofon", JSON.stringify({
						id: e.target.id.replace("funkkanal_mikrofon_", "")
					}));
					return
				})
				
				$("#funkkanal_kopfhoerer_" + funk[i].id).click(function (e) {	
					e.preventDefault(); // Prevent form from submitting
					$.post("https://emergencydispatch/lst_funkkanal_kopfhoerer", JSON.stringify({
						id: e.target.id.replace("funkkanal_kopfhoerer_", "")
					}));
					return
				})	
			}
		}
    }
	function LeitstelleSDSFormular()
	{
		var insertText = '<div style="width: 100%; margin-top:10px;text-align:center;float:left">';
			insertText += '<div style="font-size:24px;color:#818181;font-weight:bold;width:100%;border-bottom:thin solid #818181;border-width:2px;padding-bottom:5px;margin-bottom:10px;">' + SDSNachricht + '</div>';
			insertText += '<textarea class="dispatch_textbox" style="width:100%" rows="4" name="sds_message" id="sds_message"></textarea>';
		insertText += '</div>';
		
		insertText += '<div id="sds_fahrzeuge" style="width: 49%; margin-top:30px;text-align:center;float:left">';
			insertText += '<div style="font-size:24px;color:#818181;font-weight:bold;width:100%;border-bottom:thin solid #818181;border-width:2px;padding-bottom:5px;margin-bottom:10px;">besetzte Fahrzeuge:</div>';
		insertText += '</div>';
		
		insertText += '<div id="sds_freiwillig" style="width: 49%; margin-top:30px;text-align:center;float:right">';
			insertText += '<div style="font-size:24px;color:#818181;font-weight:bold;width:100%;border-bottom:thin solid #818181;border-width:2px;padding-bottom:5px;margin-bottom:10px;">Ehrenamt Melder:</div>';
		
		insertText += '</div>';
		
		insertText += '<div id="sds_wachen" style="width: 100%; margin-top:30px;text-align:left;float:left">';
			insertText += '<div style="font-size:24px;color:#818181;text-align:center;font-weight:bold;width:100%;border-bottom:thin solid #818181;border-width:2px;padding-bottom:5px;margin-bottom:10px;">Wachdurchsage:</div>';
		
		insertText += '</div>';
		
		document.getElementById("leitstelle_middle").innerHTML = insertText;
	}
	function LeitstelleEhrenamtFormular()
	{
		var InsertText = '<div style="width: 100%; height: 10px"></div>';
		InsertText += '<div id="Ehrenamtliste" style="margin-top:10px;width:100%;font-weight:bold;font-size:24px;color:#818181;text-align:center;padding-bottom:5px;border-bottom:thin solid #818181;border-width:2px;margin-bottom:20px;">Ehrenamtliche Kräfte</div>';		
		InsertText += '<table id="tabelle_ehrenamt"  class="sortable" style="text-align:center;color:white;width:100%;font-size:16px;">';
			InsertText += '<thead><tr>';
				InsertText += '<th>Organisation</th>';
				InsertText += '<th>Name</th>';
				InsertText += '<th>Verfügbar?</th>';
			InsertText += '</tr></thead>';
			InsertText += '<tbody></tbody>';
		InsertText += '</table>';
		
		document.getElementById("leitstelle_middle").innerHTML = InsertText;

		sorttable.makeSortable(document.getElementById("tabelle_ehrenamt"));		
	}
	function LeitstelleEhrenamtEintrag(srcid, Name, Organisation, Avaible)
	{		
		var table = document.getElementById("tabelle_ehrenamt").getElementsByTagName('tbody')[0];
		var row = table.insertRow();
		var cell_orga = row.insertCell(0);
		var cell_name = row.insertCell(1);
		var cell_avaible = row.insertCell(2);
		
		cell_orga.style = "padding:7px 8px;background:#222;border-radius:5px;"
		cell_orga.innerHTML = Organisation;
		
		cell_name.style = "padding:7px 8px;background:#222;border-radius:5px;"
		cell_name.innerHTML = Name;
		
		cell_avaible.id = 'ehrenamt_avaible_' + srcid
		cell_avaible.innerHTML = '&nbsp;'
		
		if (Avaible == 1)
		{
			cell_avaible.innerHTML = '<i class="fa-solid fa-check" style="padding:8px 8px;color:white;background:darkgreen;border-radius:5px"></i>'
		}
		else if (Avaible == 2)
		{
			cell_avaible.innerHTML = '<i class="fa-solid fa-question" style="padding:8px 8px;color:white;background:orange;border-radius:5px"></i>'
		}
		else if (Avaible == 3)
		{
			cell_avaible.innerHTML = '<i class="fa-solid fa-x" style="padding:8px 8px;color:white;background:darkred;border-radius:5px"></i>'
		}
	}
	function LeitstelleStatusAendernForm(vehicle, status, lststatus, pause_zeit, notizen, department, deplist)
	{
		DepartmentList = deplist
		
		if (lststatus == "?") { lststatus = "" }
		var InsertText = '<div id="Status_Aendern" style="display:none"></div>';
		
		InsertText += '<div style="float:left;background:#285170;border-radius:5px;padding:5px 5px;width:590px;font-size:24px;margin-top:5px">' + vehicle + '</div>';
		InsertText += '<div id="lst_status_aktuell_' + Status_aendern_Fahrzeug + '" style="float:left;margin-left:15px;margin-top:5px;text-align:center;width:30px;height:35px;font-size:28px;color:#F47378;font-weight:900">' + lststatus + '</div>';
		InsertText += '<div id="status_aktuell_' + Status_aendern_Fahrzeug + '" style="cursor:pointer;float:left;margin-top:5px;margin-left:15px;text-align:center;width:40px;height:34px;padding-top:6px;font-size:24px">' + status + '</div>';
		InsertText += '<div id="einsatz_am_standort" style="cursor:pointer;float:left;margin-left:15px;text-align:center;margin-top:5px;width:40px;height:34px;padding-top:6px;font-size:24px;background:#333;border-radius:5px"><i class="fa-solid fa-map-pin"></i></div>';
		
		InsertText += '<div style="float:left;width:100%;border-top:2px solid #285170;margin-top:15px;margin-bottom:15px;"></div>';
		
		InsertText += '<div style="float:left;width:100%;text-align:left;">';
			InsertText += '<i class="fa-solid fa-mug-saucer" style="float:left;font-size:20px;color:white;padding:10px 10px;background:orange;border-radius:5px;margin-right:10px"></i>';	
			if (pause_zeit >= 0)
			{
				InsertText += '<div style="font-size:20px;margin-top:10px;float:left;margin-right:10px">' + pause_zeit + ' Minute(n)</div>';
				InsertText += '<i id="pause_delete" class="fa-solid fa-trash" style="cursor:pointer;float:left;font-size:20px;color:white;padding:10px 10px;background:indianred;border-radius:5px"></i>';
			}			
			else
			{
				InsertText += '<ul style="float:left">';
					InsertText += '<li class="parent" style="margin-left:5px;padding:5px 5px;cursor:pointer;font-size:16px;"><a>Fahrzeug in Pause setzen'
					InsertText += ' <i class="fa fa-caret-down"></i></a>';
						InsertText += '<ul class="child">';
							InsertText += '<li id="veh_pause5" pause="5">5 Minuten</li>';
							InsertText += '<li id="veh_pause10" pause="10">10 Minuten</li>';
							InsertText += '<li id="veh_pause15" pause="15">15 Minuten</li>';
							InsertText += '<li id="veh_pause20" pause="20">20 Minuten</li>';
							InsertText += '<li id="veh_pause30" pause="30">30 Minuten</li>';
							InsertText += '<li id="veh_pause45" pause="45">45 Minuten</li>';
							InsertText += '<li id="veh_pause60" pause="60">60 Minuten</li>';
						InsertText += '</ul>';
					InsertText += '</li>';
				InsertText += '</ul>';
			}
			
		InsertText += '</div>';
		InsertText += '<div style="float:left;width:100%;border-top:2px solid #285170;margin-top:15px;margin-bottom:15px;"></div>';
		
		InsertText += '<div style="float:left;width:100%;text-align:left;">';
			InsertText += '<i class="fa-solid fa-house" style="float:left;font-size:20px;color:white;padding:10px 10px;background:orange;border-radius:5px;margin-right:10px"></i>';	
			InsertText += '<ul style="float:left">';
				InsertText += '<li class="parent" style="margin-left:5px;padding:5px 5px;cursor:pointer;font-size:16px;"><a>' + department
				InsertText += ' <i class="fa fa-caret-down"></i></a>';
					InsertText += '<ul class="child">';
						for (var w = 0; w < DepartmentList.length; w ++)
						{
							InsertText += '<li id="veh_move_' + w + '" department="' + DepartmentList[w] + '">' + DepartmentList[w] + '</li>';
						}
					InsertText += '</ul>';
				InsertText += '</li>';
			InsertText += '</ul>';			
		InsertText += '</div>';
		InsertText += '<div style="float:left;width:100%;border-top:2px solid #285170;margin-top:15px;margin-bottom:15px;"></div>';
				
		InsertText += '<div style="float:left;width:100%;text-align:left;">';
			InsertText += '<span style="font-size:24px"><i class="fa-solid fa-pen" style="font-size:20px;color:white;padding:10px 10px;background:#555;border-radius:5px;margin-right:10px"></i> Notizen</span>';	
			InsertText += '<textarea id="status_overview_notizen" class="dispatch_textbox" style="width:100%;margin-top:15px;margin-bottom:15px" rows="4">' + notizen + '</textarea>';
			InsertText += '<div style="width:100%;text-align:center">';
				InsertText += '<i id = "status_overview_notizen_save" class="fa-solid fa-floppy-disk" style="cursor:pointer;font-size:20px;color:white;padding:10px 10px;background:limegreen;border-radius:5px;"></i>';
				InsertText += '<i id = "status_overview_notizen_save_check" class="fa-solid fa-check" style="display:none;font-size:20px;color:white;padding:10px 10px;background:limegreen;border-radius:5px;margin-left:35px"></i>';	
			InsertText += '</div>';
		InsertText += '</div>';
		InsertText += '<div style="float:left;width:100%;border-top:2px solid #285170;margin-top:15px;margin-bottom:15px;"></div>';
				
		InsertText += '<div id="fahrzeugstatus" style="font-size: 14px; font-family: Arial;width: 50%; background: transparent; float:left; text-align: left">';
			for (var i = 0; i < 10; i++)
			{
				if (parseInt(speakstatus) != i && parseInt(speakstatus2) != i)
				{
					InsertText += '<button type="submit" style="cursor: pointer; width: 36px; height: 36px; background: ' + StatusFarbe["status" + i].background + '; border-color: #333; border-radius: 5px; border-width: 2px; border-style: solid; font-size: 18px; color: ' + StatusFarbe["status" + i].forecolor + '; font-family: Arial" id="status_aendern_' + i + '">' + i + '</button>   <b>' + StatusText["status" + i] + '</b><br /><br />';
				}
			}
		InsertText += '</div>';
		InsertText += '<div id="fahrzeugstatus" style="font-size: 14px; font-family: Arial;width: 50%; background: transparent; float:left; text-align: left">';
			InsertText += '<button type="submit" style="cursor: pointer; width: 36px; height: 36px; background: white; border-radius: 5px; border-width: 2px; border-style: solid; font-size: 18px; color: black; font-family: Arial" id="status_aendern_reset">?</button>   <b>Lst-Status zurücksetzen</b><br /><br />';
			InsertText += '<button type="submit" style="cursor: pointer; width: 36px; height: 36px; background: white; border-radius: 5px; border-width: 2px; border-style: solid; font-size: 18px; color: black; font-family: Arial" id="status_aendern_P">P</button>   <b>Nicht vorschlagen</b><br /><br />';
			InsertText += '<button type="submit" style="cursor: pointer; width: 36px; height: 36px; background: ' + StatusFarbe.statusC.background + '; border-radius: 5px; border-width: 2px; border-style: solid; font-size: 18px; color: ' + StatusFarbe.statusC.forecolor + '; font-family: Arial" id="status_aendern_C">C</button>   <b>' + StatusText.statusC + '</b><br /><br />';
			InsertText += '<button type="submit" style="cursor: pointer; width: 36px; height: 36px; background: ' + StatusFarbe.statusE.background + '; border-radius: 5px; border-width: 2px; border-style: solid; font-size: 18px; color: ' + StatusFarbe.statusE.forecolor + '; font-family: Arial" id="status_aendern_E">E</button>   <b>' + StatusText.statusE + '</b><br /><br />';
			InsertText += '<button type="submit" style="cursor: pointer; width: 36px; height: 36px; background: ' + StatusFarbe.statusF.background + '; border-radius: 5px; border-width: 2px; border-style: solid; font-size: 18px; color: ' + StatusFarbe.statusF.forecolor + '; font-family: Arial" id="status_aendern_F">F</button>   <b>' + StatusText.statusF + '</b><br /><br />';
			InsertText += '<button type="submit" style="cursor: pointer; width: 36px; height: 36px; background: ' + StatusFarbe.statusH.background + '; border-radius: 5px; border-width: 2px; border-style: solid; font-size: 18px; color: ' + StatusFarbe.statusH.forecolor + '; font-family: Arial" id="status_aendern_H">H</button>	  <b>' + StatusText.statusH + '</b><br /><br />';
			InsertText += '<button type="submit" style="cursor: pointer; width: 36px; height: 36px; background: ' + StatusFarbe.statusJ.background + '; border-radius: 5px; border-width: 2px; border-style: solid; font-size: 18px; color: ' + StatusFarbe.statusJ.forecolor + '; font-family: Arial" id="status_aendern_J">J</button>	  <b>' + StatusText.statusJ + '</b><br /><br />';
			InsertText += '<button type="submit" style="cursor: pointer; width: 36px; height: 36px; background: ' + StatusFarbe.statusL.background + '; border-radius: 5px; border-width: 2px; border-style: solid; font-size: 18px; color: ' + StatusFarbe.statusL.forecolor + '; font-family: Arial" id="status_aendern_L">L</button>	  <b>' + StatusText.statusL + '</b><br /><br />';
			InsertText += '<button type="submit" style="cursor: pointer; width: 36px; height: 36px; background: ' + StatusFarbe.statusc.background + '; border-radius: 5px; border-width: 2px; border-style: solid; font-size: 18px; color: ' + StatusFarbe.statusc.forecolor + '; font-family: Arial" id="status_aendern_c2">c</button>	  <b>' + StatusText.statusc + '</b><br /><br />';
		InsertText += '</div>';
		
		$("#leitstelle_middle").empty().append(InsertText);
		document.getElementById("leitstelle_middle").scrollTo({ top: 0 });
		
		$("#status_overview_notizen_save").click(function (e) {
			e.preventDefault(); // Prevent form from submitting
												
			$.post("https://emergencydispatch/leitstelle_fahrzeug_notizen", JSON.stringify({
				vehicle: Status_aendern_Fahrzeug,
				notizen: document.querySelector("#status_overview_notizen").value
			}));
			
			document.getElementById("status_overview_notizen_save").style.display = "none";
			
			return
		})
		
		if (pause_zeit >= 0)
		{
			$("#pause_delete").click(function (e) {
				e.preventDefault(); // Prevent form from submitting
												
				$.post("https://emergencydispatch/leitstelle_pause_setzen", JSON.stringify({
					vehicle: Status_aendern_Fahrzeug,
					zeit: 0
				}));
				return
			})
		}
		else
		{
			$("#veh_pause5").click(function (e) {
				e.preventDefault(); // Prevent form from submitting
												
				$.post("https://emergencydispatch/leitstelle_pause_setzen", JSON.stringify({
					vehicle: Status_aendern_Fahrzeug,
					zeit: parseInt(e.target.getAttribute("pause"))
				}));
				return
			})
			$("#veh_pause10").click(function (e) {
				e.preventDefault(); // Prevent form from submitting
												
				$.post("https://emergencydispatch/leitstelle_pause_setzen", JSON.stringify({
					vehicle: Status_aendern_Fahrzeug,
					zeit: parseInt(e.target.getAttribute("pause"))
				}));
				return
			})
			$("#veh_pause15").click(function (e) {
				e.preventDefault(); // Prevent form from submitting
												
				$.post("https://emergencydispatch/leitstelle_pause_setzen", JSON.stringify({
					vehicle: Status_aendern_Fahrzeug,
					zeit: parseInt(e.target.getAttribute("pause"))
				}));
				return
			})
			$("#veh_pause20").click(function (e) {
				e.preventDefault(); // Prevent form from submitting
												
				$.post("https://emergencydispatch/leitstelle_pause_setzen", JSON.stringify({
					vehicle: Status_aendern_Fahrzeug,
					zeit: parseInt(e.target.getAttribute("pause"))
				}));
				return
			})
			$("#veh_pause30").click(function (e) {
				e.preventDefault(); // Prevent form from submitting
												
				$.post("https://emergencydispatch/leitstelle_pause_setzen", JSON.stringify({
					vehicle: Status_aendern_Fahrzeug,
					zeit: parseInt(e.target.getAttribute("pause"))
				}));
				return
			})
			$("#veh_pause45").click(function (e) {
				e.preventDefault(); // Prevent form from submitting
												
				$.post("https://emergencydispatch/leitstelle_pause_setzen", JSON.stringify({
					vehicle: Status_aendern_Fahrzeug,
					zeit: parseInt(e.target.getAttribute("pause"))
				}));
				return
			})
			$("#veh_pause60").click(function (e) {
				e.preventDefault(); // Prevent form from submitting
												
				$.post("https://emergencydispatch/leitstelle_pause_setzen", JSON.stringify({
					vehicle: Status_aendern_Fahrzeug,
					zeit: parseInt(e.target.getAttribute("pause"))
				}));
				return
			})
		}

		for (var w = 0; w < DepartmentList.length; w ++)
		{
			$("#veh_move_" + w).click(function (e) {
				e.preventDefault(); // Prevent form from submitting
												
				$.post("https://emergencydispatch/leitstelle_fahrzeug_verschieben", JSON.stringify({
					vehicle: Status_aendern_Fahrzeug,
					department: e.target.getAttribute("department")
				}));
				return
			})
		}
		
		$("#einsatz_am_standort").click(function (e) {	
			e.preventDefault(); // Prevent form from submitting
			$.post("https://emergencydispatch/leitstelle_einsatz_standort", JSON.stringify({
				type: "vehicle",
				id: Status_aendern_Fahrzeug
			}));
			return
		})
		
		for (var i = 0; i < 10; i++)
		{
			if (parseInt(speakstatus) != i && parseInt(speakstatus2) != i)
			{
				$("#status_aendern_" + i).click(function (e) {	
					e.preventDefault(); // Prevent form from submitting
					
					var statusneu = parseInt(e.target.id.replace("status_aendern_", ""))
					document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).innerHTML = statusneu
					document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.background = StatusFarbe["status" + statusneu].background
					document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.color = StatusFarbe["status" + statusneu].forecolor
					
					$.post("https://emergencydispatch/leitstelle_status_aendern", JSON.stringify({
						vehicle: Status_aendern_Fahrzeug,
						status: statusneu
					}));
					return
				})
			}
		}
		
		$("#status_aendern_P").click(function (e) {	
			e.preventDefault(); // Prevent form from submitting
			
			var statusneu = e.target.id.replace("status_aendern_", "")
			document.getElementById("lst_status_aktuell_" + Status_aendern_Fahrzeug).innerHTML = statusneu
					
			$.post("https://emergencydispatch/leitstelle_status_aendern_lst", JSON.stringify({
				vehicle: Status_aendern_Fahrzeug,
				status: statusneu
			}));
			return
		})		
		$("#status_aendern_C").click(function (e) {	
			e.preventDefault(); // Prevent form from submitting
			
			var statusneu = e.target.id.replace("status_aendern_", "")
			document.getElementById("lst_status_aktuell_" + Status_aendern_Fahrzeug).innerHTML = statusneu
					
			$.post("https://emergencydispatch/leitstelle_status_aendern_lst", JSON.stringify({
				vehicle: Status_aendern_Fahrzeug,
				status: statusneu
			}));
			return
		})
		$("#status_aendern_E").click(function (e) {	
			e.preventDefault(); // Prevent form from submitting
			
			var statusneu = e.target.id.replace("status_aendern_", "")
			document.getElementById("lst_status_aktuell_" + Status_aendern_Fahrzeug).innerHTML = statusneu
					
			$.post("https://emergencydispatch/leitstelle_status_aendern_lst", JSON.stringify({
				vehicle: Status_aendern_Fahrzeug,
				status: statusneu
			}));
			return
		})
		$("#status_aendern_F").click(function (e) {	
			e.preventDefault(); // Prevent form from submitting
			
			var statusneu = e.target.id.replace("status_aendern_", "")
			document.getElementById("lst_status_aktuell_" + Status_aendern_Fahrzeug).innerHTML = statusneu
					
			$.post("https://emergencydispatch/leitstelle_status_aendern_lst", JSON.stringify({
				vehicle: Status_aendern_Fahrzeug,
				status: statusneu
			}));
			return
		})
		$("#status_aendern_H").click(function (e) {	
			e.preventDefault(); // Prevent form from submitting
			
			var statusneu = e.target.id.replace("status_aendern_", "")
			document.getElementById("lst_status_aktuell_" + Status_aendern_Fahrzeug).innerHTML = statusneu
					
			$.post("https://emergencydispatch/leitstelle_status_aendern_lst", JSON.stringify({
				vehicle: Status_aendern_Fahrzeug,
				status: statusneu
			}));
			return
		})
		$("#status_aendern_J").click(function (e) {	
			e.preventDefault(); // Prevent form from submitting
			
			var statusneu = e.target.id.replace("status_aendern_", "")
			document.getElementById("lst_status_aktuell_" + Status_aendern_Fahrzeug).innerHTML = statusneu
					
			$.post("https://emergencydispatch/leitstelle_status_aendern_lst", JSON.stringify({
				vehicle: Status_aendern_Fahrzeug,
				status: statusneu
			}));
			return
		})
		$("#status_aendern_L").click(function (e) {	
			e.preventDefault(); // Prevent form from submitting
			
			var statusneu = e.target.id.replace("status_aendern_", "")
			document.getElementById("lst_status_aktuell_" + Status_aendern_Fahrzeug).innerHTML = statusneu
					
			$.post("https://emergencydispatch/leitstelle_status_aendern_lst", JSON.stringify({
				vehicle: Status_aendern_Fahrzeug,
				status: statusneu
			}));
			return
		})
		$("#status_aendern_c2").click(function (e) {	
			e.preventDefault(); // Prevent form from submitting
			
			var statusneu = "c"
			document.getElementById("lst_status_aktuell_" + Status_aendern_Fahrzeug).innerHTML = statusneu
					
			$.post("https://emergencydispatch/leitstelle_status_aendern_lst", JSON.stringify({
				vehicle: Status_aendern_Fahrzeug,
				status: statusneu
			}));
			return
		})
		$("#status_aendern_reset").click(function (e) {	
			e.preventDefault(); // Prevent form from submitting
			
			var statusneu = "?"
			document.getElementById("lst_status_aktuell_" + Status_aendern_Fahrzeug).innerHTML = statusneu
					
			$.post("https://emergencydispatch/leitstelle_status_aendern_lst", JSON.stringify({
				vehicle: Status_aendern_Fahrzeug,
				status: statusneu
			}));
			return
		})
		
		if(status == 1) { document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.color = StatusFarbe.status1.forecolor; document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.background = StatusFarbe.status1.background; }
		else if (status == 2) { document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.color = StatusFarbe.status2.forecolor; document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.background = StatusFarbe.status2.background; }
		else if (status == 3) { document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.color = StatusFarbe.status3.forecolor; document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.background = StatusFarbe.status3.background; }
		else if (status == 4) { document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.color = StatusFarbe.status4.forecolor; document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.background = StatusFarbe.status4.background; }
		else if (status == 5) { document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.color = StatusFarbe.status5.forecolor; document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.background = StatusFarbe.status5.background; }
		else if (status == 6) { document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.color = StatusFarbe.status6.forecolor; document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.background = StatusFarbe.status6.background; }
		else if (status == 7) { document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.color = StatusFarbe.status7.forecolor; document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.background = StatusFarbe.status7.background; }
		else if (status == 8) { document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.color = StatusFarbe.status8.forecolor; document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.background = StatusFarbe.status8.background; }
		else if (status == 9) { document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.color = StatusFarbe.status9.forecolor; document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.background = StatusFarbe.status9.background; }
		else if (status == 0) { document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.color = StatusFarbe.status0.forecolor; document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.background = StatusFarbe.status0.background; }
		else if (status == "N") { document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.color = StatusFarbe.statusN.forecolor; document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.background = StatusFarbe.statusN.background; }
		else if (status == "#") { document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.color = StatusFarbe.statusR.forecolor; document.getElementById("status_aktuell_" + Status_aendern_Fahrzeug).style.background = StatusFarbe.statusR.background; }
	}
	function LeitstelleStatusOverview(statusoverview, department, vehicle)
	{
		DepartmentList = department
		
		$("#leitstelle_middle").empty().append('');
		//fahrzeugname, intern, department, status, dispatch
		
		var Wachennummer = 1;
		
		var InsertText = '<div id="Statusuebersicht_offen" style="display:none"></div>';
		InsertText += '<div style="width:100%;text-align:right;float:left;margin-bottom:25px;">';
		InsertText += '<button id="ctl_filter_besetzt" status="alle" style="cursor:pointer;padding:10px 10px;font-size:16px;border:none;border-radius:5px;background:#22323F;color:white"><i class="fa-solid fa-user-group"></i> nur besetzte Fahrzeuge anzeigen</button>';
		InsertText += '</div>';
		
		$("#leitstelle_middle").append(InsertText);
		
		$("#ctl_filter_besetzt").click(function (e) {				
			e.preventDefault(); // Prevent form from submitting
			
			if (document.getElementById("ctl_filter_besetzt").getAttribute("status") == "alle")
			{
				document.getElementById("ctl_filter_besetzt").setAttribute("status", "besetzt")
				document.getElementById("ctl_filter_besetzt").style.background = "#285170"
			}
			else
			{
				document.getElementById("ctl_filter_besetzt").setAttribute("status", "alle")
				document.getElementById("ctl_filter_besetzt").style.background = "#22323F"
			}
			
			var elements = document.getElementById('leitstelle_middle').getElementsByTagName('*');
			
			for (var i = 0; i < elements.length; i++)
			{
				if (elements[i].id.includes("veh_status_overview"))
				{
					if (document.getElementById("ctl_filter_besetzt").getAttribute("status") == "alle")
					{ elements[i].style.display = ""; }
					else
					{
						if (elements[i].getAttribute("besetzt") == "false")
						{ elements[i].style.display = "none"; }
					}
				}
			}
			
			return
		})
					
		for (var w = 0; w < department.length; w ++)
		{			
			InsertText = '<div id="dep_' + w + '" style="font-size: 14px; font-family: Arial;width: 33%; background: transparent; float:left; text-align: left">';
				InsertText += '<div style="border-bottom: thin solid white; width: 90%; font-size: 18px;margin-bottom:10px;">' + department[w] + '</div>';
			InsertText += '</div>';
			
			if (Wachennummer == 3)
			{
				Wachennummer = 1
				InsertText += '<div id="trennlinie" style="width: 100%; height: 25px; background: transparent; float:left;"></div>';
			}
			else
			{
				Wachennummer += 1
			}
			
			$("#leitstelle_middle").append(InsertText);
			InsertText = '';
			
			for (var i = 0; i < vehicle.length; i ++)
			{				
				if (department[w] == vehicle[i].department)
				{
					var fahrzeug = document.createElement('leitstelle_fahrzeug');	
									
					if (vehicle[i].leitstelle == "?")
					{ vehicle[i].leitstelle = "" }
				
					if (vehicle[i].locked == null)
					{ vehicle[i].locked = ""; }
									
					InsertText = '<div id="veh_status_overview_' + vehicle[i].intern + '" besetzt="false" style="width:231px;float:left;padding:10px 10px;margin-top:10px;background:#2A3A4A;border-radius:5px;">';
						InsertText += '<div style="float:left;width:110px;">' + vehicle[i].fahrzeugname + '<br />';
						InsertText += vehicle[i].type + '</div>';
						
						InsertText += '<div style="float:left;width:15px;margin-left:3px;">';
							InsertText += '<i id="locked_' + vehicle[i].intern + '" locked="' + vehicle[i].locked + '" class="fa-solid fa-lock" style="float:left;font-size:14px;color:indianred;cursor:pointer;"></i>'
							InsertText += '<i id="unlocked_' + vehicle[i].intern + '" class="fa-solid fa-lock-open" style="float:left;font-size:14px;color:#444;cursor:pointer;"></i>'
							InsertText += '<br /><br />';
							InsertText += '<i id="notiz_' + vehicle[i].intern + '" notiz="' + vehicle[i].notizen + '" class="fa-solid fa-note-sticky" style="float:left;font-size:14px;color:khaki;cursor:pointer;"></i>'
						InsertText += '</div>';
						
						InsertText += '<div id="lst_status_overview_' + vehicle[i].intern + '" style="float:left;margin-left:15px;text-align:center;width:30px;height:35px;font-size:28px;color:#F47378;font-weight:900">' + vehicle[i].leitstelle + '</div>';
						InsertText += '<div id="status_overview_' + vehicle[i].intern + '" style="cursor:pointer;float:left;margin-left:15px;text-align:center;width:40px;height:34px;padding-top:6px;font-size:24px">' + vehicle[i].status + '</div>';
					InsertText += '</div>'
					
					$(fahrzeug).empty().append(InsertText)
					$('#dep_' + w).append(fahrzeug);

					if (vehicle[i].notizen == "")
					{
						document.getElementById("notiz_" + vehicle[i].intern).style.visibility = "hidden";
						
					}
					else
					{
						document.getElementById("notiz_" + vehicle[i].intern).addEventListener('mouseenter', function(e) {
							document.getElementById("notizblock").style.display = "";
							document.getElementById("notizblock").style.top = e.clientY
							document.getElementById("notizblock").style.left = e.clientX
							document.getElementById("notizblock").innerHTML = e.target.getAttribute("notiz")
							document.getElementById("notizblock").style.transform = "translate(-125px,20px)"
							
						});
						document.getElementById("notiz_" + vehicle[i].intern).addEventListener('mouseleave', function(e) {
							document.getElementById("notizblock").style.display = "none";						
						});
					}
					if (vehicle[i].locked == "")
					{
						document.getElementById("locked_" + vehicle[i].intern).style.display = "none";		
						
						$("#unlocked_" + vehicle[i].intern).dblclick(function (e) {	
							var veh = e.target.id.replace('unlocked_', '');
							e.preventDefault(); // Prevent form from submitting
							$.post("https://emergencydispatch/leitstelle_fahrzeug_sperren", JSON.stringify({
								vehicle: veh,
								grund: ""
							}));
							document.getElementById("unlocked_" + veh).style.display = "none";
							document.getElementById("locked_" + veh).style.display = "";
							return
						})				
					}
					else
					{
						document.getElementById("unlocked_" + vehicle[i].intern).style.display = "none";
						
						document.getElementById("locked_" + vehicle[i].intern).addEventListener('mouseenter', function(e) {
							document.getElementById("notizblock").style.display = "";
							document.getElementById("notizblock").style.top = e.clientY
							document.getElementById("notizblock").style.left = e.clientX
							document.getElementById("notizblock").innerHTML = e.target.getAttribute("locked")
							document.getElementById("notizblock").style.transform = "translate(-125px,20px)"
							
						});
						document.getElementById("locked_" + vehicle[i].intern).addEventListener('mouseleave', function(e) {
							document.getElementById("notizblock").style.display = "none";						
						});
						
						$("#locked_" + vehicle[i].intern).dblclick(function (e) {	
							var veh = e.target.id.replace('locked_', '');
							e.preventDefault(); // Prevent form from submitting
							$.post("https://emergencydispatch/leitstelle_fahrzeug_freigeben", JSON.stringify({
								vehicle: veh
							}));
							document.getElementById("unlocked_" + veh).style.display = "";
							document.getElementById("locked_" + veh).style.display = "none";
							return
						})
					}
					if (vehicle[i].besetzt == 1)
					{
						document.getElementById("veh_status_overview_" + vehicle[i].intern).setAttribute("besetzt", "true")
						document.getElementById("veh_status_overview_" + vehicle[i].intern).style.borderLeft = "5px solid lightgreen";
						document.getElementById("veh_status_overview_" + vehicle[i].intern).style.width = "226px"
						document.getElementById("lst_status_overview_" + vehicle[i].intern).style.marginLeft = "10px"
					}
					else
					{ document.getElementById("veh_status_overview_" + vehicle[i].intern).setAttribute("besetzt", "false") }
																								
					if (vehicle[i].status == 1) { document.getElementById("status_overview_" + vehicle[i].intern).style.color = StatusFarbe.status1.forecolor; document.getElementById("status_overview_" + vehicle[i].intern).style.background = StatusFarbe.status1.background; }
					else if (vehicle[i].status == 2) { document.getElementById("status_overview_" + vehicle[i].intern).style.color = StatusFarbe.status2.forecolor; document.getElementById("status_overview_" + vehicle[i].intern).style.background = StatusFarbe.status2.background; }
					else if (vehicle[i].status == 3) { document.getElementById("status_overview_" + vehicle[i].intern).style.color = StatusFarbe.status3.forecolor; document.getElementById("status_overview_" + vehicle[i].intern).style.background = StatusFarbe.status3.background; }
					else if (vehicle[i].status == 4) { document.getElementById("status_overview_" + vehicle[i].intern).style.color = StatusFarbe.status4.forecolor; document.getElementById("status_overview_" + vehicle[i].intern).style.background = StatusFarbe.status4.background; }
					else if (vehicle[i].status == 5) { document.getElementById("status_overview_" + vehicle[i].intern).style.color = StatusFarbe.status5.forecolor; document.getElementById("status_overview_" + vehicle[i].intern).style.background = StatusFarbe.status5.background; }
					else if (vehicle[i].status == 6) { document.getElementById("status_overview_" + vehicle[i].intern).style.color = StatusFarbe.status6.forecolor; document.getElementById("status_overview_" + vehicle[i].intern).style.background = StatusFarbe.status6.background; }
					else if (vehicle[i].status == 7) { document.getElementById("status_overview_" + vehicle[i].intern).style.color = StatusFarbe.status7.forecolor; document.getElementById("status_overview_" + vehicle[i].intern).style.background = StatusFarbe.status7.background; }
					else if (vehicle[i].status == 8) { document.getElementById("status_overview_" + vehicle[i].intern).style.color = StatusFarbe.status8.forecolor; document.getElementById("status_overview_" + vehicle[i].intern).style.background = StatusFarbe.status8.background; }
					else if (vehicle[i].status == 9) { document.getElementById("status_overview_" + vehicle[i].intern).style.color = StatusFarbe.status9.forecolor; document.getElementById("status_overview_" + vehicle[i].intern).style.background = StatusFarbe.status9.background; }
					else if (vehicle[i].status == 0) { document.getElementById("status_overview_" + vehicle[i].intern).style.color = StatusFarbe.status0.forecolor; document.getElementById("status_overview_" + vehicle[i].intern).style.background = StatusFarbe.status0.background; }
					else if (vehicle[i].status == "N") { document.getElementById("status_overview_" + vehicle[i].intern).style.color = StatusFarbe.statusN.forecolor; document.getElementById("status_overview_" + vehicle[i].intern).style.background = StatusFarbe.statusN.background; }
					else if (vehicle[i].status == "#") { document.getElementById("status_overview_" + vehicle[i].intern).style.color = StatusFarbe.statusR.forecolor; document.getElementById("status_overview_" + vehicle[i].intern).style.background = StatusFarbe.statusR.background; }
					else if (vehicle[i].status == "C") { document.getElementById("status_overview_" + vehicle[i].intern).style.color = StatusFarbe.statusC.forecolor; document.getElementById("status_overview_" + vehicle[i].intern).style.background = StatusFarbe.statusC.background; }
					else if (vehicle[i].status == "E") { document.getElementById("status_overview_" + vehicle[i].intern).style.color = StatusFarbe.statusE.forecolor; document.getElementById("status_overview_" + vehicle[i].intern).style.background = StatusFarbe.statusE.background; }
					else if (vehicle[i].status == "F") { document.getElementById("status_overview_" + vehicle[i].intern).style.color = StatusFarbe.statusF.forecolor; document.getElementById("status_overview_" + vehicle[i].intern).style.background = StatusFarbe.statusF.background; }
					else if (vehicle[i].status == "H") { document.getElementById("status_overview_" + vehicle[i].intern).style.color = StatusFarbe.statusH.forecolor; document.getElementById("status_overview_" + vehicle[i].intern).style.background = StatusFarbe.statusH.background; }
					else if (vehicle[i].status == "J") { document.getElementById("status_overview_" + vehicle[i].intern).style.color = StatusFarbe.statusJ.forecolor; document.getElementById("status_overview_" + vehicle[i].intern).style.background = StatusFarbe.statusJ.background; }
					else if (vehicle[i].status == "L") { document.getElementById("status_overview_" + vehicle[i].intern).style.color = StatusFarbe.statusL.forecolor; document.getElementById("status_overview_" + vehicle[i].intern).style.background = StatusFarbe.statusL.background; }
					else if (vehicle[i].status == "c") { document.getElementById("status_overview_" + vehicle[i].intern).style.color = StatusFarbe.statusc.forecolor; document.getElementById("status_overview_" + vehicle[i].intern).style.background = StatusFarbe.statusc.background; }
					else  { document.getElementById("status_overview_" + vehicle[i].intern).style.color = "black"; document.getElementById("status_overview_" + vehicle[i].intern).style.background = "white"; }
				
					$("#status_overview_" + vehicle[i].intern).click(function (e) {	
						Status_aendern_Fahrzeug = e.target.id.replace('status_overview_', '');
						e.preventDefault(); // Prevent form from submitting
						$.post("https://emergencydispatch/status_aendern_laden", JSON.stringify({
							vehicle: e.target.id.replace('status_overview_', '')
						}));
						return
					})
				}
			}		
		}				
	}
	function AnrufleitungenUpdate(anrufleitungen)
	{
		if (document.getElementById("ctl_anrufleitungen"))
		{
			var InsertText = "";
			if (anrufleitungen.length > 0)
			{
				for (var i = 0; i < anrufleitungen.length; i ++)
				{
					//id = v.id, target = v.target, type = v.type, vehicle = v.vehicle, number = v.player.phonenumber
					
					var item_bg = "#333"
					var item_color = "white"
					var item_anrufer = anrufleitungen[i].number
                    var item_calltaker = ""
					
					if (anrufleitungen[i].target == null)
					{ item_bg = anrufleitungen[i].background; item_color = anrufleitungen[i].color; }
                   	else { item_calltaker = anrufleitungen[i].target.name }
										
					if (anrufleitungen[i].vehicle != "" && anrufleitungen[i].vehicle != null && anrufleitungen[i].vehicle)
					{ item_anrufer = anrufleitungen[i].vehicle }
					
					InsertText += '<div id="emergencycall_take_' + anrufleitungen[i].id + '" style="text-align:center;float:left;padding:5px 5px;width:165px;margin:5px 5px;background:' + item_bg + ';color:' + item_color + ';border-radius:5px;cursor:pointer;">'
						InsertText += '<b id="b_emergencycall_take_' + anrufleitungen[i].id + '">' + anrufleitungen[i].type + '</b><br />'
						InsertText += item_anrufer + '<br /><br />';
						InsertText += "(" + anrufleitungen[i].time + " Uhr)"
                    	if (item_calltaker != "")
                        { InsertText += '<br /><i class="fa-solid fa-arrow-right" style="color:white;font-size:12px;margin-right:5px;"></i>' + item_calltaker }
					InsertText += '</div>';				
				}
			}
			
			document.getElementById("ctl_anrufleitungen").innerHTML = InsertText;
			
			for (var i = 0; i < anrufleitungen.length; i++)
			{
				$("#emergencycall_take_" + anrufleitungen[i].id).click(function (e) {					
					e.preventDefault(); // Prevent form from submitting
					$.post("https://emergencydispatch/ctl_take_call", JSON.stringify({
						id: e.target.id.replace('emergencycall_take_', ''),
					}));
					return
				})	
				$("#b_emergencycall_take_" + anrufleitungen[i].id).click(function (e) {					
					e.preventDefault(); // Prevent form from submitting
					$.post("https://emergencydispatch/ctl_take_call", JSON.stringify({
						id: e.target.id.replace('b_emergencycall_take_', ''),
					}));
					return
				})	
			}
		}
	}
	function LeitstelleEinsatzliste(list, anrufleitungen)
	{
		if (EinsatzlisteLaden == true || document.getElementById("btn_e_offen"))
		{
			EinsatzlisteLaden = false;
			var Icon = "fa fa-caret-down"
			
			var insertText = '<div style="width: 100%; height: 10px"></div>';
						
			if (OffeneNotrufeOpen == "none") { Icon = "fa fa-caret-left" } else { Icon = "fa fa-caret-down" }
			
			insertText += '<button class="einsatzliste-btn" id="btn_e_offen">Einsatzliste:</button>';
			
			insertText += '<div class="einsatzliste-container" style="display:' + OffeneNotrufeOpen + '">';
				if (list.length > 0)
				{
					insertText += 'Suche:<br /><input type="text" class="dispatch_textbox" style="width: 100%" name="dispatch_list_filter" id="dispatch_list_filter">';
					insertText += '<div style="width:100%;margin-top:20px;margin-bottom:10px;text-align:left">';
						insertText += '<button id="dispatch_list_filter_info" style="padding:7px 30px;font-size:16px;background:#285170;color:white;cursor:pointer;margin-right:20px"><i class="fa-solid fa-circle-info"></i> Info</button>'
						insertText += '<button id="dispatch_list_filter_offen" style="padding:7px 30px;font-size:16px;background:#285170;color:white;cursor:pointer;margin-right:20px"><i class="fa-solid fa-circle-exclamation"></i> Offen</button>'
						insertText += '<button id="dispatch_list_filter_arbeit" style="padding:7px 30px;font-size:16px;background:#285170;color:white;cursor:pointer;margin-right:20px"><i class="fa-solid fa-hammer"></i> in Arbeit</button>'
						insertText += '<button id="dispatch_list_filter_erledigt" style="padding:7px 30px;font-size:16px;background:#285170;color:white;cursor:pointer;margin-right:20px"><i class="fa-solid fa-circle-check"></i> Erledigt</button>'
					insertText += '</div>';	
				
					list.reverse()
					insertText += '<table id="dispatch_list" class="dispatch_table">';						
						for (var i = 0; i < list.length; i ++)
						{
							var einsatz_status = '<i class="fa-solid fa-circle-exclamation" style="font-size:24px"></i>'
							var einsatz_status_bg = '#7A297B'
							var einsatzmeldung = list[i].issue
							var einsatzort = list[i].postal
							var zielort = ''
							
							if (list[i].finish_place)
							{
								if (list[i].finish_place != "")
								{ zielort = "@" + list[i].finish_place; }
							}
							if (list[i].interne_notizen)
							{
								if (list[i].interne_notizen != "")
								{
									if (zielort != "")
									{ zielort += "<br /><br />"; }
									zielort += "Notizen:<br />" + list[i].interne_notizen
								}
							}

							if (list[i].dispatch_local != "")
							{ einsatzort = list[i].postal + "<br  />" + list[i].dispatch_local; }
						
							if (list[i].dispatch_issue != "")
							{
								einsatzmeldung = ''
								
								if (list[i].dispatch_code != "")
								{ einsatzmeldung = '<b>(' + list[i].dispatch_code + ')</b><br /><br />' }
							
								einsatzmeldung += list[i].dispatch_issue
							}
							
							if (list[i].info == 1 && list[i].status < 3)
							{ einsatz_status = '<i class="fa-solid fa-circle-info" style="font-size:24px"></i>'; einsatz_status_bg = '#222' }
							else
							{
								if (list[i].status == 1)
								{
									einsatz_status = '<i class="fa-solid fa-hammer" style="font-size:24px"></i>'; einsatz_status_bg = '#232B99'
									if (list[i].occupied == false && list[i].meldestapel == 0)
									{ einsatz_status += ' <i class="fa-solid fa-empty-set" style="font-size:24px;margin-left:8px"></i>'; }
								}
								if (list[i].status == 2)
								{ einsatz_status = '<i class="fa-solid fa-circle-check" style="font-size:24px"></i>'; einsatz_status_bg = '#085820' }
							
								if (list[i].meldestapel == 1 && list[i].status < 3)
								{ einsatz_status += '<i class="fa-solid fa-alarm-clock" style="font-size:24px;margin-left:8px"></i>'; einsatz_status_bg = '#EA6000' }	
							}
							
							insertText += '<tr info="' + list[i].info + '" status="' + list[i].status + '" meldestapel="' + list[i].meldestapel + '">';							
								insertText += '<td style="white-space: nowrap;background: ' + einsatz_status_bg + '">E-Nr. ' + list[i].number + '<br />' + list[i].date + '<br /><br />' + einsatz_status + '</td>';
								insertText += '<td>' + einsatzort + '</td>';
								insertText += '<td>' + einsatzmeldung + '</td>';
								insertText += '<td>' + zielort + '</td>';
								
								insertText += '<td style="white-space: nowrap;">'
									insertText += '<i id="take_' + list[i].number + '" class="fa-solid fa-pen" style="cursor:pointer;font-size:18px;color:white;background:#1154A2;border-radius:5px;padding:7px 7px;margin-right:20px"></i>'
										
									if (list[i].status == 2)
									{ insertText += '<i id="archive_' + list[i].number + '" class="fa-solid fa-trash" style="cursor:pointer;font-size:20px;color:white;background:indianred;border-radius:5px;padding:7px 7px;"></i>' }
									else
									{ insertText += '<i id="cancel_' + list[i].number + '" class="fa-solid fa-trash" style="cursor:pointer;font-size:20px;color:white;background:indianred;border-radius:5px;padding:7px 7px;"></i>' }
								insertText += '</td>';								
							insertText += '</tr>';
						}
					insertText += '</table>';
				}
			insertText += '</div>';
			$("#leitstelle_middle").empty().append(insertText);
			
			if (document.getElementById("dispatch_list_filter"))
			{ DispatchListFilter() }
			
			AnrufleitungenUpdate(anrufleitungen);
			
			if (list.length > 0)
			{		
				document.getElementById("dispatch_list_filter").addEventListener("keyup", DispatchListFilter);	
					
				if (DispatchListInfo == false)
				{ document.getElementById("dispatch_list_filter_info").style.background = "#333" }
				if (DispatchListOffen == false)
				{ document.getElementById("dispatch_list_filter_offen").style.background = "#333" }
				if (DispatchListArbeit == false)
				{ document.getElementById("dispatch_list_filter_arbeit").style.background = "#333" }
				if (DispatchListErledigt == false)
				{ document.getElementById("dispatch_list_filter_erledigt").style.background = "#333" }
			
				$("#dispatch_list_filter_info").click(function (e) {	
					e.preventDefault(); // Prevent form from submitting
					
					if (DispatchListInfo == false)
					{ DispatchListInfo = true; document.getElementById("dispatch_list_filter_info").style.background = "#285170" }
					else
					{ DispatchListInfo = false; document.getElementById("dispatch_list_filter_info").style.background = "#333" }
					
					DispatchListFilter()
					
					return
				})	
			
				$("#dispatch_list_filter_offen").click(function (e) {	
					e.preventDefault(); // Prevent form from submitting
					
					if (DispatchListOffen == false)
					{ DispatchListOffen = true; document.getElementById("dispatch_list_filter_offen").style.background = "#285170" }
					else
					{ DispatchListOffen = false; document.getElementById("dispatch_list_filter_offen").style.background = "#333" }
					
					DispatchListFilter()
					
					return
				})	
			
				$("#dispatch_list_filter_arbeit").click(function (e) {	
					e.preventDefault(); // Prevent form from submitting
					
					if (DispatchListArbeit == false)
					{ DispatchListArbeit = true; document.getElementById("dispatch_list_filter_arbeit").style.background = "#285170" }
					else
					{ DispatchListArbeit = false; document.getElementById("dispatch_list_filter_arbeit").style.background = "#333" }
					
					DispatchListFilter()
					
					return
				})	
			
				$("#dispatch_list_filter_erledigt").click(function (e) {	
					e.preventDefault(); // Prevent form from submitting
					
					if (DispatchListErledigt == false)
					{ DispatchListErledigt = true; document.getElementById("dispatch_list_filter_erledigt").style.background = "#285170" }
					else
					{ DispatchListErledigt = false; document.getElementById("dispatch_list_filter_erledigt").style.background = "#333" }
					
					DispatchListFilter()
					
					return
				})	
			}
			
			for (var i = 0; i < list.length; i ++)
			{		
				$("#take_" + list[i].number).click(function (e) {			
					Neuer_Einsatz = false;
					e.preventDefault(); // Prevent form from submitting
					$.post("https://emergencydispatch/einsatz_laden", JSON.stringify({
						number: e.target.id.replace('take_', '')
					}));
					return
				})		

				if (document.getElementById("cancel_" + list[i].number))
				{
					$("#cancel_" + list[i].number).dblclick(function (e) {			
						Neuer_Einsatz = false;		
						EinsatzlisteLaden = true;
						e.preventDefault(); // Prevent form from submitting
						$.post("https://emergencydispatch/einsatz_beenden", JSON.stringify({
						  einsatznummer: e.target.id.replace('cancel_', ''),
						  status: 1,
						  schnell: true
						}));
						return
					})								
				}
				else
				{
					$("#archive_" + list[i].number).dblclick(function (e) {			
						Neuer_Einsatz = false;			
						EinsatzlisteLaden = true;
						e.preventDefault(); // Prevent form from submitting
						$.post("https://emergencydispatch/einsatz_archivieren", JSON.stringify({
						  einsatznummer: e.target.id.replace('archive_', ''),
						  status: 1,
						  schnell: true
						}));
						return
					})	
				}				
			}
		}
	}

	function LeitstelleEinsatzArchiv(archiv)
	{
		$("#leitstelle_middle").empty().append('');
		$("#leitstelle_middle").append('<div style="width: 100%; height: 10px"></div>');
		$("#leitstelle_middle").append('<h2>Einsatzarchiv</h2>');
		if (archiv.length === 0)
		{
			$("#leitstelle_middle").append('<span id="success">keine Einträge im Archiv</span><br />');
		}
		else
		{
					
			archiv.reverse()
			var InsertText = '<table id="dispatch_list" class="dispatch_table" style="width:100%">'
			InsertText += 'Suche:<br /><input type="text" class="dispatch_textbox" style="width: 100%" name="dispatch_list_filter" id="dispatch_list_filter">';
				
				InsertText += '<tr>';
					InsertText += '<th>E-Nr.</th>';
					InsertText += '<th>Datum<br />Uhrzeit</th>';
					InsertText += '<th>PLZ</th>';
					InsertText += '<th>Anliegen</th>';
					InsertText += '<th></th>';
				InsertText += '</tr>';
				
				for (var i = 0; i < archiv.length; i ++)
				{
					InsertText += '<tr>'
						InsertText += '<td>' + archiv[i].number + '</td>';
						InsertText += '<td>' + archiv[i].date + '<br />' + archiv[i].time + '</td>';
						InsertText += '<td>' + archiv[i].postal + '</td>';
						InsertText += '<td>'
							if (archiv[i].dispatch_issue != "")
							{ InsertText += archiv[i].dispatch_issue }
							else
							{ InsertText += archiv[i].issue }
						InsertText += '</td>';
						InsertText += '<td><i id="take_' + archiv[i].number + '" class="fa-solid fa-eye" style="font-size:16px;padding:10px 10px;border-radius:5px;cursor:pointer;background:#285170"></i></td>'
					InsertText += '</tr>';
				
				}
			InsertText += '</table>'
			
			document.getElementById("leitstelle_middle").innerHTML = InsertText
			
			document.getElementById("dispatch_list_filter").addEventListener("keyup", DispatchListFilter);	
				
			for (var i = 0; i < archiv.length; i ++)
			{
				$("#take_" + archiv[i].number).click(function (e) {			
					Neuer_Einsatz = false;	
					e.preventDefault(); // Prevent form from submitting
					$.post("https://emergencydispatch/einsatz_laden", JSON.stringify({
						number: e.target.id.replace('take_', '')
					}));
					return
				})	
			}
		}
	}


	function CreateDisptachFalse()
	{
		
	}

	function MeldungEingegeben()
	{
		if(Neuer_Einsatz == true)
		{
			if (document.getElementById("caller_issue").value != "")
			{
				document.getElementById("caller_issue").style.background = "#1F2A36";
				document.getElementById("dispatch_issue").value = document.getElementById("caller_issue").value
			}
			else
			{
				document.getElementById("caller_issue").style.background = "yellow";
			}
			
			if (document.getElementById("caller_phonenumber").value != "")
			{
				document.getElementById("caller_phonenumber").style.background = "#1F2A36";
			}
			else
			{
				document.getElementById("caller_phonenumber").style.background = "yellow";
			}
			
			if (document.getElementById("dispatch_postal_code").value != "")
			{
				document.getElementById("dispatch_postal_code").style.background = "#1F2A36";
			}
			else
			{
				document.getElementById("dispatch_postal_code").style.background = "yellow";
			}
		}
		else
		{
			if (document.getElementById("dispatch_issue").value != "")
			{
				document.getElementById("dispatch_issue").style.background = "#1F2A36";
			}
			else
			{
				document.getElementById("dispatch_issue").style.background = "yellow";
			}
		}
	}

	function StichwortAuswahl(set_bluelight)
	{	
		let mylist =  document.getElementById("dispatch_code")
		let stichwort =  document.getElementById("dispatch_code").value;
		document.getElementById("alarmierungsvorschlag").style.display = "none";
		$("#alarmierungsvorschlag").empty().append("Alarmierungsvorschlag laut Stichwort:");
		
		if(stichwort != "" && stichwort != null)
		{
			document.getElementById("alarmierungsvorschlag").style.display = "block";
			mylist.style.background = "#1F2A36";
			mylist.style.color = "white";
			for (var i = 0; i < AlarmcodeList.length; i ++)		
			{
				if (AlarmcodeList[i].code == stichwort)
				{
					if (set_bluelight == true)
					{
						if(AlarmcodeList[i].bluelight == 1)
						{
							MitBlaulicht = true;
							document.getElementById("dispatch_bluelight").style.background = "url(img/bluelight_on.png)";
						}
						else
						{
							MitBlaulicht = false;
							document.getElementById("dispatch_bluelight").style.background = "url(img/bluelight_off.png)";
						}
					}
					$("#alarmierungsvorschlag").empty().append("Alarmierungsvorschlag laut Stichwort:<br /><br />");
					var StichwortFahrzeuge = AlarmcodeList[i].vehicles.split(",");
					var FahrzeugtypenAlarmiert = [];
					
					if (StichwortFahrzeuge.length > 0)
					{
						if (DispatchVehicles.length > 0)
						{	
							for (var d = 0; d < DispatchVehicles.length; d ++)
							{
								FahrzeugtypenAlarmiert.push(DispatchVehicles[d].type);
							}
						}
						
						for (var f = 0; f < StichwortFahrzeuge.length; f ++)
						{
							var IconText = '<img id="stichwort_fahrzeug_' + f + '" src="img/kreuz.png" style="width: 20px" />';
							
							if (FahrzeugtypenAlarmiert.length > 0)
							{
								for (var d = 0; d < FahrzeugtypenAlarmiert.length; d ++)
								{
									var removed = false;
									if (StichwortFahrzeuge[f].includes("/"))
									{
										var StichwortFahrzeuge2 = StichwortFahrzeuge[f].split("/");
										for (var a = 0; a < StichwortFahrzeuge2.length; a ++)
										{	
											if (removed == false && StichwortFahrzeuge2[a] == FahrzeugtypenAlarmiert[d])
											{
												IconText = '<img id="stichwort_fahrzeug_' + f + '" src="img/haken.png" style="width: 20px" />';
												FahrzeugtypenAlarmiert.splice(d, 1);
												break;
											}
										}										
									}
									else
									{
										if (removed == false && FahrzeugtypenAlarmiert[d] == StichwortFahrzeuge[f])
										{
											IconText = '<img id="stichwort_fahrzeug_' + f + '" src="img/haken.png" style="width: 20px" />';
											FahrzeugtypenAlarmiert.splice(d, 1);
											break;
										}
									}
								}
							}
							
							$("#alarmierungsvorschlag").append(IconText + "   " + StichwortFahrzeuge[f].replaceAll("/", " oder ") + "<br />");
						}
					}
				}
			}
			
			$("#alarmierungsvorschlag").append('<br /><center><button id="aao_alarm" style="cursor:pointer; width:90%;color:white;background:darkred;border: thin solid white;border-radius:5px;font-size:14px;font-family:Arial;height:30px;">Alarmierung nach AAO durchführen</button><br /></center>');
			document.getElementById("aao_alarm").addEventListener("click", AAOAlarm);
		}
		else
		{
			mylist.style.background = "yellow";
			mylist.style.color = "black";
		}
	}
	
	function AAOAlarm()
	{		
		let mylist =  document.getElementById("dispatch_code")
		let stichwort = document.getElementById("dispatch_code").value;
		
		if (document.getElementById("dispatch_issue").value != "" && stichwort != "")
		{
			var vehiclelist = []
			for (var i = 0; i < AlarmcodeList.length; i ++)		
			{
				if (AlarmcodeList[i].code == stichwort)
				{
					var StichwortFahrzeuge = AlarmcodeList[i].vehicles.split(",");
					var FahrzeugtypenAlarmiert = [];
					
					if (StichwortFahrzeuge.length > 0)
					{
						if (DispatchVehicles.length > 0)
						{	
							for (var d = 0; d < DispatchVehicles.length; d ++)
							{
								FahrzeugtypenAlarmiert.push(DispatchVehicles[d].type);
							}
						}
						
						for (var f = 0; f < StichwortFahrzeuge.length; f ++)
						{
							var FahrzeugAlarmiert = false;
							var EhrenamtAlarmieren = "";
														
							if (FahrzeugtypenAlarmiert.length > 0)
							{
								for (var d = 0; d < FahrzeugtypenAlarmiert.length; d ++)
								{
									if (StichwortFahrzeuge[f].includes("/"))
									{
										var StichwortFahrzeuge2 = StichwortFahrzeuge[f].split("/");
										for (var a = 0; a < StichwortFahrzeuge2.length; a ++)
										{	
											if (StichwortFahrzeuge2[a] == FahrzeugtypenAlarmiert[d])
											{
												FahrzeugAlarmiert = true;
												FahrzeugtypenAlarmiert.splice(d, 1);
												break;
											}
										}										
									}
									else
									{
										if (FahrzeugtypenAlarmiert[d] == StichwortFahrzeuge[f])
										{
											FahrzeugAlarmiert = true;
											FahrzeugtypenAlarmiert.splice(d, 1);
											break;
										}
									}
								}
							}

							if (FahrzeugAlarmiert == false)
							{
								var FahrzeugID = 0;
								var FahrzeugAlarmieren = false;
								
								if (StichwortFahrzeuge[f].includes("Ehrenamt:"))
								{									
							
									var freiwillige = document.getElementById("freiwillige_alarmieren").children;
									
									for(var a = 0; a < freiwillige.length; a++)
									{										
										if(freiwillige[a].id.includes("alarm_freiwillig_"))
										{
											if (freiwillige[a].innerHTML == StichwortFahrzeuge[f].replace("Ehrenamt: ", ""))
											{
												EhrenamtAlarmieren = freiwillige[a].id.replace("alarm_freiwillig_", "")
												FahrzeugAlarmieren = true;
											}
										}
									}									
								}
								else
								{
									for (var d = 0; d < AvaibleVehicles.length; d ++)
									{
										if (StichwortFahrzeuge[f].includes("/"))
										{
											var StichwortFahrzeuge2 = StichwortFahrzeuge[f].split("/");
											for (var a = 0; a < StichwortFahrzeuge2.length; a ++)
											{
												if (StichwortFahrzeuge2[a] == AvaibleVehicles[d].type && AvaibleVehicles[d].status != StatusFinish)
												{
													FahrzeugAlarmieren = true;
													FahrzeugID = AvaibleVehicles[d].intern
													AvaibleVehicles.splice(d, 1);
													break;
												}
											}										
										}
										else
										{
											if (AvaibleVehicles[d].type == StichwortFahrzeuge[f] && AvaibleVehicles[d].status != StatusFinish)
											{
												FahrzeugAlarmieren = true;
												FahrzeugID = AvaibleVehicles[d].intern
												AvaibleVehicles.splice(d, 1);
												break;
											}
										}
									}
									
									if (FahrzeugAlarmieren == false)
									{
										for (var d = 0; d < AvaibleVehicles.length; d ++)
										{
											if (StichwortFahrzeuge[f].includes("/"))
											{
												var StichwortFahrzeuge2 = StichwortFahrzeuge[f].split("/");
												for (var a = 0; a < StichwortFahrzeuge2.length; a ++)
												{
													if (StichwortFahrzeuge2[a] == AvaibleVehicles[d].type)
													{
														FahrzeugAlarmieren = true;
														FahrzeugID = AvaibleVehicles[d].intern
														AvaibleVehicles.splice(d, 1);
														break;
													}
												}										
											}
											else
											{
												if (AvaibleVehicles[d].type == StichwortFahrzeuge[f])
												{
													FahrzeugAlarmieren = true;
													FahrzeugID = AvaibleVehicles[d].intern
													AvaibleVehicles.splice(d, 1);
													break;
												}
											}
										}
									}
								}
					
								if (FahrzeugAlarmieren == true)
								{	
									
									if (EhrenamtAlarmieren != "")
									{
										let blaulicht = "yes";					
										if (MitBlaulicht == false) { blaulicht="no";}
																
										let alarmmeldung = document.querySelector("#dispatch_issue").value;
										let zusatzinfo = document.querySelector("#dispatch_local_input").value;		
										
										$.post("https://emergencydispatch/freiwillig_alarmierung", JSON.stringify({
											vehicle: EhrenamtAlarmieren,
											einsatznummer: dispatch_number,
											stichwort: stichwort,
											alarmmeldung: alarmmeldung,
											zusatzinfo: zusatzinfo,
											postal: dispatch_postal,
											koordinaten: dispatch_location,
											city: document.getElementById("dispatch_local_city").value,
											firstname: document.getElementById("dispatch_finish_firstname").value,
											lastname: document.getElementById("dispatch_finish_lastname").value,	
											status: 1,
											blaulicht: blaulicht
										}));					
										
										document.getElementById("alarm_freiwillig_" + EhrenamtAlarmieren).style.background = "white";
										document.getElementById("alarm_freiwillig_" + EhrenamtAlarmieren).style.color = "black";
										$("#alarm_freiwillig_" + EhrenamtAlarmieren).append(" (alarmiert)");
									}
									else
									{	
										vehiclelist.push(FahrzeugID);
									}
								}
							}
						}
					}
				}
			}
			
			if (vehiclelist.length > 0)
			{
				let blaulicht = "yes";					
				if (MitBlaulicht == false) { blaulicht="no";}
										
				let alarmmeldung = document.querySelector("#dispatch_issue").value;
				let zusatzinfo = document.querySelector("#dispatch_local_input").value;		
							
				var sds_alarm = true
				var dme_alarm = true
				var wache_alarm = true
					
				if (document.getElementById("alarmierung_sds").getAttribute("aktiv") == "false")
				{ sds_alarm = false; }
				if (document.getElementById("alarmierung_dme").getAttribute("aktiv") == "false")
				{ dme_alarm = false; }
				if (document.getElementById("alarmierung_wache").getAttribute("aktiv") == "false")
				{ wache_alarm = false; }
							
				if (alarmmeldung != null && alarmmeldung != "" && stichwort != null && stichwort != "")
				{					
					dispatch_status = 1;
					Leitstelle_Einsatz_speichern(true)
					
					$.post("https://emergencydispatch/fahrzeug_alarmierung", JSON.stringify({
						vehicles: vehiclelist,
						einsatznummer: dispatch_number,
						stichwort: stichwort,
						alarmmeldung: document.getElementById("dispatch_issue").value,
						zusatzinfo: zusatzinfo,
						postal: dispatch_postal,
						koordinaten: dispatch_location,
						zielort: document.getElementById("dispatch_finish_place").value,
						city: document.getElementById("dispatch_local_city").value,
						firstname: document.getElementById("dispatch_finish_firstname").value,
						lastname: document.getElementById("dispatch_finish_lastname").value,	
						status: 1,
						blaulicht: blaulicht,
						sds_alarm: sds_alarm,
						dme_alarm: dme_alarm,
						wache_alarm: wache_alarm
					}));
				}
			}
		}
	}
	
	function AnrufDaten(coords, plz, anrufer, meldung, dispatch, location)
	{		
		document.getElementById("caller_issue").value = meldung;
		document.getElementById("caller_phonenumber").value = anrufer.phonenumber;
		document.getElementById("dispatch_postal_code").value = plz;
		document.getElementById("dispatch_issue").value = dispatch;
		document.getElementById("dispatch_local_input").value = location;
		
		PostalCheck();
		
		if (plz == null)
		{
			EinsatzCoords = null;
			document.getElementById("dispatch_postal_code").value = "";
		}
		
		EinsatzCoords = coords;
		MeldungEingegeben();
	}
	
	function POICheck()
	{
		if (document.getElementById("dispatch_local_input").value != "" || document.getElementById("dispatch_local_input").value != null)
		{
			for (var i = 0; i < POIList.length; i ++)
			{
				if (document.getElementById("dispatch_local_input").value == POIList[i].poi)
				{
					document.getElementById("dispatch_postal_code").value = POIList[i].postal[0]
					document.getElementById("dispatch_postal_city").value = POIList[i].city
					PostalCheck()
					break
				}
			}
		}
	}
	
	function PostalCheck()
	{
		MeldungEingegeben()
		if (document.getElementById("dispatch_postal_code").value == "" || document.getElementById("dispatch_postal_code").value == null)
		{
			document.getElementById("dispatch_postal_code_found").setAttribute("found", "false") 
			document.getElementById("dispatch_postal_code_found").className = "fa-solid fa-x"
			document.getElementById("dispatch_postal_code_found").style.color = "indianred"
			document.getElementById("dispatch_postal_dispatches").style.display = "none";			
		}
		else
		{
			$.post("https://emergencydispatch/plz_check", JSON.stringify({
				plz: document.getElementById("dispatch_postal_code").value
			}));		
		}
	}
	
	function LeitstelleEinsatzdaten(Header, Einsatzdaten, Notizen, Statuslog, freiwillige, coords, plz)
	{		
		EinsatzCoords = coords;
		DispatchVehicles = [];
		AvaibleVehicles = [];
		MitBlaulicht = true;
				
		var InsertText = '<div id="Einsatzmaske_offen" style="float:left;height:10px;width: 99%;"></div>';
		var dispatch_status_label = '<label style="color: indianred"><b>offen</b></label>';
		
		if (Neuer_Einsatz == false)
		{
			dispatch_number = Einsatzdaten.number;
			dispatch_status = Einsatzdaten.status;
			dispatch_postal = Einsatzdaten.postal;
			dispatch_location = Einsatzdaten.location_x + " " + Einsatzdaten.location_y + " " + Einsatzdaten.location_z;

			if (Einsatzdaten.bluelight == "no")
			{
				MitBlaulicht = false;
			}
			
			if (Einsatzdaten.status == 1 || Einsatzdaten.status == 0)
			{
				$.post("https://emergencydispatch/freie_fahrzeuge", JSON.stringify({
					number: Einsatzdaten.number
				}));
			}
			
			if (Einsatzdaten.status == 2) { dispatch_status_label = '<label style="color: lightgreen">erledigt</label>' }
			if (Einsatzdaten.status == 1) { dispatch_status_label = '<label style="color: yellow">in Arbeit</label>' }
			if (Einsatzdaten.status == 3) { dispatch_status_label = '<label style="color: skyblue"><b>archiviert</b></label>' }
					
			if (Einsatzdaten.status < 2 && Einsatzdaten.meldestapel == 1)
			{ dispatch_status_label = '<label style="color: orangered"><b>Meldestapel</b></label>' }
			else if (Einsatzdaten.status < 2 && Einsatzdaten.info == 1)
			{ dispatch_status_label = '<label style="color: white"><b>Info</b></label>' }
		
			if (Einsatzdaten.status < 3)
			{			
				InsertText += '<div style="float:left;width:100%;height:40px;margin-bottom: 20px; padding-top: 10px; padding-bottom: 10px; border: thin solid white;border-width:2px;border-radius:10px;">';	
				if (Einsatzdaten.status == 0 || Einsatzdaten.status == 1)
				{
					InsertText += '<div style="float:left;top:0px;left:0px;width:20%;height:40px;margin: auto auto"><img id="einsatz_speichern2_' + Einsatzdaten.number + '" src="img/ctl_dispatch_speichern.png" style="cursor:pointer;" height="40px" /></div>';
					InsertText += '<div style="float:left;top:0px;left:20%;width:20%;height:40px;margin: auto auto"><img id="einsatz_meldestapel2_' + Einsatzdaten.number + '" src="img/ctl_dispatch_meldestapel.png" style="cursor:pointer;" height="40px" /></div>';
					InsertText += '<div style="float:left;top:0px;left:40%;width:20%;height:40px;margin: auto auto"><img id="einsatz_kopieren2_' + Einsatzdaten.number + '" src="img/ctl_dispatch_kopieren.png" style="cursor:pointer;" height="40px" /></div>';
					InsertText += '<div style="float:left;top:0px;left:60%;width:20%;height:40px;margin: auto auto"><img id="einsatz_merge2_' + Einsatzdaten.number + '" src="img/ctl_dispatch_merge.png" style="cursor:pointer;" height="40px" /></div>';
					InsertText += '<div style="float:left;top:0px;left:80%;width:20%;height:40px;margin: auto auto"><img id="einsatz_weiterleiten2_' + Einsatzdaten.number + '" src="img/ctl_dispatch_weiterleiten.png" style="cursor:pointer;" height="40px" /></div>';
				}
				else if (Einsatzdaten.status == 2)
				{
					InsertText += '<div style="float:left; top:0px;left:75%;width:25%;height:40px;margin: auto auto"><img style="cursor:pointer" id="einsatz_archivieren2_' + Einsatzdaten.number + '" style="cursor:pointer" src="img/ctl_dispatch_archivieren.png" style="cursor:pointer;" height="40px" /></div>';
				}		
				
				InsertText += '</div>';
			}
			
			InsertText += '<div id="anruferdaten" style="float:left;font-size:20px;font-weight:bold;margin-bottom:5px">Allgemeine Angaben:</div>';
			InsertText += '<div id="anruferdaten" style="float:left;width:98%;padding:1% 1%;background:#2A3A4A;border-radius:10px;text-align:left">';
				InsertText += '<div style="float:left;width:30%;margin-right:5.0%;">';
					InsertText += 'Einsatznummer:<br /><input class="dispatch_textbox" id="label_einsatznummer" readonly type="text" value="' + Einsatzdaten.number + '" />';
				InsertText += '</div>';
				InsertText += '<div style="float:left;width:30%;margin-right:5.0%">';
					InsertText += 'Melder:<br /><input class="dispatch_textbox" id="dispatch_caller_name" type="text" value="' + Einsatzdaten.caller_name + '" />';
				InsertText += '</div>';
				InsertText += '<div style="float:right;width:30%">';
					InsertText += 'Telefon:<br /><input class="dispatch_textbox" id="dispatch_caller_phonenumber" style="width:80%" type="text" value="' + Einsatzdaten.caller_phonenumber + '" />';
					InsertText += '<i class="fa-solid fa-phone" id="dispatch_caller_call" style="color:white;margin-left:7px;cursor:pointer"></i>';
				InsertText += '</div>';
				
				InsertText += '<div style="float:right;width:100%;height:20px"></div>';
				
				InsertText += '<div style="float:left;width:30%;margin-right:5%">';
					InsertText += 'Datum, Uhrzeit:<br /><input class="dispatch_textbox" type="text" readonly value="' + Einsatzdaten.date + ', ' + Einsatzdaten.time + '" />';
				InsertText += '</div>';
				InsertText += '<div style="float:left;width:30%;margin-right:5%">';
					if (Einsatzdaten.status < 3)
					{
						InsertText += 'Status:<br />';
						InsertText += '<ul style="float:left;background:#2A3A4A;font-size:16px;">';
							InsertText += '<li class="parent" style="margin-left:5px;padding:5px 5px;cursor:pointer;font-size:16px;background:#2A3A4A;font-size:16px;">' + dispatch_status_label
							InsertText += ' <i class="fa fa-caret-down" style="margin-left:25px;"></i>';
								InsertText += '<ul class="child">';
									InsertText += '<li id="einsatzmaske_status_offen">Status: offen</li>';
									InsertText += '<li id="einsatzmaske_status_arbeit">Status: in Arbeit</li>';
									InsertText += '<li id="einsatzmaske_status_erledigt">Status: erledigt</li>';
									InsertText += '<li id="einsatzmaske_status_info">Status: Info</li>';
								InsertText += '</ul>';
							InsertText += '</li>';
						InsertText += '</ul>';						
					}
					else
					{ InsertText += 'Status:<br />' + dispatch_status_label; }
				InsertText += '</div>';
				InsertText += '<div style="float:right;width:30%">';
					InsertText += 'Disponent:<br /><input class="dispatch_textbox" type="text" readonly value="' + Einsatzdaten.dispatcher + '" />';
				InsertText += '</div>';
			InsertText += '</div>';
			
			InsertText += '<div id="anruferdaten" style="float:left;font-size:20px;margin-top:20px;font-weight:bold;margin-bottom:5px">Angaben des Anrufers:</div>';
			InsertText += '<div id="anruferdaten" style="float:left;width:98%;padding:1% 1%;background:#2A3A4A;border-radius:10px;text-align:left">';
				InsertText += '<textarea readonly class="dispatch_textbox" rows="4">' + Einsatzdaten.issue + '</textarea>';					
			InsertText += '</div>';
			
			InsertText += '<div style="float:left;width:49%;">';
				InsertText += '<div id="anruferdaten" style="float:left;font-size:20px;font-weight:bold;margin-top:20px;margin-bottom:5px">Einsatzort:</div>';
				InsertText += '<div id="anruferdaten" style="float:left;width:98%;padding:1% 1%;background:#2A3A4A;border-radius:10px;text-align:left">';
			
					InsertText += '<div style="float:left;width:100%">';
						InsertText += 'Objekt:<br />'
						InsertText += '<select id="dispatch_local_input" class="dispatch_textbox" style="width: 100%">';
							InsertText += '<option value=""></option>'
							
							for (var i = 0; i < POIList.length; i ++)
							{
								InsertText += '<option value="' + POIList[i].poi + '">' + POIList[i].poi + '</option>'						
							}
						
						InsertText += '</select>';
					InsertText += '</div>';
					
					InsertText += '<div style="float:right;width:100%;height:20px"></div>';
					
					InsertText += '<div style="float:left;width:49%">';
						InsertText += 'PLZ:<br /><input class="dispatch_textbox" id="dispatch_postal_code" type="text" readonly value="' + Einsatzdaten.postal + '" />';
					InsertText += '</div>';
					InsertText += '<div style="float:right;width:49%">';
						InsertText += 'Stadt / Ort:<br /><input class="dispatch_textbox" type="text" id="dispatch_local_city" value="';
							if(Einsatzdaten.dispatch_local_city) { InsertText += Einsatzdaten.dispatch_local_city; }
						InsertText += '" />';
					InsertText += '</div>';
				InsertText += '</div>';
			InsertText += '</div>';
			
			InsertText += '<div style="float:right;width:49%;">';
				InsertText += '<div id="anruferdaten" style="float:left;font-size:20px;font-weight:bold;margin-top:20px;margin-bottom:5px">Zielort:</div>';
				InsertText += '<div id="anruferdaten" style="float:left;width:98%;padding:1% 1%;background:#2A3A4A;border-radius:10px;text-align:left">';
					InsertText += '<div style="float:left;width:100%">';
						InsertText += 'Zielort (PLZ, Objekt):<br /><input class="dispatch_textbox" type="text" id="dispatch_finish_place" />';
					InsertText += '</div>';
					
					InsertText += '<div style="float:right;width:100%;height:20px"></div>';
					
					InsertText += '<div style="float:left;width:30%;margin-right:5%">';
						InsertText += 'Vorname:<br /><input class="dispatch_textbox" type="text" id="dispatch_finish_firstname" />';
					InsertText += '</div>';
					InsertText += '<div style="float:left;width:30%;margin-right:5%">';
						InsertText += 'Nachname:<br /><input class="dispatch_textbox" type="text" id="dispatch_finish_lastname" />';
					InsertText += '</div>';
					InsertText += '<div style="float:right;width:30%">';
						InsertText += 'Geburtsd.:<br /><input class="dispatch_textbox" type="text" id="dispatch_finish_dateofbirth" />';
					InsertText += '</div>';
				InsertText += '</div>';
			InsertText += '</div>';
			
			InsertText += '<div style="float:left;font-size:20px;font-weight:bold;margin-top:20px;margin-bottom:5px">Interne Notizen:</div>';
			InsertText += '<div style="float:left;width:98%;padding:1% 1%;background:#2A3A4A;border-radius:10px;text-align:left">';
				InsertText += '<textarea rows="4" class="dispatch_textbox" name="interne_notizen" id="interne_notizen">'
				if (Einsatzdaten.interne_notizen)
				{ InsertText += Einsatzdaten.interne_notizen; }
				InsertText += '</textarea>';
			InsertText += '</div>';	
			
			InsertText += '<div id="anruferdaten" style="float:left;font-size:20px;font-weight:bold;margin-top:20px;margin-bottom:5px">Stichwort und Einsatzmeldung:</div>';
			InsertText += '<div id="anruferdaten" style="float:left;width:98%;padding:1% 1%;background:#2A3A4A;border-radius:10px;text-align:left">';
				InsertText += '<div style="float:left;width:100%">';				
					InsertText += 'Einsatzstichwort:<br />';	
					InsertText += '<select style="width:100%;font-size:14px;font-family:Arial" id = "dispatch_code" name = "dispatch_code">';
						InsertText += '<option></option>';
						if (AlarmcodeList)
						{	
							for (var i = 0; i < AlarmcodeList.length; i ++)		
							{
								InsertText += '<option value="' + AlarmcodeList[i].code + '">' + AlarmcodeList[i].code + '</option>';
							}
						}
					InsertText += '</select>';
					
				InsertText += '</div>';
				
				InsertText += '<div style="float:right;width:100%;height:10px"></div>';
				
				InsertText += '<div id="alarmierungsvorschlag" style="float:left;display:none;width:68%;margin-left:15%;border: thin solid white;border-radius:5px;color:white;font-size:14px;font-family:Arial;padding: 1% 1%">Alarmierungsvorschlag:</div>';
				
				InsertText += '<div style="float:right;width:100%;height:10px"></div>';
				
				InsertText += '<div style="float:left;width:100%;">';
					InsertText += 'Einsatzmeldung:<br /><textarea rows="4" class="dispatch_textbox" style="width: 683px;margin-right:7px;" name="dispatch_issue" id="dispatch_issue">' + Einsatzdaten.dispatch_issue + '</textarea>';
					if (MitBlaulicht == true)
					{
						InsertText += '   <button id="dispatch_bluelight" type="submit" style="background:url(img/bluelight_on.png);width: 67px; height: 67px; border: thin solid dimgray;"></button>';
					}
					else
					{
						InsertText += '   <button id="dispatch_bluelight" type="submit" style="background:url(img/bluelight_off.png);width: 67px; height: 67px; border: thin solid dimgray;"></button>';
					}
				InsertText += '</div>';
			InsertText += '</div>';	

			InsertText += '<div id="trennlinie" style="width: 100%; height: 25px; background: transparent; float:left;"></div>';
			
			if (Einsatzdaten.status < 2)			
			{
				InsertText += '<div id="trennlinie" style="width: 100%; height: 25px; background: transparent; float:left;"></div>';
				
				InsertText += '<div style="text-align:left; height: 30px; background: transparent; float:left;border-bottom:1px solid white;">';
					InsertText += '<button id="alarmierung_fahrzeuge" style="color:white;width:150px;height:31px;border: 1px solid white;background:#333;cursor:pointer;">Fahrzeuge</button>';
					InsertText += '<button id="alarmierung_ehrenamt" style="color:white;width:150px;height:31px;border: 1px solid white;background:transparent;cursor:pointer;">Ehrenamt</button>';
					InsertText += '<button id="alarmierung_wachdurchsage" style="color:white;width:150px;height:31px;border: 1px solid white;background:transparent;cursor:pointer;">Wachdurchsage</button>';
				InsertText += '</div>';	
				
				InsertText += '<div id="alarmierung_fenster_fahrzeuge" style="width:100%;float:left;padding-top:10px;border:1px solid white;">';				
					if (Einsatzdaten.status == 1 || Einsatzdaten.status == 0)
					{
						InsertText += '<div id="fahrzeugalarmierung" style="margin-left:5px;font-size: 14px; font-family: Arial;width: 48%; background: transparent; float:left; text-align: left">';
							InsertText += '<div style="border-bottom: thin solid white; width: 90%; font-size: 18px">verfügbar:</div>';
							InsertText += '<br />';
						InsertText += '</div>';
						
						if (Einsatzdaten.status == 1)
						{				
							InsertText += '<div id="fahrzeuge_zugeordnet" style="font-size: 14px; font-family: Arial;width: 48%; background: transparent; float:left; text-align: left">';
								InsertText += '<div style="border-bottom: thin solid white; width: 90%; font-size: 18px">zugeordnet:</div>';
								InsertText += '<br />';
							InsertText += '</div>';
						}
					}
				InsertText += '</div>';
				InsertText += '<div id="alarmierung_fenster_ehrenamt" style="display:none;width:100%;padding-top:10px;float:left;border:1px solid white;">';
				
					if (freiwillige.length > 0)
					{
						InsertText += '<div id="freiwillige_alarmieren" style="text-align:center;margin-top:20px;font-size: 14px; font-family: Arial;width: 100%; background: transparent; float:left; text-align: left">';
							for (var i = 0; i < freiwillige.length; i ++)
							{
								InsertText += '<button id="alarm_freiwillig_' + freiwillige[i].item + '" type="submit" style="font-size: 14px; padding: 2px 2px; background:darkgreen; color:white;border-style: solid;border-width: 1px;border-color: white;border-radius: 5px;width: 49%;cursor: pointer;margin-bottom:10px;">' + freiwillige[i].value +'</button> ';
							}				
						InsertText += '</div>';
					}
				InsertText += '</div>';
				InsertText += '</div>';
				InsertText += '<div id="alarmierung_fenster_wachdurchsage" style="display:none;width:100%;float:left;border:1px solid white;">';
					InsertText += '<div id="trennlinie" style="width: 100%; height: 25px; background: transparent; float:left;"></div>';
					$.post("https://emergencydispatch/wachdurchsagen_laden", JSON.stringify({

					}));
				InsertText += '</div>';
									
				InsertText += '<div style="float:left;width:100%;height:40px;margin-top:20px;margin-bottom: 20px; padding-top: 10px; padding-bottom: 10px; border: thin solid white;border-width:2px;border-radius:10px;">';	
				if (Einsatzdaten.status == 0 || Einsatzdaten.status == 1)
				{
					InsertText += '<div style="float:left;top:0px;left:0px;width:20%;height:40px;margin: auto auto"><img id="einsatz_speichern_' + Einsatzdaten.number + '" src="img/ctl_dispatch_speichern.png" style="cursor:pointer;" height="40px" /></div>';
					InsertText += '<div style="float:left;top:0px;left:20%;width:20%;height:40px;margin: auto auto"><img id="einsatz_meldestapel_' + Einsatzdaten.number + '" src="img/ctl_dispatch_meldestapel.png" style="cursor:pointer;" height="40px" /></div>';
					InsertText += '<div style="float:left;top:0px;left:40%;width:20%;height:40px;margin: auto auto"><img id="einsatz_kopieren_' + Einsatzdaten.number + '" src="img/ctl_dispatch_kopieren.png" style="cursor:pointer;" height="40px" /></div>';
					InsertText += '<div style="float:left;top:0px;left:60%;width:20%;height:40px;margin: auto auto"><img id="einsatz_merge_' + Einsatzdaten.number + '" src="img/ctl_dispatch_merge.png" style="cursor:pointer;" height="40px" /></div>';
					InsertText += '<div style="float:left;top:0px;left:80%;width:20%;height:40px;margin: auto auto"><img id="einsatz_weiterleiten_' + Einsatzdaten.number + '" src="img/ctl_dispatch_weiterleiten.png" style="cursor:pointer;" height="40px" /></div>';
				}
				else if (Einsatzdaten.status == 2)
				{
					InsertText += '<div style="float:left; top:0px;left:75%;width:25%;height:40px;margin: auto auto"><img id="einsatz_archivieren_' + Einsatzdaten.number + '" src="img/ctl_dispatch_archivieren.png" style="cursor:pointer;" height="40px" /></div>';
				}		
				
				InsertText += '</div>';
			}
			if (Einsatzdaten.status < 2)			
			{
				InsertText += '<div id="trennlinie" style="width: 100%; height: 25px; background: transparent; float:left;"></div>';
				
				InsertText += '<div style="text-align:left; height: 30px; background: transparent; float:left;border-bottom:1px solid white;">';
					InsertText += '<button id="einsatzmaske_eintragnot" style="color:white;width:150px;height:31px;border: 1px solid white;background:#333;cursor:pointer;">Eintrag / Notiz</button>';
					InsertText += '<button id="einsatzmaske_gefwarn" style="color:white;width:150px;height:31px;border: 1px solid white;background:transparent;cursor:pointer;">GefWarn Meldung</button>';
				InsertText += '</div>';
				
			
				InsertText += '<div id="lagemeldung_div" style="margin-bottom:20px;width:100%;float:left;text-align:left;padding-top:10px;border:1px solid white;">';				
					InsertText += '<select id="lagemeldung_typ" class="dispatch_textbox" style="width:100%">';
						InsertText += '<option value="Lagemeldung" selected>Lagemeldung</option>';
						InsertText += '<option value="wichtige Lagemeldung">wichtige Lagemeldung</option>';
						InsertText += '<option value="Nachforderung">Nachforderung</option>';
						InsertText += '<option value="Notiz">Notiz</option>';
					InsertText += '</select><br /><br />';
					
					InsertText += '<textarea rows="4" class="dispatch_textbox" style="margin-bottom:20px; width: 100%" name="lagemeldung_text" id="lagemeldung_text"></textarea>';
				InsertText += '</div>';
			
				InsertText += '<div id="gefwarn_div" style="margin-bottom:20px;display:none;width:100%;float:left;text-align:left;padding-top:10px;border:1px solid white;">';				
					InsertText += '<select id="gefwarn_typ" class="dispatch_textbox" style="width:100%">';
						InsertText += '<option value="(Bürger Information) Warnung" selected>Warnung</option>';
						InsertText += '<option value="(Bürger Information) Entwarnung">Entwarnung</option>';
						InsertText += '<option value="(Bürger Information) Verkehr Warnung">Verkehr Warnung</option>';
						InsertText += '<option value="(Bürger Information) Verkehr Entwarnung">Verkehr Entwarnung</option>';
						InsertText += '<option value="(Bürger Information) Information">Information</option>';
						InsertText += '<option value="(Bürger Information) Ankündigung">Ankündigung</option>';
					InsertText += '</select><br /><br />';
					
					InsertText += '<textarea rows="4" class="dispatch_textbox" style="margin-bottom:20px; width: 100%" name="gefwarn_text" id="gefwarn_text"></textarea>';
				InsertText += '</div>';
			}
								
			InsertText += '<div style="text-align:left; height: 30px; background: transparent; float:left;border-bottom:1px solid white;">';
				InsertText += '<button id="einsatzmaske_lagemeldungen" style="color:white;width:150px;height:31px;border: 1px solid white;background:#333;cursor:pointer;">Lagemeldungen</button>';
				InsertText += '<button id="einsatzmaske_ereignisse" style="color:white;width:150px;height:31px;border: 1px solid white;background:transparent;cursor:pointer;">Ereignisse</button>';
				InsertText += '<button id="einsatzmaske_statuslog" style="color:white;width:150px;height:31px;border: 1px solid white;background:transparent;cursor:pointer;">Status Log</button>';
			InsertText += '</div>';
								
			Notizen.reverse()
			
			InsertText += '<div id="einsatzmaske_lagemeldungen_div" style="width:100%;float:left;text-align:left;padding-top:10px;border:1px solid white;">';				
				if(Notizen.length > 0)
				{
					for (var i = 0; i < Notizen.length; i ++)
					{
						if (Notizen[i].type != "einsatz")
						{
							var item_bg = "#013C82"
							var item_icon = '<i class="fa-solid fa-eye" style="font-size:16px;"></i>'
														
							if (Notizen[i].type == "Notiz")
							{ item_bg = "#333"; item_icon = '<i class="fa-solid fa-circle-info" style="font-size:16px;"></i>' }
							else if (Notizen[i].type == "Krankenhaus Voranmeldung")
							{ item_bg = "#333"; item_icon = '<i class="fa-solid fa-hospital" style="font-size:16px;"></i>' }
							else if (Notizen[i].type == "wichtige Lagemeldung")
							{ item_bg = "#A00808"; item_icon = '<i class="fa-solid fa-circle-exclamation" style="font-size:16px;"></i>' }
							else if (Notizen[i].type == "Nachforderung")
							{ item_bg = "#807900"; item_icon = '<i class="fa-solid fa-bell" style="font-size:16px;"></i>' }
							else if (Notizen[i].type == "(Bürger Information) Warnung")
							{ item_bg = "#692D04"; item_icon = '<i class="fa-solid fa-triangle-exclamation" style="font-size:16px;"></i>' }
							else if (Notizen[i].type == "(Bürger Information) Entwarnung")
							{ item_bg = "#085820"; item_icon = '<i class="fa-solid fa-broom-wide" style="font-size:16px;"></i>' }
							else if (Notizen[i].type == "(Bürger Information) Verkehr Warnung" ||Notizen[i].type == "(Bürger Information) Verkehr Entwarnung")
							{ item_bg = "#511252"; item_icon = '<i class="fa-solid fa-cars" style="font-size:16px;"></i>' }
							else if (Notizen[i].type == "(Bürger Information) Information")
							{ item_bg = "#010867"; item_icon = '<i class="fa-solid fa-circle-info" style="font-size:16px;"></i>' }
							else if (Notizen[i].type == "(Bürger Information) Ankündigung")
							{ item_bg = "#007380"; item_icon = '<i class="fa-solid fa-megaphone" style="font-size:16px;"></i>' }
							
							InsertText += '<div style="font-size:14px;float:left;width:88%;padding:1% 1%;margin-left:5%;margin-bottom:20px;border-radius:5px;color:white;background:' + item_bg + '">'
								InsertText += '<span style="font-size:16px;font-weight:bold">' + item_icon + " " + Notizen[i].type + "</span><br /><br />"
								InsertText += nl2br(Notizen[i].text);
								InsertText += "<br /><br />"
								InsertText += '<div style="width:100%;text-align:right;font-size: 12px">' + Notizen[i].sender + ' // ' + Notizen[i].date + ', ' + Notizen[i].time + ' Uhr</div>';
							InsertText += '</div>'
						}
					}
				}
			InsertText += '</div>';
			
			InsertText += '<div id="einsatzmaske_ereignisse_div" style="display:none;width:100%;float:left;text-align:left;padding-top:10px;border:1px solid white;">';				
				if(Notizen.length > 0)
				{
					for (var i = 0; i < Notizen.length; i ++)
					{
						if (Notizen[i].type == "einsatz")
						{
							var item_bg = "#595959"
														
							InsertText += '<div style="font-size:14px;float:left;width:88%;padding:1% 1%;margin-left:5%;margin-bottom:20px;border-radius:5px;color:white;background:' + item_bg + '">'
								InsertText += Notizen[i].sender + '<br /><span style="font-size: 10px">(' + Notizen[i].date + ', ' + Notizen[i].time + ' Uhr)</span><br /><br />';
								InsertText += nl2br(Notizen[i].text);
							InsertText += '</div>'
						}
					}
				}
			InsertText += '</div>';
			
			InsertText += '<div id="einsatzmaske_statuslog_div" style="display:none;width:100%;float:left;text-align:left;padding-top:10px;border:1px solid white;">';				
				if(Statuslog.length > 0)
				{
					Statuslog.reverse()
					for (var i = 0; i < Statuslog.length; i ++)
					{
						InsertText += '<button type="submit" style="font-size:14px;float: left;margin-right:10px" id="status_einsatz_' + i + '">' + Statuslog[i].text + '</button><span id="label_einsatz_' + i + '" style="float: left">   ' + Statuslog[i].sender + '<br /><font style="font-size: 10px">' + Statuslog[i].date + ', ' + Statuslog[i].time +' Uhr</font></span><br /><br /><br />';
					}					
				}
			InsertText += '</div>';
			
			InsertText += '<div style="width: 100%; height: 25px; float:left;"></div>';
		}
		else
		{
			$.post("https://emergencydispatch/get_dispatches", JSON.stringify({
		
			}));	
			
			InsertText += '<div id="anruferdaten" style="float:left;font-size:20px;font-weight:bold;margin-bottom:5px">Angaben zum Anrufer:</div>';
			InsertText += '<div id="anruferdaten" style="float:left;width:98%;padding:1% 1%;background:#2A3A4A;border-radius:10px;text-align:left">';
				InsertText += '<div style="float:left;width:49%;">';
					InsertText += 'Melder:<br /><input class="dispatch_textbox" name="caller_name" id="caller_name" type="text" />';
				InsertText += '</div>';
				InsertText += '<div style="float:right;width:49%">';
					InsertText += 'Telefonnummer (*):<br /><input class="dispatch_textbox" style="background:yellow" name="caller_phonenumber" id="caller_phonenumber" type="text" />';
				InsertText += '</div>';				
			InsertText += '</div>';
			
			InsertText += '<div style="float:left;width:49%;">';
				InsertText += '<div id="anruferdaten" style="float:left;font-size:20px;font-weight:bold;margin-top:20px;margin-bottom:5px">Einsatzort:</div>';
				InsertText += '<div id="anruferdaten" style="float:left;width:98%;padding:1% 1%;background:#2A3A4A;border-radius:10px;text-align:left">';
			
					InsertText += '<div style="float:left;width:100%">';
						InsertText += 'Objekt:<br />'
						InsertText += '<select id="dispatch_local_input" class="dispatch_textbox" style="width: 100%">';
							InsertText += '<option value=""></option>'
							
							for (var i = 0; i < POIList.length; i ++)
							{
								InsertText += '<option value="' + POIList[i].poi + '">' + POIList[i].poi + '</option>'						
							}
						
						InsertText += '</select>';
					InsertText += '</div>';
					
					InsertText += '<div style="float:right;width:100%;height:20px"></div>';
					
					InsertText += '<div style="float:left;width:49%">';
						InsertText += 'PLZ (*): <i class="fa-solid fa-x" found="false" id="dispatch_postal_code_found" style="font-size:16px;margin-left:15px;color:indianred"></i>';
						InsertText += '<br /><input class="dispatch_textbox" id="dispatch_postal_code" type="text" />';
					InsertText += '</div>';
					InsertText += '<div style="float:right;width:49%">';
						InsertText += 'Stadt / Ort:<br /><input class="dispatch_textbox" type="text" id="dispatch_postal_city" />';
					InsertText += '</div>';
				InsertText += '</div>';
			InsertText += '</div>';
			
			InsertText += '<div style="float:right;width:49%;">';
				InsertText += '<div id="anruferdaten" style="float:left;font-size:20px;font-weight:bold;margin-top:20px;margin-bottom:5px">Zielort:</div>';
				InsertText += '<div id="anruferdaten" style="float:left;width:98%;padding:1% 1%;background:#2A3A4A;border-radius:10px;text-align:left">';
					InsertText += '<div style="float:left;width:100%">';
						InsertText += 'Zielort (PLZ, Objekt):<br /><input class="dispatch_textbox" type="text" id="dispatch_finish_place" />';
					InsertText += '</div>';
					
					InsertText += '<div style="float:right;width:100%;height:20px"></div>';
					
					InsertText += '<div style="float:left;width:30%;margin-right:5%">';
						InsertText += 'Vorname:<br /><input class="dispatch_textbox" type="text" id="dispatch_finish_firstname" />';
					InsertText += '</div>';
					InsertText += '<div style="float:left;width:30%;margin-right:5%">';
						InsertText += 'Nachname:<br /><input class="dispatch_textbox" type="text" id="dispatch_finish_lastname" />';
					InsertText += '</div>';
					InsertText += '<div style="float:right;width:30%">';
						InsertText += 'Geburtsd.:<br /><input class="dispatch_textbox" type="text" id="dispatch_finish_dateofbirth" />';
					InsertText += '</div>';
				InsertText += '</div>';
			InsertText += '</div>';

			InsertText += '<div id="dispatch_postal_dispatches" style="display:none;margin-top: 10px; width: 100%; padding-top: 10px; padding-bottom: 10px; font-size: 14px; border: thin solid yellow; border-width: 2px; border-radius:10px; float:left;"></div>';
				
			InsertText += '<div id="trennlinie" style="width: 100%; height: 25px; background: transparent; float:left;"></div>';
								
			
			InsertText += '<div id="anruferdaten" style="float:left;font-size:20px;font-weight:bold;margin-bottom:5px">Meldung des Anrufers (*):</div>';
			InsertText += '<div id="anruferdaten" style="float:left;width:98%;padding:1% 1%;background:#2A3A4A;border-radius:10px;text-align:left">';
					InsertText += '<textarea rows="4" class="dispatch_textbox" style="width: 100%" name="caller_issue" id="caller_issue"></textarea>';
			InsertText += '</div>';
			
			InsertText += '<div id="anruferdaten" style="float:left;font-size:20px;font-weight:bold;margin-top:20px;margin-bottom:5px">Stichwort und Einsatzmeldung:</div>';
			InsertText += '<div id="anruferdaten" style="float:left;width:98%;padding:1% 1%;background:#2A3A4A;border-radius:10px;text-align:left">';
				InsertText += '<div style="float:left;width:100%">';				
					InsertText += 'Einsatzstichwort:<br />';	
					InsertText += '<select class="dispatch_textbox" style="width:100%;" id = "dispatch_code" name = "dispatch_code">';
						InsertText += '<option></option>';
						if (AlarmcodeList)
						{	
							for (var i = 0; i < AlarmcodeList.length; i ++)		
							{
								InsertText += '<option value="' + AlarmcodeList[i].code + '">' + AlarmcodeList[i].code + '</option>';
							}
						}
					InsertText += '</select>';
					
				InsertText += '</div>';
				
				InsertText += '<div style="float:right;width:100%;height:10px"></div>';
				
				InsertText += '<div style="float:left;width:100%;">';
					InsertText += 'Einsatzmeldung:<br /><textarea rows="4" class="dispatch_textbox" style="width: 100%" name="dispatch_issue" id="dispatch_issue"></textarea>';
				InsertText += '</div>';
			InsertText += '</div>';	
								
			InsertText += '<div id="trennlinie" style="width: 100%; height: 25px; background: transparent; float:left;"></div>';
			
			InsertText += '<div style="width:100%;text-align:center;margin-top:25px">';
				InsertText += '<i id="create_new_dispatch" class="fa-solid fa-plus" style="cursor:pointer;font-size:36px;padding:10px 10px;border-radius:5px;background:limegreen;margin-right:30px"></i>';
				InsertText += '<i id="create_dispatch_meldestapel" aktiv="false" class="fa-solid fa-bell" style="cursor:pointer;font-size:36px;padding:10px 10px;border-radius:5px;background:#333;"></i>';
			InsertText += '</div>';			
		}				
		document.getElementById("leitstelle_middle").innerHTML = InsertText;
		document.getElementById("leitstelle_middle").style.overflowX = "hidden";
		
		MeldungEingegeben();
		
		if (Neuer_Einsatz == false)
		{	
			if (Einsatzdaten.status < 3)
			{
				$("#einsatzmaske_status_offen").click(function (e) {		
					e.preventDefault(); // Prevent form from submitting
								
					$.post("https://emergencydispatch/einsatz_set_status", JSON.stringify({
						einsatznummer: dispatch_number,
						status: 0,
						info: 0
					}));
					
					return
				})
				$("#einsatzmaske_status_arbeit").click(function (e) {		
					e.preventDefault(); // Prevent form from submitting
								
					$.post("https://emergencydispatch/einsatz_set_status", JSON.stringify({
						einsatznummer: dispatch_number,
						status: 1,
						info: 0
					}));
					
					return
				})
				$("#einsatzmaske_status_info").click(function (e) {		
					e.preventDefault(); // Prevent form from submitting
								
					$.post("https://emergencydispatch/einsatz_set_status", JSON.stringify({
						einsatznummer: dispatch_number,
						status: dispatch_status,
						info: 1
					}));
					
					return
				})
				$("#einsatzmaske_status_erledigt").click(function (e) {		
					e.preventDefault(); // Prevent form from submitting
							
					$.post("https://emergencydispatch/einsatz_beenden", JSON.stringify({
						einsatznummer: dispatch_number,
						status: 2,
						info: 0,
						schnell: false
					}));
							
					return
				})
			}
			
			$("#dispatch_caller_call").click(function (e) {		
				e.preventDefault(); // Prevent form from submitting
						
				if (document.getElementById("dispatch_caller_phonenumber").value != "" && document.getElementById("dispatch_caller_phonenumber").value != "xxx")
				{
					$.post("https://emergencydispatch/leitstelle_anrufer_anrufen", JSON.stringify({
						phone: document.getElementById("dispatch_caller_phonenumber").value,
						type: "number"
					}));
				}
						
				return
			})
			
			
			
			$("#einsatzmaske_lagemeldungen").click(function (e) {		
				e.preventDefault(); // Prevent form from submitting
						
				document.getElementById("einsatzmaske_lagemeldungen_div").style.display = "block";
				document.getElementById("einsatzmaske_ereignisse_div").style.display = "none";
				document.getElementById("einsatzmaske_statuslog_div").style.display = "none";
				document.getElementById("einsatzmaske_lagemeldungen").style.background = "#333";
				document.getElementById("einsatzmaske_ereignisse").style.background = "transparent";
				document.getElementById("einsatzmaske_statuslog").style.background = "transparent";
						
				return
			})
			$("#einsatzmaske_ereignisse").click(function (e) {		
				e.preventDefault(); // Prevent form from submitting
						
				document.getElementById("einsatzmaske_ereignisse_div").style.display = "block";
				document.getElementById("einsatzmaske_lagemeldungen_div").style.display = "none";
				document.getElementById("einsatzmaske_statuslog_div").style.display = "none";
				document.getElementById("einsatzmaske_ereignisse").style.background = "#333";
				document.getElementById("einsatzmaske_lagemeldungen").style.background = "transparent";
				document.getElementById("einsatzmaske_statuslog").style.background = "transparent";
						
				return
			})
			$("#einsatzmaske_statuslog").click(function (e) {		
				e.preventDefault(); // Prevent form from submitting
						
				document.getElementById("einsatzmaske_statuslog_div").style.display = "block";
				document.getElementById("einsatzmaske_lagemeldungen_div").style.display = "none";
				document.getElementById("einsatzmaske_ereignisse_div").style.display = "none";
				document.getElementById("einsatzmaske_statuslog").style.background = "#333";
				document.getElementById("einsatzmaske_lagemeldungen").style.background = "transparent";
				document.getElementById("einsatzmaske_ereignisse").style.background = "transparent";
						
				return
			})
					
			document.getElementById("dispatch_issue").addEventListener("keyup", MeldungEingegeben);				
			
			if (Einsatzdaten.finish_dateofbirth != null && Einsatzdaten.finish_place != null && Einsatzdaten.finish_firstname != null && Einsatzdaten.finish_lastname != null)
			{
				document.getElementById("dispatch_finish_dateofbirth").value = Einsatzdaten.finish_dateofbirth
				document.getElementById("dispatch_finish_firstname").value = Einsatzdaten.finish_firstname
				document.getElementById("dispatch_finish_lastname").value = Einsatzdaten.finish_lastname
				document.getElementById("dispatch_finish_place").value = Einsatzdaten.finish_place
			}
			
			document.getElementById('dispatch_code').value=Einsatzdaten.dispatch_code;
			document.getElementById('dispatch_local_input').value=Einsatzdaten.dispatch_local;
			
			if(document.getElementById('dispatch_code').value != "" && document.getElementById('dispatch_code').value != null)
			{
				StichwortAuswahl(true);	
			}
			
			document.getElementById("dispatch_code").addEventListener("change", (e) => {
				StichwortAuswahl(true) });	
			
			if (Einsatzdaten.bluelight == "no")
			{ MitBlaulicht = false; document.getElementById("dispatch_bluelight").style.background = "url(img/bluelight_off.png)" }
			else
			{ MitBlaulicht = true; document.getElementById("dispatch_bluelight").style.background = "url(img/bluelight_on.png)" }
			
			if(Statuslog.length > 0 && Neuer_Einsatz == false)
			{
				for (var i = 0; i < Statuslog.length; i ++)
				{
					document.getElementById('status_einsatz_' + i).style.height = "36px";
					document.getElementById('status_einsatz_' + i).style.width = "36px";
					document.getElementById('status_einsatz_' + i).style.background = "gray";
																					
					document.getElementById('status_einsatz_' + i).style.borderRadius= "5px";
					document.getElementById('status_einsatz_' + i).style.borderColor = "black";
					document.getElementById('status_einsatz_' + i).style.borderWidth = "2px";
					document.getElementById('status_einsatz_' + i).style.borderStyle= "solid";
							
					document.getElementById('status_einsatz_' + i).style.fontSize = "18px";
					document.getElementById('status_einsatz_' + i).style.fontFamily = "Arial";
					document.getElementById('status_einsatz_' + i).style.color = "white";
							
					if (Statuslog[i].text == 1) { document.getElementById("status_einsatz_" + i).style.color = StatusFarbe.status1.forecolor; document.getElementById("status_einsatz_" + i).style.background = StatusFarbe.status1.background; }
					else if (Statuslog[i].text == 2) { document.getElementById("status_einsatz_" + i).style.color = StatusFarbe.status2.forecolor; document.getElementById("status_einsatz_" + i).style.background = StatusFarbe.status2.background; }
					else if (Statuslog[i].text == 3) { document.getElementById("status_einsatz_" + i).style.color = StatusFarbe.status3.forecolor; document.getElementById("status_einsatz_" + i).style.background = StatusFarbe.status3.background; }
					else if (Statuslog[i].text == 4) { document.getElementById("status_einsatz_" + i).style.color = StatusFarbe.status4.forecolor; document.getElementById("status_einsatz_" + i).style.background = StatusFarbe.status4.background; }
					else if (Statuslog[i].text == 5) { document.getElementById("status_einsatz_" + i).style.color = StatusFarbe.status5.forecolor; document.getElementById("status_einsatz_" + i).style.background = StatusFarbe.status5.background; }
					else if (Statuslog[i].text == 6) { document.getElementById("status_einsatz_" + i).style.color = StatusFarbe.status6.forecolor; document.getElementById("status_einsatz_" + i).style.background = StatusFarbe.status6.background; }
					else if (Statuslog[i].text == 7) { document.getElementById("status_einsatz_" + i).style.color = StatusFarbe.status7.forecolor; document.getElementById("status_einsatz_" + i).style.background = StatusFarbe.status7.background; }
					else if (Statuslog[i].text == 8) { document.getElementById("status_einsatz_" + i).style.color = StatusFarbe.status8.forecolor; document.getElementById("status_einsatz_" + i).style.background = StatusFarbe.status8.background; }
					else if (Statuslog[i].text == 9) { document.getElementById("status_einsatz_" + i).style.color = StatusFarbe.status9.forecolor; document.getElementById("status_einsatz_" + i).style.background = StatusFarbe.status9.background; }
					else if (Statuslog[i].text == 0) { document.getElementById("status_einsatz_" + i).style.color = StatusFarbe.status0.forecolor; document.getElementById("status_einsatz_" + i).style.background = StatusFarbe.status0.background; }
					else if (Statuslog[i].text == "N") { document.getElementById("status_einsatz_" + i).style.color = StatusFarbe.statusN.forecolor; document.getElementById("status_einsatz_" + i).style.background = StatusFarbe.statusN.background; }
					else if (Statuslog[i].text == "#") { document.getElementById("status_einsatz_" + i).style.color = StatusFarbe.statusR.forecolor; document.getElementById("status_einsatz_" + i).style.background = StatusFarbe.statusR.background; }
					else if (Statuslog[i].text == "C") { document.getElementById("status_einsatz_" + i).style.color = StatusFarbe.statusC.forecolor; document.getElementById("status_einsatz_" + i).style.background = StatusFarbe.statusC.background; }
					else if (Statuslog[i].text == "E") { document.getElementById("status_einsatz_" + i).style.color = StatusFarbe.statusE.forecolor; document.getElementById("status_einsatz_" + i).style.background = StatusFarbe.statusE.background; }
					else if (Statuslog[i].text == "F") { document.getElementById("status_einsatz_" + i).style.color = StatusFarbe.statusF.forecolor; document.getElementById("status_einsatz_" + i).style.background = StatusFarbe.statusF.background; }
					else if (Statuslog[i].text == "H") { document.getElementById("status_einsatz_" + i).style.color = StatusFarbe.statusH.forecolor; document.getElementById("status_einsatz_" + i).style.background = StatusFarbe.statusH.background; }
					else if (Statuslog[i].text == "J") { document.getElementById("status_einsatz_" + i).style.color = StatusFarbe.statusJ.forecolor; document.getElementById("status_einsatz_" + i).style.background = StatusFarbe.statusJ.background; }
					else if (Statuslog[i].text == "L") { document.getElementById("status_einsatz_" + i).style.color = StatusFarbe.statusL.forecolor; document.getElementById("status_einsatz_" + i).style.background = StatusFarbe.statusL.background; }
					else if (Statuslog[i].text == "c") { document.getElementById("status_einsatz_" + i).style.color = StatusFarbe.statusc.forecolor; document.getElementById("status_einsatz_" + i).style.background = StatusFarbe.statusc.background; }
					else { document.getElementById("status_einsatz_" + i).style.color = "black"; document.getElementById("status_einsatz_" + i).style.background = "white"; }
				}
			}
			
			if (Einsatzdaten.status < 3)
			{					
				if (Einsatzdaten.status < 2)
				{	
					$("#einsatzmaske_eintragnot").click(function (e) {		
						e.preventDefault(); // Prevent form from submitting
									
						document.getElementById("lagemeldung_div").style.display = "block";
						document.getElementById("gefwarn_div").style.display = "none";
						document.getElementById("einsatzmaske_eintragnot").style.background = "#333";
						document.getElementById("einsatzmaske_gefwarn").style.background = "transparent";
								
						return
					})
					$("#einsatzmaske_gefwarn").click(function (e) {		
						e.preventDefault(); // Prevent form from submitting
									
						document.getElementById("gefwarn_div").style.display = "block";
						document.getElementById("lagemeldung_div").style.display = "none";
						document.getElementById("einsatzmaske_gefwarn").style.background = "#333";
						document.getElementById("einsatzmaske_eintragnot").style.background = "transparent";
									
						return
					})
					
					$("#alarmierung_fahrzeuge").click(function (e) {		
						e.preventDefault(); // Prevent form from submitting
						
						document.getElementById("alarmierung_fenster_fahrzeuge").style.display = "block";
						document.getElementById("alarmierung_fenster_ehrenamt").style.display = "none";
						document.getElementById("alarmierung_fenster_wachdurchsage").style.display = "none";
						document.getElementById("alarmierung_fahrzeuge").style.background = "#333";
						document.getElementById("alarmierung_ehrenamt").style.background = "transparent";
						document.getElementById("alarmierung_wachdurchsage").style.background = "transparent";
						
						return
					})
					
					$("#alarmierung_ehrenamt").click(function (e) {		
						e.preventDefault(); // Prevent form from submitting
						
						document.getElementById("alarmierung_fenster_fahrzeuge").style.display = "none";
						document.getElementById("alarmierung_fenster_ehrenamt").style.display = "block";
						document.getElementById("alarmierung_fenster_wachdurchsage").style.display = "none";
						document.getElementById("alarmierung_fahrzeuge").style.background = "transparent";
						document.getElementById("alarmierung_ehrenamt").style.background = "#333";
						document.getElementById("alarmierung_wachdurchsage").style.background = "transparent";
						
						return
					})
					
					$("#alarmierung_wachdurchsage").click(function (e) {		
						e.preventDefault(); // Prevent form from submitting
						
						document.getElementById("alarmierung_fenster_fahrzeuge").style.display = "none";
						document.getElementById("alarmierung_fenster_ehrenamt").style.display = "none";
						document.getElementById("alarmierung_fenster_wachdurchsage").style.display = "block";
						document.getElementById("alarmierung_fahrzeuge").style.background = "transparent";
						document.getElementById("alarmierung_ehrenamt").style.background = "transparent";
						document.getElementById("alarmierung_wachdurchsage").style.background = "#333";
						
						return
					})
					
					$("#einsatz_weiterleiten_" + Einsatzdaten.number).click(function (e) {		
						e.preventDefault(); // Prevent form from submitting
						
						EinsatzWeiterleitenMenu_Laden()
						
						$.post("https://emergencydispatch/einsatz_weiterleiten", JSON.stringify({
						}));
						return
					})
					
					$("#einsatz_merge_" + Einsatzdaten.number).click(function (e) {		
						e.preventDefault(); // Prevent form from submitting
						
						EinsatzMergeMenu_Laden()
						
						$.post("https://emergencydispatch/einsatz_merge", JSON.stringify({
							einsatznummer: dispatch_number
						}));
						return
					})
					$("#einsatz_weiterleiten2_" + Einsatzdaten.number).click(function (e) {		
						e.preventDefault(); // Prevent form from submitting
						
						EinsatzWeiterleitenMenu_Laden()
						
						$.post("https://emergencydispatch/einsatz_weiterleiten", JSON.stringify({
						}));
						return
					})
				
					document.getElementById("dispatch_bluelight").style.cursor = "pointer";
					$("#dispatch_bluelight").click(function (e) {		
						e.preventDefault(); // Prevent form from submitting
						if (MitBlaulicht == true)
						{
							MitBlaulicht = false;
							document.getElementById("dispatch_bluelight").style.background = "url(img/bluelight_off.png)";
						}
						else
						{
							MitBlaulicht = true;
							document.getElementById("dispatch_bluelight").style.background = "url(img/bluelight_on.png)";
						}
						return
					})
					
					if (freiwillige.length > 0)
					{
						for (var i = 0; i < freiwillige.length; i ++)
						{
							$("#alarm_freiwillig_" + freiwillige[i].item).click(function (e) {
								let blaulicht = "yes";					
								if (MitBlaulicht == false) { blaulicht="no";}
								var mylist = document.getElementById("dispatch_code"); 
								let stichwort = mylist.options[mylist.selectedIndex].text;
								let alarmmeldung = document.querySelector("#dispatch_issue").value;
								let zusatzinfo = document.getElementById("dispatch_local_input").value;
								
								e.preventDefault(); // Prevent form from submitting
								if(document.getElementById(e.target.id).style.background != "white" && stichwort != "" && alarmmeldung != "")
								{						
									$.post("https://emergencydispatch/freiwillig_alarmierung", JSON.stringify({
										vehicle: e.target.id.replace('alarm_freiwillig_', ''),
										einsatznummer: dispatch_number,
										stichwort: stichwort,
										alarmmeldung: alarmmeldung,
										zusatzinfo: zusatzinfo,
										postal: dispatch_postal,
										koordinaten: dispatch_location,
										city: document.getElementById("dispatch_local_city").value,
										firstname: document.getElementById("dispatch_finish_firstname").value,
										lastname: document.getElementById("dispatch_finish_lastname").value,	
										status: 1,
										blaulicht: blaulicht
									}));									
									
									document.getElementById(e.target.id).style.background = "white";
									document.getElementById(e.target.id).style.color = "black";
									$('#' + e.target.id).append(" (alarmiert)");
									
									dispatch_status = 1;
									Leitstelle_Einsatz_speichern(true)
								}
								return
							})
						}
						InsertText += '</div>';
					}
				
					document.getElementById("lagemeldung_text").addEventListener("keydown", function(event)
					{
						if (event.key == "Enter")
						{
							if (event.shiftKey == false)
							{
								event.preventDefault();
								let lagetext = document.querySelector("#lagemeldung_text").value;
								if(lagetext != "" && document.getElementById("lagemeldung_typ").value != "")
								{
									$.post("https://emergencydispatch/lagemeldung_eintragen", JSON.stringify({
										einsatznummer: dispatch_number,
										lagemeldung: lagetext,
										lagetyp: document.getElementById("lagemeldung_typ").value
									}));
									Lage = true;
									document.querySelector("#lagemeldung_text").value = ""
								}
							}
						}
					});
					document.getElementById("gefwarn_text").addEventListener("keydown", function(event)
					{
						if (event.key == "Enter")
						{
							if (event.shiftKey == false)
							{
								event.preventDefault();
								let lagetext = document.querySelector("#gefwarn_text").value;
								if(lagetext != "" && document.getElementById("gefwarn_typ").value != "")
								{
									$.post("https://emergencydispatch/lagemeldung_eintragen", JSON.stringify({
										einsatznummer: dispatch_number,
										lagemeldung: lagetext,
										lagetyp: document.getElementById("gefwarn_typ").value
									}));
									Lage = true;
									document.querySelector("#gefwarn_text").value = ""
								}
							}
						}
					});
					$("#einsatz_speichern_" + Einsatzdaten.number).click(function (e) {	
						let blaulicht = "yes";					
						if (MitBlaulicht == false) { blaulicht="no";}
						
						var mylist = document.getElementById("dispatch_code"); 
						let stichwort = mylist.options[mylist.selectedIndex].text;
						let alarmmeldung = document.querySelector("#dispatch_issue").value;
						let zusatzinfo = document.querySelector("#dispatch_local_input").value;			
						
						e.preventDefault(); // Prevent form from submitting
						
						Leitstelle_Einsatz_speichern(true)
						
						return
					})
					$("#einsatz_meldestapel_" + Einsatzdaten.number).click(function (e) {					
						e.preventDefault(); // Prevent form from submitting
						
						Leitstelle_Einsatz_Meldestapel(true)
						
						return
					})
					$("#einsatz_kopieren_" + Einsatzdaten.number).click(function (e) {	
						e.preventDefault(); // Prevent form from submitting
											
						Leitstelle_Einsatz_speichern(false)
						
						$.post("https://emergencydispatch/einsatz_kopieren", JSON.stringify({
							einsatznummer: dispatch_number
						}));
						return
					})
						
					$("#einsatz_merge2_" + Einsatzdaten.number).click(function (e) {		
						e.preventDefault(); // Prevent form from submitting
							
						EinsatzMergeMenu_Laden()
							
						$.post("https://emergencydispatch/einsatz_merge", JSON.stringify({
							einsatznummer: dispatch_number
						}));
						return
					})
					$("#einsatz_kopieren2_" + Einsatzdaten.number).click(function (e) {	
						e.preventDefault(); // Prevent form from submitting
						
						Leitstelle_Einsatz_speichern(false)
						
						$.post("https://emergencydispatch/einsatz_kopieren", JSON.stringify({
							einsatznummer: dispatch_number
						}));
						return
					})
					$("#einsatz_meldestapel2_" + Einsatzdaten.number).click(function (e) {					
						e.preventDefault(); // Prevent form from submitting
						
						Leitstelle_Einsatz_Meldestapel(true)
						
						return
					})
					$("#einsatz_speichern2_" + Einsatzdaten.number).click(function (e) {	
						e.preventDefault(); // Prevent form from submitting
						
						Leitstelle_Einsatz_speichern(true)
						
						return
					})
				}
				else
				{
					$("#einsatz_archivieren2_" + Einsatzdaten.number).click(function (e) {				
						e.preventDefault(); // Prevent form from submitting
						$.post("https://emergencydispatch/einsatz_archivieren", JSON.stringify({
							einsatznummer: dispatch_number,
							status: 1,
							schnell: false
						}));
						return
					})
					$("#einsatz_archivieren_" + Einsatzdaten.number).click(function (e) {				
						e.preventDefault(); // Prevent form from submitting
						$.post("https://emergencydispatch/einsatz_archivieren", JSON.stringify({
							einsatznummer: dispatch_number,
							status: 1,
							schnell: false
						}));
						return
					})					
				}
			}
		}
		else
		{
			if (plz != null)
			{
				document.getElementById("dispatch_postal_code").value = plz;
				document.getElementById("dispatch_postal_code").readonly = true;
				document.getElementById("dispatch_local_input").readonly = true;
				document.getElementById("dispatch_postal_city").readonly = true;
			}
			document.getElementById("caller_issue").addEventListener("keyup", MeldungEingegeben);
			document.getElementById("caller_phonenumber").addEventListener("keyup", MeldungEingegeben);
			document.getElementById("dispatch_postal_code").addEventListener("keyup", MeldungEingegeben);
			PostalCheck();
			MeldungEingegeben()
			document.getElementById("dispatch_postal_code").addEventListener("focusout", PostalCheck)
			document.getElementById("dispatch_local_input").addEventListener("change", POICheck)
						
			$("#create_new_dispatch").click(function (e) {		
				e.preventDefault(); // Prevent form from submitting
				let anrufer_name = document.querySelector("#caller_name").value;
				let anrufer_handynummer = document.querySelector("#caller_phonenumber").value;
				let einsatzort_plz = document.querySelector("#dispatch_postal_code").value;
				let einsatzort_info = document.getElementById("dispatch_local_input").value;
				let dispatch_local_city = document.getElementById("dispatch_postal_city").value;
				let anrufer_meldung = document.querySelector("#caller_issue").value;
				var mylist = document.getElementById("dispatch_code"); 
				let einsatz_stichwort = mylist.options[mylist.selectedIndex].text;
				let einsatz_meldung = document.querySelector("#dispatch_issue").value;
				var meldestapel_aktiv = 0
				
				if (document.getElementById("create_dispatch_meldestapel").getAttribute("aktiv") == "true")
				{ meldestapel_aktiv = 1; }
			
				if(anrufer_handynummer != "" && einsatzort_plz != "" && anrufer_meldung != "" && document.getElementById("dispatch_postal_code_found").getAttribute("found") == "true" )
				{
					document.getElementById("create_new_dispatch").style.display = "none";
					$.post("https://emergencydispatch/create_new_dispatch", JSON.stringify({
					  anrufername: anrufer_name,
					  anruferhandynummer: anrufer_handynummer,
					  anrufermeldung: anrufer_meldung,
					  einsatzortplz: einsatzort_plz,
					  einsatzortinfo: einsatzort_info,
					  einsatzstichwort: einsatz_stichwort,
					  einsatzmeldung: einsatz_meldung,
					  dispatch_local_city: dispatch_local_city,
					  finish_firstname: document.getElementById("dispatch_finish_firstname").value,
					  finish_lastname: document.getElementById("dispatch_finish_lastname").value,
					  finish_place: document.getElementById("dispatch_finish_place").value,
					  finish_dateofbirth: document.getElementById("dispatch_finish_dateofbirth").value,
					  coords: EinsatzCoords,
					  meldestapel: meldestapel_aktiv
					}));
				}
				return
			})
			
			$("#create_dispatch_meldestapel").click(function (e) {		
				e.preventDefault(); // Prevent form from submitting
				
				if (e.target.getAttribute("aktiv") == "false")
				{
					e.target.setAttribute("aktiv", "true")
					e.target.style.background = "#FFA500";
				}
				else
				{
					e.target.setAttribute("aktiv", "false")
					e.target.style.background = "#333";
				}
				
				return
			})
		}
		
		if (Lage == true)
		{
			document.getElementById("lagemeldung_text").select()
			Lage = false;
		}
	}
	
	function LeitstelleEinsatzFahrzeuge(avaible, dispatch)
	{
		AvaibleVehicles = avaible;
		DispatchVehicles = dispatch;
		StichwortAuswahl(false);
		
		var acElem = document.getElementById("fahrzeuge_zugeordnet");
		var InsertText = '<div style="border-bottom: thin solid white; width: 90%; font-size: 18px">zugeordnet:</div><br />';
			
		if (acElem)
		{
			$("#fahrzeuge_zugeordnet").empty().append(InsertText);
			if (dispatch.length > 0)
			{
				for (var i = 0; i < dispatch.length; i ++)
				{
					var InsertText = '<div style="width: 100%; height: 40px; font-size: 14px" id="zugeordnet_' + dispatch[i].intern + '"><button type="submit" style="float: left;cursor: pointer; width: 36px; height: 36px; background: gray; border-radius: 5px; border: none; font-size: 18px; color: white; font-family: Arial" id="status_zugeordnet_' + dispatch[i].intern + '">' + dispatch[i].status + '</button>';
						InsertText += '<span style="float: left; padding: 3px 5px;">   ' + dispatch[i].fahrzeugname + ' (' + dispatch[i].type + ')<br /><span style="font-size: 10px" id="distance_' + dispatch[i].intern + '">Entfernung: ' + dispatch[i].distance + '</span></span>'
						
						if (dispatch[i].notizen != "")
						{ 				
							InsertText += '<i id="notiz_' + dispatch[i].intern + '" notiz="' + dispatch[i].notizen + '" class="fa-solid fa-note-sticky" style="float:left;margin-left:3px;font-size:14px;color:khaki;cursor:pointer;"></i></span>'
						}
					InsertText += '</div><br /><br />';
					
					$("#fahrzeuge_zugeordnet").append(InsertText)
					
					if (dispatch[i].status == 1) { document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.color = StatusFarbe.status1.forecolor; document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.background = StatusFarbe.status1.background; }
					else if (dispatch[i].status == 2) { document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.color = StatusFarbe.status2.forecolor; document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.background = StatusFarbe.status2.background; }
					else if (dispatch[i].status == 3) { document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.color = StatusFarbe.status3.forecolor; document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.background = StatusFarbe.status3.background; }
					else if (dispatch[i].status == 4) { document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.color = StatusFarbe.status4.forecolor; document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.background = StatusFarbe.status4.background; }
					else if (dispatch[i].status == 5) { document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.color = StatusFarbe.status5.forecolor; document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.background = StatusFarbe.status5.background; }
					else if (dispatch[i].status == 6) { document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.color = StatusFarbe.status6.forecolor; document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.background = StatusFarbe.status6.background; }
					else if (dispatch[i].status == 7) { document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.color = StatusFarbe.status7.forecolor; document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.background = StatusFarbe.status7.background; }
					else if (dispatch[i].status == 8) { document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.color = StatusFarbe.status8.forecolor; document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.background = StatusFarbe.status8.background; }
					else if (dispatch[i].status == 9) { document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.color = StatusFarbe.status9.forecolor; document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.background = StatusFarbe.status9.background; }
					else if (dispatch[i].status == 0) { document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.color = StatusFarbe.status0.forecolor; document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.background = StatusFarbe.status0.background; }
					else if (dispatch[i].status == "N") { document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.color = StatusFarbe.statusN.forecolor; document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.background = StatusFarbe.statusN.background; }
					else { document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.color = "black"; document.getElementById("status_zugeordnet_" + dispatch[i].intern).style.background = "white"; }
				
					if (document.getElementById("notiz_" + dispatch[i].intern))	
					{						
						document.getElementById("notiz_" + dispatch[i].intern).addEventListener('mouseenter', function(e) {
							document.getElementById("notizblock").style.display = "";
							document.getElementById("notizblock").style.top = e.clientY
							document.getElementById("notizblock").style.left = e.clientX
							document.getElementById("notizblock").innerHTML = e.target.getAttribute("notiz")							
							document.getElementById("notizblock").style.transform = "translate(-125px,20px)"
							
						});
						document.getElementById("notiz_" + dispatch[i].intern).addEventListener('mouseleave', function(e) {
							document.getElementById("notizblock").style.display = "none";						
						});
					}
				
					$("#status_zugeordnet_" + dispatch[i].intern).click(function (e) {
						let blaulicht = "yes";					
						if (MitBlaulicht == false) { blaulicht="no";}
						let stichwort = document.getElementById("dispatch_code").value;
						let alarmmeldung = document.querySelector("#dispatch_issue").value;
						let zusatzinfo = document.querySelector("#dispatch_local_input").value;
						
						e.preventDefault(); // Prevent form from submitting
											
						$.post("https://emergencydispatch/fahrzeug_entbinden", JSON.stringify({
						  vehicle: e.target.id.replace('status_zugeordnet_', ''),
						}));
							
						document.getElementById(e.target.id).style.background = "white";
						document.getElementById(e.target.id).style.color = "black";
						$('#' + e.target.id).empty().append("E");
						$('#zugeordnet_' + e.target.id.replace('status_zugeordnet_', '')).append(" (entbunden)");
						
						Leitstelle_Einsatz_speichern(true)
						
						return
					})
				}
			}
		}
		
		InsertText = '<div style="border-bottom: thin solid white; width: 90%; font-size: 18px">verfügbar:</div><br />';
		
		var acElem2 = document.getElementById("fahrzeugalarmierung");
			
		if (acElem2)
		{
			$("#fahrzeugalarmierung").empty().append(InsertText);
								
			AvaibleList = avaible
			
			if (avaible.length > 0)
			{
				for (var i = 0; i < avaible.length; i ++)
				{
					
					var InsertText = '<div style="background:transparent;width: 100%; height: 40px; font-size: 14px;padding-top:4px" id="fzg_alarm_' + avaible[i].intern + '"><button type="submit" style="float: left;cursor: pointer; width: 36px; height: 36px; background: gray; border-radius: 5px; border: none; font-size: 18px; color: white; font-family: Arial" id="status_alarm_' + avaible[i].intern + '">' + avaible[i].status + '</button>';
					
						InsertText += '<span style="float: left; padding: 3px 5px;">   ' + avaible[i].fahrzeugname + ' (' + avaible[i].type + ')<br /><span style="font-size: 10px" id="distance_' + avaible[i].intern + '">Entfernung: ' + avaible[i].distance + '</span></span>'
						
						if (avaible[i].notizen != "")
						{ 				
							InsertText += '<i id="notiz_' + avaible[i].intern + '" notiz="' + avaible[i].notizen + '" class="fa-solid fa-note-sticky" style="float:left;margin-left:3px;font-size:14px;color:khaki;cursor:pointer;"></i></span>'
						}						
					InsertText += '</div><br /><br />';
					
					$("#fahrzeugalarmierung").append(InsertText)
					
					
					if (avaible[i].status == 1) { document.getElementById("status_alarm_" + avaible[i].intern).style.color = StatusFarbe.status1.forecolor; document.getElementById("status_alarm_" + avaible[i].intern).style.background = StatusFarbe.status1.background; }
					else if (avaible[i].status == 2) { document.getElementById("status_alarm_" + avaible[i].intern).style.color = StatusFarbe.status2.forecolor; document.getElementById("status_alarm_" + avaible[i].intern).style.background = StatusFarbe.status2.background; }
					else if (avaible[i].status == 3) { document.getElementById("status_alarm_" + avaible[i].intern).style.color = StatusFarbe.status3.forecolor; document.getElementById("status_alarm_" + avaible[i].intern).style.background = StatusFarbe.status3.background; }
					else if (avaible[i].status == 4) { document.getElementById("status_alarm_" + avaible[i].intern).style.color = StatusFarbe.status4.forecolor; document.getElementById("status_alarm_" + avaible[i].intern).style.background = StatusFarbe.status4.background; }
					else if (avaible[i].status == 5) { document.getElementById("status_alarm_" + avaible[i].intern).style.color = StatusFarbe.status5.forecolor; document.getElementById("status_alarm_" + avaible[i].intern).style.background = StatusFarbe.status5.background; }
					else if (avaible[i].status == 6) { document.getElementById("status_alarm_" + avaible[i].intern).style.color = StatusFarbe.status6.forecolor; document.getElementById("status_alarm_" + avaible[i].intern).style.background = StatusFarbe.status6.background; }
					else if (avaible[i].status == 7) { document.getElementById("status_alarm_" + avaible[i].intern).style.color = StatusFarbe.status7.forecolor; document.getElementById("status_alarm_" + avaible[i].intern).style.background = StatusFarbe.status7.background; }
					else if (avaible[i].status == 8) { document.getElementById("status_alarm_" + avaible[i].intern).style.color = StatusFarbe.status8.forecolor; document.getElementById("status_alarm_" + avaible[i].intern).style.background = StatusFarbe.status8.background; }
					else if (avaible[i].status == 9) { document.getElementById("status_alarm_" + avaible[i].intern).style.color = StatusFarbe.status9.forecolor; document.getElementById("status_alarm_" + avaible[i].intern).style.background = StatusFarbe.status9.background; }
					else if (avaible[i].status == 0) { document.getElementById("status_alarm_" + avaible[i].intern).style.color = StatusFarbe.status0.forecolor; document.getElementById("status_alarm_" + avaible[i].intern).style.background = StatusFarbe.status0.background; }
					else if (avaible[i].status == "N") { document.getElementById("status_alarm_" + avaible[i].intern).style.color = StatusFarbe.statusN.forecolor; document.getElementById("status_alarm_" + avaible[i].intern).style.background = StatusFarbe.statusN.background; }
					else { document.getElementById("status_alarm_" + avaible[i].intern).style.color = "black"; document.getElementById("status_alarm_" + avaible[i].intern).style.background = "white"; }
					
					if (document.getElementById("notiz_" + avaible[i].intern))
					{
						document.getElementById("notiz_" + avaible[i].intern).addEventListener('mouseenter', function(e) {
							document.getElementById("notizblock").style.display = "";
							document.getElementById("notizblock").style.top = e.clientY
							document.getElementById("notizblock").style.left = e.clientX
							document.getElementById("notizblock").innerHTML = e.target.getAttribute("notiz")
							document.getElementById("notizblock").style.transform = "translate(-125px,20px)"
							
						});
						document.getElementById("notiz_" + avaible[i].intern).addEventListener('mouseleave', function(e) {
							document.getElementById("notizblock").style.display = "none";						
						});
					}
					
					$("#status_alarm_" + avaible[i].intern).click(function (e) {
						
						e.preventDefault(); // Prevent form from submitting
						
						if (document.getElementById("fzg_alarm_" + e.target.id.replace("status_alarm_", "")).style.background == "transparent")
						{
							document.getElementById("fzg_alarm_" + e.target.id.replace("status_alarm_", "")).style.background = "#333";
						}
						else
						{
							document.getElementById("fzg_alarm_" + e.target.id.replace("status_alarm_", "")).style.background  = "transparent"
						}
						
						return
					})
				}
				
				
				var InsertAlarmierung = '<div style="margin-bottom:10px;width:100%;display:flex;justify-content: space-around">'
					//<div id="sds_all" style="margin-bottom:10px;cursor:pointer;margin-left:20px;float:left;width:40px;height:40px;color:white;background:url(img/ctl_message_sepura.png);background-size:cover"></div>';
					InsertAlarmierung += '<img id="alarmierung_sds" aktiv="true" src="img/ctl_message_sepura.png" style="height:40px;cursor:pointer" />';
					InsertAlarmierung += '<img id="alarmierung_dme" aktiv="true" src="img/ctl_message_dme.png" style="height:40px;cursor:pointer" />';
					InsertAlarmierung += '<img id="alarmierung_wache" aktiv="true" src="img/ctl_message_wache.png" style="height:40px;cursor:pointer" />';
					
					InsertAlarmierung += '<i id="fahrzeuge_alarmieren" class="fa-solid fa-bell" style="text-align:center;margin-left:40px;font-size:20px;padding:10px 10px;border-radius:5px;background:indianred;color:white;cursor:pointer;"><br /><span style="font-size:14px;font-family:Arial">Alarmieren</span></i>';
				InsertAlarmierung += '</div>';
				
				$("#fahrzeugalarmierung").append(InsertAlarmierung)
					
				$("#alarmierung_sds").click(function (e)
				{
					e.preventDefault();
					
					if (e.target.getAttribute("aktiv") == "false")
					{
						e.target.setAttribute("aktiv", "true")
						e.target.src = "img/ctl_message_sepura.png"
					}
					else
					{
						e.target.setAttribute("aktiv", "false")
						e.target.src = "img/ctl_message_sepura_sw.png"
					}
					
					return;
				})
				
				$("#alarmierung_dme").click(function (e)
				{
					e.preventDefault();
					
					if (e.target.getAttribute("aktiv") == "false")
					{
						e.target.setAttribute("aktiv", "true")
						e.target.src = "img/ctl_message_dme.png"
					}
					else
					{
						e.target.setAttribute("aktiv", "false")
						e.target.src = "img/ctl_message_dme_sw.png"
					}
					
					return;					
				})
				
				$("#alarmierung_wache").click(function (e)
				{
					e.preventDefault();
					
					if (e.target.getAttribute("aktiv") == "false")
					{
						e.target.setAttribute("aktiv", "true")
						e.target.src = "img/ctl_message_wache.png"
					}
					else
					{
						e.target.setAttribute("aktiv", "false")
						e.target.src = "img/ctl_message_wache_sw.png"
					}
					
					return;					
				})
				
				$("#fahrzeuge_alarmieren").click(function (e)
				{
					let blaulicht = "yes";					
					if (MitBlaulicht == false) { blaulicht="no";}
					var mylist = document.getElementById("dispatch_code"); 
					let stichwort = mylist.options[mylist.selectedIndex].text;					
					let alarmmeldung = document.querySelector("#dispatch_issue").value;
					let zusatzinfo = document.querySelector("#dispatch_local_input").value;
						
					var vehiclealarm = document.getElementById("fahrzeugalarmierung").children;
					var vehiclelist = []
					
					var sds_alarm = true
					var dme_alarm = true
					var wache_alarm = true
					
					if (document.getElementById("alarmierung_sds").getAttribute("aktiv") == "false")
					{ sds_alarm = false; }
					if (document.getElementById("alarmierung_dme").getAttribute("aktiv") == "false")
					{ dme_alarm = false; }
					if (document.getElementById("alarmierung_wache").getAttribute("aktiv") == "false")
					{ wache_alarm = false; }
					
					for(var i = 0; i < vehiclealarm.length; i++)
					{	
						if (vehiclealarm[i].id.includes("fzg_alarm_"))
						{
							if (vehiclealarm[i].style.background != "transparent")
							{
								vehiclelist.push(vehiclealarm[i].id.replace("fzg_alarm_", ""))
							}
						}
					}
					
					if (vehiclelist.length > 0)
					{
						if (alarmmeldung != null && alarmmeldung != "" && stichwort != null && stichwort != "")
						{
							$.post("https://emergencydispatch/fahrzeug_alarmierung", JSON.stringify({
							  vehicles: vehiclelist,
							  einsatznummer: dispatch_number,
							  stichwort: stichwort,
							  alarmmeldung: alarmmeldung,
							  zusatzinfo: zusatzinfo,
							  postal: dispatch_postal,
							  koordinaten: dispatch_location,
							  zielort: document.getElementById("dispatch_finish_place").value,
							  city: document.getElementById("dispatch_local_city").value,
							  firstname: document.getElementById("dispatch_finish_firstname").value,
							  lastname: document.getElementById("dispatch_finish_lastname").value,							  
							  status: 1,
							  blaulicht: blaulicht,
							  sds_alarm: sds_alarm,
							  dme_alarm: dme_alarm,
							  wache_alarm: wache_alarm
							}));
									
							dispatch_status = 1;
							Leitstelle_Einsatz_speichern(true)

							//document.getElementById(e.target.id).style.display = "none";
						}
					}
				})
			}
		}
	}
	function LeitstelleEinsatzFahrzeugeEntfernung(vehicle, distance, vehtype)
	{
		$('#distance_' + vehicle).empty().append('<font style="font-size: 10px">Entfernung: ' + distance + '</font>');
	}
	function LeitstelleSDSFahrzeug(vehlist)
	{
		sdslist = vehlist;	
				
		var insertText = '<div style="margin-bottom:10px;float:left;width:60%;height:20px;padding:10px 10px;color:white;background:#222;border-radius:5px">alle Fahrzeuge</div>';
		insertText += '<div id="sds_all" style="margin-bottom:10px;cursor:pointer;margin-left:20px;float:left;width:40px;height:40px;color:white;background:url(img/ctl_message_sepura.png);background-size:cover"></div>';
		insertText += '<div id="dme_all" style="margin-bottom:10px;cursor:pointer;margin-left:20px;float:left;width:40px;height:40px;color:white;background:url(img/ctl_message_dme.png);background-size:cover"></div>';
		$("#sds_fahrzeuge").append(insertText);
		
		$("#dme_all").click(function (e) {
			let msg = document.querySelector("#sds_message").value;
			
			e.preventDefault(); // Prevent form from submitting
			if(msg != "")
			{
				for (var i = 0; i < sdslist.length; i ++)
				{					
					$.post("https://emergencydispatch/new_message_dme", JSON.stringify({
					  vehicle: sdslist[i].intern,
					  sds: msg
					}));
					document.getElementById('sds_' + vehlist[i].intern).style.display = "none";
					document.getElementById('dme_' + vehlist[i].intern).style.display = "none";
					
				}
				
				document.getElementById("sds_all").style.display = "none";	
				document.getElementById("dme_all").style.display = "none";
			}
			return
		})
		
		$("#sds_all").click(function (e) {
			let msg = document.querySelector("#sds_message").value;
			
			e.preventDefault(); // Prevent form from submitting
			if(msg != "")
			{
				for (var i = 0; i < sdslist.length; i ++)
				{					
					$.post("https://emergencydispatch/new_message_sds", JSON.stringify({
					  vehicle: sdslist[i].intern,
					  sds: msg
					}));
					document.getElementById('sds_' + vehlist[i].intern).style.display = "none";
					document.getElementById('dme_' + vehlist[i].intern).style.display = "none";
					
				}
				
				document.getElementById("sds_all").style.display = "none";	
				document.getElementById("dme_all").style.display = "none";
			}
			return
		})
		
		for (var i = 0; i < vehlist.length; i ++)
		{
			var insertText = '<div style="margin-bottom:10px;float:left;width:60%;height:20px;padding:10px 10px;color:white;background:#222;border-radius:5px">' + vehlist[i].fahrzeugname + '</div>';
			insertText += '<div id="sds_' + vehlist[i].intern + '" style="margin-bottom:10px;cursor:pointer;margin-left:20px;float:left;width:40px;height:40px;color:white;background:url(img/ctl_message_sepura.png);background-size:cover"></div>';
			insertText += '<div id="dme_' + vehlist[i].intern + '" style="margin-bottom:10px;cursor:pointer;margin-left:20px;float:left;width:40px;height:40px;color:white;background:url(img/ctl_message_dme.png);background-size:cover"></div>';
			$("#sds_fahrzeuge").append(insertText);

			$("#dme_" + vehlist[i].intern).click(function (e) {
				let msg = document.querySelector("#sds_message").value;
				
				e.preventDefault(); // Prevent form from submitting
				if(msg != "")
				{
					$.post("https://emergencydispatch/new_message_dme", JSON.stringify({
					  vehicle: e.target.id.replace('dme_', ''),
					  sds: msg
					}));
					
					document.getElementById(e.target.id).style.display = "none";
					document.getElementById("sds_" + e.target.id.replace('dme_', '')).style.display = "none";
				}
				return
			})
			
			$("#sds_" + vehlist[i].intern).click(function (e) {
				let msg = document.querySelector("#sds_message").value;
				
				e.preventDefault(); // Prevent form from submitting
				if(msg != "")
				{
					$.post("https://emergencydispatch/new_message_sds", JSON.stringify({
					  vehicle: e.target.id.replace('sds_', ''),
					  sds: msg
					}));
					
					document.getElementById(e.target.id).style.display = "none";
					document.getElementById("dme_" + e.target.id.replace('sds_', '')).style.display = "none";
				}
				return
			})
		}
	}
	
	function LeitstelleSDSFreiwillig(vehlist, dep)
	{		
		if (vehlist.length > 0)
		{
			for (var i = 0; i < vehlist.length; i ++)
			{
				$("#sds_freiwillig").append('<button id="sds_frei_' + vehlist[i].item + '" type="submit" style="font-size: 14px; padding: 1% 1%; background:transparent; color:white;border-style: solid;border-width: 1px;border-color: white;border-radius: 5px;width: 98%;cursor: pointer;">' + vehlist[i].value + '</button><br /><br />');  
				
				$("#sds_frei_" + vehlist[i].item).click(function (e) {
					let msg = document.querySelector("#sds_message").value;
					
					e.preventDefault(); // Prevent form from submitting
					if(document.getElementById(e.target.id).style.background != "darkgreen" && msg != "")
					{
						$.post("https://emergencydispatch/new_sds_freiwillig", JSON.stringify({
						  vehicle: e.target.id.replace('sds_frei_', ''),
						  sds: msg
						}));
						
						document.getElementById(e.target.id).style.display = "none";
					}
					return
				})
			}
		}
		
		if (dep.length > 0)
		{
			for (var i = 0; i < dep.length; i ++)
			{
				$("#sds_wachen").append('<button id="sds_department_' + dep[i].id + '" type="submit" style="font-size: 14px; padding: 1% 1%; background:transparent; color:white;border-style: solid;border-width: 1px;border-color: white;border-radius: 5px;width: 49%;cursor: pointer;margin-bottom:10px;">' + dep[i].department + '</button> ');  
				
				$("#sds_department_" + dep[i].id).click(function (e) {
					let msg = document.querySelector("#sds_message").value;
					
					e.preventDefault(); // Prevent form from submitting
					if(document.getElementById(e.target.id).style.background != "darkgreen" && msg != "")
					{
						$.post("https://emergencydispatch/new_sds_department", JSON.stringify({
						  id: e.target.id.replace('sds_department_', ''),
						  sds: msg
						}));
						
						document.getElementById(e.target.id).style.display = "none";
					}
					return
				})
			}
		}
	}

	function LeitstelleErstellen(Fahrzeugliste)
	{
		$("#leitstelle").show();
		$('#leitstelle').empty().append('<div id="leitstelle_verschieben" style="background: transparent;font-size:16px; color: white; font-family: Arial; position: absolute; top: 0px; left: 0px; width: 100%; height: 20px; cursor: move"></div>');
				
		document.getElementById("leitstelle_verschieben").addEventListener('mousedown', function(e) {
			LeitstelleMouseDown = true;
			offset = [
				$('#leitstelle_verschieben').offset().left - e.clientX,
				$('#leitstelle_verschieben').offset().top - e.clientY
			];
		}, true);
		
		if (Fahrzeugliste.length > 0)
		{
			Fahrzeugliste.sort(dynamicSort("value"));
			
			for (var i = 0; i < Fahrzeugliste.length; i ++)
			{
				var insertText = '<div style="float:left;margin-bottom:15px;">';
					insertText += '<div id="' + Fahrzeugliste[i].veh + '" style="float:left;text-align:center;width:36px;height:31px;padding-top:5px;background:gray;cursor:pointer;border-radius:5px;font-size:24px;font-family:Arial;color:white">' + Fahrzeugliste[i].status + '</div>';
					insertText += '<div id="lst_' + Fahrzeugliste[i].veh + '" style="float:left;margin-left:5px;text-align:center;width:36px;height:31px;padding-top:5px;background:gray;cursor:pointer;border-radius:5px;font-size:24px;font-family:Arial;color:white">' + Fahrzeugliste[i].leitstelle + '</div>';
					
					insertText += '<ul style="float:left;">';
						insertText += '<li class="parent" style="margin-left:5px;padding:5px 5px;cursor:pointer;font-size:16px;"><a>' + Fahrzeugliste[i].value
						insertText += ' <i id="has_pause_' + Fahrzeugliste[i].veh + '" class="fa-solid fa-mug-saucer" style="visibility:hidden;color:white;padding:5px 5px;background:orange;border-radius:5px;"></i> ';
						insertText += ' <i class="fa fa-caret-down"></i></a>';
							insertText += '<ul class="child">';
								insertText += '<li id="veh_einsatz_' + Fahrzeugliste[i].veh + '"><i class="fa-solid fa-bell"></i> aktueller Einsatz</li>';
								insertText += '<li id="veh_standort_' + Fahrzeugliste[i].veh + '"><i class="fa-solid fa-map-pin"></i> Einsatz am Standort</li>';
								insertText += '<li id="veh_einzelruf_' + Fahrzeugliste[i].veh + '"><i class="fa-solid fa-phone"></i> Einzelruf starten</li>';
								insertText += '<li id="status_pause_' + Fahrzeugliste[i].veh + '"><i class="fa-solid fa-mug-saucer"></i> Status und Pause</li>';
							insertText += '</ul>';
						insertText += '</li>';
					insertText += '</ul>';
				insertText += '</div><br />';
				
				$('#leitstelle').append(insertText);
								
				if (Fahrzeugliste[i].pause_zeit >= 0)
				{ document.getElementById("has_pause_" + Fahrzeugliste[i].veh).style.visibility = "visible"; }
					
				
				
				$("#status_pause_" + Fahrzeugliste[i].veh).click(function (e) {
					e.preventDefault(); // Prevent form from submitting
												
					Status_aendern_Fahrzeug = e.target.id.replace('status_pause_', '');
					e.preventDefault(); // Prevent form from submitting
					$.post("https://emergencydispatch/status_aendern_laden", JSON.stringify({
						vehicle: e.target.id.replace('status_pause_', '')
					}));
					return
				})
				                
				$("#veh_einsatz_" + Fahrzeugliste[i].veh).click(function (e) {
					e.preventDefault(); // Prevent form from submitting
					$.post("https://emergencydispatch/leitstelle_aktueller_einsatz", JSON.stringify({
						fahrzeug: e.target.id.replace("veh_einsatz_", "")
					}));
					return
				})
				                
				$("#veh_standort_" + Fahrzeugliste[i].veh).click(function (e) {
					e.preventDefault(); // Prevent form from submitting
					$.post("https://emergencydispatch/leitstelle_einsatz_standort", JSON.stringify({
						type: "vehicle",
						id: e.target.id.replace("veh_standort_", "")
					}));
					return
				})
                
				$("#veh_einzelruf_" + Fahrzeugliste[i].veh).click(function (e) {
					e.preventDefault(); // Prevent form from submitting
					$.post("https://emergencydispatch/ctl_einzelruf", JSON.stringify({
						anruftype: "vehicle",
						fahrzeug: e.target.id.replace('veh_einzelruf_', '')
					}));
					return
				})
				
				$("#lst_" + Fahrzeugliste[i].veh).click(function (e) {
					e.preventDefault(); // Prevent form from submitting
					$.post("https://emergencydispatch/ctl_lst_reset", JSON.stringify({
						vehicle: e.target.id.replace('lst_', '')
					}));
					return
				})
				
				LeitstelleStatus(Fahrzeugliste[i].veh, Fahrzeugliste[i].status)
				Leitstelle_LST_Status(Fahrzeugliste[i].veh, Fahrzeugliste[i].leitstelle)
			}
		}
		//document.getElementById("leitstelle").style.transform = "translate(-50%, -50%)";
		//document.getElementById("leitstelle").style.top = "50%";
	}
	function MelderSetText(mtext)
	{
		$('#melder_text').empty().append(mtext);
	}
	function DMEMelderSetText(mtext)
	{
		if (mtext == "Avaible")
		{
			$('#dme_text').empty().append("Verfügbar?");		
			document.getElementById("dme_text_avaible").style.display = "";	
		}
		else
		{
			$('#dme_text').empty().append(mtext);
		}
	}
	function LeitstelleLoeschen()
	{
		$("#leitstelle").hide();
		var content = $("#leitstelle").empty().append();
	}
	function VehicleList(veh, dep, grade, job)
	{		
		MyGrade = grade;
		MyJob = job;
		
		var insertText = '<div style="width: 100%;height:10px;">';		
		insertText += '</div>';
		insertText += '<div style="height: 50px; width: 100%;"><button id="vlist_back" style="cursor:pointer;height:50px; width: 50px; background: url(img/back.png); background-size:cover;"></button></div>';
		
		for (var i = 0; i < dep.length; i ++)
		{
			VehPos = 0;
			
			insertText += '<div style="float:left;width:623px;padding: 10px 10px;">';			
				insertText += '<div style="width:70%;color:white;font-size:20px;font-family:Arial;border-bottom: thin solid white; padding: 5px 0px;">';
					insertText += dep[i].department;
				insertText += '</div>';
				insertText += "<br />";
				
				for (var v = 0; v < veh.length; v ++)
				{
					if(dep[i].department == veh[v].department)
					{
						insertText += '<div style="margin-bottom:5px;cursor:pointer;float:left; font-size:14px;font-family:Arial;color:white;width:200px;height:48px;">';
							insertText += '<button  id="' + veh[v].intern + '" style="cursor:pointer;background: url(img/vehicles/' + veh[v].image + '.png);background-size:cover;border-radius:10px;width:48px;height:48px;"></button> ';
							insertText += '<div style="float:right; font-size:16px;width:140px;font-family:Arial;color:white;padding: 15px 0px;height:18px">';
								insertText += veh[v].vehicle;
							insertText += '</div> ';
						insertText += '</div> ';

						if (VehPos === 2)
						{
							VehPos = 0;
							insertText += '<div style="float:left;width:100%;height:10px;">';
							insertText += '</div> ';
						}
						else if(VehPos == 1)
						{
							VehPos = 2;
						}
						else
						{
							VehPos = 0;
						}
					}
				}
			insertText += '</div>';	
			insertText += "<br /><br />";
		}
				
		document.getElementById("vehicle_form").innerHTML = insertText;
		
		for (var v = 0; v < veh.length; v ++)
		{
			$("#" + veh[v].intern).click(function (e) {
				e.preventDefault(); // Prevent form from submitting
				$.post("https://emergencydispatch/vehicle_pre_selected", JSON.stringify({
				  fahrzeug: e.target.id
				}));
				return
			})			
		}
		
		$("#vlist_back").click(function (e) {
			e.preventDefault(); // Prevent form from submitting
			$("#vehicle_form").hide();
            $("#control_form").hide();
            $("#tablet_form").show();
            $("#tablet_main").show();
            $("#emergencycall_form").hide();
			$("#tablet_gefwarn_menu").hide();
			return
		})	
	}
	
	function VehicleMenu(vehicle, value, occupied, grade, job, locked, statuslog, log, img, vtype)
	{	
		var ButtonInfo = "";
		var IsLocked = false;
		
		if (locked != "" && locked != null)
		{
			IsLocked = true;
		}
		
		if (grade > 0 || IsLocked == true)
		{
			if (grade > MyGrade || MyJob != job || IsLocked == true)
			{
				ButtonInfo = "hidden";
			}
		}
	
		var insertText = "";
		insertText += '<div style="width: 100%;height:10px;">';		
		insertText += '</div>';
		insertText += '<div style="width: 100%;height:53px;border-bottom:thin solid white;">';		
			insertText += '<div style="float:left; text-align:center; height: 50px; width: 50px;"><button id="vmenu_back" style="border:none;cursor:pointer;height:50px; width: 50px; background: url(img/back.png); background-size:cover;"></button></div>';
			insertText += '<div style="float:left; text-align:center; height: 50px; width: 50px;"></div> ';
			insertText += '<div style="float:left; text-align:center; height: 50px; width: 50px;"><img src="img/vehicles/' + img + '.png" style="border-radius:10px; height:50px" /></div> ';
			insertText += '<div style="float:left; height:25px;padding: 15px 0px;text-align:center;width:340px;text-align:center;color:white;font-size:20px;font-family:Arial">' + value + ' (' + vtype + ')</div>';
			insertText += '<div style="float:left; height:50px;text-align:center;width:150px;color:white;font-size:20px;font-family:Arial"><button ' + ButtonInfo + ' id = "select_' + vehicle + '"  style="cursor:pointer;width: 150px;height:50px;color:white;background:darkgreen;font-size:16px;font-family:Arial;border-radius:10px;">Fahrzeug besetzen</button></div>';
		insertText += '</div>';
		insertText += '<br />';
		insertText += '<div style="width: 100%;height:230px;border-bottom:thin solid white;">';		
			insertText += '<div style="overflow-y: scroll;float:left; text-align:center; width: 33%;height:230px;">';
				insertText += '<center><label style="font-size:16px;font-family:Arial;color:white">Besatzung:</label><br /><br />';
				if(occupied.length > 0)
				{					
					for (var i = 0; i < occupied.length; i ++)
					{
						insertText += '<div style="text-align:center; width: 90%; padding: 10px 0px; font-size:14px;font-family:Arial;color:white;border-radius:10px;background:#111">' + occupied[i].name + '</div><br />';
					}
				}
				else
				{
					insertText += '<div style="text-align:center; width: 90%; padding: 10px 0px; font-size:14px;font-family:Arial;color:white;border-radius:10px;background:darkred">nicht besetzt</div>';
				}
			insertText += '</center></div>';
			insertText += '<div style="overflow-y: scroll;float:left; text-align:center; width: 33%;height:230px;">';
				insertText += '<center><label style="font-size:16px;font-family:Arial;color:white">Fahrzeuglog:</label><br /><br />';
				if(log.length > 0)
				{
					log.reverse();
					for (var i = 0; i < log.length; i ++)
					{
						insertText += '<div style="text-align:center; width: 90%; padding: 10px 0px; font-size:14px;font-family:Arial;color:white;border-radius:10px;background:' + log[i].background + '">' + log[i].description + '<br /><br /><div style="width:95%;font-size:10px;text-align:right">' + log[i].name + '<br />(' + log[i].date + ', ' + log[i].time + ' Uhr)</div></div><br />';
					}
				}
				else
				{
					insertText += '<div style="text-align:center; width: 90%; padding: 10px 0px; font-size:14px;font-family:Arial;color:white;border-radius:10px;background:darkgreen">keine Einträge</div>';
				}
			insertText += '</center></div>';
			insertText += '<div style="overflow-y: scroll;float:left; text-align:center; width: 33%;height:230px;">';
				insertText += '<center><label style="font-size:16px;font-family:Arial;color:white">Statuslog:</label><br /><br />';
				if(statuslog.length > 0)
				{
					statuslog.reverse();
					for (var i = 0; i < statuslog.length; i ++)
					{
						var Background = "red";
						var Color = "red";
						
						if(statuslog[i].status == "1"){ Background = StatusFarbe.status1.background; Color = StatusFarbe.status1.forecolor; } 
						else if(statuslog[i].status == "2"){ Background = StatusFarbe.status2.background; Color = StatusFarbe.status2.forecolor; }
						else if(statuslog[i].status == "3"){ Background = StatusFarbe.status3.background; Color = StatusFarbe.status3.forecolor; }
						else if(statuslog[i].status == "4"){ Background = StatusFarbe.status4.background; Color = StatusFarbe.status4.forecolor; }
						else if(statuslog[i].status == "5"){ Background = StatusFarbe.status5.background; Color = StatusFarbe.status5.forecolor; }
						else if(statuslog[i].status == "6"){ Background = StatusFarbe.status6.background; Color = StatusFarbe.status6.forecolor; }
						else if(statuslog[i].status == "7"){ Background = StatusFarbe.status7.background; Color = StatusFarbe.status7.forecolor; }
						else if(statuslog[i].status == "8"){ Background = StatusFarbe.status8.background; Color = StatusFarbe.status8.forecolor; }
						else if(statuslog[i].status == "9"){ Background = StatusFarbe.status9.background; Color = StatusFarbe.status9.forecolor; }
						else if(statuslog[i].status == "0"){ Background = StatusFarbe.status0.background; Color = StatusFarbe.status0.forecolor; }
						else if(statuslog[i].status == "N"){ Background = StatusFarbe.statusN.background; Color = StatusFarbe.statusN.forecolor; }	
						else if (statuslog[i].status == "#") { Color = StatusFarbe.statusR.forecolor; Background = StatusFarbe.statusR.background; }
						else if (statuslog[i].status == "C") { Color = StatusFarbe.statusC.forecolor; Background = StatusFarbe.statusC.background; }
						else if (statuslog[i].status == "E") { Color = StatusFarbe.statusE.forecolor; Background = StatusFarbe.statusE.background; }
						else if (statuslog[i].status == "F") { Color = StatusFarbe.statusF.forecolor; Background = StatusFarbe.statusF.background; }
						else if (statuslog[i].status == "H") { Color = StatusFarbe.statusH.forecolor; Background = StatusFarbe.statusH.background; }
						else if (statuslog[i].status == "J") { Color = StatusFarbe.statusJ.forecolor; Background = StatusFarbe.statusJ.background; }
						else if (statuslog[i].status == "L") { Color = StatusFarbe.statusL.forecolor; Background = StatusFarbe.statusL.background; }
						else if (statuslog[i].status == "c") { Color = StatusFarbe.statusc.forecolor; Background = StatusFarbe.statusc.background; }						
						else { Background = "white"; Color = "black" }
						
						insertText += '<div style="text-align:center; border-radius: 10px; width: 30px; height: 20px; padding: 5px 0px; font-size:20px;font-family:Arial;color:' + Color + ';border-radius:10px;background:' + Background + '">' + statuslog[i].status + '</div><div style="font-size:10px;">' + statuslog[i].date + ', ' + statuslog[i].time + ' Uhr</div><br />';
					}
				}
				else
				{
					insertText += '<div style="text-align:center; width: 90%; padding: 10px 0px; font-size:14px;font-family:Arial;color:white;border-radius:10px;background:darkgreen">keine Einträge</div>';
				}
			insertText += '</div>';
		insertText += '</div>';
	
		insertText += '<div style="width:643px;height:50px;border-top: thin solid white;padding: 3px 0px;font-size:14px;font-family:Arial;color:white;">';
			insertText += '<div style="width:50%;float:left;padding: 10px 0px">';
				insertText += 'Made by Love RP Scripts<br />';
				insertText += 'https://love-rp.tebex.io';
			insertText += '</div>';
			insertText += '<div style="width:50%;float:left;text-align:right">';
				insertText += '<img src="img/emergencydispatch.png" height="48px" />';
			insertText += '</div>';
		insertText += '</div>';
		
		document.getElementById("vehicle_form").innerHTML = insertText;

		$("#select_" + vehicle).click(function (e) {
			e.preventDefault(); // Prevent form from submitting
			$.post("https://emergencydispatch/vehicle_selected", JSON.stringify({
			  fahrzeug: e.target.id.replace('select_', '')
			}));
			return
		})	
		
		$("#vmenu_back").click(function (e) {
			e.preventDefault(); // Prevent form from submitting
			$.post("https://emergencydispatch/entervehicle", JSON.stringify({
			}));
			return
		})	
	}
	
	function LeitstelleStatus(fahrzeug, status)
	{
		$('#' + fahrzeug).empty().append(status);
		
		if(status == 1) { document.getElementById(fahrzeug).style.color = StatusFarbe.status1.forecolor; document.getElementById(fahrzeug).style.background = StatusFarbe.status1.background; }
		else if (status == 2) { document.getElementById(fahrzeug).style.color = StatusFarbe.status2.forecolor; document.getElementById(fahrzeug).style.background = StatusFarbe.status2.background; }
		else if (status == 3) { document.getElementById(fahrzeug).style.color = StatusFarbe.status3.forecolor; document.getElementById(fahrzeug).style.background = StatusFarbe.status3.background; }
		else if (status == 4) { document.getElementById(fahrzeug).style.color = StatusFarbe.status4.forecolor; document.getElementById(fahrzeug).style.background = StatusFarbe.status4.background; }
		else if (status == 5) { document.getElementById(fahrzeug).style.color = StatusFarbe.status5.forecolor; document.getElementById(fahrzeug).style.background = StatusFarbe.status5.background; }
		else if (status == 6) { document.getElementById(fahrzeug).style.color = StatusFarbe.status6.forecolor; document.getElementById(fahrzeug).style.background = StatusFarbe.status6.background; }
		else if (status == 7) { document.getElementById(fahrzeug).style.color = StatusFarbe.status7.forecolor; document.getElementById(fahrzeug).style.background = StatusFarbe.status7.background; }
		else if (status == 8) { document.getElementById(fahrzeug).style.color = StatusFarbe.status8.forecolor; document.getElementById(fahrzeug).style.background = StatusFarbe.status8.background; }
		else if (status == 9) { document.getElementById(fahrzeug).style.color = StatusFarbe.status9.forecolor; document.getElementById(fahrzeug).style.background = StatusFarbe.status9.background; }
		else if (status == 0) { document.getElementById(fahrzeug).style.color = StatusFarbe.status0.forecolor; document.getElementById(fahrzeug).style.background = StatusFarbe.status0.background; }
		else if (status == "N") { document.getElementById(fahrzeug).style.color = StatusFarbe.statusN.forecolor; document.getElementById(fahrzeug).style.background = StatusFarbe.statusN.background; }
		else if (status == "#") { document.getElementById(fahrzeug).style.color = StatusFarbe.statusR.forecolor; document.getElementById(fahrzeug).style.background = StatusFarbe.statusR.background; }
		else { document.getElementById(fahrzeug).style.color = "black"; document.getElementById(fahrzeug).style.background = "white"; }	
	}
	function Leitstelle_LST_Status(fahrzeug, status)
	{
		$('#lst_' + fahrzeug).empty().append(status);
		
		if(status == "C") { document.getElementById('lst_' + fahrzeug).style.color = StatusFarbe.statusC.forecolor; document.getElementById('lst_' + fahrzeug).style.background = StatusFarbe.statusC.background; }
		else if (status == "E") { document.getElementById('lst_' + fahrzeug).style.color = StatusFarbe.statusE.forecolor; document.getElementById('lst_' + fahrzeug).style.background = StatusFarbe.statusE.background; }
		else if (status == "F") { document.getElementById('lst_' + fahrzeug).style.color = StatusFarbe.statusF.forecolor; document.getElementById('lst_' + fahrzeug).style.background = StatusFarbe.statusF.background; }
		else if (status == "H") { document.getElementById('lst_' + fahrzeug).style.color = StatusFarbe.statusH.forecolor; document.getElementById('lst_' + fahrzeug).style.background = StatusFarbe.statusH.background; }
		else if (status == "J") { document.getElementById('lst_' + fahrzeug).style.color = StatusFarbe.statusJ.forecolor; document.getElementById('lst_' + fahrzeug).style.background = StatusFarbe.statusJ.background; }
		else if (status == "L") { document.getElementById('lst_' + fahrzeug).style.color = StatusFarbe.statusL.forecolor; document.getElementById('lst_' + fahrzeug).style.background = StatusFarbe.statusL.background; }
		else if (status == "c") { document.getElementById('lst_' + fahrzeug).style.color = StatusFarbe.statusc.forecolor; document.getElementById('lst_' + fahrzeug).style.background = StatusFarbe.statusc.background; }
		else { document.getElementById('lst_' + fahrzeug).style.color = "black"; document.getElementById('lst_' + fahrzeug).style.background = "white"; }	
		
		var StatusuebersichtOffen = document.getElementById("Statusuebersicht_offen");
		
		if (StatusuebersichtOffen)
		{
			if (status == "?")
			{ status = "" }
			if (document.getElementById("lst_status_overview_" + fahrzeug))
			{ document.getElementById("lst_status_overview_" + fahrzeug).innerHTML = status }
		}
	}
	
	function Remove_All_Monitor()
	{
		var tr = document.getElementById("ivena_monitor_big_table").getElementsByTagName("tr");
		if (tr.length > 1)
		{
			for (var i = 1; i < tr.length; i++)
			{
				tr[i].remove()
				Remove_All_Monitor()
				break
			}
		}
	}
	
	function playAudio(audioName, volume)
	{		
		audioPlayer = new Howl({src: ["./audio/" + audioName + ".ogg"]});
		audioPlayer.volume(volume);
		audioPlayer.play();
	}
	function playAlarm(bool, audioName)
	{		
		if (bool == false)
		{
			if(AlarmPlayer != null)
			{
				AlarmPlayer.pause();
				AlarmPlayer = null;
			}
		}
		else
		{	
			if(AlarmPlayer != null)
			{
				AlarmPlayer.pause();
				AlarmPlayer = null;
			}
			AlarmPlayer = new Howl({src: ["./audio/" + audioName + ".ogg"], loop: true});
			AlarmPlayer.volume(0.7);
			AlarmPlayer.play();			
		}
	}
	function EmergencyCallSound(audioName, volume)
	{	
		$.ajax({
			async: false,
			url: "./audio/call/" + audioName + ".ogg"
		}).done(function(){
			EmergencyPlayer = new Howl({src: ["./audio/call/" + audioName + ".ogg"], loop: true});
		}).fail(function () {
			EmergencyPlayer = new Howl({src: ["./audio/sepura/Sepura_Call_out.ogg"], loop: true});
		})
		EmergencyPlayer.volume(volume);
		EmergencyPlayer.play();
	}
	function LeitstelleAnrufSound(bool, audioName, volume)
	{		
		if (bool == false)
		{
			if(AnrufPlayer != null)
			{
				AnrufPlayer.pause();
				AnrufPlayer = null;
			}
		}
		else
		{	
			volume = document.getElementById("anruf_ui_volume").value / 100
			if(AnrufPlayer != null)
			{
				AnrufPlayer.pause();
				AnrufPlayer = null;
			}
			AnrufPlayer = new Howl({src: ["./audio/" + audioName + ".ogg"], loop: true});
			AnrufPlayer.volume(volume);
			AnrufPlayer.play();			
		}
	}
	function DMEplayAlarm(bool, audioName)
	{		
		if (bool == false)
		{
			DMEAlarmPlayer.pause();
			DMEAlarmPlayer = null;
		}
		else
		{	
			if(DMEAlarmPlayer != null)
			{
				DMEAlarmPlayer.pause();
				DMEAlarmPlayer = null;
			}
			DMEAlarmPlayer = new Howl({src: ["./audio/" + audioName + ".ogg"], loop: true});
			DMEAlarmPlayer.volume(0.7);
			DMEAlarmPlayer.play();			
		}
	}
	
	function AlarmBlinken(bool)
	{
		if(bool)
		{
			if (AlarmBlink === null)
			{
				AlarmBlink = setInterval(DMEAlarm, 750);
			}
		}
		else
		{
			clearInterval(AlarmBlink);
			DMEAlarmAktiv = false;
			document.getElementById("melder_text").style.background = DMEBackground		
			AlarmBlink = null
		}
	}
	function DMEAlarmBlinken(bool)
	{
		if(bool)
		{
			if (DMEAlarmBlink === null)
			{
				DMEAlarmBlink = setInterval(FFDMEAlarm, 750);
			}
			document.getElementById("dme_text_avaible").style.display = "none";	
		}
		else
		{
			clearInterval(DMEAlarmBlink);
			DMEAlarmAktiv = false;
			document.getElementById("dme_text").style.background = DMEBackground			
			DMEAlarmBlink = null
		}
	}
	
	function NeuerNotruf(bool, settings)
	{
		if(bool)
		{
			$('#neuer_notruf').show();
			document.getElementById('neuer_notruf').style.background = settings.background;
			document.getElementById('neuer_notruf').style.top = settings.top + "%";
			document.getElementById('neuer_notruf').style.left = settings.left + "%";
			document.getElementById('neuer_notruf').style.width = settings.width + "px";
			document.getElementById('neuer_notruf').style.height = settings.height + "px";
			document.getElementById('neuer_notruf').style.borderColor = settings.bordercolor;
			document.getElementById('neuer_notruf').style.borderWidth = settings.borderwidth + "px";
			document.getElementById('neuer_notruf').style.borderRadius = settings.radius + "%";
			
			var height = settings.width * 0.75;
						
			document.getElementById('neuer_notruf').innerHTML = '<img src="img/ctl_new_dispatch.png" style="height:' + height + 'px" />';
		}
		else
		{
			$('#neuer_notruf').hide();
		}
	}
	
	function NeuerAnruf(bool, settings)
	{
		if(bool)
		{
			$('#neuer_anruf').show();
			document.getElementById('neuer_anruf').style.background = settings.background;
			document.getElementById('neuer_anruf').style.top = settings.top + "%";
			document.getElementById('neuer_anruf').style.left = settings.left + "%";
			document.getElementById('neuer_anruf').style.width = settings.width + "px";
			document.getElementById('neuer_anruf').style.height = settings.height + "px";
			document.getElementById('neuer_anruf').style.borderColor = settings.bordercolor;
			document.getElementById('neuer_anruf').style.borderWidth = settings.borderwidth + "px";
			document.getElementById('neuer_anruf').style.borderRadius = settings.radius + "%";
			
			var height = settings.width * 0.75;
						
			document.getElementById('neuer_anruf').innerHTML = '<img src="img/ctl_new_call.png" style="height:' + height + 'px" />';
		}
		else
		{
			$('#neuer_anruf').hide();
		}
	}
	function AnrufUIUpdate(bool, target, image, state)
	{
		if (IsControl == true)
		{
			if(bool)
			{
				document.getElementById("leitstelle_anruf_ui_bild").style.background = "img/" + image + ".png"
				document.getElementById("leitstelle_anruf_ui_bild").style.backgroundSize = "cover"
				
				document.getElementById("leitstelle_anruf_ui_status").innerHTML = target
				
				document.getElementById("leitstelle_anruf_ui_weiterleiten").disabled = false
				document.getElementById("leitstelle_anruf_ui_halten").disabled = false
				document.getElementById("leitstelle_anruf_ui_auflegen").disabled = false
				
				document.getElementById("leitstelle_anruf_ui_weiterleiten").style.background = "#006400"
				document.getElementById("leitstelle_anruf_ui_halten").style.background = "#FFA500"
				document.getElementById("leitstelle_anruf_ui_auflegen").style.background = "#8B0000"
				
				if (state == "ringing")
				{
					document.getElementById("leitstelle_anruf_ui_weiterleiten").disabled = true
					document.getElementById("leitstelle_anruf_ui_halten").disabled = true
					document.getElementById("leitstelle_anruf_ui_weiterleiten").style.background = "#333"
					document.getElementById("leitstelle_anruf_ui_halten").style.background = "#333"
					document.getElementById("leitstelle_anruf_ui_status").innerHTML = target + " wird angerufen..."	
				}
			}
			else
			{				
				document.getElementById("leitstelle_anruf_ui_status").style.background = "img/person.png"
				document.getElementById("leitstelle_anruf_ui_status").style.backgroundSize = "cover"
				
				document.getElementById("leitstelle_anruf_ui_status").innerHTML = "Kein aktiver Anruf";
				
				document.getElementById("leitstelle_anruf_ui_weiterleiten").disabled = true
				document.getElementById("leitstelle_anruf_ui_halten").disabled = true
				document.getElementById("leitstelle_anruf_ui_auflegen").disabled = true
				
				document.getElementById("leitstelle_anruf_ui_weiterleiten").style.background = "#333"
				document.getElementById("leitstelle_anruf_ui_halten").style.background = "#333"	
				document.getElementById("leitstelle_anruf_ui_auflegen").style.background = "#333"				
			}
		}
		else
		{
			if (bool)
			{
				document.getElementById("phone").style.display = "";

				if (state == "ringing")
				{document.getElementById("phone_ringing").style.display = ""; document.getElementById("phone_status").innerHTML = "wird angerufen..."; }
				else
				{document.getElementById("phone_ringing").style.display = "none"; }	

				document.getElementById("phone_picture").style.background = "url(img/" + image + ".png)";
				document.getElementById("phone_picture").style.backgroundSize = "cover"
				document.getElementById("phone_caller").innerHTML = target;
				
				if (state == "ringing3")
				{document.getElementById("phone_accept").style.display = ""; document.getElementById("phone_status").innerHTML = "ruft an!"; }
				else
				{document.getElementById("phone_accept").style.display = "none"; }			

				document.getElementById("phone_deny").style.display = "";
				
				if (state == "calling")
				{ document.getElementById("phone_status").innerHTML = ""; }
				else if (state == "holding" || state == "hold")
				{ document.getElementById("phone_status").innerHTML = "wird gehalten..."; }
			}
			else
			{
				document.getElementById("phone_deny").style.display = "none";
				document.getElementById("phone_accept").style.display = "none";
				document.getElementById("phone_status").innerHTML = "beendet";
				setTimeout(function(){ $("#phone").fadeOut(); }, 2500);
			}
		}
	}
	
    function status(bool, volume) {
        if (bool === 1) { document.getElementById('statusanzeige').style.background = "green"; $('#statusanzeige').empty().append(StatusText.status1); }
        if (bool === 2) { document.getElementById('statusanzeige').style.background = "green"; $('#statusanzeige').empty().append(StatusText.status2); }
        if (bool === 3) { document.getElementById('statusanzeige').style.background = "green"; $('#statusanzeige').empty().append(StatusText.status3); }
        if (bool === 4) { document.getElementById('statusanzeige').style.background = "green"; $('#statusanzeige').empty().append(StatusText.status4); }
        if (bool === 5) { document.getElementById('statusanzeige').style.background = "green"; $('#statusanzeige').empty().append(StatusText.status5); }
        if (bool === 6) { document.getElementById('statusanzeige').style.background = "green"; $('#statusanzeige').empty().append(StatusText.status6); }
        if (bool === 7) { document.getElementById('statusanzeige').style.background = "green"; $('#statusanzeige').empty().append(StatusText.status7); }
        if (bool === 8) { document.getElementById('statusanzeige').style.background = "green"; $('#statusanzeige').empty().append(StatusText.status8); }
        if (bool === 9) { document.getElementById('statusanzeige').style.background = "green"; $('#statusanzeige').empty().append(StatusText.status9); }
        if (bool === 0) { document.getElementById('statusanzeige').style.background = "green"; $('#statusanzeige').empty().append(StatusText.status0); }
        if (bool === "N") { document.getElementById('statusanzeige').style.background = "green"; $('#statusanzeige').empty().append(StatusText.statusN); }
        if (bool === "#") { document.getElementById('statusanzeige').style.background = "green"; $('#statusanzeige').empty().append(StatusText.statusR); }
    
		if (document.getElementById("sepura_mitteilung").style.display == "block")
		{
			BildschirmschonerStop()
			clearTimeout(StatusSendenTimer); StatusSendenTimer = null;
			clearTimeout(StatusErrorTimer); StatusErrorTimer = null;
			StatusSendenTimer = setTimeout(function(){				
				if (document.getElementById("sepura_mitteilung").innerHTML.includes("Status"))
				{
					document.getElementById("sepura_mitteilung").innerHTML = "Status zugestellt";
				}
				else if (document.getElementById("sepura_mitteilung").innerHTML.includes("Mitteilung"))
				{
					document.getElementById("sepura_mitteilung").innerHTML = "Mitteilung gesendet";
				}
				playAudio("sepura/sepura_status_success", volume)
				
				clearTimeout(StatusSendenTimer); StatusSendenTimer = null;				
				StatusSendenTimer = setTimeout(function(){
					if (document.getElementById("sepura_mitteilung").innerHTML == "Status zugestellt" || document.getElementById("sepura_mitteilung").innerHTML == "Mitteilung gesendet") {
					document.getElementById("sepura_mitteilung").style.display = "none"; BildschirmschonerDeaktivieren()}
					clearTimeout(StatusSendenTimer); StatusSendenTimer = null;
				}, 2000)
			}, 1500)
		}
	}
	
    function lst_status(bool) {			
        if (bool == "?")
		{
			$("#statuslst").empty().append("");
			document.getElementById('statuslst').style.background = "transparent";
		}
		else
		{
			$("#statuslst").empty().append(bool);
			if (bool === "C") {$('#statuslst').empty().append(StatusText.statusC); }
			if (bool === "E") {$('#statuslst').empty().append(StatusText.statusE); }
			if (bool === "F") {$('#statuslst').empty().append(StatusText.statusF); }
			if (bool === "H") {$('#statuslst').empty().append(StatusText.statusH); }
			if (bool === "J") {$('#statuslst').empty().append(StatusText.statusJ); }
			if (bool === "L") {$('#statuslst').empty().append(StatusText.statusL); }
			if (bool === "c") {$('#statuslst').empty().append(StatusText.statusc); }
			document.getElementById('statuslst').style.background = "red";
		}		
    }
	
	document.onkeyup = function (data) {
        if (data.which == 27) {
			if (!document.getElementById("emergencycall_stop"))
			{
				if (SettingsControlCenterIcons == true)
				{
					SettingsControlCenterIcons = false;
					$("#admin_neuer_notruf").hide();
					$("#admin_neue_chat_nachricht").hide();
					$("#admin_neuer_anruf").hide();
				}
				
				document.getElementById("leitstelle_icon_tooltip").style.display = "none";
				document.getElementById("notizblock").style.display = "none";
				
				$.post('https://emergencydispatch/focusfalse', JSON.stringify({}));
			}
			return
        }
    };
	
	document.onmouseup = function (data)
	{
		var acElem = document.activeElement;
			
		if (acElem && (acElem.tagName.toLowerCase() == "input" || acElem.tagName.toLowerCase() == "select" || acElem.tagName.toLowerCase() == "textarea"))
		{
			$.post('https://emergencydispatch/textfield_on', JSON.stringify({}));
		}
		else
		{
			$.post('https://emergencydispatch/textfield_off', JSON.stringify({}));
		}
    };
	
	statusgeber(false)
	$("#tablet_main").hide();
	$("#leitstelle").hide();
	$("#leitstelle_main").hide();
	$("#neuer_notruf").hide();
	$("#neuer_anruf").hide();
	$("#anruf_ui").hide();
	$("#admin_neuer_anruf").hide();
	$("#admin_neue_chat_nachricht").hide();
	$("#admin_neuer_notruf").hide();
	$("#neue_chat_nachricht").hide();
	$("#dme").hide();
	$("#dme_text_avaible").hide();
	$("#leitstelle_funk").hide();

    window.addEventListener('load', function(event) {				
		document.getElementById("ctl_chat_message").addEventListener("keydown", function(event)
		{
			if (event.key == "Enter")
			{
				if (event.shiftKey == false)
				{
					event.preventDefault();
					let chatmessage = document.querySelector("#ctl_chat_message").value;
					if(chatmessage != "")
					{
						$.post("https://emergencydispatch/leitstelle_chat_nachricht", JSON.stringify({
						  message: chatmessage
						}));
						document.querySelector("#ctl_chat_message").value = ""
					}
				}
			}
		});

		var dropdown = document.getElementsByClassName("einsatzliste-btn2");

		for (var i = 0; i < dropdown.length; i++) {
			dropdown[i].addEventListener("click", function() {
				this.classList.toggle("active");
				var dropdownContent = this.nextElementSibling;	
				var displaynew = "none";
				if (dropdownContent.style.display === "none") {
				  dropdownContent.style.display = "";
				  displaynew = "block";
				} else {
				  dropdownContent.style.display = "none";
				  displaynew = "none";
				}
				
				if (displaynew == "block")
				{
					$("#" + this.id + "_icon").removeClass("fa fa-caret-left");
					$("#" + this.id + "_icon").addClass("fa fa-caret-down");
				}
				else
				{
					$("#" + this.id + "_icon").removeClass("fa fa-caret-down");
					$("#" + this.id + "_icon").addClass("fa fa-caret-left");
				}
			});
		}
	})
	
    window.addEventListener('message', function(event) {
        var item = event.data;
		
		if (item.type == "ctl_einzelruf_lst")
		{
			$.post("https://emergencydispatch/ctl_einzelruf_lst", JSON.stringify({
				job: item.job
			}));
		}
		if (item.type == "leitstelle_ctl_pos")
		{
			var insertText = '';
			
			for (var i = 0; i < item.list.length; i++)
			{
				insertText += '<option value="' + item.list[i] + '">' + item.list[i] + '</option>';
			}
			
			document.getElementById("leitstelle_dispatcher_pos").innerHTML = insertText;
		}
		
		if (item.type == "send_poi_list")
		{
			POIList = item.list
		}
		
		if (item.type === "lst_veh_pause")
		{
			if (document.getElementById("has_pause_" + item.veh))
			{ 
				if (item.in_pause == true)
				{ document.getElementById("has_pause_" + item.veh).style.visibility = "visible" }
				else
				{ document.getElementById("has_pause_" + item.veh).style.visibility = "hidden" }
			}
			
			if (item.zeige == true && item.veh == Status_aendern_Fahrzeug && document.getElementById("Status_Aendern"))
			{
				$.post("https://emergencydispatch/status_aendern_laden", JSON.stringify({
					vehicle: Status_aendern_Fahrzeug
				}));
			}
		}
		
		if (item.type === "lst_veh_department")
		{
			if (item.zeige == true && item.veh == Status_aendern_Fahrzeug && document.getElementById("Status_Aendern"))
			{
				$.post("https://emergencydispatch/status_aendern_laden", JSON.stringify({
					vehicle: Status_aendern_Fahrzeug
				}));
			}
		}
		
		if (item.type === "lst_veh_notizen")
		{			
			if (item.zeige == true && item.veh == Status_aendern_Fahrzeug && document.getElementById("Status_Aendern"))
			{
				$.post("https://emergencydispatch/status_aendern_laden", JSON.stringify({
					vehicle: Status_aendern_Fahrzeug
				}));
			}
		}
		
		if (item.type === "gefwarn_new")
		{
			var bg = item.config[item.warntype].color
			var icon = item.config[item.warntype].img
			var announcetype = item.config[item.warntype].text
				
            var InsertText = '<div id="announce_' + AnnounceID + '" data-wait=15 data-opacity=10 style="margin-top:30px;border-left:8px solid ' + bg + ';width:450px;padding:5px 5px;background:#111;border-radius:5px">';
            InsertText += '<div style="padding-bottom:5px;width:90%;border-bottom: 2px solid #555;height:50px;margin-left:2.5%;text-align:center;font-size:20px;font-family:Arial;color:white">';
            InsertText += '<div style="margin-right:20px;float:left;width:50px;height:50px;background: url(img/gefwarn/' + icon + ');background-size:cover;cursor:pointer"></div>';
            InsertText += '<div style="text-align:left;float:left;height:50px;font-size:20px;">' + announcetype;
				if (item.custom == "dispatch" && (item.postal != "" || item.obj != ""))
				{
					InsertText += "<br />"
					if (item.obj != "")
					{
						InsertText += item.obj
						if (item.postal != "")
						{ InsertText += " (PLZ " + item.postal + ")" }
					}
					else if (item.postal != "")
					{ InsertText += "PLZ " + item.postal }
				}
				InsertText += '</div>';
            InsertText += '</div>';
            InsertText += '<div style="text-align:left;margin-top:10px;margin-bottom:10px;width:90%;margin-left:2.5%;font-size:20px;font-family:Arial;color:white">';
            InsertText += nl2br(item.warntext);
            InsertText += '</div>';
            InsertText += '<div style="width:90%;border-top: 2px solid #555;height:22px;padding-top:10px;padding-bottom:10px;margin-left:2.5%;text-align:center;font-size:14px;font-family:Arial;color:white">';
            InsertText += 'Herausgeber: ' + item.author + " [" + item.datetime + "]";
            InsertText += '</div>';
            InsertText += '</div>';

            document.getElementById("announcements").innerHTML = document.getElementById("announcements").innerHTML + InsertText

            AnnounceID += 1

            if (TimerTimer == null) {
                TimerTimer = setInterval(TimerAnnounce, 1000);
                HideTimer = setInterval(HideAnnounce, 100);
            }		
		}
		
		if (item.type === "gefwarn_laden")
		{
			item.list.reverse();				
			item.list.sort(dynamicSort("number"))							
			item.list.sort(dynamicSort("custom"))			
			var InsertText = '<div style="height: 44px; width: 100%;text-align:right;"><button id="gefwarn_back" style="cursor:pointer;height:44px; width: 44px; background: url(img/back.png); background-size:cover;"></button></div>';
		
						
			for (var i = item.list.length - 1; i > -1; i--)
			{
				var bg = item.config[item.list[i].warntype].color
				var icon = item.config[item.list[i].warntype].img
				var announcetype = item.config[item.list[i].warntype].text
								
				InsertText += '<div style="width:90%;float:left;padding:5px;background:#111;border-radius:5px;margin-left:3%;margin-top:10px;margin-bottom:20px;color:white;border-left:8px solid ' + bg + '">';
					InsertText += '<div style="padding-bottom:5px;width:90%;border-bottom: 2px solid #555;height:50px;margin-left:2.5%;text-align:center;font-size:26px;font-family:Arial;color:white">';
						InsertText += '<div style="margin-right:20px;float:left;width:50px;height:50px;background: url(img/gefwarn/' + icon + ');background-size:cover;cursor:pointer"></div>';
						InsertText += '<div style="text-align:left;float:left;height:50px;font-size:18px;">' + announcetype;
							if (item.list[i].custom == "dispatch" && (item.list[i].postal != "" || item.list[i].obj != ""))
							{
								InsertText += "<br />"
								if (item.list[i].obj != "")
								{
									InsertText += item.list[i].obj
									if (item.list[i].postal != "")
									{ InsertText += " (PLZ " + item.list[i].postal + ")" }
								}
								else if (item.list[i].postal != "")
								{ InsertText += "PLZ " + item.list[i].postal }
							}
						InsertText += '</div>';
						
					InsertText += '</div>';
					InsertText += '<div style="text-align:left;margin-top:10px;margin-bottom:10px;width:90%;margin-left:2.5%;font-size:14px;font-family:Arial;color:white">';
						InsertText += nl2br(item.list[i].warntext);
					InsertText += '</div>';
					InsertText += '<div style="width:90%;border-top: 2px solid #555;height:22px;padding-top:10px;padding-bottom:10px;margin-left:2.5%;font-size:14px;font-family:Arial;color:white">';
						InsertText += 'Herausgeber: ' + item.list[i].author + " [" + item.list[i].datetime + "]";
					InsertText += '</div>';
				InsertText += '</div>';
			}				
			
			document.getElementById("tablet_gefwarn_menu").innerHTML = InsertText;
			
			$("#gefwarn_back").click(function (e) {
				e.preventDefault(); // Prevent form from submitting
				$("#vehicle_form").hide();
				$("#control_form").hide();
				$("#settings_form").hide();
				$("#vehicle_einsatz_details").hide();
				$("#tablet_form").show();
				$("#tablet_main").show();
				$("#emergencycall_form").hide();
				$("#tablet_gefwarn_menu").hide();
				$("#ivena_monitor_form").hide();
				$("#ivena_anmeldung_form").hide();
				return
			})	
		}
		
		if (item.type === "durchsage")
		{
			Durchsage(item.language, item.voice, item.durchsagetext, item.volume);
		}
		
		if (item.type === "wachdurchsagen_laden")
		{
			for (var i = 0; i < item.list.length; i ++)
			{
				var insertText = '<div style="cursor:pointer;border: 1px solid white;padding:5px 5px;margin-bottom:10px;width:45%;text-align:left;margin-left:2%;float:left;font-size:16px;" id="wachdurchsage_ansagen_' + i + '">' + item.list[i].announcement + '<br /><br /><div style="font-size:12px;width:98%;text-align:right">' + item.list[i].department + '</div></div>';
				
				$("#alarmierung_fenster_wachdurchsage").append(insertText);
				
				$("#wachdurchsage_ansagen_" + i).click(function (e) {		
					e.preventDefault(); // Prevent form from submitting

					$.post("https://emergencydispatch/wachdurchsage_ansagen", JSON.stringify({
						id: e.target.id.replace("wachdurchsage_ansagen_", "")
					}));

					document.getElementById(e.target.id).style.display = "none";
						
					return
				})
			}
		}
		
		if (item.type === "vpc_zoom_in")
		{
			$.get('https://api.ucp.li/' + item.apikey + '/zoom/' + item.identifier + '/{"lat": ' + item.y + ', "lng":' + item.x + '}', function(data, status)
			{
				
			});
		}
		
		if (item.type === "vpc_send_position")
		{
			var body = JSON.stringify({
				func: "setVehicle",
				key: item.vpc,
				cid: item.cid,
				array: {
					callsign: item.veh,
					status: item.status,
					driver: 0,
					lng: item.y,
					lat: item.x,
					color: StatusFarbe["status" + item.status].background,
					fontcolor: StatusFarbe["status" + item.status].forecolor}
			})
			VPCSendPosition(body).then((data) => {
				
			});
		}
		
		if (item.type === "api_send")
		{
			var xhttp = new XMLHttpRequest();
			xhttp.open("POST", "https://api.emergencydispatch.de");
			xhttp.setRequestHeader("Content-Type", "application/json");
			xhttp.send(item.data)
		}
		
		if (item.type === "vpc_send_status")
		{
			var body = JSON.stringify({
				func: "setVehicle",
				key: item.vpc,
				cid: item.cid,
				array: {
					callsign: item.veh,
					status: item.status,
					driver: 0,
					color: StatusFarbe["status" + item.status].background,
					fontcolor: StatusFarbe["status" + item.status].forecolor}
			})
			VPCSendPosition(body).then((data) => {
				
			});
		}
		
		if (item.type == "ivena_monitor_big")
		{
			if (item.bool == false)
			{ $('#ivena_monitor_big').hide(); return; }
				
			Remove_All_Monitor()
		
			$("#ivena_monitor_big").fadeIn();
			
			document.getElementById("ivena_monitor_big_hospital").innerHTML = item.hospital;
			
			var today = new Date();
			var h = today.getHours();
			var m = today.getMinutes();
			var actual = h * 60 + m;
				
			item.list = item.list.reverse();
			var table = document.getElementById("ivena_monitor_big_table");		
			for (var i = 0; i < item.list.length; i++)
			{				
				var eintreff = item.list[i].eintreffzeit.split(":");
				var eintreffzeit = parseInt(eintreff[0]) * 60 + parseInt(eintreff[1]) + 3
															
				if (item.list[i].hospital == item.hospital)
				{
					var sk_image = item.list[i].sk + ".gif";
					if (actual >= eintreffzeit)
					{ sk_image = "aus.png"; }
						
					var row = table.insertRow();					
					var cell_sk = row.insertCell(0);
					var cell_zeiten = row.insertCell(1);
					var cell_anlass = row.insertCell(2);
					var cell_patient = row.insertCell(3);
					var cell_schockraum = row.insertCell(4);
					var cell_reanimation = row.insertCell(5);
					var cell_arzt = row.insertCell(6);
					var cell_diagnose = row.insertCell(7);
					var cell_transport = row.insertCell(8);
					var cell_freitext = row.insertCell(9);
					
					var pzc_diagnose = ""
					
					for (var a = 0; a < PZCList.length; a++)
					{
						if (PZCList[a].pzc == item.list[i].pzc)
						{ pzc_diagnose = PZCList[a].diagnose; break; }
					}
					
					cell_sk.innerHTML = '<img src="img/hospital/' + sk_image + '" />'
					cell_zeiten.innerHTML = item.list[i].alarmzeit + "<br />" + item.list[i].eintreffzeit
					cell_anlass.innerHTML = item.list[i].anlass
					cell_patient.innerHTML = item.list[i].geschlecht + " " + item.list[i].alter
					cell_diagnose.innerHTML = item.list[i].fachrichtung + "<br />" + item.list[i].pzc + " - " + pzc_diagnose
					cell_transport.innerHTML = item.list[i].vehicle + "<br />" + item.list[i].einsatznummer
					cell_freitext.innerHTML = item.list[i].freitext
					cell_arzt.innerHTML = item.list[i].arzt + "<br />" + item.list[i].infekt
					
					if (item.list[i].sk == "1")
					{
						cell_schockraum.innerHTML = item.list[i].schockraum + "<br />" + item.list[i].herzkatheter
						cell_reanimation.innerHTML = item.list[i].reanimiert + "<br />" + item.list[i].beatmet
					}
					
					row.style.background = "#22323F";
					row.style.borderBottom = "1px solid white";
				}
			}
		}
		
		if (item.type == "hospital_monitor_overview")
		{
			if (item.bool == false)
			{ $('#ivena_monitor_overview_div').hide(); return; clearInterval(HospitalMonitorTimer) }
		
			HospitalMonitorTimer = setInterval(Hospital_Monitor_SK, 30000)
		
			$('#ivena_monitor_overview_div').show(); 
			document.getElementById("ivena_monitor_overview_kh").innerHTML = item.hospital + ' <i class="fa-solid fa-list" style="padding:3px 3px;background:#333;border-radius:5px"></i>';	
			document.getElementById("ivena_monitor_overview_tabelle").innerHTML = "";	
			
			var insertText = ''
				
			var today = new Date();
			var h = today.getHours();
			var m = today.getMinutes();
			var actual = h * 60 + m;
				
			item.list = item.list.reverse();		
			for (var i = 0; i < item.list.length; i++)
			{				
				var eintreff = item.list[i].eintreffzeit.split(":");
				var eintreffzeit = parseInt(eintreff[0]) * 60 + parseInt(eintreff[1]) + 3
				var hide_zeit = parseInt(eintreff[0]) * 60 + parseInt(eintreff[1]) + 10
															
				if (item.list[i].hospital == item.hospital && actual <= hide_zeit)
				{
					var sk_image = item.list[i].sk + ".gif";
					if (actual >= eintreffzeit)
					{ sk_image = "aus.png"; }
											
					insertText += '<tr>'
						insertText += '<td style="padding:7px 7px;border-radius:5px;background:#333"><img src="img/hospital/' + sk_image + '" /></td>';
						insertText += '<td style="padding:7px 7px;border-radius:5px;background:#333">' +  item.list[i].alarmzeit + '</td>';
						insertText += '<td style="padding:7px 7px;border-radius:5px;background:#333">' +  item.list[i].eintreffzeit + '</td>';
						insertText += '<td style="padding:7px 7px;border-radius:5px;background:#333">' +  item.list[i].fachrichtung + '</td>';
					insertText += '</tr>'
				}
			}
			
			document.getElementById("ivena_monitor_overview_tabelle").innerHTML = insertText
		}
		
		if (item.type == "ivena_monitor_laden")
		{
			$('#tablet_form').fadeOut();
			$('#ivena_monitor_form').fadeIn();
			
			document.getElementById("ivena_monitor_form_personal").innerHTML = "";			
			var table = document.getElementById("ivena_monitor_form_personal");				
			item.personal.sort(dynamicSort("hospital"))			
			for (var i = 0; i < item.personal.length; i++)
			{
				var row = table.insertRow();
				var cell_hospital = row.insertCell(0);
				var cell_personal = row.insertCell(1);
				
				cell_hospital.innerHTML = item.personal[i].hospital;
				cell_personal.innerHTML = item.personal[i].name;
				
				cell_hospital.style = "padding:7px 7px;border-radius:5px;background:#333"
				cell_personal.style = "padding:7px 7px;border-radius:5px;background:#333"
			}
			
			if (item.myhospital == null)
			{
				document.getElementById("ivena_monitor_form_anmeldemaske").style.display = "";
				document.getElementById("ivena_monitor_form_abmeldemaske").style.display = "none";
				document.getElementById("ivena_monitor_form_hospital_liste").innerHTML = "";
				for (var i = 0; i < item.hospital.length; i++)
				{$("#ivena_monitor_form_hospital_liste").append('<option>' + item.hospital[i].hospital + '</option>') }
			}
			else
			{
				document.getElementById("ivena_monitor_form_anmeldemaske").style.display = "none";
				document.getElementById("ivena_monitor_form_abmeldemaske").style.display = "";
				document.getElementById("ivena_monitor_form_hospital").innerHTML = item.myhospital;
			}
		}
		
		if (item.type == "anmeldung_kh_auswahl_laden")
		{
			$('#ivena_anmeldung_form_anmeldung').fadeOut();
			$('#ivena_anmeldung_form_anmeldung2').fadeOut();
			$('#ivena_anmeldung_form_krankenhaus_auswahl').fadeIn();	
			document.getElementById("ivena_anmeldung_form_kliniken").innerHTML = "";
			document.getElementById("ivena_anmeldung_form_kh_status").innerHTML = "";
			var kh_fachbereich = ""
			
			
			for (var i = 0; i < PZCList.length; i++)
			{
				if (PZCList[i].pzc == document.getElementById("ivena_anmeldung_form_diagnose").value)
				{ kh_fachbereich = PZCList[i].fachrichtung; break; }
			}
			
			document.getElementById("ivena_anmeldung_form_krankenhaus_fachbereich").innerHTML = "Fachrichtung: " + kh_fachbereich
				
			item.list.sort(dynamicSort("distance"))
			for (var i = 0; i < item.list.length; i++)
			{
				var avaible_bg = "red"
				
				for (var a = 0; a < item.manned.length; a++)
				{
					if (item.manned[a].hospital == item.list[i].hospital)
					{ avaible_bg = "yellow"; break; }
				}
				
				if (avaible_bg == "yellow")
				{
					for (var key in item.list[i].fachbereiche)
					{
						if (key == kh_fachbereich)
						{
							if (item.list[i].fachbereiche[key] == 1)
							{ avaible_bg = "green" }

							break;
						}
					}
				}
				
				var table = document.getElementById("ivena_anmeldung_form_kliniken");
				var row = table.insertRow();
				var cell_avaible = row.insertCell(0);
				var cell_hospital = row.insertCell(1);
				var cell_distance = row.insertCell(2);
				var cell_time = row.insertCell(3);
				var cell_action = row.insertCell(4);		
				
				var travel_time = 1

				while (item.list[i].zeit > 60)
				{
					item.list[i].zeit -= 60;
					travel_time += 1;
				}

				cell_avaible.innerHTML = '<div style="width:20px;height:20px;background:' + avaible_bg + ';border-radius:50%"></div>'
				cell_hospital.innerHTML = item.list[i].hospital
				cell_distance.innerHTML = (item.list[i].distance / 1000).toFixed(2) + " km"
				cell_time.innerHTML = travel_time + " Minuten"
				
				cell_hospital.style = "padding:7px 7px;border-radius:5px;background:#333"
				cell_distance.style = "padding:7px 7px;border-radius:5px;background:#333"
				cell_time.style = "padding:7px 7px;border-radius:5px;background:#333"
				
				if (avaible_bg != "red")
				{
					cell_action.innerHTML = '<i id="ivena_anmeldung_form_anmeldung_kh_' + i + '" class="fa-solid fa-arrow-right" hospital="' + item.list[i].hospital + '" time="' + travel_time + '" style="padding:5px 5px;background:#333;border-radius:5px;font-size:14px;cursor:pointer"></i>';
				
					$('#ivena_anmeldung_form_anmeldung_kh_' + i).click(function (e) {
						e.preventDefault(); // Prevent form from submitting
						
						$.post("https://emergencydispatch/ivena_anmeldung_senden", JSON.stringify({
							hospital: e.target.getAttribute("hospital"),
							travel: e.target.getAttribute("time"),
							einsatznummer: document.getElementById("ivena_anmeldung_form_einsatznummer").value,
							geschlecht: document.getElementById("ivena_anmeldung_form_geschlecht").value,
							alter: document.getElementById("ivena_anmeldung_form_alter").value,
							pzc: document.getElementById("ivena_anmeldung_form_diagnose").value,
							sk: document.getElementById("ivena_anmeldung_form_dringlichkeit").value,
							anlass: document.getElementById("ivena_anmeldung_form_anlass").value,
							infekt: document.getElementById("ivena_anmeldung_form_infekt").value,
							arzt: document.getElementById("ivena_anmeldung_form_arzt").value,
							freitext: document.getElementById("ivena_anmeldung_form_freitext").value,
							schockraum: document.getElementById("ivena_anmeldung_form_schockraum").value,
							herzkatheter: document.getElementById("ivena_anmeldung_form_herzkatheter").value,
							reanimiert: document.getElementById("ivena_anmeldung_form_reanimiert").value,
							beatmet: document.getElementById("ivena_anmeldung_form_beatmet").value,
						}));
						
						var dropdowns = document.getElementsByClassName("fa-solid fa-arrow-right");
						for (var i = 0; i < dropdowns.length; i++)
						{
							if (dropdowns[i].id.includes("ivena_anmeldung_form_anmeldung_kh_"))
							{ dropdowns[i].style.visibility = "hidden"; }
						}
						
						document.getElementById("ivena_anmeldung_form_kh_status").innerHTML = "Anmeldung wird ausgeführt. Bitte warten...";
						return
					})	
				}
			}
		}
		
		if (item.type === "ivena_angemeldet")
		{ document.getElementById("ivena_anmeldung_form_kh_status").innerHTML = "Anmeldung erfolgreich ausgeführt!"; }
		
		if (item.type === "admin_departments_form_standort")
		{
			document.getElementById("admin_departments_form_coords_x").value = parseFloat(item.x).toFixed(2);
			document.getElementById("admin_departments_form_coords_y").value = parseFloat(item.y).toFixed(2);
			document.getElementById("admin_departments_form_coords_z").value = parseFloat(item.z).toFixed(2);
		}
		
		if (item.type === "admin_hospital_form_standort")
		{
			document.getElementById("admin_hospital_form_coords_x").value = parseFloat(item.x).toFixed(2);
			document.getElementById("admin_hospital_form_coords_y").value = parseFloat(item.y).toFixed(2);
			document.getElementById("admin_hospital_form_coords_z").value = parseFloat(item.z).toFixed(2);
		}
				
		if (item.type == "tablet_einsatz_delete")
		{
			document.getElementById("tablet_einsatz_details_" + item.number).remove();
			$("#vehicle_form").hide();
            $("#control_form").hide();
            $("#settings_form").hide();
            $("#vehicle_einsatz_details").hide();
            $("#tablet_form").show();
            $("#tablet_main").show();
            $("#emergencycall_form").hide();
			$("#tablet_gefwarn_menu").hide();			
            $("#ivena_monitor_form").hide();
            $("#ivena_anmeldung_form").hide();
		}			
		if (item.type == "tablet_einsatz_details")
		{
			if (item.dispatch != null)
			{
				document.getElementById("einsatz_details_stichwort").innerHTML = item.dispatch.dispatch_code;
				document.getElementById("einsatz_details_meldung").innerHTML = '<img src="img/einsatz_details_lupe.png" height="24px" /> ' + item.dispatch.dispatch_issue;
				
				if (item.dispatch.bluelight == "yes")
				{
					document.getElementById("einsatz_details_ueberschrift").innerHTML = '<img src="img/einsatz_details_blaulicht.gif" height="20px" /> ' + "ALARM   " + item.dispatch.date + " " + item.dispatch.timealarm + " / " + item.dispatch.number;
				}
				else
				{
					document.getElementById("einsatz_details_ueberschrift").innerHTML = "ALARM   " + item.dispatch.date + " " + item.dispatch.timealarm + " / " + item.dispatch.number;
				}
				
				if (item.dispatch.dispatch_local != null && item.dispatch.dispatch_local != "")
				{
					document.getElementById("einsatz_details_ort").innerHTML = '<img src="img/einsatz_details_glocke.png" height="24px" />   PLZ ' + item.dispatch.postal + ', ' + item.dispatch.dispatch_local;
				}
				else
				{
					document.getElementById("einsatz_details_ort").innerHTML = '<img src="img/einsatz_details_glocke.png" height="24px" />   PLZ ' + item.dispatch.postal;
				}
				
				if (item.dispatch.finish_place != null && item.dispatch.finish_place != "")
				{
					document.getElementById("einsatz_details_ort").innerHTML = document.getElementById("einsatz_details_ort").innerHTML + '<br /><br />@' + item.dispatch.finish_place;
				}
			}
			if (item.lagen.length > 0)
			{
				item.lagen.reverse()
				var insertText = '';
				
				for (var i = 0; i < item.lagen.length; i ++)
				{
					insertText += '<div style="float:left;padding: 7px 7px; width: 291px;margin-left:5px;border-radius:5px;border: 1px solid white;margin-bottom:10px;">';
						insertText += '<div style="color:white;font-size:14px; float:left;text-align:left;width:100%;margin-bottom:5px;">' + nl2br(item.lagen[i].text) + '</div>';
						insertText += '<div style="color:white;font-size:10px; float:left;text-align:left;width:49%">' + item.lagen[i].sender + '</div>';
						insertText += '<div style="color:white;font-size:10px; float:right;text-align:right;width:49%">' + item.lagen[i].date + ' ' + item.lagen[i].time + ' Uhr</div>';
					insertText += '</div>';
				}

				document.getElementById("einsatz_details_lagemeldungen").innerHTML = insertText;
				//einsatz_details_lagemeldungen  315
			}
			if (item.vehicles.length > 0)
			{
				for (var i = 0; i < item.vehicles.length; i ++)
				{
					if (!document.getElementById("einsatz_fahrzeug_" + item.vehicles[i].veh))
					{
						var insertText = '<div id="einsatz_fahrzeug_' + item.vehicles[i].veh + '" style="float:left;width:313px;margin-bottom:10px;border-bottom:1px solid #444;color:white;font-size:16px;">';
							insertText += '<div style="float:left;padding-top:8px;color:white;font-size:16px;">' + item.vehicles[i].value + '</div>';
							insertText += '<div id="einsatz_fahrzeug_status_' + item.vehicles[i].veh + '" style="float:right;width:14px;height:14px;padding:8px 8px;background:orangered;color:white;font-size:16px;text-align:center">' + item.vehicles[i].status + '</div>';
						insertText += '</div>';
						
						$("#einsatz_details_fahrzeuge").append(insertText);
						
						if(item.vehicles[i].status == 1) { document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.color = StatusFarbe.status1.forecolor; document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.background = StatusFarbe.status1.background; }
						else if (item.vehicles[i].status == 2) { document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.color = StatusFarbe.status2.forecolor; document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.background = StatusFarbe.status2.background; }
						else if (item.vehicles[i].status == 3) { document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.color = StatusFarbe.status3.forecolor; document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.background = StatusFarbe.status3.background; }
						else if (item.vehicles[i].status == 4) { document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.color = StatusFarbe.status4.forecolor; document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.background = StatusFarbe.status4.background; }
						else if (item.vehicles[i].status == 5) { document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.color = StatusFarbe.status5.forecolor; document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.background = StatusFarbe.status5.background; }
						else if (item.vehicles[i].status == 6) { document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.color = StatusFarbe.status6.forecolor; document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.background = StatusFarbe.status6.background; }
						else if (item.vehicles[i].status == 7) { document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.color = StatusFarbe.status7.forecolor; document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.background = StatusFarbe.status7.background; }
						else if (item.vehicles[i].status == 8) { document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.color = StatusFarbe.status8.forecolor; document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.background = StatusFarbe.status8.background; }
						else if (item.vehicles[i].status == 9) { document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.color = StatusFarbe.status9.forecolor; document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.background = StatusFarbe.status9.background; }
						else if (item.vehicles[i].status == 0) { document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.color = StatusFarbe.status0.forecolor; document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.background = StatusFarbe.status0.background; }
						else if (item.vehicles[i].status == "N") { document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.color = StatusFarbe.statusN.forecolor; document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.background = StatusFarbe.statusN.background; }
						else if (item.vehicles[i].status == "#") { document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.color = StatusFarbe.statusR.forecolor; document.getElementById("einsatz_fahrzeug_status_" + item.vehicles[i].veh).style.background = StatusFarbe.statusR.background; }
	
					}
				}
			}
		}
						
		if (item.type == "sepura_new_sds")
		{	
			document.getElementById("sepura_sds_list").style.display = "none";
			document.getElementById("sepura_sds_list_text").style.display = "none";
			document.getElementById("sepura_sds").style.display = "block";
			document.getElementById("sepura_sds_bestaetigen").style.display = "block";
			document.getElementById("funkkanal_tmo_dmo").style.display = "none";
			
			document.getElementById("sepura_sds").innerHTML = item.sds;
			playAudio("sepura/Sepura_SDS", item.volume)
			SDSOffen = true;
			BildschirmschonerStop()
		}
		
		if (item.type == "sds_list")
		{	
			SDSListe = true;
			var sds = item.list.reverse();
			
			document.getElementById("sepura_sds_list").innerHTML = "";
			document.getElementById("sepura_sds_list").style.display = "block";
			
			for (var i = 0; i < sds.length; i++)
			{	
				var insertText = '<div id="sepura_sds_list_' + i + '" style="overflow: hidden;border-bottom: 1px solid black;cursor:pointer;width:155px;padding-top:2px;padding-bottom:2px;height:30px;padding-left:2px;margin-bottom:2px;font-size:14px;color:black">' + sds[i] + '</div>';
				
				$("#sepura_sds_list").append(insertText);
				
				$("#sepura_sds_list_" + i).click(function (e) {
					e.preventDefault(); // Prevent form from submitting
					
					document.getElementById("sepura_sds_list").style.display = "none";
					document.getElementById("sepura_sds_list_text").style.display = "none";
					document.getElementById("sepura_sds").style.display = "block";
					document.getElementById("sepura_sds_bestaetigen").style.display = "block";
					document.getElementById("funkkanal_tmo_dmo").style.display = "none";
					
					document.getElementById("sepura_sds").innerHTML = document.getElementById(e.target.id).innerHTML;
					SDSOffen = true;
					BildschirmschonerStop()
					
					return
				})
			}
		}
		if (item.type == "sepura_update")
		{
			if (item.sepura == "HBC3")
			{
				document.getElementById("statusgeber").style.width="235px"; document.getElementById("statusgeber").style.height="712px";
				document.getElementById("console").src = "img/sepura/sepura_hbc3.png";
				
				document.getElementById("status1").style.width="45px"; document.getElementById("status1").style.top="389px";
				document.getElementById("status1").style.height="23px"; document.getElementById("status1").style.left="39px";
				
				document.getElementById("status2").style.width="45px"; document.getElementById("status2").style.top="390px";
				document.getElementById("status2").style.height="23px"; document.getElementById("status2").style.left="94px";
				
				document.getElementById("status3").style.width="45px"; document.getElementById("status3").style.top="389px";
				document.getElementById("status3").style.height="23px"; document.getElementById("status3").style.left="149px";
				
				document.getElementById("status4").style.width="45px"; document.getElementById("status4").style.top="423px";
				document.getElementById("status4").style.height="23px"; document.getElementById("status4").style.left="39px";
				
				document.getElementById("status5").style.width="45px"; document.getElementById("status5").style.top="424px";
				document.getElementById("status5").style.height="23px"; document.getElementById("status5").style.left="94px";
				
				document.getElementById("status6").style.width="45px"; document.getElementById("status6").style.top="423px";
				document.getElementById("status6").style.height="23px"; document.getElementById("status6").style.left="149px";
				
				document.getElementById("status7").style.width="45px"; document.getElementById("status7").style.top="458px";
				document.getElementById("status7").style.height="23px"; document.getElementById("status7").style.left="39px";
				
				document.getElementById("status8").style.width="45px"; document.getElementById("status8").style.top="459px";
				document.getElementById("status8").style.height="23px"; document.getElementById("status8").style.left="94px";
				
				document.getElementById("status9").style.width="45px"; document.getElementById("status9").style.top="458px";
				document.getElementById("status9").style.height="23px"; document.getElementById("status9").style.left="149px";
				
				document.getElementById("status0").style.width="45px"; document.getElementById("status0").style.top="493px";
				document.getElementById("status0").style.height="23px"; document.getElementById("status0").style.left="94px";
				
				document.getElementById("statusn").style.width="55px"; document.getElementById("statusn").style.top="280px";
				document.getElementById("statusn").style.height="20px"; document.getElementById("statusn").style.left="89px";
				document.getElementById("statusn").style.borderRadius = "0%";
				
				document.getElementById("btn_einsatzort").style.width="45px"; document.getElementById("btn_einsatzort").style.top="492px";
				document.getElementById("btn_einsatzort").style.height="23px"; document.getElementById("btn_einsatzort").style.left="39px";
				
				document.getElementById("statuseinzel").style.width="45px"; document.getElementById("statuseinzel").style.top="492px";
				document.getElementById("statuseinzel").style.height="23px"; document.getElementById("statuseinzel").style.left="149px";
								
				document.getElementById("funk_offen").style.width="10px"; document.getElementById("funk_offen").style.top="14px";
				document.getElementById("funk_offen").style.height="19px"; document.getElementById("funk_offen").style.left="45px";
				document.getElementById("funk_offen").style.borderRadius = "2px 4px 6px 1px";
				
				document.getElementById("funk_aktiv").style.width="10px"; document.getElementById("funk_aktiv").style.top="12px";
				document.getElementById("funk_aktiv").style.height="19px"; document.getElementById("funk_aktiv").style.left="57px";
				document.getElementById("funk_aktiv").style.borderRadius = "2px 4px 6px 1px";
				
				document.getElementById("sepura_background").style.top="119px"; document.getElementById("sepura_background").style.left="32px";
				
				document.getElementById("statuslst").style.top="120px"; document.getElementById("statuslst").style.left="33px";
				document.getElementById("statusanzeige").style.top="203px"; document.getElementById("statusanzeige").style.left="34px";
				document.getElementById("sepura_group_img").style.top="139px"; document.getElementById("sepura_group_img").style.left="41px";
				document.getElementById("funkkanal_name").style.top="136px"; document.getElementById("funkkanal_name").style.left="61px";
				document.getElementById("funkkanal_nummer").style.top="157px"; document.getElementById("funkkanal_nummer").style.left="164px";
				document.getElementById("sepura_folder_img").style.top="155px"; document.getElementById("sepura_folder_img").style.left="41px";
				document.getElementById("funkkanal_ordner").style.top="154px"; document.getElementById("funkkanal_ordner").style.left="61px";
												
				document.getElementById("funkkanal_tmo_dmo").style.top="228px"; document.getElementById("funkkanal_tmo_dmo").style.left="139px";
				document.getElementById("sepura_lock").style.top="138px"; document.getElementById("sepura_lock").style.left="182px";
				document.getElementById("einzelruf_state").style.top="135px"; document.getElementById("einzelruf_state").style.left="34px";
				document.getElementById("funkkanal_gruppenruf").style.top="135px"; document.getElementById("funkkanal_gruppenruf").style.left="34px";
				document.getElementById("sepura_sds").style.top="135px"; document.getElementById("sepura_sds").style.left="34px";
				document.getElementById("sepura_sds_list").style.top="135px"; document.getElementById("sepura_sds_list").style.left="34px";
				document.getElementById("sepura_sds_list_text").style.top="228px"; document.getElementById("sepura_sds_list_text").style.left="32px";
				document.getElementById("sepura_sds_bestaetigen").style.top="228px"; document.getElementById("sepura_sds_bestaetigen").style.left="139px";
				document.getElementById("sepura_mitteilung").style.top="174px"; document.getElementById("sepura_mitteilung").style.left="34px";
				document.getElementById("sepura_bildschirmschoner").style.top="119px"; document.getElementById("sepura_bildschirmschoner").style.left="32px";
				
				document.getElementById("lautstaerke_02").style.top="220px"; document.getElementById("lautstaerke_02").style.left="186px";
				document.getElementById("lautstaerke_04").style.top="214px"; document.getElementById("lautstaerke_04").style.left="186px";
				document.getElementById("lautstaerke_06").style.top="208px"; document.getElementById("lautstaerke_06").style.left="186px";
				document.getElementById("lautstaerke_08").style.top="202px"; document.getElementById("lautstaerke_08").style.left="186px";
				document.getElementById("lautstaerke_10").style.top="196px"; document.getElementById("lautstaerke_10").style.left="186px";
				document.getElementById("lautstaerke_12").style.top="190px"; document.getElementById("lautstaerke_12").style.left="186px";
				document.getElementById("lautstaerke_14").style.top="184px"; document.getElementById("lautstaerke_14").style.left="186px";
				document.getElementById("lautstaerke_16").style.top="178px"; document.getElementById("lautstaerke_16").style.left="186px";
				
				document.getElementById("sepura_sds_button").style.width="43px"; document.getElementById("sepura_sds_button").style.top="282px";
				document.getElementById("sepura_sds_button").style.height="24px"; document.getElementById("sepura_sds_button").style.left="39px";
				
				document.getElementById("funkart_wechseln").style.width="43px"; document.getElementById("funkart_wechseln").style.top="282px";
				document.getElementById("funkart_wechseln").style.height="24px"; document.getElementById("funkart_wechseln").style.left="152px";
				
				document.getElementById("einzelruf_stop").style.width="28px"; document.getElementById("einzelruf_stop").style.top="314px";
				document.getElementById("einzelruf_stop").style.height="61px"; document.getElementById("einzelruf_stop").style.left="167px";
				
				document.getElementById("einzelruf_take").style.width="28px"; document.getElementById("einzelruf_take").style.top="314px";
				document.getElementById("einzelruf_take").style.height="61px"; document.getElementById("einzelruf_take").style.left="39px";
				
				document.getElementById("funkkanal_hoch").style.width="29px"; document.getElementById("funkkanal_hoch").style.top="323px";
				document.getElementById("funkkanal_hoch").style.height="43px"; document.getElementById("funkkanal_hoch").style.left="135px";
				
				document.getElementById("funkkanal_runter").style.width="29px"; document.getElementById("funkkanal_runter").style.top="323px";
				document.getElementById("funkkanal_runter").style.height="43px"; document.getElementById("funkkanal_runter").style.left="69px";
				
				document.getElementById("dme_show_hide").style.width="46px"; document.getElementById("dme_show_hide").style.top="54px";
				document.getElementById("dme_show_hide").style.height="22px"; document.getElementById("dme_show_hide").style.left="149px";
				
				document.getElementById("radio_on_off").style.width="46px"; document.getElementById("radio_on_off").style.top="54px";
				document.getElementById("radio_on_off").style.height="22px"; document.getElementById("radio_on_off").style.left="40px";
			}
			else
			{
				document.getElementById("statusgeber").style.width="535px"; document.getElementById("statusgeber").style.height="166px";
				document.getElementById("console").src = "img/sepura/sepura1.png";
				
				document.getElementById("status1").style.width="27px"; document.getElementById("status1").style.top="26px";
				document.getElementById("status1").style.height="26px"; document.getElementById("status1").style.left="416px";
				
				document.getElementById("status2").style.width="27px"; document.getElementById("status2").style.top="26px";
				document.getElementById("status2").style.height="26px"; document.getElementById("status2").style.left="449px";
				
				document.getElementById("status3").style.width="27px"; document.getElementById("status3").style.top="26px";
				document.getElementById("status3").style.height="26px"; document.getElementById("status3").style.left="482px";
				
				document.getElementById("status4").style.width="27px"; document.getElementById("status4").style.top="57px";
				document.getElementById("status4").style.height="26px"; document.getElementById("status4").style.left="416px";
				
				document.getElementById("status5").style.width="27px"; document.getElementById("status5").style.top="57px";
				document.getElementById("status5").style.height="26px"; document.getElementById("status5").style.left="449px";
				
				document.getElementById("status6").style.width="27px"; document.getElementById("status6").style.top="57px";
				document.getElementById("status6").style.height="26px"; document.getElementById("status6").style.left="482px";
				
				document.getElementById("status7").style.width="27px"; document.getElementById("status7").style.top="89px";
				document.getElementById("status7").style.height="26px"; document.getElementById("status7").style.left="416px";
				
				document.getElementById("status8").style.width="27px"; document.getElementById("status8").style.top="89px";
				document.getElementById("status8").style.height="26px"; document.getElementById("status8").style.left="449px";
				
				document.getElementById("status9").style.width="27px"; document.getElementById("status9").style.top="89px";
				document.getElementById("status9").style.height="26px"; document.getElementById("status9").style.left="482px";
				
				document.getElementById("status0").style.width="27px"; document.getElementById("status0").style.top="120px";
				document.getElementById("status0").style.height="26px"; document.getElementById("status0").style.left="449px";
				
				document.getElementById("statusn").style.width="21px"; document.getElementById("statusn").style.top="82px";
				document.getElementById("statusn").style.height="21px"; document.getElementById("statusn").style.left="92px";
				document.getElementById("statusn").style.borderRadius = "50%";
				
				document.getElementById("statuseinzel").style.width="27px"; document.getElementById("statuseinzel").style.top="120px";
				document.getElementById("statuseinzel").style.height="26px"; document.getElementById("statuseinzel").style.left="482px";
				
				document.getElementById("btn_einsatzort").style.width="27px"; document.getElementById("btn_einsatzort").style.top="120px";
				document.getElementById("btn_einsatzort").style.height="26px"; document.getElementById("btn_einsatzort").style.left="416px";
				
				document.getElementById("funk_offen").style.width="9px"; document.getElementById("funk_offen").style.top="45px";
				document.getElementById("funk_offen").style.height="9px"; document.getElementById("funk_offen").style.left="338px";
				document.getElementById("funk_offen").style.borderRadius = "50%";
				
				document.getElementById("funk_aktiv").style.width="9px"; document.getElementById("funk_aktiv").style.top="114px";
				document.getElementById("funk_aktiv").style.height="9px"; document.getElementById("funk_aktiv").style.left="338px";
				document.getElementById("funk_aktiv").style.borderRadius = "50%";
				
				document.getElementById("sepura_background").style.top="22px"; document.getElementById("sepura_background").style.left="135px";
				document.getElementById("statuslst").style.top="23px"; document.getElementById("statuslst").style.left="136px";
				document.getElementById("statusanzeige").style.top="106px"; document.getElementById("statusanzeige").style.left="136px";
				document.getElementById("sepura_group_img").style.top="41px"; document.getElementById("sepura_group_img").style.left="145px";
				document.getElementById("funkkanal_name").style.top="40px"; document.getElementById("funkkanal_name").style.left="164px";
				document.getElementById("funkkanal_nummer").style.top="60px"; document.getElementById("funkkanal_nummer").style.left="267px";
				document.getElementById("sepura_folder_img").style.top="58px"; document.getElementById("sepura_folder_img").style.left="145px";
				document.getElementById("funkkanal_ordner").style.top="58px"; document.getElementById("funkkanal_ordner").style.left="164px";
				
				document.getElementById("funkkanal_tmo_dmo").style.top="131px"; document.getElementById("funkkanal_tmo_dmo").style.left="242px";
				document.getElementById("sepura_lock").style.top="41px"; document.getElementById("sepura_lock").style.left="285px";
				document.getElementById("einzelruf_state").style.top="38px"; document.getElementById("einzelruf_state").style.left="137px";
				document.getElementById("funkkanal_gruppenruf").style.top="38px"; document.getElementById("funkkanal_gruppenruf").style.left="137px";
				document.getElementById("sepura_sds").style.top="38px"; document.getElementById("sepura_sds").style.left="137px";
				document.getElementById("sepura_sds_list").style.top="38px"; document.getElementById("sepura_sds_list").style.left="137px";
				document.getElementById("sepura_sds_list_text").style.top="131px"; document.getElementById("sepura_sds_list_text").style.left="136px";
				document.getElementById("sepura_sds_bestaetigen").style.top="131px"; document.getElementById("sepura_sds_bestaetigen").style.left="242px";
				document.getElementById("sepura_mitteilung").style.top="77px"; document.getElementById("sepura_mitteilung").style.left="137px";
				document.getElementById("sepura_bildschirmschoner").style.top="22px"; document.getElementById("sepura_bildschirmschoner").style.left="135px";
				
				document.getElementById("lautstaerke_02").style.top="122px"; document.getElementById("lautstaerke_02").style.left="293px";
				document.getElementById("lautstaerke_04").style.top="116px"; document.getElementById("lautstaerke_04").style.left="293px";
				document.getElementById("lautstaerke_06").style.top="110px"; document.getElementById("lautstaerke_06").style.left="293px";
				document.getElementById("lautstaerke_08").style.top="104px"; document.getElementById("lautstaerke_08").style.left="293px";
				document.getElementById("lautstaerke_10").style.top="98px"; document.getElementById("lautstaerke_10").style.left="293px";
				document.getElementById("lautstaerke_12").style.top="92px"; document.getElementById("lautstaerke_12").style.left="293px";
				document.getElementById("lautstaerke_14").style.top="86px"; document.getElementById("lautstaerke_14").style.left="293px";
				document.getElementById("lautstaerke_16").style.top="80px"; document.getElementById("lautstaerke_16").style.left="293px";
				
				document.getElementById("funkart_wechseln").style.width="25px"; document.getElementById("funkart_wechseln").style.top="133px";
				document.getElementById("funkart_wechseln").style.height="22px"; document.getElementById("funkart_wechseln").style.left="341px";
				
				document.getElementById("sepura_sds_button").style.width="25px"; document.getElementById("sepura_sds_button").style.top="133px";
				document.getElementById("sepura_sds_button").style.height="22px"; document.getElementById("sepura_sds_button").style.left="84px";
				
				document.getElementById("einzelruf_stop").style.width="32px"; document.getElementById("einzelruf_stop").style.top="129px";
				document.getElementById("einzelruf_stop").style.height="28px"; document.getElementById("einzelruf_stop").style.left="375px";
				
				document.getElementById("einzelruf_take").style.width="32px"; document.getElementById("einzelruf_take").style.top="13px";
				document.getElementById("einzelruf_take").style.height="28px"; document.getElementById("einzelruf_take").style.left="374px";
				
				document.getElementById("funkkanal_hoch").style.width="26px"; document.getElementById("funkkanal_hoch").style.top="67px";
				document.getElementById("funkkanal_hoch").style.height="33px"; document.getElementById("funkkanal_hoch").style.left="381px";
				
				document.getElementById("funkkanal_runter").style.width="26px"; document.getElementById("funkkanal_runter").style.top="67px";
				document.getElementById("funkkanal_runter").style.height="33px"; document.getElementById("funkkanal_runter").style.left="338px";
				
				document.getElementById("dme_show_hide").style.width="23px"; document.getElementById("dme_show_hide").style.top="14px";
				document.getElementById("dme_show_hide").style.height="21px"; document.getElementById("dme_show_hide").style.left="341px";
				
				document.getElementById("radio_on_off").style.width="54px"; document.getElementById("radio_on_off").style.top="10px";
				document.getElementById("radio_on_off").style.height="54px"; document.getElementById("radio_on_off").style.left="58px";
			}
		}
		if (item.type == "zoom_update")
		{
			document.getElementById("statusgeber").style.zoom = item.zoom
			document.getElementById("melder").style.zoom = item.zoom
			document.getElementById("dme").style.zoom = item.zoom
			document.getElementById("leitstelle").style.zoom = item.zoom
			document.getElementById("leitstelle_main").style.zoom = item.zoom
			document.getElementById("administration").style.zoom = item.zoom
			document.getElementById("ivena_monitor_overview_div").style.zoom = item.zoom
		}
		if (item.type == "plz_check")
		{
			document.getElementById("dispatch_postal_dispatches").style.display = "none";
			
			if (item.found == false)
			{
				document.getElementById("dispatch_postal_code_found").setAttribute("found", "false") 
				document.getElementById("dispatch_postal_code_found").className = "fa-solid fa-x"
				document.getElementById("dispatch_postal_code_found").style.color = "indianred"
			}			
			else
			{
				document.getElementById("dispatch_postal_code_found").setAttribute("found", "true") 
				document.getElementById("dispatch_postal_code_found").className = "fa-solid fa-check"
				document.getElementById("dispatch_postal_code_found").style.color = "lightgreen"
			}
			
			document.getElementById("dispatch_local_input").value = item.poi;			
			document.getElementById("dispatch_postal_city").value = item.city;
			
			if (item.d_found)
			{
				document.getElementById("dispatch_postal_dispatches").style.display = "block";
				
				var InsertText = "";
				
				if (item.dispatch.status == 0)
				{
					InsertText = "<b>Offener Einsatz an PLZ " + document.getElementById("dispatch_postal_code").value + "!</b><br /><br />";
					InsertText += "Einsatznummer: " + item.dispatch.number + "<br />";
					InsertText += "Meldung des Anrufers: " + item.dispatch.issue + "<br /><br />";
					InsertText += '<div style="width:95%;text-align:right">' + item.dispatch.date + ', ' + item.dispatch.time + ' Uhr</div>';
					InsertText += '<button type="submit" id="go_to_dispatch_' + item.dispatch.number + '" style="cursor:pointer;margin-top:15px; width:95%; height:25px;border-radius:10px; background: #333; color: white;font-size:14px;">Zu Einsatz Nr.' + item.dispatch.number + ' springen</div>';									
				}
				if (item.dispatch.status == 1)
				{
					InsertText = "<b>Laufender Einsatz an PLZ " + document.getElementById("dispatch_postal_code").value + "!</b><br /><br />";
					InsertText += "Einsatznummer: " + item.dispatch.number + "<br />";
					InsertText += "Stichwort u. Alarmmeldung: [" + item.dispatch.dispatch_code + "] " + item.dispatch.dispatch_issue + "<br /><br />";
					InsertText += '<div style="width:95%;text-align:right">' + item.dispatch.date + ', ' + item.dispatch.time + ' Uhr</div>';
					InsertText += '<button type="submit" id="go_to_dispatch_' + item.dispatch.number + '" style="cursor:pointer;margin-top:15px; width:95%; height:25px;border-radius:10px; background: #333; color: white;font-size:14px;">Zu Einsatz Nr. ' + item.dispatch.number + ' springen</div>';									
				}
								
				document.getElementById("dispatch_postal_dispatches").innerHTML = InsertText;	
				
				$("#go_to_dispatch_" + item.dispatch.number).click(function (e) {		
					Neuer_Einsatz = false;
					e.preventDefault(); // Prevent form from submitting
					$.post("https://emergencydispatch/einsatz_laden", JSON.stringify({
						number: e.target.id.replace('go_to_dispatch_', '')
					}));
					return
				})		
			}
		} 
		if (item.type == "dispatch_list")
		{
			if (document.getElementById("dispatch_postal_code").value != "")
			{
				PostalCheck()
			}
		}
		
		if (item.type == "admin_settings_status_text_color_reset")
		{
			var statustext = item.statustext;
			var statuscolor = item.statuscolor;
			for (var i = 0; i < 10; i ++)
			{
				document.getElementById("admin_settings_status_text_" + i).value = statustext["status" + i]
				document.getElementById("admin_settings_status_bg_" + i).value = statuscolor["status" + i].background
				document.getElementById("admin_settings_status_fore_" + i).value = statuscolor["status" + i].forecolor
				document.getElementById("admin_settings_status_" + i).style.background = statuscolor["status" + i].background
				document.getElementById("admin_settings_status_" + i).style.color = statuscolor["status" + i].forecolor
				document.getElementById("admin_settings_status_bg_" + i).addEventListener("change", AdministrationStatusTextColorRefresh);	
				document.getElementById("admin_settings_status_fore_" + i).addEventListener("change", AdministrationStatusTextColorRefresh);
			}
			
			document.getElementById("admin_settings_status_text_N").value = statustext.statusN
			document.getElementById("admin_settings_status_bg_N").value = statuscolor.statusN.background
			document.getElementById("admin_settings_status_fore_N").value = statuscolor.statusN.forecolor
			document.getElementById("admin_settings_status_N").style.background = statuscolor.statusN.background
			document.getElementById("admin_settings_status_N").style.color = statuscolor.statusN.forecolor
			
			document.getElementById("admin_settings_status_text_R").value = statustext.statusR
			document.getElementById("admin_settings_status_bg_R").value = statuscolor.statusR.background
			document.getElementById("admin_settings_status_fore_R").value = statuscolor.statusR.forecolor
			document.getElementById("admin_settings_status_R").style.background = statuscolor.statusR.background
			document.getElementById("admin_settings_status_R").style.color = statuscolor.statusR.forecolor
			
			document.getElementById("admin_settings_status_text_C").value = statustext.statusC
			document.getElementById("admin_settings_status_bg_C").value = statuscolor.statusC.background
			document.getElementById("admin_settings_status_fore_C").value = statuscolor.statusC.forecolor
			document.getElementById("admin_settings_status_C").style.background = statuscolor.statusC.background
			document.getElementById("admin_settings_status_C").style.color = statuscolor.statusC.forecolor
			
			document.getElementById("admin_settings_status_text_E").value = statustext.statusE
			document.getElementById("admin_settings_status_bg_E").value = statuscolor.statusE.background
			document.getElementById("admin_settings_status_fore_E").value = statuscolor.statusE.forecolor
			document.getElementById("admin_settings_status_E").style.background = statuscolor.statusE.background
			document.getElementById("admin_settings_status_E").style.color = statuscolor.statusE.forecolor
			
			document.getElementById("admin_settings_status_text_F").value = statustext.statusF
			document.getElementById("admin_settings_status_bg_F").value = statuscolor.statusF.background
			document.getElementById("admin_settings_status_fore_F").value = statuscolor.statusF.forecolor
			document.getElementById("admin_settings_status_F").style.background = statuscolor.statusF.background
			document.getElementById("admin_settings_status_F").style.color = statuscolor.statusF.forecolor
			
			document.getElementById("admin_settings_status_text_H").value = statustext.statusH
			document.getElementById("admin_settings_status_bg_H").value = statuscolor.statusH.background
			document.getElementById("admin_settings_status_fore_H").value = statuscolor.statusH.forecolor
			document.getElementById("admin_settings_status_H").style.background = statuscolor.statusH.background
			document.getElementById("admin_settings_status_H").style.color = statuscolor.statusH.forecolor
			
			document.getElementById("admin_settings_status_text_J").value = statustext.statusJ
			document.getElementById("admin_settings_status_bg_J").value = statuscolor.statusJ.background
			document.getElementById("admin_settings_status_fore_J").value = statuscolor.statusJ.forecolor
			document.getElementById("admin_settings_status_J").style.background = statuscolor.statusJ.background
			document.getElementById("admin_settings_status_J").style.color = statuscolor.statusJ.forecolor
			
			document.getElementById("admin_settings_status_text_J").value = statustext.statusJ
			document.getElementById("admin_settings_status_bg_J").value = statuscolor.statusJ.background
			document.getElementById("admin_settings_status_fore_J").value = statuscolor.statusJ.forecolor
			document.getElementById("admin_settings_status_J").style.background = statuscolor.statusJ.background
			document.getElementById("admin_settings_status_J").style.color = statuscolor.statusJ.forecolor
			
			document.getElementById("admin_settings_status_text_L").value = statustext.statusL
			document.getElementById("admin_settings_status_bg_L").value = statuscolor.statusL.background
			document.getElementById("admin_settings_status_fore_L").value = statuscolor.statusL.forecolor
			document.getElementById("admin_settings_status_L").style.background = statuscolor.statusL.background
			document.getElementById("admin_settings_status_L").style.color = statuscolor.statusL.forecolor
			
			document.getElementById("admin_settings_status_text_c").value = statustext.statusc
			document.getElementById("admin_settings_status_bg_c").value = statuscolor.statusc.background
			document.getElementById("admin_settings_status_fore_c").value = statuscolor.statusc.forecolor
			document.getElementById("admin_settings_status_c").style.background = statuscolor.statusc.background
			document.getElementById("admin_settings_status_c").style.color = statuscolor.statusc.forecolor
		}

		if (item.type === "leitstelle_chat_neu") {
            if (item.bool == true)
			{
				$('#neue_chat_nachricht').show();
				document.getElementById('neue_chat_nachricht').style.background = item.settings.background;
				document.getElementById('neue_chat_nachricht').style.top = item.settings.top + "%";
				document.getElementById('neue_chat_nachricht').style.left = item.settings.left + "%";
				document.getElementById('neue_chat_nachricht').style.width = item.settings.width + "px";
				document.getElementById('neue_chat_nachricht').style.height = item.settings.height + "px";
				document.getElementById('neue_chat_nachricht').style.borderColor = item.settings.bordercolor;	
				document.getElementById('neue_chat_nachricht').style.borderRadius = item.settings.radius + "%";	
				document.getElementById('neue_chat_nachricht').style.borderWidth = item.settings.borderwidth + "px";				
				
				var height = parseInt(item.settings.width) * 0.65;
											
				document.getElementById('neue_chat_nachricht').innerHTML = '<img src="img/ctl_new_chat.png" style="height:' + height + 'px" />';
            }
			else
			{
				$("#neue_chat_nachricht").hide();
            }
        }
        if (item.type === "zeige_statusgeber") { statusgeber(item.status, item.setstatus, item.config, item.dme) }
        if (item.type === "dme_show_hide") { if(item.bool == true) { $("#melder").show(); } else { $("#melder").hide(); } }
        if (item.type === "melder_refresh") { melderrefresh(item.config) }
        if (item.type === "dme_refresh") { dmerefresh(item.config) }
        if (item.type === "funkkanal_eingestellt")
		{
			BildschirmschonerDeaktivieren()
			$("#funkkanal_name").empty().append(item.name);
			$("#funkkanal_nummer").empty().append(item.nummer);
			$("#funkkanal_tmo_dmo").empty().append(item.art);
			document.getElementById("funkkanal_gruppenruf_gruppe").innerHTML = item.name
			
			if (item.art == "TMO") { document.getElementById("funkkanal_ordner").innerHTML = "TMO_LST"; }
			else { document.getElementById("funkkanal_ordner").innerHTML = "DMO_EST"; }
		}
        if (item.type === "sepura_notruf")
		{
			BildschirmschonerDeaktivieren()
			if(item.aktiv)
			{
				document.getElementById("sepura_background").style.background = "url(img/sepura/sepura_background_notruf.png)";
			}
			else
			{
				document.getElementById("sepura_background").style.background = "url(img/sepura/sepura_background.png)";
			}
		}
        if (item.type === "status_hot_key")
		{
			BildschirmschonerDeaktivieren()
			if(item.bool == false)
			{
				document.getElementById("sepura_lock").style.background = "url(img/sepura/sepura_lock.png)";
			}
			else
			{
				document.getElementById("sepura_lock").style.background = "transparent";
			}
		}
        if (item.type === "funk_aktiv")
		{
			BildschirmschonerStop()
			if(item.aktiv)
			{
				document.getElementById("funk_aktiv").style.background = "#DB6118";
			}
			else
			{
				document.getElementById("funk_aktiv").style.background = "transparent";
			}
		}
        if (item.type === "lst_funk_aktiv")
		{
			if(item.aktiv)
			{
				document.getElementById("ctl_funk_aktiv").style.background = "#DB6118";
			}
			else
			{
				document.getElementById("ctl_funk_aktiv").style.background = "transparent";
			}
		}
        if (item.type === "funk_offen")
		{
			BildschirmschonerStop()
			if(item.aktiv)
			{
				document.getElementById("funk_offen").style.background = "#4EC9EE";
				document.getElementById("funkkanal_gruppenruf").style.display = "block";
			}
			else
			{
				BildschirmschonerDeaktivieren()
				document.getElementById("funk_offen").style.background = "transparent";
				document.getElementById("funkkanal_gruppenruf").style.display = "none";
			}
		}
        if (item.type === "lautstaerke_eingestellt")
		{
			BildschirmschonerDeaktivieren()
			document.getElementById("lautstaerke_02").style.display = "none";
			document.getElementById("lautstaerke_04").style.display = "none";
			document.getElementById("lautstaerke_06").style.display = "none";
			document.getElementById("lautstaerke_08").style.display = "none";
			document.getElementById("lautstaerke_10").style.display = "none";
			document.getElementById("lautstaerke_12").style.display = "none";
			document.getElementById("lautstaerke_14").style.display = "none";
			document.getElementById("lautstaerke_16").style.display = "none";
			
			if(item.volume >= 1)
			{
				document.getElementById("lautstaerke_02").style.display = "";
			}
			if(item.volume >= 2)
			{
				document.getElementById("lautstaerke_04").style.display = "";				
			}
			if(item.volume >= 3)
			{
				document.getElementById("lautstaerke_06").style.display = "";				
			}
			if(item.volume >= 4)
			{
				document.getElementById("lautstaerke_08").style.display = "";				
			}
			if(item.volume >= 5)
			{
				document.getElementById("lautstaerke_10").style.display = "";				
			}
			if(item.volume >= 6)
			{
				document.getElementById("lautstaerke_12").style.display = "";				
			}
			if(item.volume >= 7)
			{
				document.getElementById("lautstaerke_14").style.display = "";				
			}
			if(item.volume >= 8)
			{
				document.getElementById("lautstaerke_16").style.display = "";				
			}
		}		
        if (item.type === "funkkanal_spricht")
		{
			//$("#funkkanal_spricht").empty().append(item.name);
			document.getElementById("funkkanal_gruppenruf_funkrufname").innerHTML = item.name;
			document.getElementById("funkkanal_gruppenruf").style.display = "block"			
		}	
		
        if (item.type === "lst_funkkanal_spricht")
		{
			document.getElementById('funkkanal_' + item.id + '_funker').innerHTML = item.name
		}
				
        if (item.type === "lst_notruf")
		{
			if (item.aktiv == false) { document.getElementById("funkkanal_" + item.id).style.background = "transparent" }
			else { document.getElementById("funkkanal_" + item.id).style.background = "url(img/lst_notruf.png)"; }
		}
				
        if (item.type === "ctl_einzelruf_state")
		{
			if (document.getElementById("ctl_funk_anruf_auflegen"))
			{
				if (item.aktiv == false)
				{
					document.getElementById("ctl_funk_anruf_auflegen").src = "img/ctl_auflegen.png";
					document.getElementById("ctl_funk_anruf_name").innerHTML = "";
				}
				else
				{
					document.getElementById("ctl_funk_anruf_auflegen").src = "img/ctl_auflegen_red.png";	
					document.getElementById("ctl_funk_anruf_name").innerHTML = item.state;			
				}
			}
		}
				
        if (item.type === "ctl_funkkanal_stumm")
		{
			if (item.stumm == true)
			{
				document.getElementById("funkkanal_kopfhoerer_" + item.id).src = "img/ctl_kopfhoerer_red.png";
				document.getElementById("funkkanal_" + item.id + "_funker").innerHTML = "";
				document.getElementById("funkkanal_" + item.id).style.background = "transparent";
			}
			else
			{
				document.getElementById("funkkanal_kopfhoerer_" + item.id).src = "img/ctl_kopfhoerer.png";
				document.getElementById("funkkanal_" + item.id + "_funker").innerHTML = item.funker;
				
				if (item.notruf == true) { document.getElementById("funkkanal_" + item.id).style.background = "url(img/lst_notruf.png)"; }
			}
		}
				
        if (item.type === "ctl_funkkanal_mikro")
		{
			var funk = item.funk
			for (var i = 0; i < funk.length; i ++)
			{
				if (document.getElementById("funkkanal_mikrofon_" + funk[i].id))
				{ document.getElementById("funkkanal_mikrofon_" + funk[i].id).src = "img/ctl_mikrofon.png"; }		
			}
			
			if (document.getElementById("funkkanal_mikrofon_" + item.id))
			{ if (item.aktiv == true) { document.getElementById("funkkanal_mikrofon_" + item.id).src = "img/ctl_mikrofon_green.png"; } }
		}
		
		if (item.type === "leitstelle_status_hide") { if(item.status == true) { $("#leitstelle").show(); } else { $("#leitstelle").hide(); } }
		if (item.type === "leitstelle_hide") { if(item.status == true) { $("#leitstelle_main").show(); } else { $("#leitstelle_main").hide(); } }
		if (item.type === "dme_hide") { if(item.status == true) { $("#dme").show(); } else { $("#dme").hide(); } }
		
		if (item.type === "status_senden")
		{
			BildschirmschonerDeaktivieren()
			clearTimeout(StatusSendenTimer); StatusSendenTimer = null;		
			clearTimeout(StatusErrorTimer); StatusErrorTimer = null;
			
			var SText = "Status senden:<br />";
			
			if (item.status == 1) { SText = SText + StatusText.status1 }
			if (item.status == 2) { SText = SText + StatusText.status2 }
			if (item.status == 3) { SText = SText + StatusText.status3 }
			if (item.status == 4) { SText = SText + StatusText.status4 }
			if (item.status == 5) { SText = SText + StatusText.status5 }
			if (item.status == 6) { SText = SText + StatusText.status6 }
			if (item.status == 7) { SText = SText + StatusText.status7 }
			if (item.status == 8) { SText = SText + StatusText.status8 }
			if (item.status == 9) { SText = SText + StatusText.status9 }
			if (item.status == 0) { SText = SText + StatusText.status0 }
			if (item.status == "N") { SText = "Mitteilung senden:<br />" + StatusText.statusN }
			if (item.status == "#") { SText = "Mitteilung senden:<br />" + StatusText.statusR }
			
			document.getElementById("sepura_mitteilung").innerHTML = SText;
			document.getElementById("sepura_mitteilung").style.display = "block";
			
			StatusErrorTimer = setTimeout(Mitteilung_Check, 4000)
		}
        if (item.type === "status") { status(item.status, item.volume) }
        if (item.type === "lst_status") { BildschirmschonerDeaktivieren(); lst_status(item.status) }
        if (item.type === "leitstelle_erstellen") { LeitstelleErstellen(item.status) }
		if (item.type == "zeige_administration") { AdminMain(item.status, item.rechte, item.log) }
        if (item.type === "leitstelle_ereignis_delete")
		{
			if (document.getElementById("leitstelle_ereignis_" + item.id))
			{ document.getElementById("leitstelle_ereignis_" + item.id).remove() }
		}
        if (item.type === "leitstelle_ereignisse") { LST_Ereignisliste_laden(item.list) }
        if (item.type === "zeige_leitstelle") { LeitstelleMain(item.status, item.newdispatch, item.newmessage, item.dispatchlist, item.sdsfahrzeug, item.sdsnachricht, item.tempvehicle) }
        if (item.type === "zeige_tablet") { tablet_main(item.status, item.leitstelle, item.fahrzeug, item.leitstelleallowed, item.fahrzeugallowed, item.value_issue, item.admin, item.managment, item.hasradio, item.bg, item.ivena_anmeldung, item.ivena_monitor, item.einsatznummer, item.pzc_category, item.pzc) }
		if (item.type === "status_text") { StatusText = item.status; }
		if (item.type === "status_farbe") { StatusFarbe = item.status; }
		if (item.type === "leitstelle_loeschen") { LeitstelleLoeschen() }
        if (item.type === "leitstelle_status") { LeitstelleStatus(item.fahrzeug, item.status) }
		
		if (item.type === "einsatz_fahrzeug_status")
		{			
			var StatusAendernOffen = document.getElementById("Status_Aendern");
			var StatusuebersichtOffen = document.getElementById("Statusuebersicht_offen");
			
			var EinsatzOffen = document.getElementById("Einsatzmaske_offen");

			if (StatusAendernOffen && Status_aendern_Fahrzeug == item.veh)
			{
				document.getElementById("status_aktuell_" + item.veh).innerHTML = item.status
				document.getElementById("status_aktuell_" + item.veh).style.background = StatusFarbe["status" + item.status].background
				document.getElementById("status_aktuell_" + item.veh).style.color = StatusFarbe["status" + item.status].forecolor
			}
			
			if (StatusuebersichtOffen)
			{
				if (document.getElementById("status_overview_" + item.veh))
				{
					document.getElementById("status_overview_" + item.veh).innerHTML = item.status
					
					if (item.status == "#")
					{ item.status = "R"; }
					
					document.getElementById("status_overview_" + item.veh).style.background = StatusFarbe["status" + item.status].background
					document.getElementById("status_overview_" + item.veh).style.color = StatusFarbe["status" + item.status].forecolor
				}
			}

			if (EinsatzOffen && Neuer_Einsatz == false)
			{
				var Fahrzeug = document.getElementById("fzg_alarm_" + item.veh);
				var FahrzeugZugeordnet = document.getElementById("zugeordnet_" + item.veh);
				
				if (Fahrzeug)
				{					
					if (parseInt(item.status) == parseInt(item.offduty))
					{
						Fahrzeug.remove()
					}
					else
					{
						document.getElementById("status_alarm_" + item.veh).innerHTML = item.status
						if (item.status == "#") { item.status = "R" }
						document.getElementById("status_alarm_" + item.veh).style.background = StatusFarbe["status" + item.status].background
						document.getElementById("status_alarm_" + item.veh).style.color = StatusFarbe["status" + item.status].forecolor						
					}
				}
				else if (FahrzeugZugeordnet)
				{
					var status_free = false;
					var free = item.free.split(",")		
					for (var i = 0; i < free.length; i ++)
					{
						if (parseInt(free[i]) == parseInt(item.status))
						{
							status_free = true;
							break;
						}
					}
					if (status_free == true)
					{
						$.post("https://emergencydispatch/freie_fahrzeuge", JSON.stringify({
							number: document.getElementById("label_einsatznummer").value
						}));
					}
					else
					{						
						document.getElementById("status_zugeordnet_" + item.veh).innerHTML = item.status
						document.getElementById("status_zugeordnet_" + item.veh).style.background = StatusFarbe["status" + item.status].background
						document.getElementById("status_zugeordnet_" + item.veh).style.color = StatusFarbe["status" + item.status].forecolor
					}
				}
				else
				{
					for (var a = 0; a < item.myjob.length; a ++)
					{
						if (item.myjob[a].job == item.job)
						{
							$.post("https://emergencydispatch/freie_fahrzeuge", JSON.stringify({
								number: document.getElementById("label_einsatznummer").value
							}));
							break						
						}
					}
				}
			}
		}
				
		if (item.type === "memberonline_status")
		{
			if (item.art == "dispatcher_status")
			{
				if (document.getElementById("memberonline_status_" + item.src))
				{
					document.getElementById("memberonline_status_" + item.src).style.background = item.status
					
					if (item.assistance == true)
					{
						$.post("https://emergencydispatch/ctl_need_assistance", JSON.stringify({
							name: item.playername
						}));
					}
				}
			}
			else
			{				
				var memberlist = document.getElementById("memberonline").children;
						
				for(var i = 0; i < memberlist.length; i++)
				{			
					var memberid = memberlist[i].id.replace("memberonline_", "")
					
					var memberchilds = memberlist[i].children;
					
					for (var a = 0; a < memberchilds.length; a++)
					{
						if (item.art == "fahrzeug_verlassen" || item.art == "leitstelle_verlassen")
						{
							if (memberid == item.src)
							{
								memberlist[i].remove();
								break;
							}
						}
						else if (item.art == "dispatch_merge")
						{
							if (document.getElementById("memberonline_einsatz_" + memberid))
							{
								if (document.getElementById("memberonline_einsatz_" + memberid).innerHTML == item.old.toString())
								{
									document.getElementById("memberonline_einsatz_" + memberid).style.background = "darkred";
									document.getElementById("memberonline_einsatz_" + memberid).innerHTML = item.new;
								}
							}
						}
						else if (item.art == "einsatz_beendet")
						{
							if (document.getElementById("memberonline_einsatz_" + memberid))
							{
								if (document.getElementById("memberonline_einsatz_" + memberid).innerHTML == item.number.toString())
								{
									document.getElementById("memberonline_einsatz_" + memberid).style.background = "darkgreen";
									document.getElementById("memberonline_einsatz_" + memberid).innerHTML = "";
								}
							}
						}
						else if (item.art == "dispatcher_job")
						{
							if (document.getElementById("memberonline_status_" + item.src))
							{ document.getElementById("memberonline_vehicle_" + item.src).innerHTML = item.action }
						}
						else if (memberchilds[a].id == "memberonline_vehicle_" + item.veh)
						{
							if (document.getElementById("memberonline_einsatz_" + memberid))
							{
								if (item.art == "entlassen")
								{
									document.getElementById("memberonline_einsatz_" + memberid).style.background = "darkgreen";
									document.getElementById("memberonline_einsatz_" + memberid).innerHTML = "";							
								}	
								
								if (item.art == "dispatch")
								{
									document.getElementById("memberonline_einsatz_" + memberid).style.background = "darkred";
									document.getElementById("memberonline_einsatz_" + memberid).innerHTML = item.number;							
								}	
							
								if (item.art == "status")
								{
									if (item.status == item.offduty)
									{
										document.getElementById("memberonline_einsatz_" + memberid).style.background = "darkred";
										document.getElementById("memberonline_einsatz_" + memberid).innerHTML = "";
									}
									else
									{
										var free = item.free.split(",");
										
										FreeSchleife: for (var f = 0; f < free.length; f++)
										{
											if (item.status == free[f] && item.removeD == true)
											{
												document.getElementById("memberonline_einsatz_" + memberid).style.background = "darkgreen";
												document.getElementById("memberonline_einsatz_" + memberid).innerHTML = "";
												break FreeSchleife;
											}
										}
									}
								}
							}
						}
					}
				}
			}
		}
        if (item.type === "leitstelle_chat_nachrichten") { LeitstellenChat(item.chatnachrichten) }
        if (item.type === "leitstelle_lst_status") { Leitstelle_LST_Status(item.fahrzeug, item.status) }
        if (item.type === "leitstelle_lst_status_form")
		{
			if (document.getElementById("Status_Aendern"))
			{
				if (document.getElementById("lst_status_aktuell_" + item.fahrzeug))
				{
					if (item.status == "?") { item.status = "" }
					document.getElementById("lst_status_aktuell_" + item.fahrzeug).innerHTML = item.status
				}
			}
		}
        if (item.type === "dme_melder_set_text") { DMEMelderSetText(item.status) }
        if (item.type === "melder_set_text") { MelderSetText(item.status) }
        if (item.type === "emergency_call_sound_start") { EmergencyCallSound(item.number, item.volume) }
        if (item.type === "emergency_call_sound_stop") { if(EmergencyPlayer != null) { EmergencyPlayer.pause(); EmergencyPlayer = null; } }
        if (item.type === "audio_play") { playAudio(item.status, item.volume) }
        if (item.type === "alarm_play") { playAlarm(item.bool, item.status) }
        if (item.type === "dme_alarm_play") { DMEplayAlarm(item.bool, item.status) }
        if (item.type === "dme_blinken") { AlarmBlinken(item.status) }
        if (item.type === "ff_dme_blinken") { DMEAlarmBlinken(item.status) }
        if (item.type === "vehicle_list") { VehicleList(item.vehicle, item.department, item.grade, item.job) }
        if (item.type === "sds_veh_list") { LeitstelleSDSFahrzeug(item.status) }
        if (item.type === "sds_freiwillig_list") { LeitstelleSDSFreiwillig(item.status, item.dep) }
        if (item.type === "neuer_notruf") { NeuerNotruf(item.status, item.settings) }
		
		if (item.type == "leitstelle_anrufliste")
		{
			var insertText = '';
			insertText += '<button id="btn_e_anrufliste" class="einsatzliste-btn" style="margin-top:10px">Anrufliste:</i></button>';
			item.list.reverse()
						
			insertText += '<table class="tabelle" style="border-spacing: 5px;width:90%;margin-left:5%;text-align:center;font-size:14px">';
			for (var i = 0; i < item.list.length; i++)
			{
				var item_anrufer = item.list[i].player.phonenumber
				var call_phone = item.list[i].player.phonenumber
				var call_type = "number"
				
				if (item.list[i].vehicle != "" && item.list[i].vehicle != null && item.list[i].vehicle)
				{ call_type = "veh"; call_phone = item.list[i].vehicle; item_anrufer = item.list[i].vehicle }
				
				insertText += '<tr>';
					var call_icon = "fa-phone-arrow-down-left"
					var call_bg = "white"
					if (item.list[i].callin == true)
					{
						if (item.list[i].target == "")
						{ call_bg = "indianred"; }
						else
						{ call_bg = "lightgreen"; }
					}
					else { call_phone = ""; call_icon = "fa-phone-arrow-up-right"; }
					insertText += '<td style="padding:5px;background:#222;border-radius:5px"><i src="' + item.list[i].src + '" phonetype = "' + call_type + '" phone="' + call_phone + '" id="anrufliste_call_' + item.list[i].id + '" class="fa-solid ' + call_icon + '" style="cursor:pointer;font-size:24px;color:' + call_bg + '"></i></td>';	
				
				insertText += '<td style="padding:5px;border-radius:5px;background:' + item.list[i].background + ';color:' + item.list[i].color + '">' + item.list[i].type + '</td>';
				insertText += '<td style="padding:5px;background:#222;border-radius:5px">'					
					insertText += item_anrufer + '<br />' + item.list[i].time + ' Uhr'
					insertText += '<br /><br /><i class="fa-solid fa-arrow-right" style="font-size:14px;margin-right:5px"></i>' + item.list[i].target
				insertText += '</td>'
				
				insertText += '</tr>';
			}
			insertText += '</table>';
			
			document.getElementById("leitstelle_middle").innerHTML = insertText;
			
			if (item.list.length > 0)
			{
				for (var i = 0; i < item.list.length; i++)
				{
					$("#anrufliste_call_" + item.list[i].id).click(function (e) {		
						e.preventDefault(); // Prevent form from submitting
									
						if (e.target.getAttribute("phone") != "")
						{
							$.post("https://emergencydispatch/leitstelle_anrufliste_take", JSON.stringify({
								id: e.target.id.replace("anrufliste_call_", "")
							}));
							$.post("https://emergencydispatch/leitstelle_anrufer_anrufen", JSON.stringify({
								phone: e.target.getAttribute("phone"),
								type: e.target.getAttribute("phonetype"),
								src: e.target.getAttribute("src")
							}));
						}
								
						return
					})
				}
			}
		}
		
		if (item.type === "neuer_notruf_refresh")
		{
			if (document.getElementById("btn_e_offen"))
			{
				EinsatzlisteLaden = true;
				$.post("https://emergencydispatch/einsatzliste_laden", JSON.stringify({
				}));
			}
		}
        if (item.type === "leitstelle_sound_volume")
		{
			document.getElementById("anruf_ui_volume").value = item.volume * 100
			document.getElementById("voice_ui_volume").value = item.radio
		}
        if (item.type === "leitstelle_anruf_sound")
		{
			if (item.emergency == false && item.intern == false)
			{ LeitstelleAnrufSound(false, "", 0.0); StateEmergency = false; StateIntern = false; }
			else if (item.emergency == true)
			{
				if (StateEmergency == false)
				{
					StateEmergency = true; StateIntern = false;
					LeitstelleAnrufSound(true, item.sound, document.getElementById("anruf_ui_volume").value / 100)
				}
			}
			else if (item.intern == true)
			{
				if (StateIntern == false)
				{
					StateEmergency = false; StateIntern = true;
					LeitstelleAnrufSound(true, item.sound, document.getElementById("anruf_ui_volume").value / 100)
				}
			}
		}		
        if (item.type === "neuer_anruf") { NeuerAnruf(item.status, item.settings) }
        if (item.type === "anruf_ui_update") { AnrufUIUpdate(item.status, item.target, item.image, item.state) }
        if (item.type === "anruf_ui_hide") { document.getElementById("leitstelle_anruf_ui_halten").style.display = item.display; document.getElementById("leitstelle_anruf_ui_weiterleiten").style.display = item.display; }
        if (item.type === "anrufleitungen_update") { AnrufleitungenUpdate(item.list) }
        if (item.type === "alarmcodes") { AlarmcodeList = item.value; }
        if (item.type === "memberonline") { MemberOnline(item.value, item.dispatcherlist, item.memberlist, item.no_online, item.member, item.action, item.jobs, item.controllist, item.offduty, item.funk) }
        if (item.type === "ctl_funkkanal_aktuell")
		{
			var FunkElement = document.getElementById("memberonline_funkkanal_" + item.src);
			
			if (typeof(FunkElement) != 'undefined' && FunkElement != null)
			{
				FunkElement.innerHTML = item.funkkanal;
				
				if (item.funkart == "TMO") { document.getElementById("memberonline_funkkanal_" + item.src).style.background = "darkgreen"; }
				if (item.funkart == "DMO") { document.getElementById("memberonline_funkkanal_" + item.src).style.background = "darkred"; }
			}
		}
		if (item.type === "admin_memberonline") { AdminMemberOnline(item.memberlist, item.adminlog) }
        if (item.type === "emergency_call") { EmergencyCall(item.jobs, item.voice) }
        if (item.type === "ctl_einsatzliste") { LeitstelleEinsatzliste(item.list, item.anrufleitungen) }
        if (item.type === "ctl_einsatzarchiv") { LeitstelleEinsatzArchiv(item.archiv) }
        if (item.type === "einsatz_standort") { Neuer_Einsatz = true; LeitstelleEinsatzdaten("Neuer Einsatz", null, null, null, null, item.coords, item.postal) }
        if (item.type === "einsatz_neu") { Neuer_Einsatz = true; LeitstelleEinsatzdaten("Neuer Einsatz", null, null, null, null, null, null) }	
        if (item.type === "ctl_call_daten") { AnrufDaten(item.coords, item.postal, item.anrufer, item.meldung, item.dispatch, item.location) }	
        if (item.type === "einsatzdaten") { Neuer_Einsatz = false; LeitstelleEinsatzdaten(item.header, item.daten, item.notizen, item.statuslog, item.freiwillige, null, null) }	
        if (item.type === "einsatz_fahrzeuge") { StatusFinish = item.finish; DispatchVehicles = []; AvaibleVehicles = []; LeitstelleEinsatzFahrzeuge(item.avaible, item.dispatch) }
		if (item.type === "einsatz_fahrzeuge_distance") { LeitstelleEinsatzFahrzeugeEntfernung(item.vehicle, item.distance, item.vehtype) }
		if (item.type === "leitstelle_status_overview") { LeitstelleStatusOverview(item.header, item.department, item.vehicle) }
		if (item.type === "status_aendern_form") { speakstatus = item.speak; speakstatus2 = item.speak2; LeitstelleStatusAendernForm(item.vehicle, item.status, item.lststatus, item.pause_zeit, item.notizen, item.department, item.deplist); }
		if (item.type === "create_dispatch_false") { CreateDisptachFalse() }
        if (item.type === "einsatz_weiterleiten_menu") { EinsatzWeiterleitenMenu(item.status, item.avatar, item.value, item.call) }
        if (item.type === "einsatz_merge_menu") { EinsatzMergeMenu(item.list) }
        if (item.type === "zeige_dme") { zeigeDME(item.bool, item.header, item.value, item.aktiv, item.config) }
        if (item.type === "liste_ehrenamt_eintrag") { LeitstelleEhrenamtEintrag(item.src, item.name, item.organisation, item.avaible) }
		
		if (item.type === "einsatz_lagemeldungen_refresh")
		{
			if (document.getElementById("einsatzmaske_lagemeldungen"))
			{
				if (dispatch_number == item.number)
				{
					var Notizen = item.list.reverse()
					
					var LagemeldungenInsert = ''
					var EinsatzInsert = ''
					
					for (var i = 0; i < Notizen.length; i ++)
					{
						if (Notizen[i].type != "einsatz")
						{
							var item_bg = "#013C82"
							var item_icon = '<i class="fa-solid fa-eye" style="font-size:16px;"></i>'
													
							if (Notizen[i].type == "Notiz")
							{ item_bg = "#333"; item_icon = '<i class="fa-solid fa-circle-info" style="font-size:16px;"></i>' }
							else if (Notizen[i].type == "Krankenhaus Voranmeldung")
							{ item_bg = "#333"; item_icon = '<i class="fa-solid fa-hospital" style="font-size:16px;"></i>' }
							else if (Notizen[i].type == "wichtige Lagemeldung")
							{ item_bg = "#A00808"; item_icon = '<i class="fa-solid fa-circle-exclamation" style="font-size:16px;"></i>' }
							else if (Notizen[i].type == "Nachforderung")
							{ item_bg = "#807900"; item_icon = '<i class="fa-solid fa-bell" style="font-size:16px;"></i>' }
							else if (Notizen[i].type == "(Bürger Information) Warnung")
							{ item_bg = "#692D04"; item_icon = '<i class="fa-solid fa-triangle-exclamation" style="font-size:16px;"></i>' }
							else if (Notizen[i].type == "(Bürger Information) Entwarnung")
							{ item_bg = "#085820"; item_icon = '<i class="fa-solid fa-broom-wide" style="font-size:16px;"></i>' }
							else if (Notizen[i].type == "(Bürger Information) Verkehr Warnung" ||Notizen[i].type == "(Bürger Information) Verkehr Entwarnung")
							{ item_bg = "#511252"; item_icon = '<i class="fa-solid fa-cars" style="font-size:16px;"></i>' }
							else if (Notizen[i].type == "(Bürger Information) Information")
							{ item_bg = "#010867"; item_icon = '<i class="fa-solid fa-circle-info" style="font-size:16px;"></i>' }
							else if (Notizen[i].type == "(Bürger Information) Ankündigung")
							{ item_bg = "#007380"; item_icon = '<i class="fa-solid fa-megaphone" style="font-size:16px;"></i>' }
							
							LagemeldungenInsert += '<div style="font-size:14px;float:left;width:88%;padding:1% 1%;margin-left:5%;margin-bottom:20px;border-radius:5px;color:white;background:' + item_bg + '">'
								LagemeldungenInsert += '<span style="font-size:16px;font-weight:bold">' + item_icon + " " + Notizen[i].type + "</span><br /><br />"
								LagemeldungenInsert += nl2br(Notizen[i].text);
								LagemeldungenInsert += "<br /><br />"
								LagemeldungenInsert += '<div style="width:100%;text-align:right;font-size: 12px">' + Notizen[i].sender + ' // ' + Notizen[i].date + ', ' + Notizen[i].time + ' Uhr</div>';
							LagemeldungenInsert += '</div>'
						}
						else
						{
							var item_bg = "#595959"
														
							EinsatzInsert += '<div style="font-size:14px;float:left;width:88%;padding:1% 1%;margin-left:5%;margin-bottom:20px;border-radius:5px;color:white;background:' + item_bg + '">'
								EinsatzInsert += Notizen[i].sender + '<br /><span style="font-size: 10px">(' + Notizen[i].date + ', ' + Notizen[i].time + ' Uhr)</span><br /><br />';
								EinsatzInsert += nl2br(Notizen[i].text);
							EinsatzInsert += '</div>'
						}
					}
					
					document.getElementById("einsatzmaske_lagemeldungen_div").innerHTML = LagemeldungenInsert
					document.getElementById("einsatzmaske_ereignisse_div").innerHTML = EinsatzInsert
				}
			}
		}

		if (item.type === "volunteering_status")
		{
			var VolElem = document.getElementById("ehrenamt_avaible_" + item.src);
			
			if (VolElem)
			{
				if (item.status == 1)
				{ VolElem.innerHTML = '<i class="fa-solid fa-check" style="padding:8px 8px;color:white;background:darkgreen;border-radius:5px"></i>' }
				else if (item.status == 2)
				{ VolElem.innerHTML = '<i class="fa-solid fa-question" style="padding:8px 8px;color:white;background:orange;border-radius:5px"></i>' }
				else if (item.status == 3)
				{ VolElem.innerHTML = '<i class="fa-solid fa-x" style="padding:8px 8px;color:white;background:darkred;border-radius:5px"></i>' }
				else
				{ VolElem.innerHTML = '&nbsp;' }
			}
		}
        
		if (item.type === "vehicle_menu") { VehicleMenu(item.veh, item.value, item.occupied, item.grade, item.job, item.locked, item.status, item.log, item.image, item.vtype) }

		if (item.type === "tablet_settings_load") { TabletSettings(item.settings,item.pager, item.dmename, item.background); }
		
		if (item.type === "admin_overview_voice_load") { AdminVoicechannel(item.voice, item.jobs, item.notification); }
		
		if (item.type === "admin_overview_departments_load") { AdminDepartmentsList(item.jobs, item.departments, item.vehicles, item.notification); }
				
		if (item.type === "admin_overview_volunteering_load") { AdminVolunteeringList(item.jobs, item.volunteering, item.items, item.notification); }
				
		if (item.type === "admin_overview_vehicles_load") { AdminVehiclesList(item.jobs, item.vehicles, item.departments, item.pictures, item.vehicletypes, item.notification, item.funkkanal); }
		
		if (item.type === "leitstelle_temp_vehicle") { ControlNewTempVehicle(item.pictures, item.vehicletypes, item.departments, item.job, item.funkkanal); }
		
		if (item.type === "admin_overview_jobs_load") { AdminJobsList(item.jobs, item.avaible, item.pictures, item.notification); }
		
		if (item.type === "admin_overview_poi_load") { PostalList = item.postals; AdminPOIList(item.list, item.notification); }
		
		if (item.type === "admin_overview_hospital_load") { AdminHospitalList(item.list, item.notification); }
		
		if (item.type === "admin_overview_logs_load") { AdminLogList(item.log, item.statuslog, item.jobs, item.notification); }
		
		if (item.type === "admin_overview_dispatches_load") { AdminDispatchesList(item.jobs, item.dispatches, item.notification); }
		
		if (item.type === "admin_overview_alarmcodes_load") { VehTypeList = item.vehtypes; AdminAlarmcodesList(item.jobs, item.alarmcodes, item.notification); }
		
		if (item.type === "admin_overview_vehicletypes_load") { AdminVehicleTypes = item.vehtypes; AdminVehicleTypeList(item.jobs, item.notification); }
				
		if (item.type === "admin_pager_config_list") { AdminPagerConfigList(item.list, item.notification) }
		
		if (item.type === "admin_pager_config_notification")
		{
			if (NotificationTimer != null)
			{ clearTimeout(NotificationTimer); NotificationTimer = null; }
			else
			{
				document.getElementById("admin_notification").style.display = "";
				document.getElementById("admin_notification").style.animation = "fadein 1s";						
			}
						
			document.getElementById("admin_notification").style.background = "darkgreen";
			document.getElementById("admin_notification").innerHTML = item.notification;
						
			NotificationTimer = setTimeout(HideNotification, 4500);
		};
		
		if (item.type === "admin_editor_notification")
		{
			if (NotificationTimer != null)
			{ clearTimeout(NotificationTimer); NotificationTimer = null; }
			else
			{
				document.getElementById("admin_notification").style.display = "";
				document.getElementById("admin_notification").style.animation = "fadein 1s";						
			}
						
			document.getElementById("admin_notification").style.background = "darkgreen";
			document.getElementById("admin_notification").innerHTML = item.notification;
						
			NotificationTimer = setTimeout(HideNotification, 4500);
		};
		
		if (item.type === "leitstelle_temp_vehicle_notify")
		{
			document.getElementById("ctl_temp_veh_notification").style.display = "block";
			document.getElementById("ctl_temp_veh_notification").innerHTML = item.notification;
			document.getElementById("ctl_temp_veh_notification").style.background = item.color;
			
			if (item.color == "darkgreen")
			{
				document.getElementById("ctl_temp_veh_name").value = "";
			}
		}
		
		if (item.type === "admin_pager_get_pager_files") { AdminPagerConfiguratorNew(item.pics, item.audio);}
		
		if (item.type === "admin_pager_delete_question") { AdminPagerDeleteQuestion(item.name, item.id);}
		
		if (item.type === "admin_log_delete_question") { AdminLogDeleteQuestion();}
		
		if (item.type === "admin_voice_delete_question") { AdminVoiceDeleteQuestion(item.voiceid, item.voicename);}
		
		if (item.type === "admin_vehicle_delete_question") { AdminVehicleDeleteQuestion(item.id, item.value, item.job);}
		
		if (item.type === "admin_departments_delete_question") { AdminDepartmentDeleteQuestion(item.id, item.dep, item.vehcount, item.job, item.joblist, item.departments);}
			
		if (item.type === "admin_vehicletype_delete_question") { AdminVehicleTypeDeleteQuestion(item.id, item.vehtype, item.job, item.jobs);}
			
		if (item.type === "admin_alarmcode_delete_question") { AdminAlarmcodeDeleteQuestion(item.id, item.code, item.job);}
			
		if (item.type === "admin_volunteering_delete_question") { AdminVolunteeringDeleteQuestion(item.id, item.value, item.job);}
		
		if (item.type === "admin_job_delete_question") { AdminJobDeleteQuestion(item.id, item.value, item.job);}
		
		if (item.type === "admin_pager_load_config") { AdminPagerLoadConfig(item.name, item.config);}
		
		if (item.type === "admin_general_settings_load") { AdminGeneralSettings(item.settings, item.items, item.dme, item.status, item.lststatus); }
				
		if (item.type === "cc_icons_update")
		{
			document.getElementById('neue_chat_nachricht').style.background = item.chat.background;
			document.getElementById('neue_chat_nachricht').style.top = item.chat.top + "%";
			document.getElementById('neue_chat_nachricht').style.left = item.chat.left + "%";
			document.getElementById('neue_chat_nachricht').style.width = item.chat.width + "px";
			document.getElementById('neue_chat_nachricht').style.height = item.chat.height + "px";
			document.getElementById('neue_chat_nachricht').style.borderColor = item.chat.bordercolor;	
			document.getElementById('neue_chat_nachricht').style.borderRadius = item.chat.radius + "%";	
			document.getElementById('neue_chat_nachricht').style.borderWidth = item.chat.borderwidth + "px";	
				
			var height = parseInt(item.chat.width) * 0.65;											
			document.getElementById('neue_chat_nachricht').innerHTML = '<img src="img/ctl_new_chat.png" style="height:' + height + 'px" />';
			
			document.getElementById('neuer_notruf').style.background = item.notruf.background;
			document.getElementById('neuer_notruf').style.top = item.notruf.top + "%";
			document.getElementById('neuer_notruf').style.left = item.notruf.left + "%";
			document.getElementById('neuer_notruf').style.width = item.notruf.width + "px";
			document.getElementById('neuer_notruf').style.height = item.notruf.height + "px";
			document.getElementById('neuer_notruf').style.borderColor = item.notruf.bordercolor;	
			document.getElementById('neuer_notruf').style.borderRadius = item.notruf.radius + "%";	
			document.getElementById('neuer_notruf').style.borderWidth = item.notruf.borderwidth + "px";	
			
			var height = item.notruf.width * 0.75;
						
			document.getElementById('neuer_notruf').innerHTML = '<img src="img/ctl_new_dispatch.png" style="height:' + height + 'px" />';			
		}
		
        if (item.type === "tablet_statistik")
		{
			document.getElementById("tablet_member_on").innerHTML = item.member;
			document.getElementById("tablet_dispatcher_on").innerHTML = item.dispatcher;
			document.getElementById("tablet_vehicles_on").innerHTML = item.vehicles;			
		}
		
		if (item.type === "tablet_background_refresh")
		{
			document.getElementById("vehicle_form").style.background = "url(img/tablet/" + item.bg + ".png)";
			document.getElementById("tablet_form").style.background = "url(img/tablet/" + item.bg + ".png)";
			document.getElementById("settings_form").style.background = "url(img/tablet/" + item.bg + ".png)";
			document.getElementById("emergencycall_form").style.background = "url(img/tablet/" + item.bg + ".png)";
			document.getElementById("tablet_gefwarn_menu").style.background = "url(img/tablet/" + item.bg + ".png)";
		}
		
		if (item.type === "melder_mute_status")
		{
			if (item.status == true) { document.getElementById('melder_muted').innerHTML = '<img src="img/melder_muted.png" style="height:15px" />'; }
			else { document.getElementById('melder_muted').innerHTML = ''; }
		}
		
		if (item.type === "statusgeber_pos")
		{
			if (item.top != null && item.top != "" && item.left != null && item.left != "")
			{
				var postop = parseInt(item.top.replace("px", ""))
				var posleft = parseInt(item.left.replace("px", ""))
				
				if (postop < screen.height && posleft < screen.width && postop > 0 && posleft > 0)
				{					
					document.getElementById('statusgeber').style.top = item.top;
					document.getElementById('statusgeber').style.left = item.left;
				}
				else
				{
					document.getElementById('statusgeber').style.top = "2%";
					document.getElementById('statusgeber').style.left = "25%";						
				}
			}
			else
			{
				document.getElementById('statusgeber').style.top = "2%";
				document.getElementById('statusgeber').style.left = "25%";				
			}
			
			if (item.dmetop != null && item.dmetop != "" && item.dmeleft != null && item.dmeleft != "")
			{
				var postop = parseInt(item.dmetop.replace("px", ""))
				var posleft = parseInt(item.dmeleft.replace("px", ""))
				
				if (postop < screen.height && posleft < screen.width && postop > 0 && posleft > 0)
				{					
					document.getElementById('melder').style.top = item.dmetop;
					document.getElementById('melder').style.left = item.dmeleft;
				}
				else
				{
					document.getElementById('melder').style.top = "2%";
					document.getElementById('melder').style.left = "50%";					
				}
			}
			else
			{
				document.getElementById('melder').style.top = "2%";
				document.getElementById('melder').style.left = "50%";
			}
		}
		
		if (item.type === "dme_pos")
		{
			if (item.top != null && item.top != "" && item.left != null && item.left != "")
			{
				var postop = parseInt(item.top.replace("px", ""))
				var posleft = parseInt(item.left.replace("px", ""))
				
				if (postop < screen.height && posleft < screen.width && postop > 0 && posleft > 0)
				{					
				document.getElementById('dme').style.top = item.top;
				document.getElementById('dme').style.left = item.left;
				}
				else
				{
					document.getElementById('dme').style.top = "2%";
					document.getElementById('dme').style.left = "2%";					
				}
			}
			else
			{
				document.getElementById('dme').style.top = "2%";
				document.getElementById('dme').style.left = "2%";				
			}
		}
		
		if (item.type === "leitstelle_pos")
		{
			if (item.top != null && item.top != "" && item.left != null && item.left != "")
			{
				var postop = parseInt(item.top.replace("px", ""))
				var posleft = parseInt(item.left.replace("px", ""))
				
				if (postop < screen.height && posleft < screen.width && postop > 0 && posleft > 0)
				{					
					document.getElementById('leitstelle').style.top = item.top;
					document.getElementById('leitstelle').style.left = item.left;
				}
				else
				{
					document.getElementById('leitstelle').style.top = "2%";
					document.getElementById('leitstelle').style.left = "2%";
				}
			}
			else
			{
				document.getElementById('leitstelle').style.top = "2%";
				document.getElementById('leitstelle').style.left = "2%";
				document.getElementById("leitstelle_main").style.left = (screen.width / 2 - 800) + "px";
				document.getElementById("leitstelle_main").style.top = (screen.height / 2 - 450) + "px";
			}
		}
		
		if (item.type === "dme_mute_status")
		{
			if (item.status == true) { document.getElementById('dme_muted').innerHTML = '<img src="img/melder_muted.png" style="height:15px" />'; }
			else { document.getElementById('dme_muted').innerHTML = ''; }
		}
		
		if (item.type === "einzelruf_state")
		{
			BildschirmschonerDeaktivieren()
			$("#einzelruf_state").hide();
			if (item.state != "")
			{
				$("#einzelruf_state").show();
				document.getElementById('einzelruf_state').innerHTML = item.state;
				BildschirmschonerStop()
			}
		}
		
        if (item.type === "tablet_fahrzeugdaten")
		{
			var insertText = '<div style="width:90%;height:30px;background:#111;color:white;font-size:16px;font-family:Arial;text-align:center;border-radius:10px;">';
			
			if (item.einsatznummer > 0)
			{
				insertText += '<div style="float:left;margin-top:8px;width:80%;text-align:center;">' + item.fahrzeug + '</div>';
				insertText += '<img id="tablet_einsatz_details_' + item.einsatznummer  + '" src="img/bluelight_on.png" style="cursor:pointer;height:26px;margin-top:2px"/>';
			}
			else
			{
				insertText += '<div style="float:left;margin-top:8px;width:100%;text-align:center;">' + item.fahrzeug + '</div>';
			}
			
			insertText += '</div><br />';
		
			var memberlist = item.member;
			
			for (var i = 0; i < memberlist.length; i ++)
			{
				var FunkartBG = "darkgreen";
				
				if (memberlist[i].funkart == "DMO")
				{
					FunkartBG = "darkred";
				}
				insertText += '<div style="float:left;width:50%;text-align:center;"><label style="padding: 5px 5px;border-radius:10px;background:#111">' + memberlist[i].name + '</label></div>';
				
				insertText += '<div style="float:left;width:15%;text-align:center;"><label style="padding: 5px 5px;border-radius:10px;background:' + FunkartBG + '">' + memberlist[i].funkart + '</label></div>';
				
				insertText += '<div style="float:left;width:15%;text-align:center;"><label style="padding: 5px 5px;border-radius:10px;background:#111">' + memberlist[i].funkkanal + '</label></div><br /><br />';
			}

			document.getElementById("tablet_vehicle_overview").innerHTML = insertText;
			
			if (item.einsatznummer != 0)
			{	
				$("#tablet_einsatz_details_" + item.einsatznummer ).click(function (e) {
					e.preventDefault(); // Prevent form from submitting
					
					Einsatz_Details(e.target.id.replace("tablet_einsatz_details_", ""));
					
					return
				})
			}
		}
	})
	
	function Einsatz_Details(enummer)
	{
		$('#tablet_form').hide();
		$('#vehicle_einsatz_details').show();
		//368
		//338
		
		//184
		
		var insertText = '<div style="height: 44px; width: 100%;text-align:right;"><button id="einsatz_back" style="cursor:pointer;height:44px; width: 44px; background: url(img/back.png); background-size:cover;"></button></div>';
		
		insertText += '<div id="einsatz_details_ueberschrift" style="float:left;width:639px;color:white;font-size:20px;background:#222;height:20px;padding: 8px 0px;padding-left:10px;"></div>';
		
		insertText += '<div style="float:left;width:315px;color:white;font-size:16px;background:#222;height:288px;">';
			insertText += '<div style="float:left;width:315px;color:white;font-size:14px;background:#222;height:144px;">';
				insertText += '<div id="einsatz_details_stichwort" style="float:left;width:305px;color:black;background:khaki;padding: 4px 0px;padding-left:10px;margin-bottom:10px;">R1-TRAUMA</div>';
				insertText += '<div id="einsatz_details_meldung" style="float:left;width:305px;color:white;padding-left:10px;margin-bottom:10px;"><img src="img/einsatz_details_lupe.png" height="24px" /> Test</div>';
				insertText += '<div id="einsatz_details_ort" style="float:left;width:305px;color:white;padding-left:10px;margin-bottom:10px;"><img src="img/einsatz_details_glocke.png" height="24px" /> PLZ 700</div>';
			insertText += '</div>';
			
			
			insertText += '<div id="einsatz_details_fahrzeuge" style="width:313px;padding-left:2px;border-top:2px solid #444;float:left;color:white;font-size:16px;background:#222;height:144px;overflow:hidden;overflow-y:scroll;">';
				
			insertText += '</div>';
		insertText += '</div>';
		
		insertText += '<div id="einsatz_details_lagemeldungen" style="float:right;width:315px;color:white;font-size:16px;background:#222;height:288px;overflow:hidden;overflow-y:scroll;">';
		
		insertText += '</div>';

		
		document.getElementById("vehicle_einsatz_details").innerHTML = insertText;
					
		$.post("https://emergencydispatch/tablet_einsatz_details", JSON.stringify({
			number: enummer
		}));
		
		$("#einsatz_back").click(function (e) {
			e.preventDefault(); // Prevent form from submitting
			$("#vehicle_form").hide();
            $("#control_form").hide();
            $("#settings_form").hide();
            $("#vehicle_einsatz_details").hide();
            $("#tablet_form").show();
            $("#tablet_main").show();
            $("#emergencycall_form").hide();
			$("#tablet_gefwarn_menu").hide();
            $("#ivena_monitor_form").hide();
            $("#ivena_anmeldung_form").hide();
			return
		})	
	}
	
    $("#statusn").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
		BildschirmschonerDeaktivieren()
        $.post("https://emergencydispatch/status", JSON.stringify({
		  status: "N"
		}));
		clearTimeout(StatusSendenTimer); StatusSendenTimer = null;
		document.getElementById("sepura_mitteilung").innerHTML = "Mitteilung senden:<br />" + StatusText.statusN;
        document.getElementById("sepura_mitteilung").style.display = "block";
		
		clearTimeout(StatusErrorTimer); StatusErrorTimer = null;
		StatusErrorTimer = setTimeout(Mitteilung_Check, 4000)
        return
    })
	
	function Mitteilung_Check()
	{
		clearTimeout(StatusSendenTimer); StatusSendenTimer = null;
		clearTimeout(StatusErrorTimer); StatusErrorTimer = null;
		if (document.getElementById("sepura_mitteilung").style.display == "block")
		{
			if (document.getElementById("sepura_mitteilung").innerHTML.includes("Status senden:"))
			{
				document.getElementById("sepura_mitteilung").innerHTML = "Status konnte nicht zugestellt werden!";
			}
			else if (document.getElementById("sepura_mitteilung").innerHTML.includes("Mitteilung senden:"))
			{
				document.getElementById("sepura_mitteilung").innerHTML = "Mitteilung konnte nicht gesendet werden!";
			}
			StatusErrorTimer = setTimeout(function() { document.getElementById("sepura_mitteilung").style.display = "none"; clearTimeout(StatusErrorTimer); StatusErrorTimer = null; }, 2500)
		}
	}
	
    $("#status1").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
		BildschirmschonerDeaktivieren()
        $.post("https://emergencydispatch/status", JSON.stringify({
		  status: 1
		}));
		
		clearTimeout(StatusSendenTimer); StatusSendenTimer = null;
		document.getElementById("sepura_mitteilung").innerHTML = "Status senden:<br />" + StatusText.status1;
        document.getElementById("sepura_mitteilung").style.display = "block";
		
		clearTimeout(StatusErrorTimer); StatusErrorTimer = null;
		StatusErrorTimer = setTimeout(Mitteilung_Check, 4000)
		return
    })
    $("#status2").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
		BildschirmschonerDeaktivieren()
        $.post("https://emergencydispatch/status", JSON.stringify({
		  status: 2
		}));
		
		clearTimeout(StatusSendenTimer); StatusSendenTimer = null;
		document.getElementById("sepura_mitteilung").innerHTML = "Status senden:<br />" + StatusText.status2;
        document.getElementById("sepura_mitteilung").style.display = "block";
		
		clearTimeout(StatusErrorTimer); StatusErrorTimer = null;
		StatusErrorTimer = setTimeout(Mitteilung_Check, 4000)
        return
    })
    $("#status3").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
		BildschirmschonerDeaktivieren()
        $.post("https://emergencydispatch/status", JSON.stringify({
		  status: 3
		}));
		
		clearTimeout(StatusSendenTimer); StatusSendenTimer = null;
		document.getElementById("sepura_mitteilung").innerHTML = "Status senden:<br />" + StatusText.status3;
        document.getElementById("sepura_mitteilung").style.display = "block";
		
		clearTimeout(StatusErrorTimer); StatusErrorTimer = null;
		StatusErrorTimer = setTimeout(Mitteilung_Check, 4000)
        return
    })
    $("#status4").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
		BildschirmschonerDeaktivieren()
        $.post("https://emergencydispatch/status", JSON.stringify({
		  status: 4
		}));
		
		clearTimeout(StatusSendenTimer); StatusSendenTimer = null;
		document.getElementById("sepura_mitteilung").innerHTML = "Status senden:<br />" + StatusText.status4;
        document.getElementById("sepura_mitteilung").style.display = "block";
		
		clearTimeout(StatusErrorTimer); StatusErrorTimer = null;
		StatusErrorTimer = setTimeout(Mitteilung_Check, 4000)
        return
    })
    $("#status5").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
		BildschirmschonerDeaktivieren()
        $.post("https://emergencydispatch/status", JSON.stringify({
		  status: 5
		}));
		
		clearTimeout(StatusSendenTimer); StatusSendenTimer = null;
		document.getElementById("sepura_mitteilung").innerHTML = "Status senden:<br />" + StatusText.status5;
        document.getElementById("sepura_mitteilung").style.display = "block";
		
		clearTimeout(StatusErrorTimer); StatusErrorTimer = null;
		StatusErrorTimer = setTimeout(Mitteilung_Check, 4000)
        return
    })
    $("#status6").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
		BildschirmschonerDeaktivieren()
        $.post("https://emergencydispatch/status", JSON.stringify({
		  status: 6
		}));
		
		clearTimeout(StatusSendenTimer); StatusSendenTimer = null;
		document.getElementById("sepura_mitteilung").innerHTML = "Status senden:<br />" + StatusText.status6;
        document.getElementById("sepura_mitteilung").style.display = "block";
		
		clearTimeout(StatusErrorTimer); StatusErrorTimer = null;
		StatusErrorTimer = setTimeout(Mitteilung_Check, 4000)
        return
    })
    $("#status7").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
		BildschirmschonerDeaktivieren()
        $.post("https://emergencydispatch/status", JSON.stringify({
		  status: 7
		}));
		
		clearTimeout(StatusSendenTimer); StatusSendenTimer = null;
		document.getElementById("sepura_mitteilung").innerHTML = "Status senden:<br />" + StatusText.status7;
        document.getElementById("sepura_mitteilung").style.display = "block";
		
		clearTimeout(StatusErrorTimer); StatusErrorTimer = null;
		StatusErrorTimer = setTimeout(Mitteilung_Check, 4000)
        return
    })
    $("#status8").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
		BildschirmschonerDeaktivieren()
        $.post("https://emergencydispatch/status", JSON.stringify({
		  status: 8
		}));
		
		clearTimeout(StatusSendenTimer); StatusSendenTimer = null;
		document.getElementById("sepura_mitteilung").innerHTML = "Status senden:<br />" + StatusText.status8;
        document.getElementById("sepura_mitteilung").style.display = "block";
		
		clearTimeout(StatusErrorTimer); StatusErrorTimer = null;
		StatusErrorTimer = setTimeout(Mitteilung_Check, 4000)
        return
    })
    $("#status9").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
		BildschirmschonerDeaktivieren()
        $.post("https://emergencydispatch/status", JSON.stringify({
		  status: 9
		}));
		
		clearTimeout(StatusSendenTimer); StatusSendenTimer = null;
		document.getElementById("sepura_mitteilung").innerHTML = "Status senden:<br />" + StatusText.status9;
        document.getElementById("sepura_mitteilung").style.display = "block";
		
		clearTimeout(StatusErrorTimer); StatusErrorTimer = null;
		StatusErrorTimer = setTimeout(Mitteilung_Check, 4000)
        return
    })
    $("#status0").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
		BildschirmschonerDeaktivieren()
        $.post("https://emergencydispatch/status", JSON.stringify({
		  status: 0
		}));
		
		clearTimeout(StatusSendenTimer); StatusSendenTimer = null;
		document.getElementById("sepura_mitteilung").innerHTML = "Status senden:<br />" + StatusText.status0;
        document.getElementById("sepura_mitteilung").style.display = "block";
		
		clearTimeout(StatusErrorTimer); StatusErrorTimer = null;
		StatusErrorTimer = setTimeout(Mitteilung_Check, 4000)
        return
    })
    $("#dme_show_hide").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
		BildschirmschonerDeaktivieren()
        $.post("https://emergencydispatch/dme_show_hide", JSON.stringify({
	
		}));
		
        return
    })
    $("#radio_on_off").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
		BildschirmschonerDeaktivieren()
        $.post("https://emergencydispatch/funk_an_aus", JSON.stringify({
	
		}));
		
        return
    })
    $("#funkkanal_hoch").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
		BildschirmschonerDeaktivieren()
        $.post("https://emergencydispatch/funkkanal_hoch", JSON.stringify({
	
		}));
        return
    })
    $("#einzelruf_stop").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
		
		BildschirmschonerDeaktivieren()
		
		if (SDSListe == true)
		{
			SDSListe = false;
			
			document.getElementById("sepura_sds_list").innerHTML = "";
			document.getElementById("sepura_sds_list").style.display = "none";
			
			$.post("https://emergencydispatch/sepura_klick_sound", JSON.stringify({
		
			}));
		}
		else
		{
			$.post("https://emergencydispatch/einzelruf_stop", JSON.stringify({
		
			}));
		}
		
        return
    })
    $("#einzelruf_take").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
		BildschirmschonerStop();
        $.post("https://emergencydispatch/einzelruf_take", JSON.stringify({
	
		}));
        return
    })
    $("#funkart_wechseln").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
		BildschirmschonerDeaktivieren()
        
		if (SDSOffen == true)
		{
			document.getElementById("sepura_sds_list").style.display = "none";
			document.getElementById("sepura_sds_list_text").style.display = "block";
			document.getElementById("sepura_sds").style.display = "none";
			document.getElementById("sepura_sds_bestaetigen").style.display = "none";
			document.getElementById("funkkanal_tmo_dmo").style.display = "block";
			
			SDSOffen = false;
			$.post("https://emergencydispatch/sepura_klick_sound", JSON.stringify({
				
			}));
		}
		else
		{
			$.post("https://emergencydispatch/funkart_wechseln", JSON.stringify({
		
			}));
		}
        return
    })
    $("#sepura_sds_button").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
        
		if (SDSOffen == false)
		{
			BildschirmschonerDeaktivieren()
			$.post("https://emergencydispatch/sds_list", JSON.stringify({
				
			}));
		}
        return
    })
    $("#funkkanal_runter").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
		BildschirmschonerDeaktivieren()
        $.post("https://emergencydispatch/funkkanal_runter", JSON.stringify({
	
		}));
        return
    })
    $("#lst_funkkanal_hoch").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
        $.post("https://emergencydispatch/funkkanal_hoch", JSON.stringify({
	
		}));
        return
    })
    $("#lst_funkkanal_runter").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
        $.post("https://emergencydispatch/funkkanal_runter", JSON.stringify({
	
		}));
        return
    })
    $("#statuseinzel").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
		BildschirmschonerDeaktivieren()
        $.post("https://emergencydispatch/status", JSON.stringify({
		  status: "#"
		}));
		clearTimeout(StatusSendenTimer); StatusSendenTimer = null;
		document.getElementById("sepura_mitteilung").innerHTML = "Mitteilung senden:<br />" + StatusText.statusR;
        document.getElementById("sepura_mitteilung").style.display = "block";
		
		clearTimeout(StatusErrorTimer); StatusErrorTimer = null;
		StatusErrorTimer = setTimeout(Mitteilung_Check, 4000)
        return
    })
    $("#btn_einsatzort").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
        $.post("https://emergencydispatch/funk_einsatzort", JSON.stringify({

		}));
        return
    })
    $("#statuslst").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
        return
    })
    $("#melder_bestaetigen").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
        $.post("https://emergencydispatch/melder_reset", JSON.stringify({
		}));
        return
    })
    $("#dme_bestaetigen").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
        $.post("https://emergencydispatch/dme_reset", JSON.stringify({
		}));
        return
    })
    $("#dme_aus").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
        $.post("https://emergencydispatch/dme_aus", JSON.stringify({
		}));
        return
    })
    $("#dme_hide").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
        $.post("https://emergencydispatch/dme_hide", JSON.stringify({
		}));
        return
    })
    $("#melder_hide").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
        $.post("https://emergencydispatch/melder_hide", JSON.stringify({
		}));
        return
    })
    $("#entervehicle").click(function (e) {
		if (IsVehicle == true)
		{
			$.post("https://emergencydispatch/vehicle_left", JSON.stringify({
			}));
			
			if(AlarmPlayer != null)
			{
				AlarmPlayer.pause();
				AlarmPlayer = null;
			}

			if(AlarmBlink != null)
			{
				clearInterval(AlarmBlink);
				DMEAlarmAktiv = false;
				document.getElementById("melder_text").style.background = DMEBackground		
				AlarmBlink = null
			}
		}
		else if (AccessVehicle == true && IsControl == false)
		{
			if (HasRadio == true)
			{
				$("#tablet_form").hide();
				$("#emergencycall_form").hide();
				$("#tablet_gefwarn_menu").hide();
				$("#vehicle_form").show();
				$("#tablet_gefwarn_menu").hide();
				$('#vehicle_form').empty().append('');
				
				$.post("https://emergencydispatch/entervehicle", JSON.stringify({
				}));
			}	
			else
			{
				$("#tablet_error").show();
				NoAccess = setTimeout(DisableError, 3500);
			}		
		}
		else
		{
			$("#tablet_error").show();
			NoAccess = setTimeout(DisableError, 3500);
		}
		e.preventDefault(); // Prevent form from submitting
        return;
    })
    $("#tablet_admin").click(function (e) {		
		if (AccessAdmin == true)
		{
			$.post("https://emergencydispatch/enter_admin", JSON.stringify({
			}));
		}
		else
		{
			$("#tablet_error").show();
			NoAccess = setTimeout(DisableError, 3500);
		}
        e.preventDefault(); // Prevent form from submitting
        return
    })
    $("#tablet_settings").click(function (e) {		
		$.post("https://emergencydispatch/tablet_settings", JSON.stringify({
		}));
        e.preventDefault(); // Prevent form from submitting
        return
    })
	
    $("#entercontrol").click(function (e) {		
		if (IsControl == true)
		{
			IsControl = false;
			 $.post("https://emergencydispatch/exit_ctl", JSON.stringify({
			}));
		}
		else if (AccessControl == true && IsVehicle == false)
		{
			if (HasRadio == true)
			{
				IsControl = true;
				$.post("https://emergencydispatch/enter_ctl", JSON.stringify({
				}));
			}	
			else
			{
				$("#tablet_error").show();
				NoAccess = setTimeout(DisableError, 3500);
			}		
		}
		else
		{
			$("#tablet_error").show();
			NoAccess = setTimeout(DisableError, 3500);
		}
        e.preventDefault(); // Prevent form from submitting
        return
    })
    $("#emergencycall").click(function (e) {
		EmPos = 1;
		EmPosY = 150;
		EmPosX = "20%";
		
		$("#tablet_call_emergency_div").show();
		$("#tablet_call_question_div").hide();	
		$("#tablet_gefwarn_menu").hide();
		document.getElementById("emergencycall_question").style.border="0px solid white";
		document.getElementById("emergencycall_emergency").style.border="1px solid white";
		
        e.preventDefault(); // Prevent form from submitting
        $.post("https://emergencydispatch/emergencycall", JSON.stringify({
		}));
        return
    })
    $("#gefwarn").click(function (e) {
        e.preventDefault(); // Prevent form from submitting
		
		document.getElementById("tablet_form").style.display = "none";
		document.getElementById("tablet_gefwarn_menu").style.display = "";
				
        $.post("https://emergencydispatch/gefwarn_laden", JSON.stringify({}));
        return
    })
    $("#dme_mute").click(function (e) {				
        e.preventDefault(); // Prevent form from submitting
        $.post("https://emergencydispatch/dme_mute", JSON.stringify({
		}));
        return
    })
    $("#melder_mute").click(function (e) {				
        e.preventDefault(); // Prevent form from submitting
        $.post("https://emergencydispatch/melder_mute", JSON.stringify({
		}));
        return
    })
	
    $("#dme_text_1_avaible").click(function (e) {				
        e.preventDefault(); // Prevent form from submitting
        $.post("https://emergencydispatch/dme_avaible", JSON.stringify({
			status: 1
		}));
        return
    })
	
    $("#dme_text_2_avaible").click(function (e) {				
        e.preventDefault(); // Prevent form from submitting
        $.post("https://emergencydispatch/dme_avaible", JSON.stringify({
			status: 2
		}));
        return
    })
	
    $("#dme_text_3_avaible").click(function (e) {				
        e.preventDefault(); // Prevent form from submitting
        $.post("https://emergencydispatch/dme_avaible", JSON.stringify({
			status: 3
		}));
        return
    })

	document.getElementById("leitstelle_haupt_verschieben").addEventListener('mousedown', function(e) {
		LeitstelleHauptMouseDown = true;
		offset = [
			$('#leitstelle_haupt_verschieben').offset().left - e.clientX,
			$('#leitstelle_haupt_verschieben').offset().top - e.clientY
		];
	}, true);

	document.getElementById("ivena_monitor_overview_verschieben").addEventListener('mousedown', function(e) {
		IvenaMonitorMouseDown = true;
		offset = [
			$('#ivena_monitor_overview_verschieben').offset().left - e.clientX,
			$('#ivena_monitor_overview_verschieben').offset().top - e.clientY
		];
	}, true);
	
	function DisableError()
	{
		$("#tablet_error").hide();
		NoAccess = clearTimeout(NoAccess);
		NoAccess = null;
	}
	
	$("#btn_ctl_map").click(function (e) {						
		e.preventDefault(); // Prevent form from submitting
		
		$.post("https://emergencydispatch/leitstelle_open_map", JSON.stringify({
			  
		}));
							
		return
	})
	$("#ctl_overview_vehicle").click(function (e) {						
		e.preventDefault(); // Prevent form from submitting
				
		$.post("https://emergencydispatch/leitstelle_vehicle_overview", JSON.stringify({
				  
		}));
						
		return
	})
	$("#new_temp_veh").click(function (e) {		
		e.preventDefault(); // Prevent form from submitting
				
		$.post("https://emergencydispatch/leitstelle_temp_vehicle", JSON.stringify({
		}));
							
		return
	})
		
	$("#btn_liste_ehrenamt").click(function (e) {	
		LeitstelleEhrenamtFormular();
		e.preventDefault(); // Prevent form from submitting
		$.post("https://emergencydispatch/liste_ehrenamt_anfordern", JSON.stringify({
		}));
			
		return
	})
			
	$("#dispatch_archive").click(function (e) {				
		e.preventDefault(); // Prevent form from submitting
		$.post("https://emergencydispatch/einsatzarchiv_laden", JSON.stringify({
		}));
		return
	})
	$("#new_dispatch").click(function (e) {				
		e.preventDefault(); // Prevent form from submitting
		Neuer_Einsatz = true;
		LeitstelleEinsatzdaten("Neuer Einsatz", null, null, null, null, null, null);
		return
	})
		
	$("#dispatchlist").click(function (e) {				
		e.preventDefault(); // Prevent form from submitting
		EinsatzlisteLaden = true;
		$.post("https://emergencydispatch/einsatzliste_laden", JSON.stringify({
		}));
		return
	})
	$("#new_message").click(function (e) {				
		e.preventDefault(); // Prevent form from submitting
		LeitstelleSDSFormular();
		$.post("https://emergencydispatch/ctl_new_message_freiwillig", JSON.stringify({
		}));
		$.post("https://emergencydispatch/ctl_new_message", JSON.stringify({
		}));
		return
	})
	$("#overview_status").click(function (e) {				
		e.preventDefault(); // Prevent form from submitting
		$.post("https://emergencydispatch/overview_status", JSON.stringify({
		}));
		return
	})
		
	$("#dispatcher_status_avaible").click(function (e) {		
		e.preventDefault(); // Prevent form from submitting
		$.post("https://emergencydispatch/dispatcher_status", JSON.stringify({
			status: "darkgreen",
			assistance: false
		}));
		return
	})
	$("#dispatcher_status_afk").click(function (e) {		
		e.preventDefault(); // Prevent form from submitting
		$.post("https://emergencydispatch/dispatcher_status", JSON.stringify({
			status: "orange",
			assistance: false
		}));
		return
	})
	$("#dispatcher_status_busy").click(function (e) {		
		e.preventDefault(); // Prevent form from submitting
		$.post("https://emergencydispatch/dispatcher_status", JSON.stringify({
			status: "darkred",
			assistance: false
		}));
		return
	})
	$("#dispatcher_status_assistance").click(function (e) {		
		e.preventDefault(); // Prevent form from submitting
		$.post("https://emergencydispatch/dispatcher_status", JSON.stringify({
			status: "#7393B3",
			assistance: true
		}));
		return
	})
	$("#leitstelle_anruf_ui_auflegen").click(function (e) {
		e.preventDefault(); // Prevent form from submitting
		
		if (e.target.style.background != "rgb(51, 51, 51)")
		{	
			$.post("https://emergencydispatch/emergencycall_stop", JSON.stringify({
				cursor: false
			}));
		}
		return
	})
	$("#leitstelle_anruf_ui_halten").click(function (e) {
		e.preventDefault(); // Prevent form from submitting
		
		if (e.target.style.background != "rgb(51, 51, 51)")
		{	
			if (document.getElementById("leitstelle_anruf_ui_weiterleiten").style.background != "rgb(51, 51, 51)")
			{
				document.getElementById("leitstelle_anruf_ui_weiterleiten").style.background = "#333"
				document.getElementById("leitstelle_anruf_ui_auflegen").style.background = "#333"
			}
			else
			{
				document.getElementById("leitstelle_anruf_ui_weiterleiten").style.background = "#006400"
				document.getElementById("leitstelle_anruf_ui_auflegen").style.background = "#8B0000"
			}
			
			$.post("https://emergencydispatch/emergencycall_hold", JSON.stringify({
					
			}));
		}
		return
	})
	$("#button_ivena_anmeldung").click(function (e) {
		e.preventDefault(); // Prevent form from submitting
		
		$('#tablet_form').fadeOut();
		$('#ivena_anmeldung_form').fadeIn();
		$('#ivena_anmeldung_form_anmeldung').show();
		$('#ivena_anmeldung_form_anmeldung2').show();
		$('#ivena_anmeldung_form_krankenhaus_auswahl').hide();	
		document.getElementById("ivena_anmeldung_form_diagnose_auswahl").style.display = "none";
		
		document.getElementById("ivena_anmeldung_form_sk1_optionen").style.visibility = 'hidden'
		document.getElementById("ivena_anmeldung_form_dringlichkeit").innerHTML = ''
		document.getElementById("ivena_anmeldung_form_diagnose").value = ''
		document.getElementById("ivena_anmeldung_form_freitext").value = ''
		document.getElementById("ivena_anmeldung_form_alter").value = ''
		document.getElementById("ivena_anmeldung_form_anlass").value = 'k.A.'
		document.getElementById("ivena_anmeldung_form_infekt").value = 'nein'
		document.getElementById("ivena_anmeldung_form_arzt").value = 'N-'
		document.getElementById("ivena_anmeldung_form_schockraum").value = 'S-'
		document.getElementById("ivena_anmeldung_form_herzkatheter").value = 'H-'
		document.getElementById("ivena_anmeldung_form_reanimiert").value = 'R-'
		document.getElementById("ivena_anmeldung_form_beatmet").value = 'B-'
		return
	})
	$("#button_ivena_monitor").click(function (e) {
		e.preventDefault(); // Prevent form from submitting
					
		$.post("https://emergencydispatch/ivena_monitor_laden", JSON.stringify({					
		}));
		
		return
	})
	$("#ivena_anmeldung_form_diagnose").click(function (e) {
		e.preventDefault(); // Prevent form from submitting
				
		$('#ivena_anmeldung_form_anmeldung').fadeOut();
		$('#ivena_anmeldung_form_anmeldung2').fadeOut();
		$('#ivena_anmeldung_form_diagnose_auswahl').fadeIn();
		
		return
	})
	$("#ivena_anmeldung_form_button_kh").click(function (e) {
		e.preventDefault(); // Prevent form from submitting
				
		if (document.getElementById("ivena_anmeldung_form_alter").value == "" || document.getElementById("ivena_anmeldung_form_dringlichkeit").value == "" || document.getElementById("ivena_anmeldung_form_diagnose").value == "")
		{ return; }
						
		$.post("https://emergencydispatch/anmeldung_kh_auswahl_laden", JSON.stringify({					
		}));
		
		return
	})
	
	$("#ivena_monitor_form_anmelden").click(function (e) {
		if (document.getElementById("ivena_monitor_form_hospital_liste").value == "")
		{ return }
	
		$.post("https://emergencydispatch/ivena_monitor_anmelden", JSON.stringify({	
			hospital: document.getElementById("ivena_monitor_form_hospital_liste").value
		}));				
	})
	$("#ivena_monitor_form_abmelden").click(function (e) {		
		$.post("https://emergencydispatch/ivena_monitor_abmelden", JSON.stringify({					
		}));		
	})
	$("#ivena_monitor_form_voranmeldungen").click(function (e) {		
		$.post("https://emergencydispatch/ivena_monitor_voranmeldungen", JSON.stringify({					
		}));		
	})
	
	$("#ivena_anmeldung_form_back").click(function (e) {
		e.preventDefault(); // Prevent form from submitting
		$("#vehicle_form").hide();
        $("#control_form").hide();
        $("#settings_form").hide();
        $("#vehicle_einsatz_details").hide();
        $("#tablet_form").show();
        $("#tablet_main").show();
        $("#emergencycall_form").hide();
		$("#tablet_gefwarn_menu").hide();
        $("#ivena_monitor_form").hide();
        $("#ivena_anmeldung_form").hide();
		return
	})
	$("#ivena_monitor_form_back").click(function (e) {
		e.preventDefault(); // Prevent form from submitting
		$("#vehicle_form").hide();
        $("#control_form").hide();
        $("#settings_form").hide();
        $("#vehicle_einsatz_details").hide();
        $("#tablet_form").show();
        $("#tablet_main").show();
        $("#emergencycall_form").hide();
		$("#tablet_gefwarn_menu").hide();
        $("#ivena_monitor_form").hide();
        $("#ivena_anmeldung_form").hide();
		return
	})
	$("#ivena_anmeldung_form_kh_back").click(function (e) {
		e.preventDefault(); // Prevent form from submitting
		$('#ivena_anmeldung_form_anmeldung').fadeIn();
		$('#ivena_anmeldung_form_anmeldung2').fadeIn();
		$('#ivena_anmeldung_form_krankenhaus_auswahl').fadeOut();
		return
	})
	$("#ivena_monitor_big_back").click(function (e) {
		e.preventDefault(); // Prevent form from submitting
		$('#ivena_monitor_big').fadeOut();
		$.post('https://emergencydispatch/focusfalse', JSON.stringify({}));
		return
	})
	$("#ivena_monitor_overview_kh").click(function (e) {
		e.preventDefault(); // Prevent form from submitting
		$.post('https://emergencydispatch/ivena_monitor_big', JSON.stringify({}));
		return
	})
	$("#ivena_monitor_form_voranmeldungen").click(function (e) {
		e.preventDefault(); // Prevent form from submitting
		$.post('https://emergencydispatch/ivena_monitor_big', JSON.stringify({}));
		return
	})
	
	document.getElementById("leitstelle_dispatcher_pos").addEventListener("change", function()
	{
		$.post('https://emergencydispatch/dispatcher_job', JSON.stringify({
			action: document.getElementById("leitstelle_dispatcher_pos").value
		}));		
	});	
	
	document.getElementById("ivena_anmeldung_form_dringlichkeit").addEventListener("change", function()
	{
		if (document.getElementById("ivena_anmeldung_form_dringlichkeit").value == "1")
		{ document.getElementById("ivena_anmeldung_form_sk1_optionen").style.visibility = "visible"; }
		else
		{ document.getElementById("ivena_anmeldung_form_sk1_optionen").style.visibility = "hidden"; }
	});	
		
	$("#emergencycall_back").click(function (e) {
		e.preventDefault(); // Prevent form from submitting
		$("#vehicle_form").hide(); $("#control_form").hide(); $("#settings_form").hide();
		$("#vehicle_einsatz_details").hide(); $("#tablet_form").show(); $("#tablet_main").show();
		$("#emergencycall_form").hide(); $("#ivena_monitor_form").hide(); $("#ivena_anmeldung_form").hide();
		$("#tablet_gefwarn_menu").hide();
		return
	})
		
	$("#emergencycall_question").click(function (e) {
		e.preventDefault(); // Prevent form from submitting
		$("#tablet_call_emergency_div").hide();
		$("#tablet_call_question_div").show();
		document.getElementById("emergencycall_question").style.border="1px solid white";
		document.getElementById("emergencycall_emergency").style.border="0px solid white";
		return
	})
		
	$("#emergencycall_emergency").click(function (e) {
		e.preventDefault(); // Prevent form from submitting
		$("#tablet_call_emergency_div").show();
		$("#tablet_call_question_div").hide();		
		document.getElementById("emergencycall_question").style.border="0px solid white";
		document.getElementById("emergencycall_emergency").style.border="1px solid white";
		return
	})
	
	$("#voice_ui_volume").change(function (e) {
		e.preventDefault(); // Prevent form from submitting
		$.post('https://emergencydispatch/voice_volume', JSON.stringify({
			volume: document.getElementById("voice_ui_volume").value			
		}));
		
		return
	})
	
	$("#anruf_ui_volume").change(function (e) {
		e.preventDefault(); // Prevent form from submitting
		if (AnrufPlayer != null)
		{
			AnrufPlayer.volume(document.getElementById("anruf_ui_volume").value / 100)
		}
		
		return
	})
		
	$("#phone_deny").click(function (e) {
		e.preventDefault(); // Prevent form from submitting
		$.post("https://emergencydispatch/emergencycall_stop", JSON.stringify({
			cursor: true
		}));
		document.getElementById("phone").style.display = "none"
		return
	})
	$("#phone_accept").click(function (e) {
		e.preventDefault(); // Prevent form from submitting
		$.post("https://emergencydispatch/phone_accept", JSON.stringify({
		}));
		return
	})
	
	for (var i = 0; i < 10; i++)
	{
		$("#leitstelle_phone_" + i).click(function (e) {
			e.preventDefault(); // Prevent form from submitting
			
			document.getElementById("leitstelle_phone_number").value += e.target.innerHTML			
			return
		})
	}
	$("#leitstelle_anruf_ui_tastenfeld").click(function (e) {
		e.preventDefault(); // Prevent form from submitting
		if (document.getElementById("leitstelle_tastenfeld").style.display == "none")
		{ $("#leitstelle_tastenfeld").fadeIn(); setTimeout(function() {document.getElementById("leitstelle_tastenfeld").style.display = "";}, 200) }
		else
		{ $("#leitstelle_tastenfeld").fadeOut(); setTimeout(function() {document.getElementById("leitstelle_tastenfeld").style.display = "none";}, 200) }
		return
	})
	$("#leitstelle_anruf_ui_anrufliste").click(function (e) {
		e.preventDefault(); // Prevent form from submitting
		$.post("https://emergencydispatch/leitstelle_anrufliste", JSON.stringify({}));
		return
	})
	$("#leitstelle_phone_hide").click(function (e) {
		e.preventDefault(); // Prevent form from submitting
		$("#leitstelle_tastenfeld").fadeOut(); setTimeout(function() {document.getElementById("leitstelle_tastenfeld").style.display = "none";}, 200)
		return
	})
	$("#leitstelle_phone_clear").click(function (e) {
		e.preventDefault(); // Prevent form from submitting
		document.getElementById("leitstelle_phone_number").value = ""
		return
	})
	$("#leitstelle_phone_call").click(function (e) {
		e.preventDefault(); // Prevent form from submitting
		if (document.getElementById("leitstelle_phone_number").value != "")
		{
			$.post("https://emergencydispatch/leitstelle_anrufer_anrufen", JSON.stringify({
				phone: document.getElementById("leitstelle_phone_number").value
			}));
		}
		document.getElementById("leitstelle_phone_number").value = "";
		return
	})
})
