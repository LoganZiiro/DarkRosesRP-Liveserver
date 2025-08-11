const app = new Vue({
    el: '#app',

    data: {
        nomeRisorsa: GetParentResourceName(),
        schermata: 'license',
        domande: [],
        allQuestions: {}, // Alle Fragen nach Führerschein-Typ
        license: [],
        userLicense: [],
        currentQuestions: false,
        currentQuestion: {},
        selectedIndex: false,
        licenseSelected: false,
        correctAnswers: 0,
        descriptionTitle: "",
        puntiMinimi: 1,
        facendoTeoria: false,
        facendoPratica: false,
        // TIMER HINZUGEFÜGT - KORRIGIERT: Initialisierung
        timeLeft: 30,
        timerInterval: null,
        timePerQuestion: 30,
        // NEU: Cooldown Status für praktische Prüfungen
        practiceCooldowns: {}, // { licenseType: { active: true, hoursLeft: 12 } }
        config: {
            Lang: {
                dmv: 'Fahrschule Los Santos',
                point: 'Punkte',
                error: 'Fehler',
                ok: 'OK',
                start_theory: 'Theorie starten',
                theory_before: 'Theorie zuerst',
                test_passed: 'Bestanden',
                already_done: 'Bereits gemacht',
                start_practice: 'Praxis starten',
                theory_success: 'Theorieprüfung bestanden!',
                theory_error: 'Theorieprüfung nicht bestanden!',
                practice_success: 'Praktische Prüfung bestanden!',
                practice_error: 'Praktische Prüfung nicht bestanden!',
                money_error: 'Sie benötigen noch %s$ mehr!',
                practice_cooldown_active: 'Sie müssen noch %s Stunde(n) warten!',
                practice_blocked: 'Gesperrt für %s Std.'
            },
            MaxErrors: 3
        },
        contanti: 0,
        banca: 0
    },

    methods: {
        postMessage(type, data) {
            $.post(`https://${this.nomeRisorsa}/${type}`, JSON.stringify(data));
        },

        // GEÄNDERT: Cooldown-Status berücksichtigen
        checkLicense(license) {
            if (!this.userLicense || !Array.isArray(this.userLicense)) {
                return "theory";
            }
            
            // Prüfen ob praktische Prüfung im Cooldown ist
            if (this.practiceCooldowns[license] && this.practiceCooldowns[license].active) {
                return "cooldown";
            }
            
            for(const[k,v] of Object.entries(this.userLicense)) {
                if(v.id == license) {
                    if(v.theory && !v.practice) {
                        return "practice"
                    } else if(v.theory && v.practice) {
                        return "none"
                    } else {
                        return "theory"
                    }
                }
            }
            return "theory"; // Default: theory verfügbar
        },

        // NEU: Cooldown-Status für Anzeige formatieren
        getCooldownText(license) {
            if (!this.practiceCooldowns[license]) return "";
            
            const cooldown = this.practiceCooldowns[license];
            if (cooldown.active && cooldown.hoursLeft) {
                return this.config.Lang.practice_blocked.replace("%s", cooldown.hoursLeft);
            }
            return "";
        },

        getNotAttr() {
            var cosi = []
            if (!this.currentQuestions) return cosi;
            
            for(const[k,v] of Object.entries(this.currentQuestions)) {
                if(!v.attr) {
                    cosi.push(k)
                }
            }
            return cosi
        },

        // TIMER FUNKTIONEN HINZUGEFÜGT - KORRIGIERT
        startTimer() {
            this.stopTimer(); // Vorherigen Timer stoppen
            this.timeLeft = this.timePerQuestion;
            
            this.timerInterval = setInterval(() => {
                this.timeLeft--;
                
                if (this.timeLeft <= 0) {
                    // Zeit abgelaufen - automatisch nächste Frage
                    console.log('Zeit abgelaufen! Gehe zur nächsten Frage');
                    this.updateQuestion();
                }
            }, 1000);
        },

        stopTimer() {
            if (this.timerInterval) {
                clearInterval(this.timerInterval);
                this.timerInterval = null;
            }
        },

        // TIMER STATUS ANZEIGEN - KORRIGIERT
        getTimerColor() {
            if (!this.timeLeft || this.timeLeft <= 5) return '#ff4444'; // Rot
            if (this.timeLeft <= 10) return '#ff8800'; // Orange
            return '#00ff00'; // Grün
        },

        updateQuestion(disableupdate, controllocheck) {
            // Timer stoppen
            this.stopTimer();
            
            $("input[type='radio']").prop('checked', false);
            if(!disableupdate) {
                if(this.selectedIndex !== false) {
                    if(this.currentQuestion && this.currentQuestion.options && 
                       this.currentQuestion.options[this.selectedIndex] && 
                       this.currentQuestion.options[this.selectedIndex].correct) {
                        this.correctAnswers = this.correctAnswers + 1
                    }
                }
            }

            if(this.getNotAttr().length == 0) {
                this.currentQuestion = false
                this.updateSchermata('risultato')
                this.selectedIndex = false
                if(this.correctAnswers >= this.puntiMinimi) {
                    this.postMessage('theoryOk', {
                        license: this.licenseSelected
                    })
                    this.licenseSelected = false
                    this.descriptionTitle = this.config.Lang.theory_success
                } else {
                    this.descriptionTitle = this.config.Lang.theory_error
                }
                if (this.currentQuestions) {
                    for(const[k,v] of Object.entries(this.currentQuestions)) {
                        v.attr = false
                    }
                }
                return
            }
            
            if (!this.domande || this.domande.length === 0) {
                console.error('Keine Fragen verfügbar');
                return;
            }
            
            var randomNumber = Math.floor(Math.random() * this.domande.length);
            for(const[k,v] of Object.entries(this.currentQuestions)) {
                if(k == randomNumber && v.attr) {
                    this.updateQuestion(true)
                    return
                }
            }
            for(const[k,v] of Object.entries(this.currentQuestions)) {
                if(k == randomNumber) {
                    v.attr = true
                    this.currentQuestion = this.domande[randomNumber]
                    this.descriptionTitle = this.currentQuestion ? this.currentQuestion.label : ""
                }
            }
            this.updateSelectedQuestion(false)
            
            // TIMER STARTEN für neue Frage - nur wenn Theorie aktiv
            if (this.facendoTeoria) {
                this.startTimer();
            }
        },  

        updateSelectedQuestion(index) {
            this.selectedIndex = index
        },

        // GEÄNDERT: Führerschein-spezifische Fragen laden - KORRIGIERT
        startTheory(id, question) {
            console.log('Starting theory for license:', id);
            console.log('Available questions:', this.allQuestions);
            
            // Führerschein-spezifische Fragen laden
            let licenseQuestions = this.allQuestions[id] || this.allQuestions['auto'] || [];
            
            if (licenseQuestions.length === 0) {
                console.error('Keine Fragen für Führerschein-Typ gefunden:', id);
                this.descriptionTitle = "Fehler: Keine Fragen verfügbar";
                setTimeout(() => {
                    this.descriptionTitle = ""
                }, 3000);
                return;
            }
            
            console.log('Using questions for license type:', id, licenseQuestions);
            
            // Geld prüfen und abziehen
            let canAfford = false;
            for(const[k,v] of Object.entries(this.license)) {
                if(v.id == id) {
                    if(this.contanti >= v.pricing.theory) {
                        this.postMessage('removeMoney', {
                            account: "money",
                            amount: v.pricing.theory
                        })
                        canAfford = true;
                    } else if(this.banca >= v.pricing.theory) {
                        this.postMessage('removeMoney', {
                            account: "bank",
                            amount: v.pricing.theory
                        })
                        canAfford = true;
                    } else {
                        var missingMoney = v.pricing.theory - this.contanti
                        this.descriptionTitle = this.config.Lang.money_error.replace("%s", missingMoney)
                        setTimeout(() => {
                            this.descriptionTitle = ""
                        }, 5000);
                        return
                    }
                    break;
                }
            }
            
            if (!canAfford) {
                this.descriptionTitle = "Nicht genug Geld verfügbar";
                setTimeout(() => {
                    this.descriptionTitle = ""
                }, 3000);
                return;
            }
            
            this.facendoTeoria = true
            this.facendoPratica = false
            this.licenseSelected = id + "dmv"
            this.correctAnswers = 0
            this.updateSchermata('theory')
            
            // GEÄNDERT: Führerschein-spezifische Fragen verwenden
            this.domande = licenseQuestions;
            this.currentQuestions = licenseQuestions.map(() => ({ attr: false }));
            
            // Mindestpunktzahl auf 80% der Fragen setzen
            this.puntiMinimi = Math.ceil(licenseQuestions.length * 0.8);
            
            console.log('Questions loaded:', this.domande.length, 'Minimum points:', this.puntiMinimi);
            
            this.correctAnswers = 0
            this.updateQuestion()
        },

        // GEÄNDERT: Cooldown-Check für praktische Prüfung
        startPractice(id) {
            // Prüfen ob praktische Prüfung im Cooldown ist
            if (this.practiceCooldowns[id] && this.practiceCooldowns[id].active) {
                const hoursLeft = this.practiceCooldowns[id].hoursLeft || 0;
                this.descriptionTitle = this.config.Lang.practice_cooldown_active.replace("%s", hoursLeft);
                setTimeout(() => {
                    this.descriptionTitle = ""
                }, 5000);
                return;
            }

            let canAfford = false;
            for(const[k,v] of Object.entries(this.license)) {
                if(v.id == id) {
                    if(this.contanti >= v.pricing.practice) {
                        this.postMessage('removeMoney', {
                            account: "money",
                            amount: v.pricing.practice
                        })
                        canAfford = true;
                    } else if(this.banca >= v.pricing.practice) {
                        this.postMessage('removeMoney', {
                            account: "bank",
                            amount: v.pricing.practice
                        })
                        canAfford = true;
                    } else {
                        var missingMoney = v.pricing.practice - this.contanti
                        this.descriptionTitle = this.config.Lang.money_error.replace("%s", missingMoney)
                        setTimeout(() => {
                            this.descriptionTitle = ""
                        }, 5000);
                        return
                    }
                    break;
                }
            }
            
            if (!canAfford) {
                this.descriptionTitle = "Nicht genug Geld verfügbar";
                setTimeout(() => {
                    this.descriptionTitle = ""
                }, 3000);
                return;
            }
            
            this.licenseSelected = id
            this.facendoTeoria = false 
            this.facendoPratica = true
            $("#app").fadeOut(800)
            this.postMessage("close")
            this.postMessage('startPractice', {
                license: id
            })   
        },

        updateDescription(msg) {
            this.descriptionTitle = msg || ""
        },

        close() {
            this.facendoPratica = false
            this.facendoTeoria = false
            this.stopTimer(); // Timer beim Schließen stoppen
            $("#app").fadeOut(800)
            this.postMessage("close")
        },

        updateSchermata(sch) {
            this.schermata = sch
            if(sch == "license") {
                this.updateDescription("")
                this.facendoTeoria = false
                this.facendoPratica = false
                this.stopTimer(); // Timer stoppen wenn zurück zum Hauptmenü
            }
        }
    },

    // VUE LIFECYCLE - Timer cleanup - KORRIGIERT
    beforeDestroy() {
        this.stopTimer();
    },
    
    // HINZUGEFÜGT: Mounted lifecycle
    mounted() {
        console.log('Vue app mounted');
    }
});

window.addEventListener('message', function(event) {
    var data = event.data;
    console.log('Message received:', data);
    
    if (data.type === "OPEN") {
        $("#app").fadeIn(500)
        app.userLicense = data.licenses || []
        app.license = data.license || []
        app.updateSchermata('license')
    } else if(data.type === "UPDATE_LICENSE") {
        app.userLicense = data.licenses || []
    } else if(data.type === "DISPLAY_RISULTATO") {
        $("#app").fadeIn(800)
        app.correctAnswers = data.errori || 0
        app.updateSchermata('risultato')
        app.facendoPratica = true
        app.facendoTeoria = false
        if(data.errori >= app.config.MaxErrors) {
            app.descriptionTitle = app.config.Lang["practice_error"]
        } else {
            app.descriptionTitle = app.config.Lang["practice_success"]
            app.postMessage('practiceOk', {
                license: app.licenseSelected
            })
        }
    } else if(data.type === "SET_CONFIG") {
        console.log('Setting config:', data.config);
        // Config-Daten sicher übernehmen
        if(data.config && data.config.Lang) {
            app.config.Lang = Object.assign(app.config.Lang, data.config.Lang);
        }
        
        // GEÄNDERT: Alle Fragen nach Führerschein-Typ speichern
        if(data.config && data.config.Questions) {
            app.allQuestions = data.config.Questions;
            console.log('All questions loaded:', app.allQuestions);
        }
        
        // TIMER KONFIGURATION HINZUGEFÜGT
        if(data.config && data.config.TimePerQuestion) {
            app.timePerQuestion = data.config.TimePerQuestion;
            app.timeLeft = app.timePerQuestion; // Initialisierung korrigiert
        }
        
        if(data.config && data.config.PuntiMinimi) {
            app.puntiMinimi = data.config.PuntiMinimi;
        }
        if(data.config && data.config.MaxErrors) {
            app.config.MaxErrors = data.config.MaxErrors;
        }
    } else if(data.type === "SET_MONEY") {
        app.contanti = data.contanti || 0;
        app.banca = data.banca || 0;
    } else if(data.type === "SET_PRACTICE_COOLDOWN") {
        // NEU: Cooldown-Status für praktische Prüfungen setzen
        console.log('Setting practice cooldown:', data);
        if (data.licenseType && data.cooldown) {
            app.practiceCooldowns[data.licenseType] = {
                active: data.cooldown.active || false,
                hoursLeft: data.cooldown.hoursLeft || 0
            };
        }
    }
});

document.onkeyup = function (data) {
    if (data.key == 'Escape' && app.schermata == 'license') {
        $("#app").fadeOut(800)
        app.postMessage("close")
    }
};