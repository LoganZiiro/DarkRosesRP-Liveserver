import { useEffect, useState } from "react";
import { FiPackage, FiShoppingBag } from "react-icons/fi";
import { post } from "../../lib/post";
import { ListingCard, Spinner } from "./components";
import { Listing, asArray, money } from "./lib";
import { useNeedIt } from "./index";

interface MyData {
  listings: Listing[];
  purchases: Listing[];
  balance: number;
}

const My = () => {
  const { setPage, refreshTick } = useNeedIt();

  const [data, setData] = useState<MyData | null>(null);
  const [loading, setLoading] = useState(true);
  const [loadedAt, setLoadedAt] = useState(Date.now());
  const [tab, setTab] = useState<"listings" | "purchases">("listings");

  const load = (silent?: boolean) => {
    if (!silent) setLoading(true);
    post("needit:getMy")
      .then((result: any) => {
        if (result) {
          setData({
            listings: asArray<Listing>(result.listings),
            purchases: asArray<Listing>(result.purchases),
            balance: result.balance || 0,
          });
          setLoadedAt(Date.now());
        }
      })
      .catch(() => {})
      .finally(() => setLoading(false));
  };

  useEffect(() => load(), []);
  useEffect(() => load(true), [refreshTick]);

  const entries = tab === "listings" ? data?.listings : data?.purchases;

  return (
    <div className="absolute inset-0 flex flex-col">
      <div className="shrink-0 px-3 pt-8 pb-2">
        <div className="flex items-center justify-between">
          <h1 className="text-lg font-extrabold">Meins</h1>
          <button
            onClick={() => setPage({ page: "wallet" })}
            className="text-xs font-bold text-emerald-600 dark:text-emerald-400"
          >
            {money(data?.balance)} Guthaben
          </button>
        </div>

        <div className="flex gap-1.5 mt-2">
          <button
            onClick={() => setTab("listings")}
            className={`flex-1 rounded-lg py-1.5 text-xs font-semibold flex items-center justify-center gap-1.5 transition-colors ${
              tab === "listings"
                ? "bg-emerald-500 text-white"
                : "bg-black/5 dark:bg-white/10 opacity-70"
            }`}
          >
            <FiPackage /> Meine Anzeigen
          </button>
          <button
            onClick={() => setTab("purchases")}
            className={`flex-1 rounded-lg py-1.5 text-xs font-semibold flex items-center justify-center gap-1.5 transition-colors ${
              tab === "purchases"
                ? "bg-emerald-500 text-white"
                : "bg-black/5 dark:bg-white/10 opacity-70"
            }`}
          >
            <FiShoppingBag /> Gekauft
          </button>
        </div>
      </div>

      <div className="flex-1 overflow-y-auto scrollbar-hide px-3 pb-3 space-y-2">
        {loading ? (
          <Spinner />
        ) : !entries || entries.length === 0 ? (
          <div className="text-center text-xs opacity-50 pt-14 px-6">
            {tab === "listings" ? (
              <>
                Du hast noch keine Anzeigen.
                <br />
                Tippe unten auf das Plus, um etwas zu verkaufen!
              </>
            ) : (
              <>Du hast noch nichts gekauft.</>
            )}
          </div>
        ) : (
          entries.map((listing) => (
            <div key={listing.id}>
              <ListingCard
                listing={listing}
                loadedAt={loadedAt}
                showStatus
                onClick={() => setPage({ page: "detail", id: listing.id })}
              />
              {/* Abhol-Hinweis */}
              {listing.escrowState === "held" &&
                ((tab === "purchases" && listing.status === "sold") ||
                  (tab === "listings" &&
                    (listing.status === "cancelled" || listing.status === "expired"))) && (
                  <p className="text-[0.6rem] text-emerald-600 dark:text-emerald-400 font-semibold px-2 pt-0.5">
                    → Am Handelspunkt {tab === "purchases" ? "abholen" : "zurückholen"}
                  </p>
                )}
            </div>
          ))
        )}
      </div>
    </div>
  );
};

export default My;
