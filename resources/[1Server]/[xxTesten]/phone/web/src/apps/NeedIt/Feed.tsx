import { useEffect, useState } from "react";
import { FiSearch } from "react-icons/fi";
import { post } from "../../lib/post";
import { ListingCard, Spinner } from "./components";
import { Listing, asArray } from "./lib";
import { useNeedIt } from "./index";

const TYPE_FILTERS = [
  { id: "all", label: "Alle" },
  { id: "direct", label: "Sofortkauf" },
  { id: "auction", label: "Auktionen" },
  { id: "ad", label: "Anzeigen" },
];

const Feed = () => {
  const { setPage, config, refreshTick } = useNeedIt();

  const [listings, setListings] = useState<Listing[]>([]);
  const [loading, setLoading] = useState(true);
  const [loadedAt, setLoadedAt] = useState(Date.now());
  const [search, setSearch] = useState("");
  const [type, setType] = useState("all");
  const [category, setCategory] = useState("all");

  const load = (silent?: boolean) => {
    if (!silent) setLoading(true);
    post("needit:getListings", { search, type, category })
      .then((data: any) => {
        setListings(asArray<Listing>(data?.listings));
        setLoadedAt(Date.now());
      })
      .catch(() => {})
      .finally(() => setLoading(false));
  };

  useEffect(() => load(), [type, category]);
  useEffect(() => load(true), [refreshTick]);

  // Suche mit kleiner Verzögerung
  useEffect(() => {
    const timeout = setTimeout(() => load(true), 350);
    return () => clearTimeout(timeout);
  }, [search]);

  return (
    <div className="absolute inset-0 flex flex-col">
      {/* Kopfbereich */}
      <div className="shrink-0 px-3 pt-8 pb-2">
        <div className="flex items-baseline gap-1 select-none">
          <h1 className="text-xl font-extrabold tracking-tight">
            Need it <span className="text-emerald-500">?</span>
          </h1>
          <span className="text-[0.6rem] opacity-40 font-semibold">
            Der Marktplatz von Los Santos
          </span>
        </div>

        {/* Suche */}
        <div className="relative mt-2">
          <FiSearch className="absolute left-2.5 top-1/2 -translate-y-1/2 opacity-40" />
          <input
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Wonach suchst du?"
            className="input !rounded-lg !pl-8 !py-1.5 text-sm"
          />
        </div>

        {/* Typ-Filter */}
        <div className="flex gap-1.5 mt-2">
          {TYPE_FILTERS.map((filter) => (
            <button
              key={filter.id}
              onClick={() => setType(filter.id)}
              className={`text-[0.65rem] font-semibold rounded-full px-2.5 py-1 transition-colors ${
                type === filter.id
                  ? "bg-emerald-500 text-white"
                  : "bg-black/5 dark:bg-white/10 opacity-70 hover:opacity-100"
              }`}
            >
              {filter.label}
            </button>
          ))}
        </div>

        {/* Kategorien */}
        <div className="flex gap-1.5 mt-1.5 overflow-x-auto scrollbar-hide">
          <button
            onClick={() => setCategory("all")}
            className={`shrink-0 text-[0.6rem] font-semibold rounded-full px-2 py-0.5 transition-colors ${
              category === "all"
                ? "bg-zinc-800 text-white dark:bg-white dark:text-zinc-900"
                : "bg-black/5 dark:bg-white/10 opacity-70 hover:opacity-100"
            }`}
          >
            Alle Kategorien
          </button>
          {config.categories.map((cat) => (
            <button
              key={cat.id}
              onClick={() => setCategory(cat.id)}
              className={`shrink-0 text-[0.6rem] font-semibold rounded-full px-2 py-0.5 transition-colors ${
                category === cat.id
                  ? "bg-zinc-800 text-white dark:bg-white dark:text-zinc-900"
                  : "bg-black/5 dark:bg-white/10 opacity-70 hover:opacity-100"
              }`}
            >
              {cat.label}
            </button>
          ))}
        </div>
      </div>

      {/* Liste */}
      <div className="flex-1 overflow-y-auto scrollbar-hide px-3 pb-3 space-y-2">
        {loading ? (
          <Spinner />
        ) : listings.length === 0 ? (
          <div className="text-center text-xs opacity-50 pt-14 px-6">
            Keine Anzeigen gefunden.
            <br />
            Sei der Erste und verkaufe etwas!
          </div>
        ) : (
          listings.map((listing) => (
            <ListingCard
              key={listing.id}
              listing={listing}
              loadedAt={loadedAt}
              onClick={() => setPage({ page: "detail", id: listing.id })}
            />
          ))
        )}
      </div>
    </div>
  );
};

export default Feed;
