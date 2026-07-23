import React, { FC, useCallback, useEffect, useState } from "react";
import { FiBriefcase, FiSearch } from "react-icons/fi";
import AppTemplate, { AppHeader } from "../../components/AppTemplate";
import { IPageElement, Pages } from "../../components/Pages";
import Detail from "./Detail";
import Editor from "./Editor";
import Hours from "./Hours";
import Reviews from "./Reviews";
import { BusinessAvatar, DutyBadge, OpenBadge, Stars } from "./components";
import {
  EMPTY_OVERVIEW,
  IBusinessSummary,
  IOverview,
  apiGetOverview,
  clamp,
} from "./lib";

const Business = () => {
  const [page, setPage] = useState<any>({ page: "main" });

  const pages = [
    { name: "main", Element: HomePage },
    { name: "detail", Element: Detail },
    { name: "editor", Element: Editor },
    { name: "hours", Element: Hours },
    { name: "reviews", Element: Reviews },
  ];

  return (
    <AppTemplate>
      <Pages page={page} pages={pages} setPage={setPage} />
    </AppTemplate>
  );
};

const HomePage: FC<IPageElement> = ({ setPage }) => {
  const [state, setState] = useState<IOverview>(EMPTY_OVERVIEW);
  const [tab, setTab] = useState<string>("all");
  const [search, setSearch] = useState("");

  const load = useCallback(() => {
    apiGetOverview().then(setState);
  }, []);

  useEffect(() => {
    load();
  }, [load]);

  // Live-Sync: Leitstelle/News/Bewertungen haben sich geaendert -> neu laden
  useEffect(() => {
    const listener = (e: MessageEvent) => {
      if (e.data?.type === "businessRefresh") {
        load();
      }
    };
    window.addEventListener("message", listener);
    return () => window.removeEventListener("message", listener);
  }, [load]);

  const filtered = state.businesses.filter((b) => {
    if (tab !== "all" && b.category !== tab) return false;
    if (search.trim() !== "" && !b.label.toLowerCase().includes(search.trim().toLowerCase()))
      return false;
    return true;
  });

  return (
    <AppTemplate className="px-4 pt-10 pb-6 flex flex-col">
      <AppHeader className="flex justify-between items-start mb-3">
        <div>
          <h1 className="text-3xl font-bold leading-none">Unternehmen</h1>
          <p className="text-xs text-zinc-400 font-normal mt-1">
            {state.businesses.length} Unternehmen in Los Santos
          </p>
        </div>
      </AppHeader>

      {/* Suche */}
      <div className="flex items-center gap-2 px-3 py-2 rounded-xl bg-black/5 dark:bg-white/5 mb-2">
        <FiSearch size={14} className="text-zinc-400 shrink-0" />
        <input
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          placeholder="Suchen..."
          className="bg-transparent outline-none text-sm w-full placeholder-zinc-400"
        />
      </div>

      {/* Kategorie-Tabs */}
      <div className="flex gap-1 p-1 rounded-xl bg-black/5 dark:bg-white/5 mb-3 text-xs font-semibold overflow-x-auto scrollbar-hide">
        <TabButton active={tab === "all"} onClick={() => setTab("all")}>
          Alle
        </TabButton>
        {state.categories.map((c) => (
          <TabButton key={c.id} active={tab === c.id} onClick={() => setTab(c.id)}>
            {c.label}
          </TabButton>
        ))}
      </div>

      <div className="flex-1 overflow-auto -mx-1 px-1 space-y-2.5">
        {filtered.length === 0 ? (
          <EmptyState />
        ) : (
          filtered.map((b) => (
            <BusinessCard
              key={b.id}
              business={b}
              categoryLabel={state.categories.find((c) => c.id === b.category)?.label}
              onClick={() => setPage("detail", { id: b.id })}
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

const BusinessCard: FC<{
  business: IBusinessSummary;
  categoryLabel?: string;
  onClick: () => void;
}> = ({ business, categoryLabel, onClick }) => (
  <button
    onClick={onClick}
    className="text-left w-full rounded-2xl p-3.5 bg-white dark:bg-zinc-800 shadow-sm ring-1 ring-black/5 dark:ring-white/10 hover:ring-black/10 dark:hover:ring-white/20 hover:-translate-y-0.5 transition-all flex flex-col gap-2"
  >
    <div className="flex gap-3 items-center">
      <BusinessAvatar business={business} />
      <div className="flex-1 min-w-0">
        <h3 className="font-bold text-sm leading-tight" style={clamp(1)}>
          {business.label}
        </h3>
        <div className="flex items-center gap-1.5 mt-0.5 flex-wrap">
          {categoryLabel && (
            <span className="text-[10px] font-semibold text-zinc-400">{categoryLabel}</span>
          )}
          {business.rating && business.rating.count > 0 && (
            <span className="inline-flex items-center gap-1 text-[10px] text-zinc-400">
              <Stars rating={business.rating.average} size={10} />
              {business.rating.average.toFixed(1)}
            </span>
          )}
        </div>
      </div>
      <OpenBadge hours={business.hours} />
    </div>

    {business.description && (
      <p className="text-xs text-zinc-500 dark:text-zinc-400 leading-snug" style={clamp(2)}>
        {business.description}
      </p>
    )}

    <div className="flex items-center gap-2">
      <DutyBadge business={business} />
      {business.isEmployee && (
        <span className="text-[10px] font-semibold px-2 py-0.5 rounded-full bg-black/5 dark:bg-white/10 text-zinc-500 dark:text-zinc-300">
          Mein Unternehmen
        </span>
      )}
    </div>
  </button>
);

const EmptyState: FC = () => (
  <div className="h-full flex flex-col items-center justify-center text-center text-zinc-400 gap-3 py-16">
    <div className="h-16 w-16 rounded-2xl bg-black/5 dark:bg-white/5 flex items-center justify-center">
      <FiBriefcase className="opacity-40" size={22} />
    </div>
    <p className="text-sm">Keine Unternehmen gefunden</p>
  </div>
);

export default Business;
