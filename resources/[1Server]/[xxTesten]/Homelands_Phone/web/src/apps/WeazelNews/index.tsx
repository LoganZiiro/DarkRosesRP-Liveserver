import React, { FC, useCallback, useEffect, useState } from "react";
import { FiClock, FiEdit3, FiEye, FiFileText, FiPlus } from "react-icons/fi";
import AppTemplate, { AppHeader } from "../../components/AppTemplate";
import { IPageElement, Pages } from "../../components/Pages";
import Article from "./Article";
import Drafts from "./Drafts";
import Editor from "./Editor";
import {
  EMPTY_FEED_STATE,
  IArticleSummary,
  IFeedState,
  accentOf,
  apiGetFeed,
  clamp,
  timeAgo,
} from "./lib";

const WeazelNews = () => {
  const [page, setPage] = useState<any>({ page: "main" });

  const pages = [
    { name: "main", Element: HomePage },
    { name: "article", Element: Article },
    { name: "editor", Element: Editor },
    { name: "drafts", Element: Drafts },
  ];

  return (
    <AppTemplate>
      <Pages page={page} pages={pages} setPage={setPage} />
    </AppTemplate>
  );
};

const HomePage: FC<IPageElement> = ({ setPage }) => {
  const [state, setState] = useState<IFeedState>(EMPTY_FEED_STATE);
  const [tab, setTab] = useState<string>("all");

  const load = useCallback(() => {
    apiGetFeed().then(setState);
  }, []);

  useEffect(() => {
    load();
  }, [load]);

  // Live-Sync: Redaktion hat veroeffentlicht/bearbeitet -> neu laden
  useEffect(() => {
    const listener = (e: MessageEvent) => {
      if (e.data?.type === "weazelnewsRefresh" && e.data?.what === "articles") {
        load();
      }
    };
    window.addEventListener("message", listener);
    return () => window.removeEventListener("message", listener);
  }, [load]);

  const openArticle = (a: IArticleSummary) => setPage("article", { id: a.id });
  const compose = () => setPage("editor", { state, new: true });
  const openDrafts = () => setPage("drafts", { state });

  const categoryLabel = (id?: string | null) =>
    state.config.categories.find((c) => c.id === id)?.label;

  const heroArticle =
    tab === "all" ? state.articles.find((a) => a.featured) || state.articles[0] : undefined;

  const filtered = state.articles.filter((a) => {
    if (heroArticle && a.id === heroArticle.id) return false;
    if (tab !== "all" && a.category !== tab) return false;
    return true;
  });

  return (
    <AppTemplate className="px-4 pt-10 pb-6 flex flex-col">
      <AppHeader className="flex justify-between items-start mb-3">
        <div>
          <h1 className="text-3xl font-bold leading-none">Weazel News</h1>
          <p className="text-xs text-zinc-400 font-normal mt-1">
            {state.canEdit && state.editorLabel ? (
              <span className={`inline-flex items-center gap-1 ${accentOf(state.editorColor).text}`}>
                <FiEdit3 size={11} /> {state.editorLabel}
              </span>
            ) : (
              `${state.articles.length} Artikel`
            )}
          </p>
        </div>
        {state.canEdit && (
          <div className="flex items-center gap-2">
            <button
              onClick={openDrafts}
              className="h-10 w-10 rounded-full bg-black/5 dark:bg-white/10 flex items-center justify-center transition-all active:scale-95"
              title="Meine Entwürfe"
            >
              <FiFileText size={16} />
            </button>
            <button
              onClick={compose}
              className={`h-10 w-10 rounded-full text-white flex items-center justify-center shadow-lg transition-all active:scale-95 ${accentOf(state.editorColor).btn}`}
            >
              <FiPlus size={20} />
            </button>
          </div>
        )}
      </AppHeader>

      {/* Kategorie-Tabs */}
      <div className="flex gap-1 p-1 rounded-xl bg-black/5 dark:bg-white/5 mb-3 text-xs font-semibold overflow-x-auto scrollbar-hide">
        <TabButton active={tab === "all"} onClick={() => setTab("all")}>
          Alle
        </TabButton>
        {state.config.categories.map((c) => (
          <TabButton key={c.id} active={tab === c.id} onClick={() => setTab(c.id)}>
            {c.label}
          </TabButton>
        ))}
      </div>

      <div className="flex-1 overflow-auto -mx-1 px-1 space-y-2.5">
        {heroArticle && (
          <HeroCard
            article={heroArticle}
            categoryLabel={categoryLabel(heroArticle.category)}
            onClick={() => openArticle(heroArticle)}
          />
        )}

        {filtered.length === 0 && !heroArticle ? (
          <EmptyState canEdit={state.canEdit} onCompose={compose} />
        ) : (
          filtered.map((a) => (
            <ArticleCard
              key={a.id}
              article={a}
              categoryLabel={categoryLabel(a.category)}
              onClick={() => openArticle(a)}
            />
          ))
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
    className={`shrink-0 px-3 py-1.5 rounded-lg transition-all ${
      active
        ? "bg-white dark:bg-zinc-700 shadow-sm text-zinc-900 dark:text-white"
        : "text-zinc-500 hover:text-zinc-700 dark:hover:text-zinc-300"
    }`}
  >
    {children}
  </button>
);

const HeroCard: FC<{
  article: IArticleSummary;
  categoryLabel?: string;
  onClick: () => void;
}> = ({ article, categoryLabel, onClick }) => (
  <button
    onClick={onClick}
    className="relative w-full h-44 rounded-2xl overflow-hidden text-left shadow-sm ring-1 ring-black/5 dark:ring-white/10 mb-1 block"
  >
    {article.coverImage ? (
      <img src={article.coverImage} className="absolute inset-0 w-full h-full object-cover" />
    ) : (
      <div className="absolute inset-0 bg-gradient-to-br from-red-600 to-zinc-900" />
    )}
    <div className="absolute inset-0 bg-gradient-to-t from-black/90 via-black/30 to-transparent" />
    <div className="absolute inset-x-0 bottom-0 p-3.5 flex flex-col gap-1.5">
      <div className="flex items-center gap-1.5">
        <span className="text-[10px] font-bold px-2 py-0.5 rounded-full bg-red-600 text-white inline-flex items-center gap-1">
          🔴 EILMELDUNG
        </span>
        {categoryLabel && (
          <span className="text-[10px] font-semibold px-2 py-0.5 rounded-full bg-white/20 text-white backdrop-blur-sm">
            {categoryLabel}
          </span>
        )}
      </div>
      <h3 className="font-bold text-white text-lg leading-tight" style={clamp(2)}>
        {article.title}
      </h3>
      <div className="flex items-center gap-2 text-[11px] text-white/70">
        <span>{article.authorName || article.authorLabel}</span>
        <span>·</span>
        <span className="inline-flex items-center gap-1">
          <FiEye size={11} />
          {article.views}
        </span>
        <span>·</span>
        <span>{timeAgo(article.publishedAt || article.createdAt)}</span>
      </div>
    </div>
  </button>
);

const ArticleCard: FC<{
  article: IArticleSummary;
  categoryLabel?: string;
  onClick: () => void;
}> = ({ article, categoryLabel, onClick }) => (
  <button
    onClick={onClick}
    className="text-left w-full rounded-2xl p-3.5 bg-white dark:bg-zinc-800 shadow-sm ring-1 ring-black/5 dark:ring-white/10 hover:ring-black/10 dark:hover:ring-white/20 hover:-translate-y-0.5 transition-all flex flex-col gap-2"
  >
    {categoryLabel && (
      <span className="text-[10px] font-semibold px-2 py-0.5 rounded-full bg-red-500/10 text-red-500 w-fit">
        {categoryLabel}
      </span>
    )}

    <div className="flex gap-3">
      <div className="flex-1 min-w-0">
        <h3 className="font-bold text-sm leading-tight" style={clamp(2)}>
          {article.title}
        </h3>
        {article.excerpt && (
          <p className="text-xs text-zinc-500 dark:text-zinc-400 leading-snug mt-1" style={clamp(2)}>
            {article.excerpt}
          </p>
        )}
      </div>
      {article.coverImage && (
        <img
          src={article.coverImage}
          className="w-16 h-16 rounded-xl object-cover shrink-0 ring-1 ring-black/5 dark:ring-white/10"
        />
      )}
    </div>

    <div className="flex items-center gap-2 text-[10px] text-zinc-400 mt-0.5">
      <span>{article.authorName || article.authorLabel}</span>
      <span>·</span>
      <span className="inline-flex items-center gap-1">
        <FiEye size={10} />
        {article.views}
      </span>
      <span>·</span>
      <span className="inline-flex items-center gap-1">
        <FiClock size={10} />
        {timeAgo(article.publishedAt || article.createdAt)}
      </span>
    </div>
  </button>
);

const EmptyState: FC<{ canEdit: boolean; onCompose: () => void }> = ({ canEdit, onCompose }) => (
  <div className="h-full flex flex-col items-center justify-center text-center text-zinc-400 gap-3 py-16">
    <div className="h-16 w-16 rounded-2xl bg-black/5 dark:bg-white/5 flex items-center justify-center">
      <FiFileText className="opacity-40" size={22} />
    </div>
    <p className="text-sm">Noch keine Artikel</p>
    {canEdit && (
      <button onClick={onCompose} className="text-xs font-semibold text-red-500 hover:text-red-600">
        Ersten Artikel verfassen
      </button>
    )}
  </div>
);

export default WeazelNews;
