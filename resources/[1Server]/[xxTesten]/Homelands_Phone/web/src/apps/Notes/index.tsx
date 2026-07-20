import React, { FC, useCallback, useEffect, useState } from "react";
import { FaThumbtack } from "react-icons/fa";
import { FiLock, FiPlus, FiSearch, FiUsers } from "react-icons/fi";
import AppTemplate, { AppHeader } from "../../components/AppTemplate";
import { IPageElement, Pages } from "../../components/Pages";
import { useNuiEvent } from "../../lib/hooks/useNuiEvent";
import { useCore } from "../../providers/CoreProvider";
import { INote, apiGetNotes, clamp, colorOf, timeAgo } from "./lib";
import Note from "./Note";

const Notes = () => {
  const [page, setPage] = useState<any>({ page: "main" });

  const pages = [
    { name: "main", Element: HomePage },
    { name: "note", Element: Note },
  ];

  return (
    <AppTemplate>
      <Pages page={page} pages={pages} setPage={setPage} />
    </AppTemplate>
  );
};

const HomePage: FC<IPageElement> = ({ setPage }) => {
  const { locales } = useCore();
  const [notes, setNotes] = useState<INote[]>([]);
  const [search, setSearch] = useState("");

  const load = useCallback(() => {
    apiGetNotes().then(setNotes);
  }, []);

  useEffect(() => {
    load();
  }, [load]);

  // Live-Sync: jemand hat geteilt/bearbeitet -> neu laden
  useNuiEvent("notes:refresh", useCallback(() => load(), [load]));

  const openNote = (note: INote) => setPage("note", { note });
  const createNote = () => setPage("note", { new: true });

  const q = search.trim().toLowerCase();
  const filtered = q
    ? notes.filter((n) => `${n.title} ${n.content}`.toLowerCase().includes(q))
    : notes;

  const byRecent = (a: INote, b: INote) => (b.updated_at || 0) - (a.updated_at || 0);
  const pinned = filtered.filter((n) => n.pinned).sort(byRecent);
  const others = filtered.filter((n) => !n.pinned).sort(byRecent);

  return (
    <AppTemplate className="px-4 pt-10 pb-6 flex flex-col">
      <AppHeader className="flex justify-between items-start mb-4">
        <div>
          <h1 className="text-3xl font-bold leading-none">{locales?.notesTitle}</h1>
          <p className="text-xs text-zinc-400 font-normal mt-1">
            {notes.length} {locales?.notesTitle}
          </p>
        </div>
        <button
          onClick={createNote}
          className="h-10 w-10 rounded-full bg-blue-500 hover:bg-blue-600 text-white flex items-center justify-center shadow-lg shadow-blue-500/30 transition-all active:scale-95"
        >
          <FiPlus size={20} />
        </button>
      </AppHeader>

      <div className="relative mb-3">
        <FiSearch className="absolute left-3 top-1/2 -translate-y-1/2 text-zinc-400" />
        <input
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          placeholder={locales?.searchNotes}
          className="w-full rounded-xl bg-black/5 dark:bg-white/5 focus:bg-black/10 dark:focus:bg-white/10 py-2.5 pl-9 pr-3 outline-none transition-all placeholder:text-zinc-400 text-sm"
        />
      </div>

      <div className="flex-1 overflow-auto -mx-1 px-1">
        {filtered.length === 0 ? (
          <EmptyState label={locales?.noNotesFound} />
        ) : (
          <>
            {pinned.length > 0 && (
              <Section title={locales?.pinnedNotes}>
                <Grid notes={pinned} onOpen={openNote} locales={locales} />
              </Section>
            )}
            {others.length > 0 && (
              <Section title={pinned.length > 0 ? locales?.otherNotes : undefined}>
                <Grid notes={others} onOpen={openNote} locales={locales} />
              </Section>
            )}
          </>
        )}
      </div>
    </AppTemplate>
  );
};

const Section: FC<{ title?: string; children: React.ReactNode }> = ({ title, children }) => (
  <div className="mb-4">
    {title && (
      <h2 className="text-[11px] font-semibold uppercase tracking-wider text-zinc-400 mb-2 px-1">
        {title}
      </h2>
    )}
    {children}
  </div>
);

const Grid: FC<{ notes: INote[]; onOpen: (n: INote) => void; locales: any }> = ({
  notes,
  onOpen,
  locales,
}) => (
  <div className="grid grid-cols-2 gap-2.5 items-start">
    {notes.map((n) => (
      <NoteCard key={n.id} note={n} onClick={() => onOpen(n)} locales={locales} />
    ))}
  </div>
);

const NoteCard: FC<{ note: INote; onClick: () => void; locales: any }> = ({
  note,
  onClick,
  locales,
}) => {
  const c = colorOf(note.color);
  const preview = (note.content || "").trim();
  const shareCount = note.shares ? note.shares.length : 0;
  const title = note.title?.trim();

  return (
    <button
      onClick={onClick}
      className={`text-left w-full rounded-2xl p-3 ${c.card} shadow-sm ring-1 ring-black/5 dark:ring-white/10 hover:ring-black/10 dark:hover:ring-white/20 hover:-translate-y-0.5 transition-all min-h-[96px] flex flex-col gap-1.5 relative`}
    >
      {note.pinned && (
        <FaThumbtack className="absolute top-3 right-3 text-zinc-400/70 rotate-12" size={11} />
      )}

      <h3 className="font-semibold text-sm leading-tight pr-5" style={clamp(1)}>
        {title || <span className="opacity-40">{locales?.emptyNote}</span>}
      </h3>

      {preview ? (
        <p
          className="text-xs text-zinc-600 dark:text-zinc-400 leading-snug whitespace-pre-wrap flex-1"
          style={clamp(4)}
        >
          {preview}
        </p>
      ) : (
        <div className="flex-1" />
      )}

      <div className="flex items-center gap-2 text-[10px] text-zinc-400 mt-0.5">
        <span>{timeAgo(note.updated_at, locales?.justNow)}</span>
        <div className="ml-auto flex items-center gap-1.5">
          {!note.isOwner && (
            <span className="inline-flex items-center gap-1 text-blue-500" title={locales?.sharedBy}>
              {!note.canEdit && <FiLock size={10} />}
              <FiUsers size={11} />
            </span>
          )}
          {note.isOwner && shareCount > 0 && (
            <span className="inline-flex items-center gap-0.5 text-blue-500">
              <FiUsers size={11} />
              {shareCount}
            </span>
          )}
        </div>
      </div>
    </button>
  );
};

const EmptyState: FC<{ label: string }> = ({ label }) => (
  <div className="h-full flex flex-col items-center justify-center text-center text-zinc-400 gap-3 py-16">
    <div className="h-16 w-16 rounded-2xl bg-black/5 dark:bg-white/5 flex items-center justify-center">
      <FaThumbtack className="opacity-40" size={22} />
    </div>
    <p className="text-sm">{label}</p>
  </div>
);

export default Notes;
