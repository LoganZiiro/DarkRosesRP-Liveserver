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

export interface IShare {
  identifier: string;
  number: string;
  name: string;
  can_edit: boolean;
}

export interface INote {
  id: string;
  title: string;
  content: string;
  color: string;
  pinned: boolean;
  created_at: number;
  updated_at: number;
  ownerName?: string;
  ownerNumber?: string;
  updatedBy?: string;
  isOwner: boolean;
  canEdit: boolean;
  shared: boolean;
  shares?: IShare[] | null;
}

export interface IContact {
  name: string;
  number: string;
  favourite?: boolean;
  default?: boolean;
}

// Farbpalette der Notizen (volle Tailwind-Klassen, damit JIT sie erkennt)
export const NOTE_COLORS: Record<
  string,
  { label: string; card: string; dot: string; ring: string }
> = {
  default: { label: "Standard", card: "bg-white dark:bg-zinc-800", dot: "bg-zinc-400", ring: "ring-zinc-400" },
  rose: { label: "Rosa", card: "bg-rose-100 dark:bg-rose-950/50", dot: "bg-rose-500", ring: "ring-rose-500" },
  amber: { label: "Gelb", card: "bg-amber-100 dark:bg-amber-950/50", dot: "bg-amber-500", ring: "ring-amber-500" },
  emerald: { label: "Grün", card: "bg-emerald-100 dark:bg-emerald-950/50", dot: "bg-emerald-500", ring: "ring-emerald-500" },
  sky: { label: "Blau", card: "bg-sky-100 dark:bg-sky-950/50", dot: "bg-sky-500", ring: "ring-sky-500" },
  violet: { label: "Lila", card: "bg-violet-100 dark:bg-violet-950/50", dot: "bg-violet-500", ring: "ring-violet-500" },
};

export const COLOR_KEYS = Object.keys(NOTE_COLORS);
export const colorOf = (c?: string) => NOTE_COLORS[c || "default"] || NOTE_COLORS.default;

export const nowSec = () => Math.floor(Date.now() / 1000);

export function timeAgo(ts?: number, justNow = "gerade eben"): string {
  if (!ts) return "";
  const diff = Math.max(0, nowSec() - ts);
  if (diff < 60) return justNow;
  if (diff < 3600) return `vor ${Math.floor(diff / 60)} Min.`;
  if (diff < 86400) return `vor ${Math.floor(diff / 3600)} Std.`;
  if (diff < 604800) return `vor ${Math.floor(diff / 86400)} T.`;
  return new Date(ts * 1000).toLocaleDateString("de-DE");
}

/* -------------------------------------------------------------------------- */
/* API-Wrapper: nutzt die NUI-Callbacks, faellt im Browser-Dev auf localStorage */
/* zurueck, damit das Redesign in der Vorschau vollstaendig testbar ist.        */
/* -------------------------------------------------------------------------- */

const DEV: boolean = Boolean((import.meta as any).env?.DEV);
const LS_KEY = "notes_dev_v1";

const devSeed = (): INote[] => {
  const t = nowSec();
  return [
    {
      id: "seed-1", title: "Einkaufsliste", content: "Milch\nBrot\nEier\nKaffee\nPfandflaschen zurück",
      color: "amber", pinned: true, created_at: t - 90000, updated_at: t - 1800,
      ownerName: "Ich", ownerNumber: "555-0100", updatedBy: "Ich",
      isOwner: true, canEdit: true, shared: false, shares: [],
    },
    {
      id: "seed-2", title: "Tresor Sandy Shores", content: "Lager hinter der Werkstatt.\nCode: 44-21-08\nNur nachts abholen.",
      color: "rose", pinned: false, created_at: t - 400000, updated_at: t - 20000,
      ownerName: "Ich", ownerNumber: "555-0100", updatedBy: "Ich",
      isOwner: true, canEdit: true, shared: true,
      shares: [{ identifier: "bob", number: "555-0142", name: "Bob Miller", can_edit: true }],
    },
    {
      id: "seed-3", title: "Deal Notizen", content: "Treffpunkt 22:00 am Pier.\nNur Bargeld.\nSarah bringt den Rest.",
      color: "sky", pinned: false, created_at: t - 200000, updated_at: t - 5000,
      ownerName: "Sarah Klein", ownerNumber: "555-0199", updatedBy: "Sarah Klein",
      isOwner: false, canEdit: true, shared: true, shares: null,
    },
  ];
};

const devContacts = (): IContact[] => [
  { name: "Bob Miller", number: "555-0142", favourite: true },
  { name: "Sarah Klein", number: "555-0199" },
  { name: "Mike Ross", number: "555-0177" },
  { name: "Lena Fischer", number: "555-0163", favourite: true },
];

function devLoad(): INote[] {
  try {
    const raw = localStorage.getItem(LS_KEY);
    if (raw) return JSON.parse(raw);
  } catch {}
  const seed = devSeed();
  devStore(seed);
  return seed;
}
function devStore(notes: INote[]) {
  try {
    localStorage.setItem(LS_KEY, JSON.stringify(notes));
  } catch {}
}

export async function apiGetNotes(): Promise<INote[]> {
  try {
    const data = await post<INote[]>("getNotes");
    return Array.isArray(data) ? data : [];
  } catch {
    if (DEV) return devLoad();
    return [];
  }
}

export async function apiSaveNote(note: {
  id: string;
  title: string;
  content: string;
  color: string;
  pinned: boolean;
  new?: boolean;
}): Promise<any> {
  try {
    return await post("saveNote", note);
  } catch {
    if (!DEV) return { ok: false };
    const notes = devLoad();
    const idx = notes.findIndex((n) => n.id === note.id);
    if (idx >= 0) {
      notes[idx] = { ...notes[idx], ...note, updated_at: nowSec(), updatedBy: "Ich" };
    } else {
      notes.push({
        ...note, created_at: nowSec(), updated_at: nowSec(),
        ownerName: "Ich", ownerNumber: "555-0100", updatedBy: "Ich",
        isOwner: true, canEdit: true, shared: false, shares: [],
      });
    }
    devStore(notes);
    return { ok: true };
  }
}

export async function apiDeleteNote(id: string): Promise<any> {
  try {
    return await post("deleteNote", { id });
  } catch {
    if (!DEV) return { ok: false };
    devStore(devLoad().filter((n) => n.id !== id));
    return { ok: true };
  }
}

export async function apiShareNote(
  id: string,
  numbers: string[],
  can_edit: boolean
): Promise<{ ok: boolean; shares?: IShare[] }> {
  try {
    return await post("shareNote", { id, numbers, can_edit });
  } catch {
    if (!DEV) return { ok: false };
    const notes = devLoad();
    const note = notes.find((n) => n.id === id);
    if (!note) return { ok: false };
    const contacts = devContacts();
    note.shares = note.shares || [];
    numbers.forEach((num) => {
      const c = contacts.find((x) => x.number === num);
      const existing = note.shares!.find((s) => s.number === num);
      if (existing) {
        existing.can_edit = can_edit;
      } else {
        note.shares!.push({ identifier: num, number: num, name: c ? c.name : num, can_edit });
      }
    });
    note.shared = note.shares.length > 0;
    devStore(notes);
    return { ok: true, shares: note.shares };
  }
}

export async function apiUnshare(id: string, identifier: string): Promise<{ ok: boolean; shares?: IShare[] }> {
  try {
    return await post("unshareNote", { id, identifier });
  } catch {
    if (!DEV) return { ok: false };
    const notes = devLoad();
    const note = notes.find((n) => n.id === id);
    if (!note || !note.shares) return { ok: false };
    note.shares = note.shares.filter((s) => s.identifier !== identifier);
    note.shared = note.shares.length > 0;
    devStore(notes);
    return { ok: true, shares: note.shares };
  }
}

export async function apiSetPermission(
  id: string,
  identifier: string,
  can_edit: boolean
): Promise<{ ok: boolean; shares?: IShare[] }> {
  try {
    return await post("setNotePermission", { id, identifier, can_edit });
  } catch {
    if (!DEV) return { ok: false };
    const notes = devLoad();
    const note = notes.find((n) => n.id === id);
    if (!note || !note.shares) return { ok: false };
    const s = note.shares.find((x) => x.identifier === identifier);
    if (s) s.can_edit = can_edit;
    devStore(notes);
    return { ok: true, shares: note.shares };
  }
}

export async function apiGetContacts(): Promise<IContact[]> {
  try {
    const data = await post<IContact[]>("getContacts");
    return Array.isArray(data) ? data : [];
  } catch {
    if (DEV) return devContacts();
    return [];
  }
}

export const newNoteId = () => v4();
