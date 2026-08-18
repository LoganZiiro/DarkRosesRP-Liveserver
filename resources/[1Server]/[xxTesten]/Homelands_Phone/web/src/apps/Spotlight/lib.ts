import { format } from "date-fns";

export interface IGUser {
  id: number;
  username: string;
  display_name?: string;
  avatar?: string;
  bio?: string;
  verified: boolean;
  notify_new_posts?: boolean;
}

export interface IGPost {
  id: string;
  caption: string;
  images: string[];
  user: IGUser;
  date: number;
  likes: number;
  comments: number;
  isLiked: boolean;
}

export interface IGComment {
  id: string;
  content: string;
  user: IGUser;
  date: number;
  likes: number;
  isLiked: boolean;
}

export interface IGStory {
  id: string;
  image: string;
  caption?: string;
  date: number;
  seen: boolean;
  views: number;
}

export interface IGStoryGroup {
  user: IGUser;
  isOwn: boolean;
  allSeen: boolean;
  stories: IGStory[];
}

export interface IGProfile extends IGUser {
  bio?: string;
  followers: number;
  following: number;
  posts: number;
  isFollowing: boolean;
  isBlocked: boolean;
  isOwn: boolean;
  blockedMe?: boolean;
}

// Spotlight Story-Ring Gradient
export const STORY_GRADIENT =
  "bg-gradient-to-tr from-yellow-400 via-pink-500 to-purple-600";

// Spotlight Akzentfarbe
export const IG_BLUE = "#0095F6";

export const timeAgo = (ts: number): string => {
  const diff = Math.floor(Date.now() / 1000) - ts;
  if (diff < 60) return "gerade eben";
  if (diff < 3600) return `vor ${Math.floor(diff / 60)} Min.`;
  if (diff < 86400) return `vor ${Math.floor(diff / 3600)} Std.`;
  if (diff < 604800) return `vor ${Math.floor(diff / 86400)} T.`;
  return format(new Date(ts * 1000), "dd.MM.yyyy");
};
