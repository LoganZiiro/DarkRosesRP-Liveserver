// Twitter App JavaScript
class TwitterApp {
    constructor() {
        this.init();
    }
    
    init() {
        this.setupEventListeners();
    }
    
    setupEventListeners() {
        // Tweet Button
        const tweetBtn = document.querySelector('.tweet-btn');
        if (tweetBtn) {
            tweetBtn.addEventListener('click', () => {
                this.postTweet();
            });
        }
        
        // Tweet Text Area
        const tweetText = document.getElementById('tweet-text');
        if (tweetText) {
            tweetText.addEventListener('input', () => {
                this.updateTweetButton();
            });
        }
    }
    
    postTweet() {
        const tweetText = document.getElementById('tweet-text');
        const text = tweetText.value.trim();
        
        if (text.length === 0) {
            alert('Bitte geben Sie einen Tweet-Text ein');
            return;
        }
        
        if (text.length > 280) {
            alert('Tweet ist zu lang (max. 280 Zeichen)');
            return;
        }
        
        // Tweet hinzufügen
        this.addTweet(text);
        
        // Textarea leeren
        tweetText.value = '';
        this.updateTweetButton();
    }
    
    addTweet(text) {
        const twitterFeed = document.querySelector('.twitter-feed');
        const tweetElement = document.createElement('div');
        tweetElement.className = 'tweet';
        
        const now = new Date();
        const timeString = `vor ${Math.floor(Math.random() * 60)} Minuten`;
        
        tweetElement.innerHTML = `
            <div class="tweet-avatar">👤</div>
            <div class="tweet-content">
                <div class="tweet-author">@DarkRosesRP</div>
                <div class="tweet-text">${text}</div>
                <div class="tweet-time">${timeString}</div>
            </div>
        `;
        
        twitterFeed.insertBefore(tweetElement, twitterFeed.firstChild);
    }
    
    updateTweetButton() {
        const tweetText = document.getElementById('tweet-text');
        const tweetBtn = document.querySelector('.tweet-btn');
        const text = tweetText.value.trim();
        
        if (text.length === 0) {
            tweetBtn.disabled = true;
            tweetBtn.style.opacity = '0.5';
        } else {
            tweetBtn.disabled = false;
            tweetBtn.style.opacity = '1';
        }
    }
}

// Initialize when DOM is loaded
document.addEventListener('DOMContentLoaded', () => {
    new TwitterApp();
});

// Listen for theme changes from parent
window.addEventListener('message', (event) => {
    if (event.data.type === 'themeChange') {
        const twitterApp = document.querySelector('.twitter-app');
        if (event.data.darkMode) {
            twitterApp.classList.add('dark-mode');
        } else {
            twitterApp.classList.remove('dark-mode');
        }
    }
});
