var Config = {};
var Lang = {};

function setConfig(config, lang) {
	Config = config;
	Lang = lang;
}

function isPrivate(pack) {
	if (pack in Config.Tokens) {
		return `&token=${Config.Tokens[pack]}`
	}
	return "";
}

function openPack(data) {
	var pack = `<div class="pack"><img src="images/${data.packName}/${data.packName}boosterpack${Config.FileExtension}"></img></div>`;
	var card = `<div class="card-single"><img src="images/${data.packName}/back${Config.FileExtension}"></img></div>`;
	if (Config.UseRepo) {
		pack = `<div class="pack"><img src="https://api.t3dev.tech/viewImage?file=${data.packName}/${data.packName}boosterpack${Config.FileExtension}${isPrivate(data.packName)}"></img></div>`;
		card = `<div class="card-single"><img src="https://api.t3dev.tech/viewImage?file=${data.packName}/back${Config.FileExtension}${isPrivate(data.packName)}"></img></div>`;
	}
	$("#main-container").append(pack);
	setTimeout(() => {
		$(".pack").addClass("anim-open-pack");
	}, 50);
	setTimeout(() => {
		$("#main-container").append(card);
		new Audio('sounds/packet.mp3').play();
		setTimeout(() => {
			$(".card-single").addClass("anim-open-card");
		}, 1500);
	}, 2450);
	setTimeout(() => {
		$(".pack").remove();
		$(".card-single").remove();
		data.cards.forEach((obj, i) => {
			setTimeout(() => {
				var cards = `<div class="cards" id="${i}" onclick="spinout(${i},'${obj.name}',${obj.shiny},'${data.packName}',${obj.chance})"><div class="card-overlay-cards"><img src="images/${data.packName}/back${Config.FileExtension}"></img></div></div>`;
				if (Config.UseRepo) {
					cards = `<div class="cards" id="${i}" onclick="spinout(${i},'${obj.name}',${obj.shiny},'${data.packName}',${obj.chance})"><div class="card-overlay-cards"><img src="https://api.t3dev.tech/viewImage?file=${data.packName}/back${Config.FileExtension}${isPrivate(data.packName)}"></img></div><div id=preLoad${i} style="opacity:0;position:absolute;background-image:url('https://api.t3dev.tech/viewImage?file=${data.packName}/${obj.name}${Config.FileExtension}${isPrivate(data.packName)}');"></div></div>`;
				}
				$("#main-container").append(cards);
				new Audio('sounds/card.mp3').play();
			}, 200 * i);
		});
	}, 4900);
}

function openCard(data) {
	var card = `<div class="card-open"><div class="card-cont" onclick="cardMenu(event,'${data.packName}','${data.name}','${data.shiny}',${data.grade})"><div class="card-overlay"><img src="images/${data.packName}/${data.name}${Config.FileExtension}"></img></div></div></div>`;
	if (Config.UseRepo) {
		card = `<div class="card-open"><div class="card-cont" onclick="cardMenu(event,'${data.packName}','${data.name}','${data.shiny}',${data.grade})"><div class="card-overlay"><img src="https://api.t3dev.tech/viewImage?file=${data.packName}/${data.name}${Config.FileExtension}${isPrivate(data.packName)}"></img></div></div></div>`;
	}
	if (data.grade) {
		card = `<div class="card-open"><div class="card-cont" onclick="cardMenu(event,'${data.packName}','${data.name}','${data.shiny}',${data.grade})"><img class="graded" src="images/graded${Config.FileExtension}"></img><h2 class="graded-grade">${data.grade}</h2><div id="graded-box"><h2 id="graded-desc">${data.name}</h2><h2 id="graded-desc2">Pack: ${data.packName}</h2></div><div class="card-overlay"><img src="images/${data.packName}/${data.name}${Config.FileExtension}"></img></div></div></div>`;
		if (Config.UseRepo) {
			card = `<div class="card-open"><div class="card-cont" onclick="cardMenu(event,'${data.packName}','${data.name}','${data.shiny}',${data.grade})"><img class="graded" src="https://api.t3dev.tech/viewImage?file=graded${Config.FileExtension}"></img><h2 class="graded-grade">${data.grade}</h2><div id="graded-box"><h2 id="graded-desc">${data.name}</h2><h2 id="graded-desc2">Pack: ${data.packName}</h2></div><div class="card-overlay"><img src="https://api.t3dev.tech/viewImage?file=${data.packName}/${data.name}${Config.FileExtension}${isPrivate(data.packName)}"></img></div></div></div>`;
		}
	};
	$("#main-container").append(card);
	if (data.grade) {
		resizeBox()
	}
	setTimeout(() => {
		$(".card-open").addClass("anim-show-card");
		new Audio('sounds/card.mp3').play();
		if (data.shiny === true) {
			$(".card-overlay").attr("id", "shiny");
			holo();
		}
	}, 50);
	/*$(".card-open").children("img").tilt({
		maxTilt: 10,
		glare: true,
		maxGlare: .7,
		reset: false
	});*/
	$(".card-cont").tilt({
		maxTilt: 5,
		reset: false,
	});
}

var box = document.getElementById("graded-box");
var text = document.getElementById("graded-desc");
var text2 = document.getElementById("graded-desc2");

function resizeBox() {
	box = document.getElementById("graded-box");
	text = document.getElementById("graded-desc");
	text2 = document.getElementById("graded-desc2");
	calcTextWidth();
	calcTextSize();
	calcTextWidth2();
	calcTextSize2();
}
function calcTextWidth() {
	const currentTextWidth = text.scrollWidth;
	const currentFontStretch = parseInt(window.getComputedStyle(text).fontStretch);
	const newValue = Math.min(Math.max(300, (235 / currentTextWidth) * currentFontStretch), 500)

	text.style.setProperty('--fontStretch', newValue + '%');
}
function calcTextSize() {
	const currentTextWidth = text.scrollWidth;
	const currentFontSize = parseInt(window.getComputedStyle(text).fontSize);
	const newValue = Math.min(Math.max(12, (235 / currentTextWidth) * currentFontSize), 500)

	if (newValue > 40) {
		newValue = 40;
	}
	text.style.setProperty('--fontSize', newValue + 'px');
}
function calcTextWidth2() {
	const currentTextWidth = text2.scrollWidth;
	const currentFontStretch = parseInt(window.getComputedStyle(text2).fontStretch);
	const newValue = Math.min(Math.max(300, (235 / currentTextWidth) * currentFontStretch), 500)

	text.style.setProperty('--fontStretch', newValue + '%');
}
function calcTextSize2() {
	const currentTextWidth = text2.scrollWidth;
	const currentFontSize = parseInt(window.getComputedStyle(text2).fontSize);
	const newValue = Math.min(Math.max(8, (235 / currentTextWidth) * currentFontSize), 500)

	if (newValue > 20) {
		newValue = 20;
	}
	text2.style.setProperty('--fontSize', newValue + 'px');
}

function showCard(data) {
	var card = `<div class="card-open"><div class="card-cont" onclick="putaway(${true},${false},'${data.packName}','${data.name}',${data.shiny})"><div class="card-overlay"><img src="images/${data.packName}/${data.name}${Config.FileExtension}"></img></div></div></div>`;
	if (Config.UseRepo) {
		card = `<div class="card-open"><div class="card-cont" onclick="putaway(${true},${false},'${data.packName}','${data.name}',${data.shiny})"><div class="card-overlay"><img src="https://api.t3dev.tech/viewImage?file=${data.packName}/${data.name}${Config.FileExtension}${isPrivate(data.packName)}"></img></div></div></div>`;
	}
	if (data.grade) {
		card = `<div class="card-open"><div class="card-cont" onclick="putaway(${true},${false},'${data.packName}','${data.name}',${data.shiny})"><img class="graded" src="images/graded${Config.FileExtension}"></img><h2 class="graded-grade">${data.grade}</h2><div id="graded-box"><h2 id="graded-desc">${data.name}</h2><h2 id="graded-desc2">Pack: ${data.packName}</h2></div><div class="card-overlay"><img src="images/${data.packName}/${data.name}${Config.FileExtension}"></img></div></div></div>`;
		if (Config.UseRepo) {
			card = `<div class="card-open"><div class="card-cont" onclick="putaway(${true},${false},'${data.packName}','${data.name}',${data.shiny})"><img class="graded" src="https://api.t3dev.tech/viewImage?file=graded${Config.FileExtension}"></img><h2 class="graded-grade">${data.grade}</h2><div id="graded-box"><h2 id="graded-desc">${data.name}</h2><h2 id="graded-desc2">Pack: ${data.packName}</h2></div><div class="card-overlay"><img src="https://api.t3dev.tech/viewImage?file=${data.packName}/${data.name}${Config.FileExtension}${isPrivate(data.packName)}"></img></div></div></div>`;
		}
	}
	$("#main-container").append(card);
	if (data.grade) {
		resizeBox()
	}
	setTimeout(() => {
		$(".card-open").addClass("anim-show-card");
		new Audio('sounds/card.mp3').play();
		if (data.shiny === true) {
			$(".card-overlay").attr("id", "shiny");
			holo();
		}
	}, 50);
	/*$(".card-open").children("img").tilt({
		maxTilt: 10,
		glare: true,
		maxGlare: .7,
		reset: false
	});*/
	$(".card-cont").tilt({
		maxTilt: 5,
		reset: false,
	});
}

function shown(data) {
	if (data.show === true) {
		$(".card-open").addClass("spin");
		new Audio('sounds/flip.mp3').play();
		$(".card-open").removeClass("spin2");
		setTimeout(() => {
			if (Config.UseRepo) {
				$(".card-open").children(".card-overlay").children("img").attr("src", `https://api.t3dev.tech/viewImage?file=${data.packName}/back${Config.FileExtension}${isPrivate(data.packName)}`);
			} else {
				$(".card-open").children(".card-overlay").children("img").attr("src", `images/${data.packName}/back${Config.FileExtension}`);
			}
			$(".card-open").children(".card-overlay").attr("onclick", `spinBack('${data.packName}','${data.name}',${data.shiny},${data.grade})`);
			if (data.shiny === true) {
				$(".card-overlay").attr("id", "not");
				holoOff();
			}
		}, 250);
	} else {
		var notify = '<div class="notify"><p>' + Lang["nobody"] + '</p></div>';
		$("#main-container").append(notify);
		setTimeout(() => {
			$(".notify").remove();
		}, 5000);
	}
}

function spinBack(pack, name, shiny, grade) {
	$(".card-open").addClass("spin2");
	new Audio('sounds/flip.mp3').play();
	$(".card-open").removeClass("spin");
	setTimeout(() => {
		if (Config.UseRepo) {
			$(".card-open").children(".card-overlay").children("img").attr("src", `https://api.t3dev.tech/viewImage?file=${pack}/${name}${Config.FileExtension}${isPrivate(pack)}`);
		} else {
			$(".card-open").children(".card-overlay").children("img").attr("src", `images/${pack}/${name}${Config.FileExtension}`);
		}
		$(".card-open").children(".card-overlay").attr("onclick", `cardMenu(event,'${pack}','${name}','${shiny}',${grade})`);
		if (shiny === true) {
			$(".card-overlay").attr("id", "shiny");
			holo();
		}
		$.post("https://DarkRoses_Tradingcards/closeTarget", JSON.stringify({ pack: pack, name: name, shiny: shiny }));
	}, 250);
}

var albumOpen = false;
var cardOpen = false;
var showMissing = false;
var cache = {};
var cachedtarget;
var state = 0;
var pageTemplateLeft = '<div class="folder-page-left" onclick="closePage()" id="left">' +
	'	<div class="folder-pocket pocket-1"></div>' +
	'	<div class="folder-pocket pocket-2"></div>' +
	'	<div class="folder-pocket pocket-3"></div>' +
	'	<div class="folder-pocket pocket-4"></div>' +
	'	<div class="folder-pocket pocket-5"></div>' +
	'	<div class="folder-pocket pocket-6"></div>' +
	'	<div class="folder-pocket pocket-7"></div>' +
	'	<div class="folder-pocket pocket-8"></div>' +
	'	<div class="folder-pocket pocket-9"></div>' +
	'</div>';
var pageTemplateRight = '<div class="folder-page-right" onclick="openPage()" id="right">' +
	'	<div class="folder-pocket pocket-1"></div>' +
	'	<div class="folder-pocket pocket-2"></div>' +
	'	<div class="folder-pocket pocket-3"></div>' +
	'	<div class="folder-pocket pocket-4"></div>' +
	'	<div class="folder-pocket pocket-5"></div>' +
	'	<div class="folder-pocket pocket-6"></div>' +
	'	<div class="folder-pocket pocket-7"></div>' +
	'	<div class="folder-pocket pocket-8"></div>' +
	'	<div class="folder-pocket pocket-9"></div>' +
	'</div>';
var busy = false;

function openFolder(data) {
	cache = data;
	albumOpen = true;
	state = 0;
	var folder = '<div class="folder-container">' +
		`	<div class="folder-cover" id="front" onclick="openPage()">` +
		`		<div id="slider">` +
		`			<input type="checkbox" id="switch" ${showMissing && 'checked'} /><label for="switch">Toggle</label>` +
		`			<span>Show missing cards?</span>` +
		`		</div>` +
		`		<img src="images/${data.pack.packName}/foldercover${Config.FileExtension}"></img>` +
		`	</div>` +
		'   <div class="folder-cover" id="back"></div>' +
		'</div>';
	if (Config.UseRepo) {
		folder = '<div class="folder-container">' +
			`	<div class="folder-cover" id="front" onclick="openPage()">` +
			`		<div id="slider">` +
			`			<input type="checkbox" id="switch" ${showMissing && 'checked'} /><label for="switch">Toggle</label>` +
			`			<span>Show missing cards?</span>` +
			`		</div>` +
			`		<img src="https://api.t3dev.tech/viewImage?file=${data.pack.packName}/foldercover${Config.FileExtension}${isPrivate(data.pack.packName)}"></img>` +
			`	</div>` +
			'   <div class="folder-cover" id="back"></div>' +
			'</div>';
	}
	$("#main-container").append(folder);
	$("#front").css("visibility", "visible");
	setTimeout(() => {
		$(".folder-container").addClass("show-folder");
		$(".folder-container").attr("style", "display:block");
		$('#switch').click(function () {
			if ($(this).is(':checked')) {
				showMissing = true;
				updateCards();
			} else {
				showMissing = false;
				updateCards();
			}
		});
	}, 50);
}

function clickMissingCards() {
	if ($('#switch').is(':checked')) {
		showMissing = true;
		updateCards();
	} else {
		showMissing = false;
		updateCards();
	}
}

function updateCards() {
	if (showMissing) {
		Config.Packs[cache.pack.packName].forEach((obj, i) => {
			if ((state - 2) * 9 <= obj.slot && obj.slot <= (state - 1) * 9) {
				if (!$("#left" + (state - 1) + " .pocket-" + (obj.slot - ((state - 2) * 9)) + "").children().length > 0) {
					if (Config.UseRepo) {
						$("#left" + (state - 1) + " .pocket-" + (obj.slot - ((state - 2) * 9)) + "").append(`<img class="greyscale" src="https://api.t3dev.tech/viewImage?file=${cache.pack.packName}/${obj.name}${Config.FileExtension}${isPrivate(cache.pack.packName)}"></img>`);
					} else {
						$("#left" + (state - 1) + " .pocket-" + (obj.slot - ((state - 2) * 9)) + "").append(`<img class="greyscale" src="images/${cache.pack.packName}/${obj.name}${Config.FileExtension}"></img>`);
					}
				}
			} else if ((state - 1) * 9 <= obj.slot && obj.slot <= state * 9) {
				if (!$("#right" + state + " .pocket-" + (obj.slot - ((state - 1) * 9)) + "").children().length > 0) {
					if (Config.UseRepo) {
						$("#right" + state + " .pocket-" + (obj.slot - ((state - 1) * 9)) + "").append(`<img class="greyscale" src="https://api.t3dev.tech/viewImage?file=${cache.pack.packName}/${obj.name}${Config.FileExtension}${isPrivate(cache.pack.packName)}"></img>`);
					} else {
						$("#right" + state + " .pocket-" + (obj.slot - ((state - 1) * 9)) + "").append(`<img class="greyscale" src="images/${cache.pack.packName}/${obj.name}${Config.FileExtension}"></img>`);
					}
				}
			}
		});
	} else {
		$(".greyscale").remove();
	}
}

function openPage() {
	if (!busy) {
		if (state === 0) {
			busy = true;
			state = state + 1;
			$("#front").addClass("open-cover");
			$("#front").css("z-index", "99");
			$(".folder-container").append(pageTemplateRight);
			$("#right").attr("id", "right" + state + "");
			$("#right" + state + "").css("visibility", "visible");
			$("#back").css("visibility", "visible");
			cache.cards.forEach((obj, i) => {
				if (obj.slot <= state * 9) {
					if (Config.UseRepo) {
						$("#right" + state + " .pocket-" + (obj.slot - ((state - 1) * 9)) + "").append(`<img onclick="pullCard(event,'${cache.pack.packName}','${obj.card.card}',${obj.card.shiny})" src="https://api.t3dev.tech/viewImage?file=${cache.pack.packName}/${obj.card.card}${Config.FileExtension}${isPrivate(cache.pack.packName)}"></img>`);
					} else {
						$("#right" + state + " .pocket-" + (obj.slot - ((state - 1) * 9)) + "").append(`<img onclick="pullCard(event,'${cache.pack.packName}','${obj.card.card}',${obj.card.shiny})" src="images/${cache.pack.packName}/${obj.card.card}${Config.FileExtension}"></img>`);
					}
				}
			});
			updateCards();
			setTimeout(() => {
				$("#front img").css("visibility", "hidden")
				$("#front #slider").css("display", "flex")
				$("#front").css("z-index", "0");
				$("#front").attr("onclick", "");
				setTimeout(() => {
					busy = false;
				}, 400);
			}, 400);
		} else if ((state - 1) < (Math.floor((cache.pack.totalSlots) / 9)) && state < (Math.floor((cache.pack.totalSlots) / 9))) {
			busy = true;
			state = state + 2;
			$("#right" + (state - 2) + "").removeClass("close-page-right");
			$("#right" + (state - 2) + "").addClass("open-page");
			$(".open-page").css("z-index", "99");
			$(".folder-container").append(pageTemplateRight);
			$("#right").attr("id", "right" + state + "");
			$(".folder-container").append(pageTemplateLeft);
			$("#left").attr("id", "left" + (state - 1) + "");
			$("#right" + state + "").css("visibility", "visible");
			$("#left" + (state - 1) + "").addClass("open-page-left");
			cache.cards.forEach((obj, i) => {
				if ((state - 2) * 9 <= obj.slot && obj.slot <= (state - 1) * 9) {
					if (Config.UseRepo) {
						$("#left" + (state - 1) + " .pocket-" + (obj.slot - ((state - 2) * 9)) + "").append(`<img onclick="pullCard(event,'${cache.pack.packName}','${obj.card.card}',${obj.card.shiny})" src="https://api.t3dev.tech/viewImage?file=${cache.pack.packName}/${obj.card.card}${Config.FileExtension}${isPrivate(cache.pack.packName)}"></img>`);
					} else {
						$("#left" + (state - 1) + " .pocket-" + (obj.slot - ((state - 2) * 9)) + "").append(`<img onclick="pullCard(event,'${cache.pack.packName}','${obj.card.card}',${obj.card.shiny})" src="images/${cache.pack.packName}/${obj.card.card}${Config.FileExtension}"></img>`);
					}
				} else if ((state - 1) * 9 <= obj.slot && obj.slot <= state * 9) {
					if (Config.UseRepo) {
						$("#right" + state + " .pocket-" + (obj.slot - ((state - 1) * 9)) + "").append(`<img onclick="pullCard(event,'${cache.pack.packName}','${obj.card.card}',${obj.card.shiny})" src="https://api.t3dev.tech/viewImage?file=${cache.pack.packName}/${obj.card.card}${Config.FileExtension}${isPrivate(cache.pack.packName)}"></img>`);
					} else {
						$("#right" + state + " .pocket-" + (obj.slot - ((state - 1) * 9)) + "").append(`<img onclick="pullCard(event,'${cache.pack.packName}','${obj.card.card}',${obj.card.shiny})" src="images/${cache.pack.packName}/${obj.card.card}${Config.FileExtension}"></img>`);
					}
				}
			});
			updateCards();
			setTimeout(() => {
				$(".open-page").remove();
				$("#left" + (state - 1) + "").css("visibility", "visible");
				setTimeout(() => {
					$("#left" + (state - 3) + "").remove();
					busy = false;
				}, 400);
			}, 400);
		} else {
			busy = true;
			state = state + 2;
			$("#right" + (state - 2) + "").removeClass("close-page-right");
			$("#right" + (state - 2) + "").addClass("open-page");
			$(".open-page").css("z-index", "99");
			$(".folder-container").append(pageTemplateLeft);
			$("#left").attr("id", "left" + (state - 1) + "");
			$("#left" + (state - 1) + "").addClass("open-page-left");
			cache.cards.forEach((obj, i) => {
				if ((state - 2) * 9 <= obj.slot && obj.slot <= (state - 1) * 9) {
					if (Config.UseRepo) {
						$("#left" + (state - 1) + " .pocket-" + (obj.slot - ((state - 2) * 9)) + "").append(`<img onclick="pullCard(event,'${cache.pack.packName}','${obj.card.card}',${obj.card.shiny})" src="https://api.t3dev.tech/viewImage?file=${cache.pack.packName}/${obj.card.card}${Config.FileExtension}${isPrivate(cache.pack.packName)}"></img>`);
					} else {
						$("#left" + (state - 1) + " .pocket-" + (obj.slot - ((state - 2) * 9)) + "").append(`<img onclick="pullCard(event,'${cache.pack.packName}','${obj.card.card}',${obj.card.shiny})" src="images/${cache.pack.packName}/${obj.card.card}${Config.FileExtension}"></img>`);
					}
				}
			});
			updateCards();
			setTimeout(() => {
				$(".open-page").remove();
				$("#left" + (state - 1) + "").css("visibility", "visible");
				setTimeout(() => {
					$("#left" + (state - 3) + "").remove();
					busy = false;
				}, 400);
			}, 400);
		}
	} else {

	}
}

function closePage() {
	if (!busy) {
		if (state == 3) {
			busy = true;
			state = state - 2;
			$("#left" + (state + 1) + "").removeClass("open-page-left");
			$("#left" + (state + 1) + "").addClass("close-page");
			$(".close-page").css("z-index", "99");
			$(".folder-container").append(pageTemplateRight);
			$("#right").attr("id", "right" + state + "");
			$("#right" + state + "").addClass("close-page-right");
			$(".close-page-right").css("z-index", "99");
			cache.cards.forEach((obj, i) => {
				if (obj.slot <= state * 9) {
					if (Config.UseRepo) {
						$("#right" + state + " .pocket-" + (obj.slot - ((state - 1) * 9)) + "").append(`<img onclick="pullCard(event,'${cache.pack.packName}','${obj.card.card}',${obj.card.shiny})" src="https://api.t3dev.tech/viewImage?file=${cache.pack.packName}/${obj.card.card}${Config.FileExtension}${isPrivate(cache.pack.packName)}"></img>`);
					} else {
						$("#right" + state + " .pocket-" + (obj.slot - ((state - 1) * 9)) + "").append(`<img onclick="pullCard(event,'${cache.pack.packName}','${obj.card.card}',${obj.card.shiny})" src="images/${cache.pack.packName}/${obj.card.card}${Config.FileExtension}"></img>`);
					}
				}
			});
			updateCards();
			setTimeout(() => {
				$(".close-page").remove();
				$("#right" + state + "").css("visibility", "visible");
				setTimeout(() => {
					$("#right" + (state + 2) + "").remove();
					busy = false;
				}, 400);
			}, 400);
		} else {
			busy = true;
			state = state - 2;
			$("#left" + (state + 1) + "").removeClass("open-page-left");
			$("#left" + (state + 1) + "").addClass("close-page");
			$(".close-page").css("z-index", "99");
			$(".folder-container").append(pageTemplateLeft);
			$("#left").attr("id", "left" + (state - 1) + "");
			$(".folder-container").append(pageTemplateRight);
			$("#right").attr("id", "right" + state + "");
			$("#left" + (state - 1) + "").css("visibility", "visible");
			$("#right" + state + "").addClass("close-page-right");
			$(".close-page-right").css("z-index", "99");
			cache.cards.forEach((obj, i) => {
				if ((state - 2) * 9 <= obj.slot && obj.slot <= (state - 1) * 9) {
					if (Config.UseRepo) {
						$("#left" + (state - 1) + " .pocket-" + (obj.slot - ((state - 2) * 9)) + "").append(`<img onclick="pullCard(event,'${cache.pack.packName}','${obj.card.card}',${obj.card.shiny})" src="https://api.t3dev.tech/viewImage?file=${cache.pack.packName}/${obj.card.card}${Config.FileExtension}${isPrivate(cache.pack.packName)}"></img>`);
					} else {
						$("#left" + (state - 1) + " .pocket-" + (obj.slot - ((state - 2) * 9)) + "").append(`<img onclick="pullCard(event,'${cache.pack.packName}','${obj.card.card}',${obj.card.shiny})" src="images/${cache.pack.packName}/${obj.card.card}${Config.FileExtension}"></img>`);
					}
				} else if ((state - 1) * 9 <= obj.slot && obj.slot <= state * 9) {
					if (Config.UseRepo) {
						$("#right" + state + " .pocket-" + (obj.slot - ((state - 1) * 9)) + "").append(`<img onclick="pullCard(event,'${cache.pack.packName}','${obj.card.card}',${obj.card.shiny})" src="https://api.t3dev.tech/viewImage?file=${cache.pack.packName}/${obj.card.card}${Config.FileExtension}${isPrivate(cache.pack.packName)}"></img>`);
					} else {
						$("#right" + state + " .pocket-" + (obj.slot - ((state - 1) * 9)) + "").append(`<img onclick="pullCard(event,'${cache.pack.packName}','${obj.card.card}',${obj.card.shiny})" src="images/${cache.pack.packName}/${obj.card.card}${Config.FileExtension}"></img>`);
					}
				}
			});
			updateCards();
			setTimeout(() => {
				$(".close-page").remove();
				$("#right" + state + "").css("visibility", "visible");
				setTimeout(() => {
					$("#right" + (state + 2) + "").remove();
					busy = false;
				}, 400);
			}, 400);
		}
	} else {

	}
}

var async = false;

function pullCard(e, pack, name, shiny) {
	e.stopPropagation();
	if (!busy) {
		busy = true;
		cachedtarget = e.target;
		$(cachedtarget).addClass("card-up");
		setTimeout(() => {
			var card = `<div class="card-open"><div class="card-cont" onclick="cardMenu2(event,'${pack}','${name}')"><div class="card-overlay"><img src="images/${pack}/${name}${Config.FileExtension}"></img></div></div></div>`;
			if (Config.UseRepo) {
				card = `<div class="card-open"><div class="card-cont" onclick="cardMenu2(event,'${pack}','${name}')"><div class="card-overlay"><img src="https://api.t3dev.tech/viewImage?file=${pack}/${name}${Config.FileExtension}${isPrivate(pack)}"></img></div></div></div>`;
			}
			$("#main-container").append(card);
			setTimeout(() => {
				$(".card-open").addClass("anim-show-card-down");
				new Audio('sounds/card.mp3').play();
				if (shiny === true) {
					$(".card-overlay").attr("id", "shiny");
					holo();
					setTimeout(() => {
						cardOpen = true;
					}, 500);
				}
			}, 50);
			/*$(".card-open").children("img").tilt({
				maxTilt: 10,
				glare: true,
				maxGlare: .7,
				reset: false
			});*/
			$(".card-cont").tilt({
				maxTilt: 5,
				reset: false,
			});
		}, 1500)
	}
}

function cardMenu(e, pack, name, shiny, grade) {
	if (!$(".menu").length) {
		var menu = `<div class="menu"><h3 class="menu-title">What would you like to do?</h3><button class="menu-button" onclick="putaway(${false},${true},'${pack}','${name}',${grade})">${Lang["store"]}</button><button class="menu-button" onclick="putaway(${false},${false},'${pack}','${name}')">${Lang["pocket"]}</button><button class="menu-button" onclick="showFriend('${pack}','${name}','${shiny}',${grade})">${Lang["friend"]}</button></div>`;
		if (grade) {
			menu = `<div class="menu"><h3 class="menu-title">What would you like to do?</h3><button class="menu-button" onclick="notifyGrade()">${Lang["store"]}</button><button class="menu-button" onclick="putaway(${false},${false},'${pack}','${name}')">${Lang["pocket"]}</button><button class="menu-button" onclick="showFriend('${pack}','${name}','${shiny}',${grade})">${Lang["friend"]}</button><button class="menu-button" onclick="removeGrade('${pack}','${name}','${shiny}',${grade})">${Lang["removeGrade"]}</button></div>`;
		}
		$("#main-container").append(menu);
		var posx = 0;
		var posy = 0;
		if (!e) var e = window.event;
		if (e.pageX || e.pageY) {
			posx = e.pageX;
			posy = e.pageY;
		}
		else if (e.clientX || e.clientY) {
			posx = e.clientX;
			posy = e.clientY;
		}
		$(".menu").css({
			"left": posx,
			"top": posy
		})
		setTimeout(() => {
			$(".menu").addClass("open-menu");
		}, 50);
	}
}

function notifyGrade() {
	var notify = `<div class="notify"><p>${Lang["storeGraded"]}</p></div>`;
	$("#main-container").append(notify);
	setTimeout(() => {
		$(".notify").remove();
	}, 5000);
}

function cardMenu2(e, pack, name) {
	if (!$(".menu").length) {
		var menu = `<div class="menu"><h3 class="menu-title">What would you like to do?</h3><button class="menu-button" onclick="folderputback()">${Lang["putBack"]}</button><button class="menu-button" onclick="foldertakeout('${pack}','${name}')">${Lang["takeOut"]}</button></div>`;
		$("#main-container").append(menu);
		var posx = 0;
		var posy = 0;
		if (!e) var e = window.event;
		if (e.pageX || e.pageY) {
			posx = e.pageX;
			posy = e.pageY;
		}
		else if (e.clientX || e.clientY) {
			posx = e.clientX;
			posy = e.clientY;
		}
		$(".menu").css({
			"left": posx,
			"top": posy
		})
		setTimeout(() => {
			$(".menu").addClass("open-menu");
		}, 50);
	}
}

function folderputback() {
	if (!async) {
		async = true;
		$(".menu").addClass("close-menu");
		setTimeout(() => {
			$(".card-open").addClass("slide-up");
			new Audio('sounds/card-reverse.mp3').play();
			setTimeout(() => {
				$(".card-open").remove();
				$(".menu").remove();
				holoOff();
				$(cachedtarget).addClass("card-down");
				setTimeout(() => {
					$(cachedtarget).removeClass("card-up");
					$(cachedtarget).removeClass("card-down");
					busy = false;
					cardOpen = false;
					async = false;
				}, 1500);
			}, 400);
		}, 400);
	}
}

function foldertakeout(pack, name) {
	if (!async) {
		async = true;
		$(".menu").addClass("close-menu");
		setTimeout(() => {
			$(".card-open").addClass("slide-up");
			new Audio('sounds/card-reverse.mp3').play();
			setTimeout(() => {
				$(".card-open").remove();
				$(".menu").remove();
				holoOff();
				$.post("https://DarkRoses_Tradingcards/giveCardFromAlbum", JSON.stringify({ pack: pack, name: name }));
				busy = false;
				cardOpen = false;
				async = false;
			}, 400);
			$(cachedtarget).remove();
			cache.cards.forEach((obj, i, t) => {
				if (obj.name == name) {
					t.splice(i, 1);
				}
			});
			setTimeout(() => {
				updateCards();
			}, 400);
		}, 400);
	}
}

function hideFolder() {
	busy = true;
	$("#right" + (state) + "").addClass("close-folder-page-right");
	$("#left" + (state - 1) + "").addClass("close-folder-page-left");
	$("#front").addClass("close-folder-front");
	$("#back").addClass("close-folder-back");
	setTimeout(() => {
		$(".folder-container").addClass("close-folder");
		$(".folder-container").removeClass("open-folder");
		setTimeout(() => {
			$(".folder-container").remove();
			busy = false;
			albumOpen = false;
			$.post("https://DarkRoses_Tradingcards/closeNUI");
		}, 300)
	}, 300)
}

//*
$(document).keyup(function (e) {
	if (e.keyCode === 27 || e.keyCode === 8) {
		if (albumOpen && state != 0) {
			if (busy && cardOpen) {
				folderputback();
				setTimeout(() => {
					hideFolder();
				}, 2300)
			} else if (!busy) {
				hideFolder();
			}
		} else if (albumOpen && state == 0) {
			busy = true;
			$(".folder-container").addClass("hide-folder");
			$(".folder-container").removeClass("open-folder");
			setTimeout(() => {
				$(".folder-container").remove();
				busy = false;
				albumOpen = false;
				$.post("https://DarkRoses_Tradingcards/closeNUI");
			}, 600)
		}
		/*$.post("https://DarkRoses_Tradingcards/closeNUI");
		$(".card-single").remove();
		$(".cards").remove();*/
	}
	/*// Below used for testing purposes
	if (e.keyCode === 84) { //T
		openPack({ packName: "pokemon", cards: [{ name: "abra", shiny: false }, { name: "pikachu", shiny: false }, { name: "bulbasaur", shiny: false }, { name: "chansey", shiny: true }, { name: "mewtwo", shiny: true }, { name: "energydoublecolorless", shiny: false }, { name: "energyfighting", shiny: false }, { name: "energyfire", shiny: false }, { name: "energywater", shiny: false }, { name: "energywater", shiny: false }, { name: "energypsychic", shiny: false }] })
	}
	if (e.keyCode === 79) { //O
		openCard({ packName: "pokemon", name: "mew", shiny: true, grade: 7.5 })
	}
	if (e.keyCode === 70) { //F
		openFolder({ pack: { packName: "pokemon", totalSlots: 151 }, cards: [{ name: "charmeleon", shiny: false, slot: 5 }, { name: "squirtle", shiny: false, slot: 7 }, { name: "caterpie", shiny: false, slot: 10 }, { name: "ekans", shiny: false, slot: 23 }] })
	}
	if (e.keyCode === 78) { //N
		var notify = '<div class="notify"><p>' + Lang["nobody"] + '</p></div>';
		$("#main-container").append(notify);
		setTimeout(() => {
			$(".notify").remove();
		}, 5000);
	}
	//*/
});

function spinout(id, name, shiny, pack, chance) {
	if ($("#" + id).is(':last-of-type') && !$("#flipped").length) {
		$("#" + id).addClass("spin-out");
		new Audio('sounds/flip.mp3').play();
		setTimeout(() => {
			if (Config.UseRepo) {
				$("#" + id).children(".card-overlay-cards").children("img").attr("src", `https://api.t3dev.tech/viewImage?file=${pack}/${name}${Config.FileExtension}${isPrivate(pack)}`);
			} else {
				$("#" + id).children(".card-overlay-cards").children("img").attr("src", `images/${pack}/${name}${Config.FileExtension}`);
			}
			$("#" + id).children(".card-overlay-cards").addClass("flipped");
			if (shiny === true) {
				$("#" + id).children(".card-overlay-cards").attr("id", "shiny");
				holo(true);
				if (chance <= 50) {
					new Audio('sounds/holo2.mp3').play();
				} else {
					new Audio('sounds/holo.mp3').play();
				}
			}
			$("#" + id).attr("id", "flipped-container");
			$(".flipped").attr("onclick", `slideout('${id}')`);
			/*$("#flipped").children("img").tilt({
				maxTilt: 10,
				glare: true,
				maxGlare: .8,
				reset: false,
				fullPageListening: true
			});*/
			$(".flipped").tilt({
				maxTilt: 5,
				reset: false,
			});
		}, 300);
	}
};

function slideout(id) {
	if (!async) {
		async = true;
		$("#flipped-container").addClass("slide-out");
		new Audio('sounds/card-reverse.mp3').play();
		setTimeout(() => {
			$("#flipped-container").remove();
			holoOff();
			if (!$(".cards").length) {
				$.post("https://DarkRoses_Tradingcards/closeNUI");
			}
			async = false;
		}, 400);
		$.post("https://DarkRoses_Tradingcards/giveCard", JSON.stringify({ id: id }));
	}
}

function putaway(friend, store, pack, name, shiny, grade) {
	if (!async) {
		async = true;
		$(".menu").addClass("close-menu");
		setTimeout(() => {
			$(".card-open").addClass("slide-down");
			new Audio('sounds/card-reverse.mp3').play();
			setTimeout(() => {
				$(".card-open").remove();
				$(".menu").remove();
				holoOff();
			}, 400);
			if (store === true) {
				$.post("https://DarkRoses_Tradingcards/storeCard", JSON.stringify({ pack: pack, name: name, grade: grade }));
			}
			if (friend === true) {
				$.post("https://DarkRoses_Tradingcards/closeSource", JSON.stringify({ pack: pack, name: name, shiny: shiny }));
			}
			$.post("https://DarkRoses_Tradingcards/closeNUI");
			async = false;
		}, 400);
	}
}

function removeGrade(pack, name, shiny, grade) {
	if (!async) {
		async = true;
		$(".menu").addClass("close-menu");
		setTimeout(() => {
			$(".card-overlay").addClass("card-slide-up");
			new Audio('sounds/card-reverse.mp3').play();
			setTimeout(() => {
				$(".menu").remove();
				$(".card-open").addClass("slide-down");
				new Audio('sounds/drop.mp3').play();
				setTimeout(() => {
					$.post("https://DarkRoses_Tradingcards/removeGrade", JSON.stringify({ pack: pack, name: name, shiny: shiny, grade: grade }));
					$(".card-cont").children("img").remove();
					$(".card-cont").children("h2").remove();
					$(".card-cont").children("#graded-box").remove();
					$(".card-cont").attr("onclick", `cardMenu(event,'${pack}','${name}','${shiny}',${null})`);
					const card = $(".card-open");
					$(".main-container").html('');
					setTimeout(() => {
						$(".main-container").append(card);
						$(".card-overlay").removeClass("card-slide-up");
						$(".card-open").removeClass("slide-down");
						$(".card-open").addClass("anim-show-card-down");
						new Audio('sounds/card.mp3').play();
						setTimeout(() => {
							async = false;
						}, 800);
					}, 400);
				}, 600);
			}, 400);
		}, 400);
	}
}

function showFriend(pack, name, shiny, grade) {
	if (!async) {
		async = true;
		$(".menu").addClass("close-menu");
		setTimeout(() => {
			$.post("https://DarkRoses_Tradingcards/showFriend", JSON.stringify({ pack: pack, name: name, shiny: shiny, grade: grade }));
			$(".menu").remove();
			async = false;
		}, 400);
	}
}

window.onload = function () {
	var eventCallback = {
		openCard: function (data) {
			openCard(data)
		},
		openPack: function (data) {
			openPack(data)
		},
		openAlbum: function (data) {
			openFolder(data)
		},
		showCard: function (data) {
			showCard(data)
		},
		shown: function (data) {
			shown(data)
		},
		closeFromTarget: function (data) {
			spinBack(data.packName, data.name, data.shiny, data.grade)
		},
		closeFromSource: function (data) {
			putaway(false, false, data.packName, data.name, data.shiny)
		},
		setConfig: function (data) {
			setConfig(data.config, data.lang)
		}
	}

	window.addEventListener('message', function (event) {
		eventCallback[event.data.action](event.data.data);
	})

}



function holo(pack) {
	var $cards = $(".card-cont");
	if (pack) {
		$cards = $(".card-overlay-cards");
	}
	var $style = $(".hover");

	$cards
		.on("mousemove", function (e) {
			// normalise touch/mouse
			var pos = [e.offsetX, e.offsetY];
			e.preventDefault();
			var $card = $(this);
			// math for mouse position
			var l = pos[0];
			var t = pos[1];
			var h = $card.height();
			var w = $card.width();
			var px = Math.abs(Math.floor(100 / w * l) - 100);
			var py = Math.abs(Math.floor(100 / h * t) - 100);
			var pa = (50 - px) + (50 - py);
			// math for gradient / background positions
			var lp = (50 + (px - 50) / 1.5);
			var tp = (50 + (py - 50) / 1.5);
			var px_spark = (50 + (px - 50) / 7);
			var py_spark = (50 + (py - 50) / 7);
			var p_opc = 20 + (Math.abs(pa) * 1.5);
			var ty = ((tp - 50) / 2) * -1;
			var tx = ((lp - 50) / 1.5) * .5;
			// css to apply for active card
			var grad_pos = `background-position: ${lp}% ${tp}%;`
			var sprk_pos = `background-position: ${px_spark}% ${py_spark}%;`
			var opc = `opacity: ${p_opc / 100};`
			var tf = `transform: translate(-50%, -50%) rotateX(${ty}deg) rotateY(${tx}deg)`
			// need to use a <style> tag for psuedo elements
			var style = `
		  .card-overlay#shiny:before { ${grad_pos} }  /* gradient */
		  .card-overlay#shiny:after { ${sprk_pos} ${opc} }   /* sparkles */ 
		  .card-overlay-cards#shiny:before { ${grad_pos} }  /* gradient */
		  .card-overlay-cards#shiny:after { ${sprk_pos} ${opc} }   /* sparkles */ 
		`
			// set / apply css class and style
			//$cards.removeClass("active");
			//$card.attr( "style", tf );
			$style.html(style);
		});
};

function holoOff() {
	var $style = $(".hover");
	$style.html("");
};
