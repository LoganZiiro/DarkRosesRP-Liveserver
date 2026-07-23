import React, { FC, useCallback, useEffect, useState } from "react";
import { FaThumbtack } from "react-icons/fa";
import { FiAlertTriangle, FiEdit3, FiPlus, FiSearch } from "react-icons/fi";
import AppTemplate, { AppHeader } from "../../components/AppTemplate";
import { IPageElement, Pages } from "../../components/Pages";
import { useNuiEvent } from "../../lib/hooks/useNuiEvent";
import Article from "./Article";
import {
  INewsArticle,
  INewsState,
  accentOf,
  apiGetNews,
  clamp,
  timeAgo,
  warnStyleOf,
} from "./lib";

const EMPTY: INewsState = {
  articles: [],
  canEdit: false,
  editorColor: "blue",
  config: { categories: [], warningLevels: [] },
};

const News = () => {
  const [page, setPage] = useState<any>({ page: "main" });

  const pages = [
    { name: "main", Element: HomePage },
    { name: "article", Element: Article },
  ];

  return (
    <AppTemplate>
      <Pages page={page} pages={pages} setPage={setPage} />
    </AppTemplate>
  );
};

type Tab = "all" | "news" | "warning";

const HomePage: FC<IPageElement> = ({ setPage }) => {
  const [state, setState] = useState<INewsState>(EMPTY);
  const [tab, setTab] = useState<Tab>("all");
  const [search, setSearch] = useState("");

  const load = useCallback(() => {
    apiGetNews().then(setState);
  }, []);

  useEffect(() => {
    load();
  }, [load]);

  // Live-Sync: Redaktion hat veroeffentlicht/bearbeitet -> neu laden
  useNuiEvent("news:refresh", useCallback(() => load(), [load]));

  const openArticle = (article: INewsArticle) =>
    setPage("article", { article, state });
  const compose = () => setPage("article", { new: true, state });

  const categoryLabel = (id?: string | null) =>
    state.config.categories.find((c) => c.id === id)?.label;

  const q = search.trim().toLowerCase();
  const filtered = state.articles.filter((a) => {
    if (tab === "news" && a.kind !== "news") return false;
    if (tab === "warning" && a.kind !== "warning") return false;
    if (q && !`${a.title} ${a.body} ${a.authorLabel || ""}`.toLowerCase().includes(q))
      return false;
    return true;
  });

  const warningCount = state.articles.filter((a) => a.kind === "warning").length;

  return (
    <AppTemplate className="px-4 pt-10 pb-6 flex flex-col">
      <AppHeader className="flex justify-between items-start mb-3">
        <div>
          <h1 className="text-3xl font-bold leading-none">Meldungen</h1>
          <p className="text-xs text-zinc-400 font-normal mt-1">
            {state.canEdit && state.editorLabel ? (
              <span className={`inline-flex items-center gap-1 ${accentOf(state.editorColor).text}`}>
                <FiEdit3 size={11} /> {state.editorLabel}
              </span>
            ) : (
              `${state.articles.length} Beiträge`
            )}
          </p>
        </div>
        {state.canEdit && (
          <button
            onClick={compose}
            className={`h-10 w-10 rounded-full text-white flex items-center justify-center shadow-lg transition-all active:scale-95 ${accentOf(state.editorColor).btn}`}
          >
            <FiPlus size={20} />
          </button>
        )}
      </AppHeader>

      {/* Segmented Tabs */}
      <div className="flex gap-1 p-1 rounded-xl bg-black/5 dark:bg-white/5 mb-3 text-xs font-semibold">
        <TabButton active={tab === "all"} onClick={() => setTab("all")}>
          Alle
        </TabButton>
        <TabButton active={tab === "news"} onClick={() => setTab("news")}>
          Meldungen
        </TabButton>
        <TabButton active={tab === "warning"} onClick={() => setTab("warning")}>
          <span className="inline-flex items-center gap-1">
            Warnungen
            {warningCount > 0 && (
              <span className="min-w-[16px] h-4 px-1 rounded-full bg-red-500 text-white text-[10px] leading-4 text-center">
                {warningCount}
              </span>
            )}
          </span>
        </TabButton>
      </div>

      <div className="relative mb-3">
        <FiSearch className="absolute left-3 top-1/2 -translate-y-1/2 text-zinc-400" />
        <input
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          placeholder="News durchsuchen..."
          className="w-full rounded-xl bg-black/5 dark:bg-white/5 focus:bg-black/10 dark:focus:bg-white/10 py-2.5 pl-9 pr-3 outline-none transition-all placeholder:text-zinc-400 text-sm"
        />
      </div>

      <div className="flex-1 overflow-auto -mx-1 px-1 space-y-2.5">
        {filtered.length === 0 ? (
          <EmptyState canEdit={state.canEdit} onCompose={compose} />
        ) : (
          filtered.map((a) =>
            a.kind === "warning" ? (
              <WarningCard key={a.id} article={a} onClick={() => openArticle(a)} />
            ) : (
              <NewsCard
                key={a.id}
                article={a}
                categoryLabel={categoryLabel(a.category)}
                onClick={() => openArticle(a)}
              />
            )
          )
        )}
      </div>
    </AppTemplate>
  );
};

const TabButton: FC<{ active: boolean; onClick: () => void; children: React.ReactNode }> = ({
  active,
  onClick,
  children,
}) => (
  <button
    onClick={onClick}
    className={`flex-1 py-1.5 rounded-lg transition-all ${
      active
        ? "bg-white dark:bg-zinc-700 shadow-sm text-zinc-900 dark:text-white"
        : "text-zinc-500 hover:text-zinc-700 dark:hover:text-zinc-300"
    }`}
  >
    {children}
  </button>
);

const NewsCard: FC<{
  article: INewsArticle;
  categoryLabel?: string;
  onClick: () => void;
}> = ({ article, categoryLabel, onClick }) => {
  const accent = accentOf(article.authorColor);
  return (
    <button
      onClick={onClick}
      className={`text-left w-full rounded-2xl p-3.5 bg-white dark:bg-zinc-800 shadow-sm ring-1 ring-black/5 dark:ring-white/10 hover:ring-black/10 dark:hover:ring-white/20 hover:-translate-y-0.5 transition-all flex flex-col gap-2 relative`}
    >
      {article.pinned && (
        <FaThumbtack className="absolute top-3.5 right-3.5 text-zinc-400/70 rotate-12" size={11} />
      )}

      <div className="flex items-center gap-2 flex-wrap pr-5">
        <span className={`text-[10px] font-semibold px-2 py-0.5 rounded-full ${accent.chipBg}`}>
          {article.authorLabel || "Redaktion"}
        </span>
        {categoryLabel && (
          <span className="text-[10px] font-medium px-2 py-0.5 rounded-full bg-black/5 dark:bg-white/10 text-zinc-500 dark:text-zinc-400">
            {categoryLabel}
          </span>
        )}
      </div>

      {article.image ? (
        <div className="flex gap-3">
          <div className="flex-1 min-w-0">
            <h3 className="font-bold text-sm leading-tight" style={clamp(2)}>
              {article.title}
            </h3>
            <p className="text-xs text-zinc-500 dark:text-zinc-400 leading-snug mt-1" style={clamp(2)}>
              {article.body}
            </p>
          </div>
          <img
            src={article.image}
            className="w-16 h-16 rounded-xl object-cover shrink-0 ring-1 ring-black/5 dark:ring-white/10"
          />
        </div>
      ) : (
        <>
          <h3 className="font-bold text-sm leading-tight" style={clamp(2)}>
            {article.title}
          </h3>
          <p className="text-xs text-zinc-500 dark:text-zinc-400 leading-snug" style={clamp(3)}>
            {article.body}
          </p>
        </>
      )}

      <div className="flex items-center gap-2 text-[10px] text-zinc-400 mt-0.5">
        <span>{article.authorName}</span>
        <span>·</span>
        <span>{timeAgo(article.createdAt)}</span>
      </div>
    </button>
  );
};

const WarningCard: FC<{ article: INewsArticle; onClick: () => void }> = ({ article, onClick }) => {
  const w = warnStyleOf(article.level);
  return (
    <button
      onClick={onClick}
      className={`text-left w-full rounded-2xl p-3.5 pl-4 bg-white dark:bg-zinc-800 shadow-sm ring-1 ring-black/5 dark:ring-white/10 border-l-4 ${w.border} hover:ring-black/10 dark:hover:ring-white/20 hover:-translate-y-0.5 transition-all flex flex-col gap-2 relative`}
    >
      {article.pinned && (
        <FaThumbtack className={`absolute top-3.5 right-3.5 rotate-12 ${w.text} opacity-70`} size={11} />
      )}

      <div className="flex items-center gap-2 pr-5 flex-wrap">
        <span className={`text-[10px] font-bold px-2 py-0.5 rounded-full inline-flex items-center gap-1 ${w.chip}`}>
          <FiAlertTriangle size={10} /> {w.label.toUpperCase()}
        </span>
        <span className={`text-[10px] font-semibold ${w.text}`}>
          {article.authorLabel || "Behörde"}
        </span>
      </div>

      <h3 className="font-bold text-sm leading-tight text-zinc-900 dark:text-white" style={clamp(2)}>
        {article.title}
      </h3>
      <p className="text-xs text-zinc-600 dark:text-zinc-300 leading-snug" style={clamp(3)}>
        {article.body}
      </p>

      <div className="flex items-center gap-2 text-[10px] text-zinc-400 mt-0.5">
        <span>{article.authorName}</span>
        <span>·</span>
        <span>{timeAgo(article.createdAt)}</span>
      </div>
    </button>
  );
};

const EmptyState: FC<{ canEdit: boolean; onCompose: () => void }> = ({ canEdit, onCompose }) => (
  <div className="h-full flex flex-col items-center justify-center text-center text-zinc-400 gap-3 py-16">
    <div className="h-16 w-16 rounded-2xl bg-black/5 dark:bg-white/5 flex items-center justify-center">
      <FiSearch className="opacity-40" size={22} />
    </div>
    <p className="text-sm">Keine Beiträge vorhanden</p>
    {canEdit && (
      <button
        onClick={onCompose}
        className="text-xs font-semibold text-blue-500 hover:text-blue-600"
      >
        Ersten Beitrag verfassen
      </button>
    )}
  </div>
);

export default News;
