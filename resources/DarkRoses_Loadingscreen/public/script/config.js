const config = {
    autoSlideInterval: 10000, // Automatic slide transition time (ms) - 10 Sekunden
    autoPlay: true, // Boolean value to control autoplay
    musicVolume: 0.05, // Default volume level (0 = 0%; 0.5 = 50%; 1 = 100%)

    logoURL: '/public/images/icon.png', // logo url

    background: {
        type: "video", // "image" or "video"
        url: "https://files.darkroses-rp.de/raw/vYGRXGmEJnjOqlrw.mp4", // MP4 video file path or image file path
    },

    socialMedia: [
        // Maximum of 4 items
        { name: "Website", icon: "/public/images/web.svg", link: "https://docs.loganziro.de/" },
        { name: "Discord", icon: "/public/images/discord.svg", link: "https://docs.loganziro.de/" },
        { name: "YouTube", icon: "/public/images/youtube.svg", link: "https://docs.loganziro.de/" },
        { name: "Instagram", icon: "/public/images/insta.svg", link: "https://docs.loganziro.de/" }
    ],

    images: [
        // Lokale Bilder:
        'https://files.darkroses-rp.de/raw/vVHKePGHINTw8lmM.png',
        'https://files.darkroses-rp.de/raw/sKE3OlkWrZNk7UcB.jpg',
        'https://files.darkroses-rp.de/raw/aqXuEC46nslUO7AR.png',
        '/public/images/images_4.png',
        
        // Externe Links (beispiele):
        // 'https://example.com/bild1.jpg',
        // 'https://example.com/bild2.jpg',
        
        // Du kannst sowohl lokale Bilder als auch externe Links verwenden
    ],

    songs: [
        // You can add more songs
        {
            title: 'SleepWalking',
            artist: 'The Chain Gang Of 1974',
            src: '/public/music/Chain-Gang-of-1974-Sleepwalking.mp3',
            img: '/public/images/sleepwalking.jpg'
        },
        {
            title: 'The Setup',
            artist: 'Favored Nations',
            src: '/public/music/The-Setup.mp3',
            img: '/public/images/the-setup.jpg'
        },
        {
            title: 'Welcome The Los Santos',
            artist: 'Oh No',
            src: '/public/music/Welcome-To-Los-Santos.mp3',
            img: '/public/images/welcome-lst.jpg'
        },
    ],

    locales: {
        headerTitle: "Dark Roses RolePlay", // Header title
        headerSubtitles: [
            "Willkommen",
            "Dein neues Roleplay Zeitalter",
            // You can add more subtitles
        ],
        cardTitles: [
            "Willkommen",
            "Erkunde die weiten Welten von Dark Roses",
            // You can add more titles
        ],
        cardDescriptions: [
            "Hier könnte dein Text stehen",
            // You can add more descriptions
        ],
        serverGalleryTitle: "Server Bilder", // Title for the server gallery section
        serverGalleryDescription: "Schau dich um", // Description for the server gallery section
        socialMediaText: "Vergesse unser Sozial Media Kanäle nicht", // Text for social media section
   
    },
};
