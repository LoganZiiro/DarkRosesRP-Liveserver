$(document).ready(function () {
	// Debug: Bildänderungen überwachen
	window.logImageEvents = false;  // Changed from true to false

	function logImageEvent(message) {
		if (window.logImageEvents) {
			console.log("[IMAGE EVENT]", message);
		}
	}

	function resetPlayerImageStyles($img) {
		if (!$img || $img.length === 0) return;
		$img.css({
			width: "",
			height: "",
			"max-width": "",
			"max-height": "",
			"object-fit": "",
			"object-position": ""
		});
	}

	function captureImageBounds($img) {
		if (!$img || $img.length === 0) return { width: 0, height: 0 };

		var rect = $img[0].getBoundingClientRect ? $img[0].getBoundingClientRect() : { width: 0, height: 0 };
		var width = rect.width || 0;
		var height = rect.height || 0;

		if (!width) {
			var cssWidth = parseFloat($img.css("width"));
			if (!isNaN(cssWidth) && cssWidth > 0) {
				width = cssWidth;
			}
		}

		if (!height) {
			var cssHeight = parseFloat($img.css("height"));
			if (!isNaN(cssHeight) && cssHeight > 0) {
				height = cssHeight;
			}
		}

		if (!width) {
			width = $img.width() || $img.data("fallbackWidth") || 0;
		}

		if (!height) {
			height = $img.height() || $img.data("fallbackHeight") || 0;
		}

		if (width > 0) {
			$img.data("fallbackWidth", width);
		}
		if (height > 0) {
			$img.data("fallbackHeight", height);
		}

		return { width: width || 0, height: height || 0 };
	}

	function applyImageClamp($img, bounds) {
		if (!$img || $img.length === 0) return;

		var cssUpdates = {
			"object-fit": "cover",
			"object-position": "center"
		};

		if (bounds && bounds.width) {
			cssUpdates.width = bounds.width + "px";
			cssUpdates["max-width"] = bounds.width + "px";
		}

		if (bounds && bounds.height) {
			cssUpdates.height = bounds.height + "px";
			cssUpdates["max-height"] = bounds.height + "px";
		}

		$img.css(cssUpdates);
	}

	// Überwache alle Änderungen an Bildelementen
	$(document).on("DOMNodeInserted", function(e) {
		if (e.target.nodeName === "IMG") {
			logImageEvent("Image inserted: " + e.target.id);
		}
	});

	var selectedLicenses = []
	var targetLicenses = []
	var currentIdentifier = ""
	var showString = ""
	var deleteString = ""
	var subtitleString = ""
	var clickTo = ""
	closeAll()
	// changeLanguage()
	$.getJSON("config.json", function (json) {
		for (const [primKey, primvalue] of Object.entries(json)) {
			const prefix = primKey.substring(0, 2);
			for (const [key, value] of Object.entries(primvalue)) {
				$(`#${prefix}_${key}`).html(value);
			}
			if (primKey == "menu") {
				showString = primvalue["show"]
				deleteString = primvalue["delete"]
				subtitleString = primvalue["subtitle"]
				$('#openLicenseMenu').text(primvalue["openLicenseMenu"]);
				$('.titleDoc').text(primvalue["documents"]);
				$('.titleSubDoc').text(primvalue["documentsSubtitle"]);
				$('#myDocuments').text(primvalue["myDocuments"]);
				$('#savedDocuments').text(primvalue["savedDocuments"]);
			}

			if (primKey == "giveLicenseMenu") {
				$("#verticalTitle").text(primvalue["title"]);
				$("#giveLicensesTitle").text(primvalue["giveTo"]);
				$("#accept").text(primvalue["accept"]);
				$("#abort").text(primvalue["abort"]);
				clickTo = primvalue["assign"]
			}

		}
	});

	window.addEventListener('message', (event) => {
		const data = event.data
		switch (data.type) {
			case "showCard":
				showCard(data.card, data.data)
				break;
			case "closeAll":
				closeAll()
				break;
			case "closeCard":
				$(`#${data.card}`).hide();
				break;
			case "openMenu":
				openMenu(data.ownedDocs, data.savedDocs, data.giveableLicenses)
				break;
			case "hideMenu":
				$('#menu').hide();
				break;
			case "showMenu":
				$('#menu').show();
				break;
			case "refreshSavedDocs":
				refreshSavedDocs(data.datas)
				break;
			case "setName":
				selectedLicenses = []
				for (const i in data.targetLicenses) {
					const v = data.targetLicenses[i];
					var elem = $("#licenses").find(`[data-type='${v.type}']`)
					selectedLicenses.push(v.type)
					if (elem.text() != "") {
						elem.find("i").text("check_circle")
						elem.toggleClass("selected")
					} 
				}
				currentIdentifier = data.identifier
				var string = $('#giveLicensesTitle').text();
				$('#giveLicensesTitle').text(string.replace("NAMEPLACEHOLDER", data.name));
				$('#licensesMenu').show();
				$('#menu').hide();
				break;
			case "setCardLocation":
				const list = document.getElementsByClassName("sect")
				while (list.length != 0) {
					list[0].className = data.position
				}
				break;
			default:
				console.log("The type is not registered");
				break;
		}
	})

	$('#savedDocuments').click(function (e) {
		$("#myDocumentsList").hide()
		$("#savedDocumentsList").show()
		$("#myDocuments").removeClass("selected");
		$(this).addClass("selected")
	});

	$('#myDocuments').click(function (e) {
		$("#savedDocumentsList").hide()
		$("#myDocumentsList").show()
		$("#savedDocuments").removeClass("selected");
		$(this).addClass("selected")
	});

	$('#closeBtn').click(function (e) {
		$("#menu").hide()
		$.post('http://DarkRoses_Ausweise/closeMenu');
	});

	$('#openLicenseMenu').click(function (e) {
		$.post('http://DarkRoses_Ausweise/openLicenseMenu');
	});

	$('#accept').click(function (e) {
		$.post('http://DarkRoses_Ausweise/addLicenses', JSON.stringify({ licenses: selectedLicenses, identifier: currentIdentifier }));
		$('#licensesMenu').hide();
		$('#menu').show();
		selectedLicenses = []
		currentIdentifier = ""

		const elem = document.getElementById("licenses")
		const list = elem.getElementsByClassName("selected")
		while (list.length != 0) {
			$('#licenses').find(".selected").find("i").text("lens");
			list[0].className = "license"
		}
		$.post('http://DarkRoses_Ausweise/removeBlur');
	});

	$('#abort').click(function (e) {
		$('#licensesMenu').hide();
		$('#menu').show();
		selectedLicenses = []
		currentIdentifier = ""
		const elem = document.getElementById("licenses")
		const list = elem.getElementsByClassName("selected")
		while (list.length != 0) {
			$('#licenses').find(".selected").find("i").text("lens");
			list[0].className = "license"
		}
		$.post('http://DarkRoses_Ausweise/removeBlur');
	});
	
	function showCard(card, data) {
		logImageEvent("Showing card: " + card + " with data: " + JSON.stringify(data));
		
		$("#" + card).show();
		var prefix = "#" + card.substring(0, 2) + "_"
		
		// Setze alle Daten außer playerImage
		for (const v in data) {
			if (v !== "playerImage") {
				$(prefix + v).html(data[v]);
			}
		}
		
		// Standard-Bilderlogik für das Geschlecht
		var sexImgElement = $(prefix + "sexImg");
		if (sexImgElement.length > 0) {
			resetPlayerImageStyles(sexImgElement);
			// Setze erst das Standard-Geschlechtsbild
			if (card != "businessCard") {
				if (data["sex"] == "M") {
					sexImgElement.attr("src", "./img/male.png");
				} else {
					sexImgElement.attr("src", "./img/female.png");
				}
			} else {
				// Business Card Hintergrund
				if (data["sex"] == "M") {
					$("#businessCard").css("background-image", "url('./img/bu_male.png')");
				} else {
					$("#businessCard").css("background-image", "url('./img/bu_female.png')");
				}
			}
		}
		
		// Setze das benutzerdefinierte Bild mit Verzögerung, wenn vorhanden
		if (data["playerImage"] && data["playerImage"].trim() !== "") {
			setTimeout(function() {
				loadCustomPlayerImage(card, data["playerImage"]);
			}, 100);
		}
	}
	
	// Neue Funktion zum Laden und Einsetzen des benutzerdefinierten Bildes
	function loadCustomPlayerImage(card, imageUrl) {
		if (!imageUrl || imageUrl === "") return;
		
		logImageEvent("Loading custom image for " + card + ": " + imageUrl);
		
		var prefix = "#" + card.substring(0, 2) + "_";
		var sexImgElement = $(prefix + "sexImg");
		
		if (sexImgElement.length > 0) {
			// Cache-Busting-Parameter hinzufügen
			var cacheBuster = "?nocache=" + new Date().getTime();
			var fullUrl = imageUrl + cacheBuster;
			var fallbackBounds = captureImageBounds(sexImgElement);
			
			// Bild vorladen und dann einsetzen
			var img = new Image();
			img.onload = function() {
				logImageEvent("Custom image loaded successfully");
				
				// Bild mehrfach setzen, um sicherzustellen, dass es angezeigt wird
				sexImgElement.attr("src", fullUrl);
				applyImageClamp(sexImgElement, fallbackBounds);
				
				// Mehrere Versuche mit zunehmender Verzögerung
				for (let i = 1; i <= 5; i++) {
					setTimeout(function() {
						sexImgElement.attr("src", fullUrl);
						applyImageClamp(sexImgElement, fallbackBounds);
						logImageEvent("Setting image attempt " + i);
					}, i * 100);
				}
			};
			
			img.onerror = function() {
				logImageEvent("Failed to load custom image: " + imageUrl);
				// Fallback zum Standard-Geschlechtsbild - nichts tun, da es bereits gesetzt ist
			};
			
			img.src = fullUrl;
		}
	}

	function closeAll() {
		$('#idcard').hide();
		$('#visa').hide();
		$('#drive').hide();
		$('#hunting').hide();
		$('#fly').hide();
		$('#boat').hide();
		$('#md').hide();
		$('#pd').hide();
		$('#weapon').hide();
		$('#lawyer').hide();
		$('#businessCard').hide();
		$('#menu').hide();
		$('#licensesMenu').hide();
	}

	function refreshSavedDocs(savedDocs) {
		var savedDocsString = ""
		$('#savedDocumentsList').html("");

		for (const i in savedDocs) {
			const v = savedDocs[i];

			savedDocsString += `
				<div class="document white madeTommyRegular noMarginPadding" data-type="${v.type}" data-id="${v.id}">
					<div id="titleDiv">
						<p id="title" class="noMarginPadding">${v.label}</p>
						<p id="subtitle" class="noMarginPadding">${v.timestamp}</p>
					</div>
					<img src="./img/${v.type}Preview.png" class="noMarginPadding">
					<p id="button" class="noMarginPadding delete">${deleteString}</p>
				</div>`

			$('#savedDocumentsList').html(savedDocsString);

			$('.delete').click(function (e) {
				$.post('http://DarkRoses_Ausweise/delete', JSON.stringify({ id: $(this).parent().data("id") }));
				$(this).parent().remove();
			});

			$('.document').click(function (e) {
				if ($(e.target).text() != $(this).find(".delete").text()) {
					$('#menu').hide();
					$.post('http://DarkRoses_Ausweise/showMe', JSON.stringify({ type: $(this).data("type"), id: $(this).parent().data("id") }));
				}
			});
		}
	}


	function openMenu(ownedDocs, savedDocs, giveableLicenses, targetLicenses) {
		$('#savedDocumentsList').hide();
		$('#myDocumentsList').show();
		$("#myDocuments").addClass("selected");
		$("#savedDocuments").removeClass("selected")
		var myDocumentsString = ""
		var savedDocsString = ""

		for (const i in ownedDocs) {
			const v = ownedDocs[i];

			myDocumentsString += `
			<div class="document white madeTommyRegular noMarginPadding" data-type="${v.type}">
				<div id="titleDiv">
					<p id="title" class="noMarginPadding">${v.label}</p>
					<p id="subtitle" class="noMarginPadding">${subtitleString}</p>
				</div>
				<img src="./img/${v.type}Preview.png" class="noMarginPadding">
				<p id="button" class="noMarginPadding show">${showString}</p>
			</div>`

			$('#myDocumentsList').html(myDocumentsString);

			$('.show').click(function (e) {
				$.post('http://DarkRoses_Ausweise/showOther', JSON.stringify({ type: $(this).parent().data("type") }));
			});

			$('.document').click(function (e) {
				if ($(e.target).text() != $(this).find(".delete").text() && $(this).find(".show").text() != $(e.target).text()) {
					$('#menu').hide();
					$.post('http://DarkRoses_Ausweise/showMe', JSON.stringify({ type: $(this).data("type") }));
				}
			});
		}

		for (const i in savedDocs) {
			const v = savedDocs[i];

			savedDocsString += `
					<div class="document white madeTommyRegular noMarginPadding" data-type="${v.type}" data-id="${v.id}">
						<div id="titleDiv">
							<p id="title" class="noMarginPadding">${v.label}</p>
							<p id="subtitle" class="noMarginPadding">${v.timestamp}</p>
						</div>
						<img src="./img/${v.type}Preview.png" class="noMarginPadding">
						<p id="button" class="noMarginPadding delete">${deleteString}</p>
					</div>`

			$('#savedDocumentsList').html(savedDocsString);

			$('.delete').click(function (e) {
				$.post('http://DarkRoses_Ausweise/delete', JSON.stringify({ id: $(this).parent().data("id") }));
				$(this).parent().remove();
			});

			$('.document').click(function (e) {
				if ($(e.target).text() != $(this).find(".delete").text() && $(this).find(".show").text() != $(e.target).text()) {
					$('#menu').hide();
					$.post('http://DarkRoses_Ausweise/showMe', JSON.stringify({ type: $(this).data("type"), id: $(this).data("id") }));
				}
			});
		}

		if (giveableLicenses.length > 0) {
			$('#openLicenseMenu').show();
			selectedLicenses = []
			var string = ""
			for (const i in giveableLicenses) {
				const v = giveableLicenses[i];

				string += `<div class="license" data-type="${v.type}">
					<i class="material-icons">lens</i>
					<div>
						<p class="licenseTitle noMarginPadding">${v.label}</p>
						<p class="licenseSubtitle noMarginPadding">${clickTo}</p>
					</div>
				</div>`

			}
			$('#licenses').html(string);

			$('.license').click(function (e) {
				$(this).toggleClass("selected");
				if ($(this).hasClass("selected")) {
					selectedLicenses.push($(this).data("type"))
					$(this).find("i").text("check_circle");
				} else {
					var index = selectedLicenses.indexOf($(this).data("type"));
					selectedLicenses.splice(index, 1);
					$(this).find("i").text("lens");
				}
			});
		} else {
			$('#openLicenseMenu').hide();
		}
		$('#menu').show();
	}
});