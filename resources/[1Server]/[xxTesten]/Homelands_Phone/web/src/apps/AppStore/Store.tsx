import { LinearProgress } from "@mui/material";
import { FC, useState } from "react";
import { FaGamepad, FaSearch } from "react-icons/fa";
import AppTemplate from "../../components/AppTemplate";
import { IPageElement } from "../../components/Pages";
import { useCore } from "../../providers/CoreProvider";
import { BalanceChip, PillButton, Stars } from "./components";
import { isGame, IStoreApp } from "./lib";
import { useStore } from "./index";

type Tab = "all" | "apps" | "games";

const Store: FC<IPageElement> = ({ setPage }) => {
  const { locales } = useCore();
  const { apps, ratings, loading } = useStore();
  const [tab, setTab] = useState<Tab>("all");
  const [search, setSearch] = useState("");

  const openDetail = (app: IStoreApp) => {
    setPage("detail", { appId: app.id });
  };

  const tabs: Array<{ id: Tab; label: string }> = [
    { id: "all", label: locales?.storeTabAll || "Entdecken" },
    { id: "apps", label: locales?.storeTabApps || "Apps" },
    { id: "games", label: locales?.storeTabGames || "Spiele" },
  ];

  const featured = apps.find((app) => app.featured);

  const visible = apps.filter((app) => {
    if (tab === "apps" && isGame(app)) return false;
    if (tab === "games" && !isGame(app)) return false;
    if (search && !app.name.toLowerCase().includes(search.toLowerCase()))
      return false;
    return true;
  });

  const showFeatured = tab === "all" && !search && featured;

  return (
    <AppTemplate className="flex flex-col pt-10">
      <header className="px-5">
        <div className="flex items-center justify-between">
          <h1 className="text-2xl font-bold select-none">
            {locales?.appstoreTitle || "App Store"}
          </h1>
          <BalanceChip />
        </div>

        <div className="relative mt-3">
          <FaSearch className="absolute left-3 top-1/2 -translate-y-1/2 text-sm opacity-40" />
          <input
            className="w-full rounded-xl bg-black/5 dark:bg-white/10 py-2 pl-9 pr-3 text-sm outline-none placeholder:opacity-50 focus:ring-2 ring-blue-400 transition-all"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder={locales?.searchApps || "Apps & Spiele suchen..."}
          />
        </div>

        <div className="flex bg-black/5 dark:bg-white/10 rounded-xl p-1 mt-3 select-none">
          {tabs.map((t) => (
            <button
              key={t.id}
              onClick={() => setTab(t.id)}
              className={`flex-1 py-1.5 rounded-lg text-sm font-medium transition-all outline-none ${
                tab === t.id
                  ? "bg-white dark:bg-zinc-700 shadow"
                  : "opacity-60 hover:opacity-90"
              }`}
            >
              {t.label}
            </button>
          ))}
        </div>
      </header>

      <div className="flex-1 overflow-y-auto px-5 pb-8 mt-3">
        {loading ? (
          <LinearProgress className="mx-2 mt-4" />
        ) : (
          <>
            {showFeatured && (
              <FeaturedCard app={featured!} onClick={() => openDetail(featured!)} />
            )}

            {visible.length > 0 ? (
              <div className="divide-y divide-black/5 dark:divide-white/5">
                {visible.map((app) => (
                  <AppRow
                    key={app.id}
                    app={app}
                    rating={ratings?.[app.id]}
                    onClick={() => openDetail(app)}
                  />
                ))}
              </div>
            ) : (
              <EmptyState games={tab === "games"} />
            )}
          </>
        )}
      </div>
    </AppTemplate>
  );
};

// Banner fuer die hervorgehobene App
const FeaturedCard: FC<{ app: IStoreApp; onClick: () => void }> = ({
  app,
  onClick,
}) => {
  const { locales } = useCore();

  return (
    <div
      onClick={onClick}
      className="relative overflow-hidden rounded-2xl bg-gradient-to-tr from-blue-600 via-indigo-500 to-purple-500 text-white p-4 mb-3 cursor-pointer select-none shadow-lg"
    >
      <p className="text-[0.6rem] font-bold uppercase tracking-widest opacity-80">
        {locales?.storeFeatured || "App der Woche"}
      </p>
      <div className="flex items-center gap-3 mt-2">
        <div className="w-14 h-14 shrink-0 rounded-2xl bg-white/20 backdrop-blur flex items-center justify-center">
          <img src={`./apps/${app.id}.svg`} className="w-10 h-10" />
        </div>
        <div className="min-w-0">
          <p className="text-lg font-bold leading-tight">{app.name}</p>
          {app.description && (
            <p
              className="text-xs opacity-80 overflow-hidden"
              style={{
                display: "-webkit-box",
                WebkitLineClamp: 2,
                WebkitBoxOrient: "vertical",
              }}
            >
              {app.description}
            </p>
          )}
        </div>
      </div>
    </div>
  );
};

const AppRow: FC<{
  app: IStoreApp;
  rating?: { count: number; average: number };
  onClick: () => void;
}> = ({ app, rating, onClick }) => {
  const { locales } = useCore();

  return (
    <div
      onClick={onClick}
      className="flex items-center gap-3 py-2.5 cursor-pointer group"
    >
      <img
        src={`./apps/${app.id}.svg`}
        className="w-12 h-12 shrink-0 rounded-xl shadow-sm group-hover:scale-105 transition-transform"
      />
      <div className="flex-1 min-w-0">
        <p className="font-medium truncate leading-tight">{app.name}</p>
        <div className="flex items-center gap-1.5 text-[0.65rem] opacity-60 mt-0.5">
          {rating && rating.count > 0 ? (
            <>
              <Stars value={rating.average} className="text-amber-400" />
              <span>({rating.count})</span>
            </>
          ) : (
            <span>{locales?.storeNoRatings || "Noch keine Bewertungen"}</span>
          )}
          <span>·</span>
          <span>
            {isGame(app)
              ? locales?.storeCategoryGame || "Spiel"
              : locales?.storeCategoryApp || "App"}
          </span>
        </div>
      </div>
      <PillButton app={app} />
    </div>
  );
};

const EmptyState: FC<{ games: boolean }> = ({ games }) => {
  const { locales } = useCore();

  return (
    <div className="flex flex-col items-center justify-center text-center opacity-40 py-14 select-none">
      {games ? (
        <>
          <FaGamepad className="text-4xl mb-2" />
          <p className="text-sm">
            {locales?.storeNoGames || "Noch keine Spiele verfügbar"}
          </p>
        </>
      ) : (
        <>
          <FaSearch className="text-3xl mb-2" />
          <p className="text-sm">{locales?.storeNoApps || "Keine Apps gefunden"}</p>
        </>
      )}
    </div>
  );
};

export default Store;
