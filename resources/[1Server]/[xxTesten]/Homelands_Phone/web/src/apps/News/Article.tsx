import { FC, useMemo, useState } from "react";
import { FaThumbtack } from "react-icons/fa";
import {
  FiAlertTriangle,
  FiArrowLeft,
  FiCheck,
  FiEdit3,
  FiImage,
  FiSend,
  FiTrash2,
} from "react-icons/fi";
import AppTemplate from "../../components/AppTemplate";
import { IPageElement } from "../../components/Pages";
import {
  INewsArticle,
  INewsState,
  NewsKind,
  accentOf,
  apiDeleteNews,
  apiSaveNews,
  fullDate,
  newId,
  warnStyleOf,
} from "./lib";

const EMPTY_STATE: INewsState = {
  articles: [],
  canEdit: false,
  editorColor: "blue",
  config: { categories: [], warningLevels: [] },
};

const Article: FC<IPageElement> = ({ setPage, args }) => {
  const state: INewsState = args?.state || EMPTY_STATE;
  const existing: INewsArticle | undefined = args?.article;
  const isNew = !!args?.new;

  const [mode, setMode] = useState<"read" | "edit">(isNew ? "edit" : "read");

  if (mode === "edit") {
    return (
      <Editor
        state={state}
        existing={existing}
        isNew={isNew}
        onClose={() => (isNew ? setPage("main") : setMode("read"))}
        onDone={() => setPage("main")}
      />
    );
  }

  return (
    <Reader
      article={existing!}
      state={state}
      onBack={() => setPage("main")}
      onEdit={() => setMode("edit")}
      onDelete={() => setPage("main")}
    />
  );
};

/* --------------------------------- Lesen ---------------------------------- */

const Reader: FC<{
  article: INewsArticle;
  state: INewsState;
  onBack: () => void;
  onEdit: () => void;
  onDelete: () => void;
}> = ({ article, state, onBack, onEdit, onDelete }) => {
  const isWarning = article.kind === "warning";
  const accent = accentOf(article.authorColor);
  const w = warnStyleOf(article.level);
  const categoryLabel = state.config.categories.find((c) => c.id === article.category)?.label;

  const remove = () => {
    apiDeleteNews(article.id);
    onDelete();
  };

  return (
    <AppTemplate className="flex flex-col">
      <div className="flex items-center gap-2 px-4 pt-10 pb-3 shrink-0">
        <button onClick={onBack} className="back-btn shrink-0">
          <FiArrowLeft />
        </button>
        <div className="flex-1" />
        {state.canEdit && (
          <>
            <button onClick={onEdit} className="back-btn shrink-0" title="Bearbeiten">
              <FiEdit3 />
            </button>
            <button onClick={remove} className="back-btn shrink-0 !text-red-500" title="Löschen">
              <FiTrash2 />
            </button>
          </>
        )}
      </div>

      <div className="flex-1 overflow-auto px-4 pb-6">
        {/* Kennzeichnung */}
        <div className="flex items-center gap-2 flex-wrap mb-3">
          {isWarning ? (
            <span className={`text-[11px] font-bold px-2.5 py-1 rounded-full inline-flex items-center gap-1 ${w.chip}`}>
              <FiAlertTriangle size={11} /> {w.label.toUpperCase()}
            </span>
          ) : (
            <span className={`text-[11px] font-semibold px-2.5 py-1 rounded-full ${accent.chipBg}`}>
              {article.authorLabel || "Redaktion"}
            </span>
          )}
          {!isWarning && categoryLabel && (
            <span className="text-[11px] font-medium px-2.5 py-1 rounded-full bg-black/5 dark:bg-white/10 text-zinc-500 dark:text-zinc-400">
              {categoryLabel}
            </span>
          )}
          {article.pinned && (
            <span className="text-[11px] text-zinc-400 inline-flex items-center gap-1">
              <FaThumbtack size={10} className="rotate-12" /> Angepinnt
            </span>
          )}
        </div>

        <h1 className="text-2xl font-bold leading-tight mb-2">{article.title}</h1>

        <div className="flex items-center gap-2 text-xs text-zinc-400 mb-4">
          {isWarning && <span className={`font-semibold ${w.text}`}>{article.authorLabel}</span>}
          <span>{article.authorName}</span>
          <span>·</span>
          <span>{fullDate(article.createdAt)}</span>
        </div>

        {article.image && (
          <img
            src={article.image}
            className="w-full rounded-2xl mb-4 ring-1 ring-black/5 dark:ring-white/10 object-cover"
          />
        )}

        <p className="text-[15px] leading-relaxed whitespace-pre-wrap text-zinc-700 dark:text-zinc-200">
          {article.body}
        </p>

        {article.updatedAt > article.createdAt && (
          <p className="text-[11px] text-zinc-400 mt-6 pt-4 border-t border-black/10 dark:border-white/10">
            Zuletzt bearbeitet {fullDate(article.updatedAt)}
            {article.updatedBy ? ` · ${article.updatedBy}` : ""}
          </p>
        )}
      </div>
    </AppTemplate>
  );
};

/* -------------------------------- Editor ---------------------------------- */

const Editor: FC<{
  state: INewsState;
  existing?: INewsArticle;
  isNew: boolean;
  onClose: () => void;
  onDone: () => void;
}> = ({ state, existing, isNew, onClose, onDone }) => {
  const categories = state.config.categories;
  const levels = state.config.warningLevels;

  const [kind, setKind] = useState<NewsKind>(existing?.kind || "news");
  const [category, setCategory] = useState<string>(
    existing?.category || categories[0]?.id || "general"
  );
  const [level, setLevel] = useState<string>(existing?.level || levels[0]?.id || "warning");
  const [title, setTitle] = useState(existing?.title || "");
  const [body, setBody] = useState(existing?.body || "");
  const [image, setImage] = useState(existing?.image || "");
  const [pinned, setPinned] = useState(!!existing?.pinned);
  const [busy, setBusy] = useState(false);

  const accent = accentOf(state.editorColor);
  const canSubmit = title.trim().length > 0 && !busy;

  const publish = async () => {
    if (!canSubmit) return;
    setBusy(true);
    const res = await apiSaveNews({
      id: existing?.id || newId(),
      new: isNew,
      kind,
      category: kind === "news" ? category : null,
      level: kind === "warning" ? level : null,
      title: title.trim(),
      body: body.trim(),
      image: image.trim() || null,
      pinned,
    });
    setBusy(false);
    if (res.ok) onDone();
  };

  return (
    <AppTemplate className="flex flex-col">
      <div className="flex items-center gap-2 px-4 pt-10 pb-3 shrink-0 border-b border-black/5 dark:border-white/10">
        <button onClick={onClose} className="back-btn shrink-0">
          <FiArrowLeft />
        </button>
        <h2 className="font-bold text-lg flex-1">{isNew ? "Neuer Beitrag" : "Bearbeiten"}</h2>
        <button
          onClick={publish}
          disabled={!canSubmit}
          className={`h-9 px-4 rounded-full text-white text-sm font-semibold inline-flex items-center gap-1.5 shadow-lg transition-all active:scale-95 disabled:opacity-40 disabled:cursor-not-allowed ${accent.btn}`}
        >
          <FiSend size={14} /> {isNew ? "Posten" : "Speichern"}
        </button>
      </div>

      <div className="flex-1 overflow-auto px-4 py-4 space-y-4">
        {/* Beitragsart */}
        <div>
          <Label>Beitragsart</Label>
          <div className="flex gap-1 p-1 rounded-xl bg-black/5 dark:bg-white/5 text-sm font-semibold">
            <button
              onClick={() => setKind("news")}
              className={`flex-1 py-2 rounded-lg transition-all inline-flex items-center justify-center gap-1.5 ${
                kind === "news"
                  ? "bg-white dark:bg-zinc-700 shadow-sm"
                  : "text-zinc-500"
              }`}
            >
              <FiEdit3 size={14} /> News
            </button>
            <button
              onClick={() => setKind("warning")}
              className={`flex-1 py-2 rounded-lg transition-all inline-flex items-center justify-center gap-1.5 ${
                kind === "warning"
                  ? "bg-amber-500 text-white shadow-sm"
                  : "text-zinc-500"
              }`}
            >
              <FiAlertTriangle size={14} /> Warnung
            </button>
          </div>
        </div>

        {/* Kategorie / Warnstufe */}
        {kind === "news" ? (
          <div>
            <Label>Kategorie</Label>
            <div className="flex flex-wrap gap-2">
              {categories.map((c) => (
                <Chip key={c.id} active={category === c.id} onClick={() => setCategory(c.id)}>
                  {c.label}
                </Chip>
              ))}
            </div>
          </div>
        ) : (
          <div>
            <Label>Dringlichkeit</Label>
            <div className="flex flex-wrap gap-2">
              {levels.map((l) => {
                const w = warnStyleOf(l.id);
                const active = level === l.id;
                return (
                  <button
                    key={l.id}
                    onClick={() => setLevel(l.id)}
                    className={`text-xs font-semibold px-3 py-1.5 rounded-full transition-all ${
                      active ? w.chip : "bg-black/5 dark:bg-white/10 text-zinc-500"
                    }`}
                  >
                    {w.emoji} {l.label}
                  </button>
                );
              })}
            </div>
          </div>
        )}

        {/* Titel */}
        <div>
          <Label>Titel</Label>
          <input
            value={title}
            onChange={(e) => setTitle(e.target.value)}
            placeholder="Schlagzeile eingeben..."
            maxLength={255}
            className="input !rounded-xl font-semibold"
          />
        </div>

        {/* Inhalt */}
        <div>
          <Label>Inhalt</Label>
          <textarea
            value={body}
            onChange={(e) => setBody(e.target.value)}
            placeholder="Text des Beitrags..."
            rows={7}
            className="input !rounded-xl resize-none leading-relaxed"
          />
        </div>

        {/* Bild (optional) */}
        <div>
          <Label>Bild-URL (optional)</Label>
          <div className="relative">
            <FiImage className="absolute left-3 top-1/2 -translate-y-1/2 text-zinc-400" />
            <input
              value={image}
              onChange={(e) => setImage(e.target.value)}
              placeholder="https://..."
              className="input !rounded-xl !pl-9"
            />
          </div>
          {image.trim() && (
            <img
              src={image}
              className="w-full h-32 object-cover rounded-xl mt-2 ring-1 ring-black/5 dark:ring-white/10"
              onError={(e) => ((e.target as HTMLImageElement).style.display = "none")}
              onLoad={(e) => ((e.target as HTMLImageElement).style.display = "block")}
            />
          )}
        </div>

        {/* Anpinnen */}
        <button
          onClick={() => setPinned((p) => !p)}
          className="w-full flex items-center justify-between rounded-xl bg-black/5 dark:bg-white/5 px-4 py-3"
        >
          <span className="text-sm font-medium inline-flex items-center gap-2">
            <FaThumbtack className={pinned ? "rotate-12 text-blue-500" : "text-zinc-400"} size={13} />
            Beitrag anpinnen
          </span>
          <span
            className={`w-10 h-6 rounded-full p-0.5 transition-colors shrink-0 ${
              pinned ? "bg-blue-500" : "bg-black/20 dark:bg-white/20"
            }`}
          >
            <span
              className={`block h-5 w-5 rounded-full bg-white shadow transition-transform ${
                pinned ? "translate-x-4" : ""
              }`}
            />
          </span>
        </button>

        {kind === "warning" && (
          <p className="text-[11px] text-amber-500 flex items-center gap-1.5 px-1">
            <FiCheck size={12} /> Alle Spieler erhalten beim Posten eine Benachrichtigung.
          </p>
        )}
      </div>
    </AppTemplate>
  );
};

const Label: FC<{ children: React.ReactNode }> = ({ children }) => (
  <p className="text-[11px] font-semibold uppercase tracking-wider text-zinc-400 mb-1.5">
    {children}
  </p>
);

const Chip: FC<{ active: boolean; onClick: () => void; children: React.ReactNode }> = ({
  active,
  onClick,
  children,
}) => (
  <button
    onClick={onClick}
    className={`text-xs font-semibold px-3 py-1.5 rounded-full transition-all ${
      active
        ? "bg-blue-500 text-white shadow-sm shadow-blue-500/30"
        : "bg-black/5 dark:bg-white/10 text-zinc-500 hover:text-zinc-700 dark:hover:text-zinc-300"
    }`}
  >
    {children}
  </button>
);

export default Article;
