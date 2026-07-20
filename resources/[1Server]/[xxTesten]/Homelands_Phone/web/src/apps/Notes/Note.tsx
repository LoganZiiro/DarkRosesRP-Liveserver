import { FC, useCallback, useEffect, useRef, useState } from "react";
import { FaThumbtack } from "react-icons/fa";
import {
  FiArrowLeft,
  FiCheck,
  FiLock,
  FiLogOut,
  FiShare2,
  FiTrash2,
  FiUsers,
  FiX,
} from "react-icons/fi";
import AppTemplate, { Modal } from "../../components/AppTemplate";
import { IPageElement } from "../../components/Pages";
import { useNuiEvent } from "../../lib/hooks/useNuiEvent";
import { useCore } from "../../providers/CoreProvider";
import {
  COLOR_KEYS,
  IContact,
  INote,
  IShare,
  NOTE_COLORS,
  apiDeleteNote,
  apiGetContacts,
  apiGetNotes,
  apiSaveNote,
  apiSetPermission,
  apiShareNote,
  apiUnshare,
  colorOf,
  newNoteId,
} from "./lib";

const Note: FC<IPageElement> = ({ setPage, args }) => {
  const { locales } = useCore();
  const existing: INote | undefined = args?.note;
  const isNew = !!args?.new;
  const isOwner = isNew ? true : !!existing?.isOwner;

  const [title, setTitle] = useState(existing?.title || "");
  const [content, setContent] = useState(existing?.content || "");
  const [color, setColor] = useState(existing?.color || "default");
  const [pinned, setPinned] = useState(!!existing?.pinned);
  const [canEdit, setCanEdit] = useState(isNew ? true : !!existing?.canEdit);
  const [shares, setShares] = useState<IShare[]>(existing?.shares || []);
  const [meta, setMeta] = useState({
    ownerName: existing?.ownerName,
    updatedBy: existing?.updatedBy,
  });
  const [showShare, setShowShare] = useState(false);

  const idRef = useRef<string | null>(existing?.id || null);
  const firstRun = useRef(true);
  const readOnly = !canEdit;

  const save = useCallback(async () => {
    if (readOnly) return;
    const hasContent = title.trim().length > 0 || content.trim().length > 0;
    if (!idRef.current) {
      if (!hasContent) return;
      idRef.current = newNoteId();
      return apiSaveNote({ id: idRef.current, title, content, color, pinned, new: true });
    }
    return apiSaveNote({ id: idRef.current, title, content, color, pinned });
  }, [title, content, color, pinned, readOnly]);

  // Debounced auto-save (erste Runde beim Oeffnen ueberspringen)
  useEffect(() => {
    if (firstRun.current) {
      firstRun.current = false;
      return;
    }
    const t = setTimeout(() => {
      save();
    }, 500);
    return () => clearTimeout(t);
  }, [title, content, color, pinned, save]);

  // Beim Verlassen letzten Stand sichern
  const saveRef = useRef(save);
  saveRef.current = save;
  useEffect(() => {
    return () => {
      saveRef.current();
    };
  }, []);

  // Live-Sync: Freigaben/Rechte aktualisieren, ohne die eigenen Eingaben zu ueberschreiben
  useNuiEvent(
    "notes:refresh",
    useCallback(() => {
      if (!idRef.current) return;
      apiGetNotes().then((all) => {
        const found = all.find((n) => n.id === idRef.current);
        if (!found) {
          setPage("main");
          return;
        }
        setCanEdit(!!found.canEdit);
        setShares(found.shares || []);
        setMeta({ ownerName: found.ownerName, updatedBy: found.updatedBy });
      });
    }, [setPage])
  );

  const removeNote = () => {
    if (idRef.current) apiDeleteNote(idRef.current);
    setPage("main");
  };

  const openShare = async () => {
    await save();
    if (idRef.current) setShowShare(true);
  };

  const c = colorOf(color);

  return (
    <AppTemplate>
      {/* Notizfarbe als Hintergrund */}
      <div className={`absolute inset-0 ${c.card} transition-colors`} />

      <div className="relative h-full flex flex-col px-4 pt-10 pb-4">
        {/* Kopfzeile */}
        <div className="flex items-center gap-2 mb-3">
          <button onClick={() => setPage("main")} className="back-btn shrink-0">
            <FiArrowLeft />
          </button>

          <div className="flex-1 min-w-0">
            {!isOwner && meta.ownerName && (
              <p className="text-[11px] text-zinc-500 dark:text-zinc-400 truncate flex items-center gap-1">
                <FiUsers size={11} /> {locales?.sharedBy} {meta.ownerName}
              </p>
            )}
            {readOnly ? (
              <span className="inline-flex items-center gap-1 text-[11px] font-medium text-amber-500">
                <FiLock size={11} /> {locales?.readOnly}
              </span>
            ) : meta.updatedBy && !isOwner ? (
              <p className="text-[11px] text-zinc-500 dark:text-zinc-400 truncate">
                {locales?.lastEditedBy} {meta.updatedBy}
              </p>
            ) : null}
          </div>

          {canEdit && (
            <button
              onClick={() => setPinned((p) => !p)}
              className={`back-btn shrink-0 ${pinned ? "!text-blue-500" : ""}`}
              title={pinned ? locales?.unpinNote : locales?.pinNote}
            >
              <FaThumbtack className={pinned ? "rotate-12" : ""} />
            </button>
          )}

          {isOwner && (
            <button onClick={openShare} className="back-btn shrink-0 relative" title={locales?.shareNote}>
              <FiShare2 />
              {shares.length > 0 && (
                <span className="absolute -top-1 -right-1 bg-blue-500 text-white text-[9px] h-4 min-w-[16px] px-1 rounded-full flex items-center justify-center">
                  {shares.length}
                </span>
              )}
            </button>
          )}

          <button
            onClick={removeNote}
            className="back-btn shrink-0 !text-red-500"
            title={isOwner ? locales?.deleteNote : locales?.leaveNote}
          >
            {isOwner ? <FiTrash2 /> : <FiLogOut />}
          </button>
        </div>

        {/* Titel */}
        <input
          value={title}
          onChange={(e) => setTitle(e.target.value)}
          readOnly={readOnly}
          placeholder={locales?.noteTitle}
          className="bg-transparent text-2xl font-bold outline-none w-full mb-1 placeholder:text-zinc-400/50 read-only:cursor-default"
        />

        {/* Inhalt */}
        <textarea
          value={content}
          onChange={(e) => setContent(e.target.value)}
          readOnly={readOnly}
          placeholder={locales?.enterNote}
          className="bg-transparent flex-1 resize-none outline-none w-full leading-relaxed text-[15px] placeholder:text-zinc-400/50 read-only:cursor-default"
        />

        {/* Farbauswahl */}
        {canEdit && (
          <div className="flex items-center gap-2.5 pt-3 mt-1 border-t border-black/10 dark:border-white/10">
            {COLOR_KEYS.map((k) => (
              <button
                key={k}
                onClick={() => setColor(k)}
                title={NOTE_COLORS[k].label}
                className={`h-7 w-7 rounded-full ${NOTE_COLORS[k].dot} flex items-center justify-center ring-2 transition ${
                  color === k ? NOTE_COLORS[k].ring : "ring-transparent"
                }`}
              >
                {color === k && <FiCheck className="text-white" size={13} />}
              </button>
            ))}
          </div>
        )}
      </div>

      {isOwner && idRef.current && (
        <ShareModal
          isOpen={showShare}
          close={() => setShowShare(false)}
          noteId={idRef.current}
          shares={shares}
          setShares={setShares}
          locales={locales}
        />
      )}
    </AppTemplate>
  );
};

/* -------------------------------- Freigabe-Modal -------------------------------- */

const ShareModal: FC<{
  isOpen: boolean;
  close: () => void;
  noteId: string;
  shares: IShare[];
  setShares: (s: IShare[]) => void;
  locales: any;
}> = ({ isOpen, close, noteId, shares, setShares, locales }) => {
  const [contacts, setContacts] = useState<IContact[]>([]);
  const [query, setQuery] = useState("");
  const [selected, setSelected] = useState<Set<string>>(new Set());
  const [canEditNew, setCanEditNew] = useState(false);
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    // Standard-Kontakte (Leitstelle/Gewerbe) sind bei Freigaben nicht erlaubt
    if (isOpen)
      apiGetContacts().then((result) =>
        setContacts((result || []).filter((c) => !c.default))
      );
  }, [isOpen]);

  const q = query.trim().toLowerCase();
  const filtered = contacts.filter(
    (c) => !q || c.name.toLowerCase().includes(q) || c.number.toLowerCase().includes(q)
  );

  const toggleSelect = (number: string) => {
    setSelected((prev) => {
      const next = new Set(prev);
      if (next.has(number)) {
        next.delete(number);
      } else {
        next.add(number);
      }
      return next;
    });
  };

  const submit = async () => {
    const numbers = new Set<string>(selected);
    const m = query.trim();
    if (m.length >= 3 && !shares.some((s) => s.number === m)) numbers.add(m);
    if (numbers.size === 0) return;

    setBusy(true);
    const res = await apiShareNote(noteId, Array.from(numbers), canEditNew);
    setBusy(false);
    if (res.ok && res.shares) setShares(res.shares);
    setSelected(new Set());
    setQuery("");
  };

  const togglePerm = async (s: IShare) => {
    const res = await apiSetPermission(noteId, s.identifier, !s.can_edit);
    if (res.ok && res.shares) setShares(res.shares);
  };

  const remove = async (s: IShare) => {
    const res = await apiUnshare(noteId, s.identifier);
    if (res.ok) setShares(res.shares || []);
  };

  const canSubmit = selected.size > 0 || query.trim().length >= 3;

  return (
    <Modal isOpen={isOpen} close={close}>
      <div className="flex items-center justify-between mb-3">
        <h2 className="text-lg font-semibold">{locales?.shareNote}</h2>
        <button onClick={close} className="text-zinc-400 hover:text-zinc-600 dark:hover:text-white p-1">
          <FiX size={18} />
        </button>
      </div>

      {/* Aktuelle Kollaboratoren */}
      {shares.length > 0 ? (
        <div className="mb-4">
          <p className="text-[11px] font-semibold uppercase tracking-wide text-zinc-400 mb-1.5">
            {locales?.sharedWith}
          </p>
          <div className="space-y-1.5 max-h-36 overflow-auto">
            {shares.map((s) => (
              <div
                key={s.identifier}
                className="flex items-center gap-2 bg-black/5 dark:bg-white/5 rounded-lg p-2"
              >
                <Avatar name={s.name} />
                <div className="min-w-0 flex-1">
                  <p className="text-sm font-medium truncate">{s.name}</p>
                  <p className="text-[11px] text-zinc-400 truncate">{s.number}</p>
                </div>
                <button
                  onClick={() => togglePerm(s)}
                  className={`text-[10px] px-2 py-1 rounded-full font-medium transition-colors ${
                    s.can_edit ? "bg-blue-500 text-white" : "bg-black/10 dark:bg-white/10"
                  }`}
                >
                  {s.can_edit ? locales?.canEditLabel : locales?.readOnly}
                </button>
                <button onClick={() => remove(s)} className="text-red-500 p-1">
                  <FiTrash2 size={14} />
                </button>
              </div>
            ))}
          </div>
        </div>
      ) : (
        <p className="text-xs text-zinc-400 mb-4">{locales?.noCollaborators}</p>
      )}

      {/* Personen hinzufuegen */}
      <p className="text-[11px] font-semibold uppercase tracking-wide text-zinc-400 mb-1.5">
        {locales?.addPeople}
      </p>
      <input
        value={query}
        onChange={(e) => setQuery(e.target.value)}
        placeholder={locales?.searchOrNumber}
        className="input mb-2 !rounded-lg !py-2"
      />

      <div className="max-h-36 overflow-auto space-y-1 mb-3">
        {filtered.length === 0 ? (
          <p className="text-xs text-zinc-400 text-center py-3">{locales?.noContactsToShare}</p>
        ) : (
          filtered.map((con) => {
            const already = shares.some((s) => s.number === con.number);
            const sel = selected.has(con.number);
            return (
              <button
                key={con.number}
                disabled={already}
                onClick={() => toggleSelect(con.number)}
                className={`w-full flex items-center gap-2 p-2 rounded-lg transition-all ${
                  sel
                    ? "bg-blue-500/15 ring-1 ring-blue-500"
                    : "bg-black/5 dark:bg-white/5 hover:bg-black/10 dark:hover:bg-white/10"
                } ${already ? "opacity-40 cursor-default" : ""}`}
              >
                <Avatar name={con.name} />
                <div className="min-w-0 flex-1 text-left">
                  <p className="text-sm truncate">{con.name}</p>
                  <p className="text-[11px] text-zinc-400 truncate">{con.number}</p>
                </div>
                {already ? (
                  <span className="text-[10px] text-zinc-400">{locales?.sharedNote}</span>
                ) : sel ? (
                  <FiCheck className="text-blue-500 shrink-0" />
                ) : null}
              </button>
            );
          })
        )}
      </div>

      {/* Recht fuer neue Freigaben */}
      <div className="flex items-center justify-between mb-3 px-1">
        <span className="text-sm">{locales?.canEditLabel}</span>
        <Switch on={canEditNew} onChange={setCanEditNew} />
      </div>

      <button
        onClick={submit}
        disabled={!canSubmit || busy}
        className="btn-2 bg-blue-500 hover:bg-blue-600 text-white disabled:opacity-40 disabled:cursor-not-allowed flex items-center justify-center gap-2"
      >
        <FiShare2 size={15} />
        {locales?.shareNote}
      </button>
    </Modal>
  );
};

const Avatar: FC<{ name?: string }> = ({ name }) => {
  const initials = (name || "?")
    .split(" ")
    .map((s) => s[0])
    .filter(Boolean)
    .slice(0, 2)
    .join("")
    .toUpperCase();
  return (
    <div className="h-8 w-8 shrink-0 rounded-full bg-blue-500/15 text-blue-500 flex items-center justify-center text-xs font-semibold">
      {initials}
    </div>
  );
};

const Switch: FC<{ on: boolean; onChange: (v: boolean) => void }> = ({ on, onChange }) => (
  <button
    onClick={() => onChange(!on)}
    className={`w-10 h-6 rounded-full p-0.5 transition-colors shrink-0 ${
      on ? "bg-blue-500" : "bg-black/20 dark:bg-white/20"
    }`}
  >
    <div
      className={`h-5 w-5 rounded-full bg-white shadow transition-transform ${on ? "translate-x-4" : ""}`}
    />
  </button>
);

export default Note;
