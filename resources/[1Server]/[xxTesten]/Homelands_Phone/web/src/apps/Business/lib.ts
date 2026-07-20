import type { CSSProperties } from "react";
import { post } from "../../lib/post";

// Mehrzeiliges Abschneiden (Tailwind 3.0 hat noch kein line-clamp)
export const clamp = (lines: number): CSSProperties => ({
  display: "-webkit-box",
  WebkitLineClamp: lines,
  WebkitBoxOrient: "vertical",
  overflow: "hidden",
});

/* -------------------------------------------------------------------------- */
/* Typen                                                                      */
/* -------------------------------------------------------------------------- */

export interface ICategory {
  id: string;
  label: string;
}

export interface IRating {
  count: number;
  average: number;
}

// Oeffnungszeiten: always = 24/7, sonst 7 Tage (0 = Montag ... 6 = Sonntag)
export interface IDayHours {
  closed: boolean;
  open: string; // "08:00"
  close: string; // "20:00"
}

export interface IHours {
  always: boolean;
  days: IDayHours[];
}

export const DAY_NAMES = [
  "Montag",
  "Dienstag",
  "Mittwoch",
  "Donnerstag",
  "Freitag",
  "Samstag",
  "Sonntag",
];

export const DEFAULT_HOURS: IHours = {
  always: false,
  days: Array.from({ length: 7 }, () => ({
    closed: false,
    open: "09:00",
    close: "18:00",
  })),
};

export interface IDutyMember {
  identifier: string;
  name: string;
  since: number;
}

export interface IEmployee {
  identifier: string;
  name: string;
  grade: number;
  gradeLabel?: string | null;
  number?: string | null;
  email?: string | null;
}

export interface IPost {
  id: string;
  business: string;
  title: string;
  content: string;
  image?: string | null;
  authorName?: string | null;
  createdAt: number;
  updatedAt: number;
}

export interface IReview {
  id: string;
  business: string;
  authorName: string;
  rating: number;
  content?: string | null;
  createdAt: number;
  updatedAt: number;
  isOwn?: boolean;
}

export interface IBusinessSummary {
  id: string;
  label: string;
  category?: string;
  color: string;
  description?: string;
  logo?: string | null;
  number?: string | null;
  dispatchLabel: string;
  dutyCount: number;
  rating?: IRating | null;
  hours?: IHours | null;
  isEmployee?: boolean;
}

export interface IBusinessDetail extends IBusinessSummary {
  email?: string | null;
  address?: string | null;
  duty: IDutyMember[];
  onDuty: boolean;
  employees?: IEmployee[] | null;
  posts: IPost[];
  canDuty: boolean;
  canManage: boolean;
  reviewsEnabled: boolean;
  canReview: boolean;
}

export interface IOverview {
  businesses: IBusinessSummary[];
  categories: ICategory[];
}

export const EMPTY_OVERVIEW: IOverview = { businesses: [], categories: [] };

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
  grad: string;
}

export const ACCENTS: Record<string, IAccent> = {
  blue: { text: "text-blue-500", chipBg: "bg-blue-500 text-white", softBg: "bg-blue-500/10", ring: "ring-blue-500/30", bar: "bg-blue-500", btn: "bg-blue-500 hover:bg-blue-600 shadow-blue-500/30", grad: "from-blue-600 to-blue-400" },
  sky: { text: "text-sky-500", chipBg: "bg-sky-500 text-white", softBg: "bg-sky-500/10", ring: "ring-sky-500/30", bar: "bg-sky-500", btn: "bg-sky-500 hover:bg-sky-600 shadow-sky-500/30", grad: "from-sky-600 to-sky-400" },
  red: { text: "text-red-500", chipBg: "bg-red-500 text-white", softBg: "bg-red-500/10", ring: "ring-red-500/30", bar: "bg-red-500", btn: "bg-red-500 hover:bg-red-600 shadow-red-500/30", grad: "from-red-600 to-red-400" },
  rose: { text: "text-rose-500", chipBg: "bg-rose-500 text-white", softBg: "bg-rose-500/10", ring: "ring-rose-500/30", bar: "bg-rose-500", btn: "bg-rose-500 hover:bg-rose-600 shadow-rose-500/30", grad: "from-rose-600 to-rose-400" },
  amber: { text: "text-amber-500", chipBg: "bg-amber-500 text-white", softBg: "bg-amber-500/10", ring: "ring-amber-500/30", bar: "bg-amber-500", btn: "bg-amber-500 hover:bg-amber-600 shadow-amber-500/30", grad: "from-amber-600 to-amber-400" },
  emerald: { text: "text-emerald-500", chipBg: "bg-emerald-500 text-white", softBg: "bg-emerald-500/10", ring: "ring-emerald-500/30", bar: "bg-emerald-500", btn: "bg-emerald-500 hover:bg-emerald-600 shadow-emerald-500/30", grad: "from-emerald-600 to-emerald-400" },
  violet: { text: "text-violet-500", chipBg: "bg-violet-500 text-white", softBg: "bg-violet-500/10", ring: "ring-violet-500/30", bar: "bg-violet-500", btn: "bg-violet-500 hover:bg-violet-600 shadow-violet-500/30", grad: "from-violet-600 to-violet-400" },
  zinc: { text: "text-zinc-500", chipBg: "bg-zinc-500 text-white", softBg: "bg-zinc-500/10", ring: "ring-zinc-500/30", bar: "bg-zinc-500", btn: "bg-zinc-500 hover:bg-zinc-600 shadow-zinc-500/30", grad: "from-zinc-600 to-zinc-400" },
};
export const accentOf = (c?: string | null): IAccent => ACCENTS[c || "blue"] || ACCENTS.blue;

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

export function sinceTime(ts?: number): string {
  if (!ts) return "";
  return new Date(ts * 1000).toLocaleTimeString("de-DE", { hour: "2-digit", minute: "2-digit" });
}

export function fullDate(ts?: number): string {
  if (!ts) return "";
  return new Date(ts * 1000).toLocaleString("de-DE", {
    day: "2-digit", month: "long", year: "numeric", hour: "2-digit", minute: "2-digit",
  });
}

// Aktuell geoeffnet? (null = keine Zeiten hinterlegt)
export function isOpenNow(hours?: IHours | null): boolean | null {
  if (!hours) return null;
  if (hours.always) return true;
  if (!Array.isArray(hours.days) || hours.days.length < 7) return null;

  const now = new Date();
  const day = (now.getDay() + 6) % 7; // JS: 0 = Sonntag -> 0 = Montag
  const today = hours.days[day];
  if (!today || today.closed) return false;

  const minutes = now.getHours() * 60 + now.getMinutes();
  const parse = (t: string) => {
    const [h, m] = (t || "0:0").split(":").map((x) => parseInt(x, 10) || 0);
    return h * 60 + m;
  };
  const open = parse(today.open);
  const close = parse(today.close);
  if (open === close) return true; // z.B. 00:00 - 00:00 = ganztags
  if (close > open) return minutes >= open && minutes < close;
  // Ueber Mitternacht (z.B. 20:00 - 04:00)
  return minutes >= open || minutes < close;
}

/* -------------------------------------------------------------------------- */
/* API-Wrapper: NUI-Callbacks, im Browser-Dev Fallback auf localStorage,      */
/* damit die App inkl. Verwaltung in der Vorschau testbar ist.                */
/* -------------------------------------------------------------------------- */

const DEV: boolean = Boolean((import.meta as any).env?.DEV);
const LS_STATE = "business_dev_state_v1";

interface IDevState {
  duty: Record<string, IDutyMember[]>;
  posts: Record<string, IPost[]>;
  reviews: Record<string, IReview[]>;
  hours: Record<string, IHours>;
}

const DEV_CATEGORIES: ICategory[] = [
  { id: "fraktion", label: "Fraktionen" },
  { id: "gewerbe", label: "Gewerbe" },
  { id: "kanzlei", label: "Kanzleien" },
];

const DEV_BUSINESSES: (IBusinessSummary & Partial<IBusinessDetail>)[] = [
  {
    id: "police",
    label: "Police Department",
    category: "fraktion",
    color: "blue",
    description: "Das Police Department von Los Santos. Wir sind rund um die Uhr für eure Sicherheit im Einsatz.",
    number: "police",
    email: "leitstelle@police.ls",
    address: "Mission Row, Los Santos",
    dispatchLabel: "Leitstelle",
    dutyCount: 0,
    isEmployee: true,
    canDuty: true,
    canManage: true,
  },
  {
    id: "medic",
    label: "Medical Department",
    category: "fraktion",
    color: "red",
    description: "Das Medical Department kümmert sich um alle medizinischen Notfälle in Los Santos.",
    number: "medic",
    email: "leitstelle@medic.ls",
    address: "Pillbox Hill Medical Center",
    dispatchLabel: "Leitstelle",
    dutyCount: 0,
  },
  {
    id: "kanzlei_smith",
    label: "Kanzlei Smith & Partner",
    category: "kanzlei",
    color: "amber",
    description: "Ihre Kanzlei für Straf- und Zivilrecht in Los Santos. Erstberatung jederzeit.",
    number: "555201301",
    email: "info@smith-partner.ls",
    address: "Pacific Bluffs, Los Santos",
    dispatchLabel: "Kanzlei-Zentrale",
    dutyCount: 0,
    employees: [
      { identifier: "e1", name: "Johanna Smith", grade: 3, gradeLabel: "Partnerin", number: "555201301", email: "j.smith@smith-partner.ls" },
      { identifier: "e2", name: "Robert Vance", grade: 2, gradeLabel: "Anwalt", number: "555201302", email: "r.vance@smith-partner.ls" },
      { identifier: "e3", name: "Lena Torres", grade: 1, gradeLabel: "Assistentin", number: "555201303", email: "l.torres@smith-partner.ls" },
    ],
  },
  {
    id: "burgershot",
    label: "Burger Shot",
    category: "gewerbe",
    color: "emerald",
    description: "Die besten Burger der Stadt – frisch gegrillt, schnell serviert.",
    number: "555404040",
    email: "info@burgershot.ls",
    address: "Vespucci Boulevard, Los Santos",
    dispatchLabel: "Theke",
    dutyCount: 0,
  },
];

const devSeed = (): IDevState => {
  const t = nowSec();
  return {
    duty: {
      medic: [{ identifier: "m1", name: "Dr. Sarah Klein", since: t - 3200 }],
    },
    posts: {
      police: [
        {
          id: "p1", business: "police",
          title: "Verstärkung eingestellt", content: "Ab sofort patrouillieren zusätzliche Streifen im Stadtgebiet. Bei Notfällen erreicht ihr uns jederzeit über die Leitstelle.",
          authorName: "Chief Miller", createdAt: t - 86400, updatedAt: t - 86400,
        },
      ],
      burgershot: [
        {
          id: "p2", business: "burgershot",
          title: "Neue Happy Hour!", content: "Jeden Abend zwischen 18 und 20 Uhr gibt es alle Menüs zum halben Preis. Kommt vorbei!",
          image: "https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800&q=60",
          authorName: "Big Smoke", createdAt: t - 7200, updatedAt: t - 7200,
        },
      ],
    },
    reviews: {
      burgershot: [
        { id: "r1", business: "burgershot", authorName: "Max Mustermann", rating: 5, content: "Bester Burger in ganz Los Santos!", createdAt: t - 40000, updatedAt: t - 40000 },
        { id: "r2", business: "burgershot", authorName: "Lisa Lang", rating: 4, content: "Lecker, aber manchmal lange Wartezeit.", createdAt: t - 20000, updatedAt: t - 20000 },
      ],
    },
    hours: {
      police: { ...DEFAULT_HOURS, always: true },
      burgershot: {
        always: false,
        days: Array.from({ length: 7 }, (_, i) => ({
          closed: i === 6,
          open: "11:00",
          close: "23:00",
        })),
      },
    },
  };
};

function devLoad(): IDevState {
  try {
    const raw = localStorage.getItem(LS_STATE);
    if (raw) return JSON.parse(raw);
  } catch {}
  const seed = devSeed();
  devStore(seed);
  return seed;
}

function devStore(state: IDevState) {
  try {
    localStorage.setItem(LS_STATE, JSON.stringify(state));
  } catch {}
}

const devRating = (state: IDevState, id: string): IRating | null => {
  const reviews = state.reviews[id] || [];
  if (reviews.length === 0) return null;
  return {
    count: reviews.length,
    average: reviews.reduce((sum, r) => sum + r.rating, 0) / reviews.length,
  };
};

export async function apiGetOverview(): Promise<IOverview> {
  try {
    const data = await post<IOverview>("business:getOverview");
    return {
      businesses: Array.isArray(data?.businesses) ? data.businesses : [],
      categories: Array.isArray(data?.categories) ? data.categories : [],
    };
  } catch {
    if (!DEV) return { ...EMPTY_OVERVIEW };
    const state = devLoad();
    return {
      businesses: DEV_BUSINESSES.map((b) => ({
        ...b,
        dutyCount: (state.duty[b.id] || []).length,
        rating: devRating(state, b.id),
        hours: state.hours[b.id] || null,
      })),
      categories: DEV_CATEGORIES,
    };
  }
}

export async function apiGetBusiness(id: string): Promise<IBusinessDetail | null> {
  try {
    return await post<IBusinessDetail | null>("business:getBusiness", { id });
  } catch {
    if (!DEV) return null;
    const state = devLoad();
    const base = DEV_BUSINESSES.find((b) => b.id === id);
    if (!base) return null;
    const duty = state.duty[id] || [];
    return {
      ...base,
      duty,
      dutyCount: duty.length,
      onDuty: duty.some((d) => d.identifier === "me"),
      posts: (state.posts[id] || []).sort((a, b) => b.createdAt - a.createdAt),
      rating: devRating(state, id),
      hours: state.hours[id] || null,
      canDuty: !!base.canDuty,
      canManage: !!base.canManage,
      isEmployee: !!base.isEmployee,
      reviewsEnabled: true,
      canReview: !base.isEmployee,
      employees: base.employees || null,
    } as IBusinessDetail;
  }
}

export async function apiToggleDuty(id: string): Promise<{ ok: boolean; onDuty?: boolean; duty?: IDutyMember[] }> {
  try {
    return await post("business:toggleDuty", { id });
  } catch {
    if (!DEV) return { ok: false };
    const state = devLoad();
    const duty = state.duty[id] || [];
    const mine = duty.findIndex((d) => d.identifier === "me");
    if (mine >= 0) duty.splice(mine, 1);
    else duty.push({ identifier: "me", name: "Ich", since: nowSec() });
    state.duty[id] = duty;
    devStore(state);
    return { ok: true, onDuty: mine < 0, duty };
  }
}

export interface ISavePost {
  business: string;
  id?: string;
  title: string;
  content: string;
  image?: string | null;
}

export async function apiSavePost(data: ISavePost): Promise<{ ok: boolean; id?: string; error?: string }> {
  try {
    return await post("business:savePost", data);
  } catch {
    if (!DEV) return { ok: false };
    const state = devLoad();
    const posts = state.posts[data.business] || [];
    const now = nowSec();
    if (data.id) {
      const idx = posts.findIndex((p) => p.id === data.id);
      if (idx >= 0) {
        posts[idx] = { ...posts[idx], title: data.title, content: data.content, image: data.image, updatedAt: now };
      }
    } else {
      posts.unshift({
        id: "p" + Date.now(), business: data.business,
        title: data.title, content: data.content, image: data.image,
        authorName: "Ich", createdAt: now, updatedAt: now,
      });
    }
    state.posts[data.business] = posts;
    devStore(state);
    return { ok: true };
  }
}

export async function apiDeletePost(business: string, id: string): Promise<{ ok: boolean }> {
  try {
    return await post("business:deletePost", { business, id });
  } catch {
    if (!DEV) return { ok: false };
    const state = devLoad();
    state.posts[business] = (state.posts[business] || []).filter((p) => p.id !== id);
    devStore(state);
    return { ok: true };
  }
}

export async function apiSaveHours(business: string, hours: IHours): Promise<{ ok: boolean }> {
  try {
    return await post("business:saveHours", { business, hours });
  } catch {
    if (!DEV) return { ok: false };
    const state = devLoad();
    state.hours[business] = hours;
    devStore(state);
    return { ok: true };
  }
}

export interface IReviewsResult {
  reviews: IReview[];
  rating?: IRating | null;
}

export async function apiGetReviews(business: string): Promise<IReviewsResult> {
  try {
    return await post<IReviewsResult>("business:getReviews", { business });
  } catch {
    if (!DEV) return { reviews: [] };
    const state = devLoad();
    return {
      reviews: (state.reviews[business] || []).sort((a, b) => b.updatedAt - a.updatedAt),
      rating: devRating(state, business),
    };
  }
}

export async function apiSaveReview(
  business: string,
  rating: number,
  content: string
): Promise<{ ok: boolean; error?: string; reviews?: IReview[]; rating?: IRating | null }> {
  try {
    return await post("business:saveReview", { business, rating, content });
  } catch {
    if (!DEV) return { ok: false };
    const state = devLoad();
    const reviews = state.reviews[business] || [];
    const now = nowSec();
    const mine = reviews.findIndex((r) => r.isOwn);
    if (mine >= 0) {
      reviews[mine] = { ...reviews[mine], rating, content, updatedAt: now };
    } else {
      reviews.unshift({
        id: "r" + Date.now(), business, authorName: "Ich",
        rating, content, createdAt: now, updatedAt: now, isOwn: true,
      });
    }
    state.reviews[business] = reviews;
    devStore(state);
    return { ok: true, reviews, rating: devRating(state, business) };
  }
}

export async function apiDeleteReview(
  business: string
): Promise<{ ok: boolean; reviews?: IReview[]; rating?: IRating | null }> {
  try {
    return await post("business:deleteReview", { business });
  } catch {
    if (!DEV) return { ok: false };
    const state = devLoad();
    state.reviews[business] = (state.reviews[business] || []).filter((r) => !r.isOwn);
    devStore(state);
    return { ok: true, reviews: state.reviews[business], rating: devRating(state, business) };
  }
}

// Anruf ueber die Telefon-App starten
export function apiCall(number: string) {
  post("call", { number }).catch(() => {});
}
