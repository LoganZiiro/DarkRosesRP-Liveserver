import { format } from "date-fns";

export interface TUser {
  id?: number;
  username: string;
  display_name?: string;
  avatar?: string;
  banner?: string;
  bio?: string;
  verified: boolean;
  notify_new_posts?: boolean;
}

export interface TPost {
  feedId: string;
  id: string;
  content: string;
  images: string[];
  user: TUser;
  date: number;
  likes: number;
  replies: number;
  reposts: number;
  isLiked: boolean;
  isReposted: boolean;
  repostedBy?: { username: string; display_name?: string };
}

export interface TProfile extends TUser {
  bio?: string;
  followers: number;
  following: number;
  posts: number;
  isFollowing: boolean;
  isBlocked: boolean;
  isOwn: boolean;
  blockedMe?: boolean;
}

// Threadly Akzentfarbe (Violett)
export const ACCENT = "#8B5CF6";

// Repost-Gruen
export const REPOST_GREEN = "#00BA7C";

// Banner-Fallback, wenn kein eigenes Banner gesetzt ist
export const BANNER_GRADIENT =
  "bg-gradient-to-r from-violet-600 via-purple-500 to-fuchsia-500";

export const timeAgo = (ts: number): string => {
  const diff = Math.floor(Date.now() / 1000) - ts;
  if (diff < 60) return "jetzt";
  if (diff < 3600) return `${Math.floor(diff / 60)} Min.`;
  if (diff < 86400) return `${Math.floor(diff / 3600)} Std.`;
  if (diff < 604800) return `${Math.floor(diff / 86400)} T.`;
  return format(new Date(ts * 1000), "dd.MM.yyyy");
};
