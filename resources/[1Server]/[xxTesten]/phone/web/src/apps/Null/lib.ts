import { format } from "date-fns";

export interface NGroup {
  id: number;
  name: string;
  hasPassword: boolean;
  isOwner: boolean;
  members: number;
  unread: number;
  lastMessage?: {
    content: string;
    alias: string;
    timestamp: number;
  };
}

export interface NMessage {
  id: number;
  content: string;
  alias: string;
  mine: boolean;
  timestamp: number;
}

// Null Akzentfarbe (Giftgruen auf Schwarz)
export const ACCENT = "#00E68A";
export const ACCENT_DIM = "rgba(0,230,138,0.12)";
export const BG = "#050807";
export const PANEL = "#0C1210";

export const timeAgo = (ts: number): string => {
  const diff = Math.floor(Date.now() / 1000) - ts;
  if (diff < 60) return "jetzt";
  if (diff < 3600) return `${Math.floor(diff / 60)} Min.`;
  if (diff < 86400) return `${Math.floor(diff / 3600)} Std.`;
  if (diff < 604800) return `${Math.floor(diff / 86400)} T.`;
  return format(new Date(ts * 1000), "dd.MM.yyyy");
};

export const msgTime = (ts: number): string => {
  const date = new Date(ts * 1000);
  const now = new Date();
  const sameDay = date.toDateString() === now.toDateString();
  return sameDay
    ? format(date, "HH:mm")
    : format(date, "dd.MM. HH:mm");
};
