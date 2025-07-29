// Globale Variablen
let currentLicenseType = null;
let currentQuestions = [];
let currentQuestionIndex = 0;
let correctAnswers = 0;
let timeLeft = 30;
let timerInterval = null;
let selectedAnswer = null;

// Event Listeners
document.addEventListener('DOMContentLoaded', function() {
    setupEventListeners();
    
    // Message Listener für FiveM
    window.addEventListener('message', function(event) {
        const data = event.data;
        
        switch(data.action) {
            case 'openDMV':
                openInterface();
                break;
            case 'closeDMV':
                closeInterface();
                break;
            case 'startTheoryTest':
                startTheoryTest(data.licenseType, data.questions);
                break;
            case 'showResult':
                showTestResult(data.passed, data.score, data.correctAnswers, data.totalQuestions);
                break;
            case 'updateTimer':
                updateTimer(data.time);
                break;
        }
    });
});

function setupEventListeners() {
    // Lizenz-Karten
    document.querySelectorAll('.license-card').forEach(card => {
        card.addEventListener('click', function() {
            const licenseType = this.dataset.type;
            selectLicense(licenseType);
        });
    });
    
    // Test-Karten
    document.querySelectorAll('.test-card').forEach(card => {
        card.addEventListener('click', function() {
            const testType = this.dataset.test;
            selectTest(testType);
        });
    });
    
    // Antwort-Buttons
    document.querySelectorAll('.answer-btn').forEach(btn => {
        btn.addEventListener('click', function() {
            selectAnswer(parseInt(this.dataset.answer));
        });
    });
    
    // ESC-Taste zum Schließen
    document.addEventListener('keydown', function(e) {
        if (e.key === 'Escape') {
            closeInterface();
        }
    });
}

// Interface-Management
function openInterface() {
    document.getElementById('dmv-container').classList.remove('hidden');
    showMainMenu();
    
    // Cursor aktivieren
    fetch('http://localhost/enableCursor', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ enable: true })
    }).catch(() => {});
}

function closeInterface() {
    document.getElementById('dmv-container').classList.add('hidden');
    resetInterface();
    
    // Cursor deaktivieren und FiveM benachrichtigen
    fetch('http://localhost/enableCursor', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ enable: false })
    }).catch(() => {});
    
    fetch('http://localhost/closeDMV', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    }).catch(() => {});
}

function resetInterface() {
    // Alle Panels verstecken
    document.querySelectorAll('.menu-panel').forEach(panel => {
        panel.classList.add('hidden');
    });
    
    // Timer stoppen
    if (timerInterval) {
        clearInterval(timerInterval);
        timerInterval = null;
    }
    
    // Variablen zurücksetzen
    currentLicenseType = null;
    currentQuestions = [];
    currentQuestionIndex = 0;
    correctAnswers = 0;
    selectedAnswer = null;
    timeLeft = 30;
}

// Menu Navigation
function showMainMenu() {
    hideAllPanels();
    document.getElementById('main-menu').classList.remove('hidden');
}

function showTestMenu() {
    hideAllPanels();
    document.getElementById('test-menu').classList.remove('hidden');
}

function showTheoryTest() {
    hideAllPanels();
    document.getElementById('theory-test').classList.remove('hidden');
}

function showTestResult(passed, score, correct, total) {
    hideAllPanels();
    
    const resultPanel = document.getElementById('test-result');
    const resultIcon = document.getElementById('result-icon');
    const resultTitle = document.getElementById('result-title');
    const correctAnswersSpan = document.getElementById('correct-answers');
    const totalQuestionsSpan = document.getElementById('total-questions');
    const finalScoreSpan = document.getElementById('final-score');
    
    if (passed) {
        resultIcon.textContent = '✅';
        resultIcon.className = 'result-icon success';
        resultTitle.textContent = 'Test bestanden! 🎉';
    } else {
        resultIcon.textContent = '❌';
        resultIcon.className = 'result-icon failure';
        resultTitle.textContent = 'Test nicht bestanden 😔';
    }
    
    correctAnswersSpan.textContent = correct;
    totalQuestionsSpan.textContent = total;
    finalScoreSpan.textContent = score + '%';
    
    resultPanel.classList.remove('hidden');
}

function hideAllPanels() {
    document.querySelectorAll('.menu-panel').forEach(panel => {
        panel.classList.add('hidden');
    });
}

// Lizenz-Auswahl
function selectLicense(licenseType) {
    currentLicenseType = licenseType;
    
    const licenseNames = {
        'auto': 'PKW Führerschein (Klasse B)',
        'motorrad': 'Motorrad Führerschein (Klasse A)',
        'lkw': 'LKW Führerschein (Klasse C)'
    };
    
    document.getElementById('selected-license').textContent = licenseNames[licenseType];
    showTestMenu();
}

// Test-Auswahl
function selectTest(testType) {
    if (testType === 'theory') {
        // FiveM benachrichtigen, dass Theorietest gestartet werden soll
        fetch('http://localhost/startTheoryTest', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ licenseType: currentLicenseType })
        }).catch(() => {});
        
    } else if (testType === 'practical') {
        // FiveM benachrichtigen, dass praktischer Test gestartet werden soll
        fetch('http://localhost/startPracticalTest', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ licenseType: currentLicenseType })
        }).catch(() => {});
        
        closeInterface();
    }
}

// Theorietest-Funktionen
function startTheoryTest(licenseType, questions) {
    currentLicenseType = licenseType;
    currentQuestions = questions;
    currentQuestionIndex = 0;
    correctAnswers = 0;
    timeLeft = 30;
    
    showTheoryTest();
    displayQuestion();
    startTimer();
}

function displayQuestion() {
    if (currentQuestionIndex >= currentQuestions.length) {
        finishTest();
        return;
    }
    
    const question = currentQuestions[currentQuestionIndex];
    
    // Frage-Info aktualisieren
    document.getElementById('question-counter').textContent = 
        `Frage ${currentQuestionIndex + 1} von ${currentQuestions.length}`;
    
    // Frage anzeigen
    document.getElementById('question-text').textContent = question.question;
    
    // Antworten aktualisieren
    const answerButtons = document.querySelectorAll('.answer-btn');
    answerButtons.forEach((btn, index) => {
        if (index < question.answers.length) {
            btn.style.display = 'flex';
            btn.querySelector('.answer-text').textContent = question.answers[index];
            btn.classList.remove('selected', 'correct', 'wrong');
        } else {
            btn.style.display = 'none';
        }
    });
    
    // Button-Status zurücksetzen
    selectedAnswer = null;
    document.getElementById('next-question').style.display = 'inline-block';
    document.getElementById('finish-test').classList.add('hidden');
    
    // Timer zurücksetzen
    timeLeft = 30;
    updateTimerDisplay();
}

function selectAnswer(answerIndex) {
    // Vorherige Auswahl entfernen
    document.querySelectorAll('.answer-btn').forEach(btn => {
        btn.classList.remove('selected');
    });
    
    // Neue Auswahl markieren
    const selectedBtn = document.querySelector(`[data-answer="${answerIndex}"]`);
    selectedBtn.classList.add('selected');
    
    selectedAnswer = answerIndex;
}

function nextQuestion() {
    if (selectedAnswer === null) {
        showNotification('Bitte wählen Sie eine Antwort aus!');
        return;
    }
    
    const question = currentQuestions[currentQuestionIndex];
    
    // Richtige/falsche Antwort markieren
    document.querySelectorAll('.answer-btn').forEach((btn, index) => {
        const answerIndex = parseInt(btn.dataset.answer);
        if (answerIndex === question.correct) {
            btn.classList.add('correct');
        } else if (answerIndex === selectedAnswer && selectedAnswer !== question.correct) {
            btn.classList.add('wrong');
        }
    });
    
    // Richtige Antwort zählen
    if (selectedAnswer === question.correct) {
        correctAnswers++;
    }
    
    // Kurz warten, dann nächste Frage
    setTimeout(() => {
        currentQuestionIndex++;
        
        if (currentQuestionIndex >= currentQuestions.length) {
            document.getElementById('next-question').classList.add('hidden');
            document.getElementById('finish-test').classList.remove('hidden');
        } else {
            displayQuestion();
            startTimer();
        }
    }, 1500);
}

function finishTest() {
    stopTimer();
    
    const totalQuestions = currentQuestions.length;
    const score = Math.round((correctAnswers / totalQuestions) * 100);
    const passed = score >= 80; // 80% zum Bestehen
    
    // FiveM über Testergebnis informieren
    fetch('http://localhost/finishTheoryTest', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
            licenseType: currentLicenseType,
            passed: passed,
            score: score,
            correctAnswers: correctAnswers,
            totalQuestions: totalQuestions
        })
    }).catch(() => {});
    
    showTestResult(passed, score, correctAnswers, totalQuestions);
}

// Timer-Funktionen
function startTimer() {
    stopTimer(); // Vorherigen Timer stoppen
    
    timerInterval = setInterval(() => {
        timeLeft--;
        updateTimerDisplay();
        
        if (timeLeft <= 0) {
            // Zeit abgelaufen, automatisch nächste Frage
            if (selectedAnswer === null) {
                selectedAnswer = 1; // Erste Antwort als Standard
            }
            nextQuestion();
        }
    }, 1000);
}

function stopTimer() {
    if (timerInterval) {
        clearInterval(timerInterval);
        timerInterval = null;
    }
}

function updateTimerDisplay() {
    const timerElement = document.getElementById('timer');
    timerElement.textContent = `Zeit: ${timeLeft}s`;
    
    // Farbe ändern bei wenig Zeit
    if (timeLeft <= 10) {
        timerElement.style.color = '#ff6b6b';
    } else if (timeLeft <= 20) {
        timerElement.style.color = '#ffa726';
    } else {
        timerElement.style.color = '#4facfe';
    }
}

// Utility-Funktionen
function showNotification(message) {
    // Einfache Benachrichtigung erstellen
    const notification = document.createElement('div');
    notification.style.cssText = `
        position: fixed;
        top: 20px;
        right: 20px;
        background: linear-gradient(45deg, #ff6b6b, #fa5252);
        color: white;
        padding: 15px 20px;
        border-radius: 8px;
        z-index: 10000;
        font-weight: bold;
        box-shadow: 0 5px 15px rgba(255, 107, 107, 0.4);
        animation: slideInRight 0.3s ease-out;
    `;
    notification.textContent = message;
    
    document.body.appendChild(notification);
    
    // Nach 3 Sekunden automatisch entfernen
    setTimeout(() => {
        notification.style.animation = 'slideOutRight 0.3s ease-out';
        setTimeout(() => {
            if (notification.parentNode) {
                notification.parentNode.removeChild(notification);
            }
        }, 300);
    }, 3000);
}

// CSS-Animationen für Benachrichtigungen hinzufügen
const style = document.createElement('style');
style.textContent = `
    @keyframes slideInRight {
        from {
            transform: translateX(100%);
            opacity: 0;
        }
        to {
            transform: translateX(0);
            opacity: 1;
        }
    }
    
    @keyframes slideOutRight {
        from {
            transform: translateX(0);
            opacity: 1;
        }
        to {
            transform: translateX(100%);
            opacity: 0;
        }
    }
`;
document.head.appendChild(style);

// Entwicklungshelfer (nur für Tests)
if (window.location.hostname === 'localhost' || window.location.hostname === '127.0.0.1') {
    // Test-Daten für lokale Entwicklung
    window.testDMV = function() {
        const testQuestions = [
            {
                question: "Was ist die Höchstgeschwindigkeit innerhalb geschlossener Ortschaften?",
                answers: ["30 km/h", "50 km/h", "60 km/h", "70 km/h"],
                correct: 2
            },
            {
                question: "Bei welcher Promillegrenze ist das Fahren verboten?",
                answers: ["0,3 ‰", "0,5 ‰", "0,8 ‰", "1,0 ‰"],
                correct: 2
            }
        ];
        
        openInterface();
        setTimeout(() => {
            startTheoryTest('auto', testQuestions);
        }, 1000);
    };
    
    console.log('DMV UI geladen. Verwende window.testDMV() zum Testen.');
}