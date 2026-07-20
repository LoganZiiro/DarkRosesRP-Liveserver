import { format } from "date-fns";

export interface LProfile {
  id: number;
  name: string;
  age: number;
  gender: string;
  bio?: string;
  job?: string;
  photos: string[];
  interests: string[];
  online?: boolean;
  superliked_me?: boolean;
  action?: string;
  // Nur beim eigenen Profil:
  interested_in?: string;
  min_age?: number;
  max_age?: number;
  paused?: boolean;
  superlikesLeft?: number;
}

export interface LMatch {
  matchId: number;
  matchedAt: number;
  profile: LProfile;
  lastMessage?: string;
  lastDate?: number;
  lastMine?: boolean;
  unread: number;
}

export interface LMessage {
  id: number;
  content: string;
  mine: boolean;
  date: number;
}

// Lovely Akzentfarben (Rosa/Rot wie eine Dating-App)
export const ACCENT = "#F43F5E";
export const GRADIENT = "bg-gradient-to-tr from-rose-600 via-pink-500 to-orange-400";
export const GRADIENT_TEXT =
  "bg-gradient-to-r from-rose-500 to-orange-400 bg-clip-text text-transparent";

export const MAX_PHOTOS = 6;
export const MAX_INTERESTS = 6;
export const MAX_BIO = 300;

// Auswahl an Interessen fuers Profil
export const INTERESTS = [
  "Autos",
  "Tuning",
  "Motorräder",
  "Feiern",
  "Musik",
  "Fitness",
  "Kaffee",
  "Gaming",
  "Kunst",
  "Tattoos",
  "Fotografie",
  "Kochen",
  "Shoppen",
  "Karaoke",
  "Casino",
  "Strand",
  "Hunde",
  "Katzen",
  "Angeln",
  "Basketball",
];

// Gespraechseinstiege fuer leere Chats
export const ICEBREAKERS = [
  "Hey! Deine Fotos sind echt nice 😍",
  "Zwei Wahrheiten, eine Lüge – los! 🎲",
  "Kaffee oder Cocktail für unser erstes Date? ☕🍹",
  "Was machst du gerade so in der Stadt?",
  "Endlich ein Match, das gut aussieht 😏",
];

export const genderLabel = (gender?: string): string => {
  if (gender === "male") return "Mann";
  if (gender === "female") return "Frau";
  return "Divers";
};

export const interestedInLabel = (value?: string): string => {
  if (value === "male") return "Männer";
  if (value === "female") return "Frauen";
  return "Alle";
};

export const timeAgo = (ts: number): string => {
  const diff = Math.floor(Date.now() / 1000) - ts;
  if (diff < 60) return "jetzt";
  if (diff < 3600) return `${Math.floor(diff / 60)} Min.`;
  if (diff < 86400) return `${Math.floor(diff / 3600)} Std.`;
  if (diff < 604800) return `${Math.floor(diff / 86400)} T.`;
  return format(new Date(ts * 1000), "dd.MM.yyyy");
};

export const messageTime = (ts: number): string =>
  format(new Date(ts * 1000), "HH:mm");
