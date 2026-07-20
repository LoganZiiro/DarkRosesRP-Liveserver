import type { CSSProperties } from "react";
import { v4 } from "uuid";
import { post } from "../../lib/post";

// Mehrzeiliges Abschneiden (Tailwind 3.0 hat noch kein line-clamp)
export const clamp = (lines: number): CSSProperties => ({
  display: "-webkit-box",
  WebkitLineClamp: lines,
  WebkitBoxOrient: "vertical",
  overflow: "hidden",
});

export type BlockType = "heading" | "text" | "image" | "video";

export interface IBlock {
  id: string;
  type: BlockType;
  content?: string;
  url?: string;
  caption?: string;
}

export type ArticleStatus = "draft" | "published";

export interface IArticleSummary {
  id: string;
  status: ArticleStatus;
  category?: string | null;
  title: string;
  excerpt?: string;
  coverImage?: string | null;
  featured: boolean;
  authorName?: string | null;
  authorLabel?: string | null;
  views: number;
  createdAt: number;
  updatedAt: number;
  publishedAt: number;
}

export interface IArticleDetail extends IArticleSummary {
  blocks: IBlock[];
  authorJob?: string | null;
  updatedBy?: string | null;
  canEdit?: boolean;
}

export interface IComment {
  id: string;
  articleId: string;
  authorName: string;
  content: string;
  createdAt: number;
  isOwn?: boolean;
}

export interface ICategory {
  id: string;
  label: string;
}

export interface IFeedState {
  articles: IArticleSummary[];
  canEdit: boolean;
  editorLabel?: string | null;
  editorColor: string;
  config: {
    categories: ICategory[];
  };
}

export const EMPTY_FEED_STATE: IFeedState = {
  articles: [],
  canEdit: false,
  editorColor: "red",
  config: { categories: [] },
};

/* -------------------------------------------------------------------------- */
/* Styling-Helfer                                                             */
/* Volle Tailwind-Klassen als Literale, damit der JIT sie erkennt.            */
/* -------------------------------------------------------------------------- */

export interface IAccent {
  text: string;
  chipBg: string;
  softBg: string;
  ring: string;
  bar: string;
  btn: string;
}

export const ACCENTS: Record<string, IAccent> = {
  blue: { text: "text-blue-500", chipBg: "bg-blue-500 text-white", softBg: "bg-blue-500/10", ring: "ring-blue-500/30", bar: "bg-blue-500", btn: "bg-blue-500 hover:bg-blue-600 shadow-blue-500/30" },
  sky: { text: "text-sky-500", chipBg: "bg-sky-500 text-white", softBg: "bg-sky-500/10", ring: "ring-sky-500/30", bar: "bg-sky-500", btn: "bg-sky-500 hover:bg-sky-600 shadow-sky-500/30" },
  red: { text: "text-red-500", chipBg: "bg-red-500 text-white", softBg: "bg-red-500/10", ring: "ring-red-500/30", bar: "bg-red-500", btn: "bg-red-500 hover:bg-red-600 shadow-red-500/30" },
  rose: { text: "text-rose-500", chipBg: "bg-rose-500 text-white", softBg: "bg-rose-500/10", ring: "ring-rose-500/30", bar: "bg-rose-500", btn: "bg-rose-500 hover:bg-rose-600 shadow-rose-500/30" },
  amber: { text: "text-amber-500", chipBg: "bg-amber-500 text-white", softBg: "bg-amber-500/10", ring: "ring-amber-500/30", bar: "bg-amber-500", btn: "bg-amber-500 hover:bg-amber-600 shadow-amber-500/30" },
  emerald: { text: "text-emerald-500", chipBg: "bg-emerald-500 text-white", softBg: "bg-emerald-500/10", ring: "ring-emerald-500/30", bar: "bg-emerald-500", btn: "bg-emerald-500 hover:bg-emerald-600 shadow-emerald-500/30" },
  violet: { text: "text-violet-500", chipBg: "bg-violet-500 text-white", softBg: "bg-violet-500/10", ring: "ring-violet-500/30", bar: "bg-violet-500", btn: "bg-violet-500 hover:bg-violet-600 shadow-violet-500/30" },
  zinc: { text: "text-zinc-500", chipBg: "bg-zinc-500 text-white", softBg: "bg-zinc-500/10", ring: "ring-zinc-500/30", bar: "bg-zinc-500", btn: "bg-zinc-500 hover:bg-zinc-600 shadow-zinc-500/30" },
};
export const accentOf = (c?: string | null): IAccent => ACCENTS[c || "red"] || ACCENTS.red;

export const nowSec = () => Math.floor(Date.now() / 1000);

export function timeAgo(ts?: number, justNow = "gerade eben"): string {
  if (!ts) return "";
  const diff = Math.max(0, nowSec() - ts);
  if (diff < 60) return justNow;
  if (diff < 3600) return `vor ${Math.floor(diff / 60)} Min.`;
  if (diff < 86400) return `vor ${Math.floor(diff / 3600)} Std.`;
  if (diff < 604800) return `vor ${Math.floor(diff / 86400)} T.`;
  return new Date(ts * 1000).toLocaleDateString("de-DE", { day: "2-digit", month: "short" });
}

export function fullDate(ts?: number): string {
  if (!ts) return "";
  return new Date(ts * 1000).toLocaleString("de-DE", {
    day: "2-digit", month: "long", year: "numeric", hour: "2-digit", minute: "2-digit",
  });
}

export const newId = () => v4();

/* -------------------------------------------------------------------------- */
/* API-Wrapper: NUI-Callbacks, im Browser-Dev Fallback auf localStorage,      */
/* damit die App inkl. Redaktions-Ansicht in der Vorschau testbar ist.        */
/* -------------------------------------------------------------------------- */

const DEV: boolean = Boolean((import.meta as any).env?.DEV);
const LS_ARTICLES = "weazelnews_dev_articles_v1";
const LS_COMMENTS = "weazelnews_dev_comments_v1";

const DEV_CATEGORIES: ICategory[] = [
  { id: "politik", label: "Politik" },
  { id: "alltag", label: "Alltag" },
  { id: "unterhaltung", label: "Unterhaltung" },
];

const devSeedArticles = (): IArticleDetail[] => {
  const t = nowSec();
  return [
    {
      id: "seed-1", status: "published", category: "alltag", featured: true,
      title: "Großbrand im Hafenviertel – Feuerwehr im Dauereinsatz",
      excerpt: "Ein Großbrand hat am Abend das Hafenviertel erschüttert. Die Feuerwehr kämpft seit Stunden gegen die Flammen.",
      coverImage: "https://images.unsplash.com/photo-1523528283115-9bf9b1699245?w=800&q=60",
      blocks: [
        { id: "b1", type: "text", content: "Am gestrigen Abend brach im Hafenviertel von Los Santos ein Großbrand aus, der mehrere Lagerhallen erfasste. Die Feuerwehr rückte mit einem Großaufgebot an, um ein Übergreifen der Flammen auf umliegende Gebäude zu verhindern." },
        { id: "b2", type: "image", url: "https://images.unsplash.com/photo-1600411833196-7c1f6b1a8b0b?w=800&q=60", caption: "Löscharbeiten dauerten die ganze Nacht an." },
        { id: "b3", type: "heading", content: "Ursache noch unklar" },
        { id: "b4", type: "text", content: "Über die Ursache des Feuers herrscht bislang Unklarheit. Ermittler gehen derzeit von einem technischen Defekt aus, schließen jedoch Brandstiftung nicht vollständig aus." },
      ],
      authorName: "Gus Chill", authorLabel: "Weazel News Redaktion", views: 284,
      createdAt: t - 5400, updatedAt: t - 5400, publishedAt: t - 5400,
    },
    {
      id: "seed-2", status: "published", category: "politik", featured: false,
      title: "Bürgermeister kündigt neues Infrastrukturpaket an",
      excerpt: "In einer Pressekonferenz stellte die Stadtverwaltung umfangreiche Investitionen in Straßen und Nahverkehr vor.",
      coverImage: null,
      blocks: [
        { id: "b1", type: "text", content: "In der heutigen Pressekonferenz stellte der Bürgermeister ein umfangreiches Investitionsprogramm vor. Geplant sind Sanierungen der Hauptverkehrsstraßen sowie der Ausbau des öffentlichen Nahverkehrs in den kommenden Monaten." },
      ],
      authorName: "Jack Chill-Reese", authorLabel: "Weazel News Redaktion", views: 96,
      createdAt: t - 9000, updatedAt: t - 9000, publishedAt: t - 9000,
    },
    {
      id: "seed-3", status: "published", category: "unterhaltung", featured: false,
      title: "Neues Vinewood-Kino eröffnet am Wochenende",
      excerpt: "Los Santos bekommt ein neues Lichtspielhaus mit acht Sälen direkt am Vinewood Boulevard.",
      coverImage: null,
      blocks: [
        { id: "b1", type: "text", content: "Am Wochenende eröffnet am Vinewood Boulevard ein neues Kino mit acht Sälen und moderner Technik. Zur Eröffnung wird ein Rahmenprogramm mit Live-Musik geboten." },
      ],
      authorName: "Gus Chill", authorLabel: "Weazel News Redaktion", views: 41,
      createdAt: t - 40000, updatedAt: t - 40000, publishedAt: t - 40000,
    },
    {
      id: "seed-draft-1", status: "draft", category: "alltag", featured: false,
      title: "Entwurf: Neue Buslinie geplant",
      excerpt: "",
      coverImage: null,
      blocks: [
        { id: "b1", type: "text", content: "Noch nicht fertig ausformuliert..." },
      ],
      authorName: "Ich", authorLabel: "Weazel News Redaktion", views: 0,
      createdAt: t - 600, updatedAt: t - 600, publishedAt: 0,
    },
  ];
};

const devSeedComments = (): Record<string, IComment[]> => ({
  "seed-1": [
    { id: "c1", articleId: "seed-1", authorName: "Max Mustermann", content: "Hoffentlich ist niemand verletzt worden!", createdAt: nowSec() - 3000 },
    { id: "c2", articleId: "seed-1", authorName: "Ich", content: "Ich habe den Rauch bis zum Vinewood Hills gesehen.", createdAt: nowSec() - 1200, isOwn: true },
  ],
});

function devLoadArticles(): IArticleDetail[] {
  try {
    const raw = localStorage.getItem(LS_ARTICLES);
    if (raw) return JSON.parse(raw);
  } catch {}
  const seed = devSeedArticles();
  devStoreArticles(seed);
  return seed;
}
function devStoreArticles(list: IArticleDetail[]) {
  try {
    localStorage.setItem(LS_ARTICLES, JSON.stringify(list));
  } catch {}
}
function devLoadComments(): Record<string, IComment[]> {
  try {
    const raw = localStorage.getItem(LS_COMMENTS);
    if (raw) return JSON.parse(raw);
  } catch {}
  const seed = devSeedComments();
  devStoreComments(seed);
  return seed;
}
function devStoreComments(map: Record<string, IComment[]>) {
  try {
    localStorage.setItem(LS_COMMENTS, JSON.stringify(map));
  } catch {}
}

const toSummary = (a: IArticleDetail): IArticleSummary => {
  const { blocks, authorJob, updatedBy, canEdit, ...summary } = a;
  return summary;
};

export async function apiGetFeed(): Promise<IFeedState> {
  try {
    const data = await post<IFeedState>("weazelnews:getFeed");
    return {
      articles: Array.isArray(data?.articles) ? data.articles : [],
      canEdit: !!data?.canEdit,
      editorLabel: data?.editorLabel,
      editorColor: data?.editorColor || "red",
      config: { categories: data?.config?.categories || [] },
    };
  } catch {
    if (!DEV) return { ...EMPTY_FEED_STATE };
    const list = devLoadArticles()
      .filter((a) => a.status === "published")
      .map(toSummary)
      .sort((a, b) => Number(b.featured) - Number(a.featured) || (b.publishedAt || 0) - (a.publishedAt || 0));
    return {
      articles: list,
      canEdit: true,
      editorLabel: "Weazel News Redaktion",
      editorColor: "red",
      config: { categories: DEV_CATEGORIES },
    };
  }
}

export async function apiGetArticle(id: string): Promise<IArticleDetail | null> {
  try {
    return await post<IArticleDetail | null>("weazelnews:getArticle", { id });
  } catch {
    if (!DEV) return null;
    const list = devLoadArticles();
    const idx = list.findIndex((a) => a.id === id);
    if (idx < 0) return null;
    if (list[idx].status === "published") {
      list[idx] = { ...list[idx], views: (list[idx].views || 0) + 1 };
      devStoreArticles(list);
    }
    return { ...list[idx], canEdit: true };
  }
}

export async function apiGetMyDrafts(): Promise<IArticleSummary[]> {
  try {
    return await post<IArticleSummary[]>("weazelnews:getMyDrafts");
  } catch {
    if (!DEV) return [];
    return devLoadArticles().filter((a) => a.status === "draft").map(toSummary);
  }
}

export interface ISaveArticle {
  id: string;
  new?: boolean;
  status: ArticleStatus;
  category?: string | null;
  title: string;
  excerpt?: string;
  coverImage?: string | null;
  featured: boolean;
  blocks: IBlock[];
}

export async function apiSaveArticle(article: ISaveArticle): Promise<{ ok: boolean; id?: string; error?: string }> {
  try {
    return await post("weazelnews:saveArticle", article);
  } catch {
    if (!DEV) return { ok: false };
    const list = devLoadArticles();
    const idx = list.findIndex((a) => a.id === article.id);
    const now = nowSec();
    if (idx >= 0) {
      const publishedAt = list[idx].publishedAt || (article.status === "published" ? now : 0);
      list[idx] = { ...list[idx], ...article, updatedAt: now, publishedAt } as IArticleDetail;
    } else {
      list.push({
        ...article,
        authorName: "Ich", authorLabel: "Weazel News Redaktion", views: 0,
        createdAt: now, updatedAt: now, publishedAt: article.status === "published" ? now : 0,
      } as IArticleDetail);
    }
    devStoreArticles(list);
    return { ok: true, id: article.id };
  }
}

export async function apiDeleteArticle(id: string): Promise<{ ok: boolean }> {
  try {
    return await post("weazelnews:deleteArticle", { id });
  } catch {
    if (!DEV) return { ok: false };
    devStoreArticles(devLoadArticles().filter((a) => a.id !== id));
    return { ok: true };
  }
}

export async function apiGetComments(articleId: string): Promise<IComment[]> {
  try {
    return await post<IComment[]>("weazelnews:getComments", { articleId });
  } catch {
    if (!DEV) return [];
    return devLoadComments()[articleId] || [];
  }
}

export async function apiAddComment(articleId: string, content: string): Promise<{ ok: boolean; comment?: IComment }> {
  try {
    return await post("weazelnews:addComment", { articleId, content });
  } catch {
    if (!DEV) return { ok: false };
    const map = devLoadComments();
    const comment: IComment = { id: newId(), articleId, authorName: "Ich", content, createdAt: nowSec(), isOwn: true };
    map[articleId] = [...(map[articleId] || []), comment];
    devStoreComments(map);
    return { ok: true, comment };
  }
}

export async function apiDeleteComment(id: string): Promise<{ ok: boolean }> {
  try {
    return await post("weazelnews:deleteComment", { id });
  } catch {
    if (!DEV) return { ok: false };
    const map = devLoadComments();
    for (const key of Object.keys(map)) {
      map[key] = map[key].filter((c) => c.id !== id);
    }
    devStoreComments(map);
    return { ok: true };
  }
}
