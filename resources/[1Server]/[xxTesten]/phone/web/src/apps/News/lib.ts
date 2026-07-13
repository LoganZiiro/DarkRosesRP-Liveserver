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

export type NewsKind = "news" | "warning";

export interface INewsArticle {
  id: string;
  kind: NewsKind;
  category?: string | null;
  level?: string | null;
  title: string;
  body: string;
  image?: string | null;
  pinned: boolean;
  authorName?: string | null;
  authorLabel?: string | null;
  authorColor: string;
  createdAt: number;
  updatedAt: number;
  updatedBy?: string | null;
}

export interface ICategory {
  id: string;
  label: string;
}
export interface ILevel {
  id: string;
  label: string;
}

export interface INewsState {
  articles: INewsArticle[];
  canEdit: boolean;
  editorLabel?: string | null;
  editorColor: string;
  config: {
    categories: ICategory[];
    warningLevels: ILevel[];
  };
}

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

// Akzentfarbe der Redaktion (author_color)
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
export const accentOf = (c?: string | null): IAccent => ACCENTS[c || "blue"] || ACCENTS.blue;

// Warnstufen-Design
// Neutraler, gut lesbarer Karten-Hintergrund (wie die News-Karten) + kraeftiger
// Farbbalken links als Warnhinweis -- so bleibt der Text in Hell- und Dunkelmodus
// immer kontrastreich lesbar.
export interface IWarnStyle {
  label: string;
  emoji: string;
  border: string;
  chip: string;
  text: string;
  bar: string;
}
export const WARN_STYLES: Record<string, IWarnStyle> = {
  info: {
    label: "Hinweis", emoji: "ℹ️",
    border: "border-sky-500",
    chip: "bg-sky-500 text-white", text: "text-sky-600 dark:text-sky-400", bar: "bg-sky-500",
  },
  warning: {
    label: "Warnung", emoji: "⚠️",
    border: "border-amber-500",
    chip: "bg-amber-500 text-white", text: "text-amber-600 dark:text-amber-400", bar: "bg-amber-500",
  },
  critical: {
    label: "Katastrophe", emoji: "🚨",
    border: "border-red-500",
    chip: "bg-red-500 text-white", text: "text-red-600 dark:text-red-400", bar: "bg-red-500",
  },
};
export const warnStyleOf = (id?: string | null): IWarnStyle =>
  WARN_STYLES[id || "warning"] || WARN_STYLES.warning;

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
const LS_KEY = "news_dev_v1";

const DEV_CATEGORIES: ICategory[] = [
  { id: "general", label: "Allgemein" },
  { id: "politics", label: "Politik" },
  { id: "economy", label: "Wirtschaft" },
  { id: "event", label: "Event" },
  { id: "traffic", label: "Verkehr" },
];
const DEV_LEVELS: ILevel[] = [
  { id: "info", label: "Hinweis" },
  { id: "warning", label: "Warnung" },
  { id: "critical", label: "Katastrophe" },
];

const devSeed = (): INewsArticle[] => {
  const t = nowSec();
  return [
    {
      id: "seed-1", kind: "warning", level: "critical",
      title: "Großbrand im Industriegebiet – Gebiet weiträumig meiden",
      body: "Im Industriegebiet von El Burro Heights ist ein Großbrand ausgebrochen. Der Rettungsdienst und die Feuerwehr sind im Einsatz. Bitte meiden Sie das gesamte Areal und lassen Sie die Zufahrtsstraßen für Einsatzkräfte frei.",
      image: null, pinned: true,
      authorName: "Dr. Sarah Klein", authorLabel: "Medical Center", authorColor: "rose",
      createdAt: t - 1800, updatedAt: t - 1800, updatedBy: "Dr. Sarah Klein",
    },
    {
      id: "seed-2", kind: "news", category: "politics",
      title: "Bürgermeister kündigt neues Infrastrukturpaket an",
      body: "In der heutigen Pressekonferenz stellte der Bürgermeister ein umfangreiches Investitionsprogramm vor. Geplant sind Sanierungen der Hauptverkehrsstraßen sowie der Ausbau des öffentlichen Nahverkehrs in den kommenden Monaten.",
      image: null, pinned: false,
      authorName: "Regierungssprecher", authorLabel: "Regierung Los Santos", authorColor: "blue",
      createdAt: t - 9000, updatedAt: t - 9000, updatedBy: "Regierungssprecher",
    },
    {
      id: "seed-3", kind: "news", category: "traffic",
      title: "Vollsperrung der Del Perro Freeway am Wochenende",
      body: "Aufgrund von Bauarbeiten wird die Del Perro Freeway zwischen Samstag und Sonntag voll gesperrt. Der Verkehr wird umgeleitet. Bitte planen Sie zusätzliche Fahrzeit ein.",
      image: null, pinned: false,
      authorName: "Officer Reyes", authorLabel: "Los Santos Police Dept.", authorColor: "sky",
      createdAt: t - 40000, updatedAt: t - 40000, updatedBy: "Officer Reyes",
    },
  ];
};

function devLoad(): INewsArticle[] {
  try {
    const raw = localStorage.getItem(LS_KEY);
    if (raw) return JSON.parse(raw);
  } catch {}
  const seed = devSeed();
  devStore(seed);
  return seed;
}
function devStore(list: INewsArticle[]) {
  try {
    localStorage.setItem(LS_KEY, JSON.stringify(list));
  } catch {}
}
function devSort(list: INewsArticle[]) {
  return [...list].sort(
    (a, b) => Number(b.pinned) - Number(a.pinned) || (b.createdAt || 0) - (a.createdAt || 0)
  );
}

export async function apiGetNews(): Promise<INewsState> {
  try {
    const data = await post<INewsState>("getNews");
    return {
      articles: Array.isArray(data?.articles) ? data.articles : [],
      canEdit: !!data?.canEdit,
      editorLabel: data?.editorLabel,
      editorColor: data?.editorColor || "blue",
      config: {
        categories: data?.config?.categories || [],
        warningLevels: data?.config?.warningLevels || [],
      },
    };
  } catch {
    if (!DEV) {
      return { articles: [], canEdit: false, editorColor: "blue", config: { categories: [], warningLevels: [] } };
    }
    return {
      articles: devSort(devLoad()),
      canEdit: true,
      editorLabel: "Regierung Los Santos",
      editorColor: "blue",
      config: { categories: DEV_CATEGORIES, warningLevels: DEV_LEVELS },
    };
  }
}

export interface ISaveNews {
  id: string;
  new?: boolean;
  kind: NewsKind;
  category?: string | null;
  level?: string | null;
  title: string;
  body: string;
  image?: string | null;
  pinned: boolean;
}

export async function apiSaveNews(article: ISaveNews): Promise<{ ok: boolean; error?: string }> {
  try {
    return await post("saveNews", article);
  } catch {
    if (!DEV) return { ok: false };
    const list = devLoad();
    const idx = list.findIndex((n) => n.id === article.id);
    if (idx >= 0) {
      list[idx] = { ...list[idx], ...article, updatedAt: nowSec(), updatedBy: "Ich" } as INewsArticle;
    } else {
      list.push({
        ...article,
        authorName: "Ich", authorLabel: "Regierung Los Santos", authorColor: "blue",
        createdAt: nowSec(), updatedAt: nowSec(), updatedBy: "Ich",
      } as INewsArticle);
    }
    devStore(list);
    return { ok: true };
  }
}

export async function apiDeleteNews(id: string): Promise<{ ok: boolean }> {
  try {
    return await post("deleteNews", { id });
  } catch {
    if (!DEV) return { ok: false };
    devStore(devLoad().filter((n) => n.id !== id));
    return { ok: true };
  }
}
