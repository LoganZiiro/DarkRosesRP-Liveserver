import { CircularProgress } from "@mui/material";
import {
  createContext,
  FC,
  useContext,
  useEffect,
  useState,
} from "react";
import { Modal } from "../../components/AppTemplate";
import FlightModeActive from "../../components/FlightModeActive";
import { Pages } from "../../components/Pages";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";
import AppDetail from "./AppDetail";
import { formatCurrency, getPrice, IRatingSummary, IStoreApp } from "./lib";
import Store from "./Store";

interface IStoreContext {
  apps: IStoreApp[];
  installed: string[];
  purchased: string[];
  balance: number;
  balanceEnabled: boolean;
  ratings: Record<string, IRatingSummary>;
  loading: boolean;
  install: (app: IStoreApp) => void;
  uninstall: (appId: string) => void;
  isInstalling: (appId: string) => boolean;
  updateRatings: (ratings: Record<string, IRatingSummary>) => void;
}

const StoreContext = createContext<IStoreContext | null>(null);

export const useStore = () => useContext(StoreContext) as IStoreContext;

const AppStore = () => {
  const { flightMode, downloads, startDownload, locales } = useCore();
  const [page, setPage] = useState<any>({ page: "main" });

  const [apps, setApps] = useState<IStoreApp[]>([]);
  const [installed, setInstalled] = useState<string[]>([]);
  const [purchased, setPurchased] = useState<string[]>([]);
  const [balance, setBalance] = useState(0);
  const [balanceEnabled, setBalanceEnabled] = useState(false);
  const [ratings, setRatings] = useState<Record<string, IRatingSummary>>({});
  const [loading, setLoading] = useState(true);

  const [buyTarget, setBuyTarget] = useState<IStoreApp | null>(null);

  useEffect(() => {
    post("getApps").then((data: any) => {
      setApps(Array.isArray(data?.apps) ? data.apps : []);
      setInstalled(Array.isArray(data?.installed) ? data.installed : []);
      setPurchased(Array.isArray(data?.purchased) ? data.purchased : []);
      setBalance(typeof data?.balance === "number" ? data.balance : 0);
      setBalanceEnabled(data?.balanceEnabled === true);
      setRatings(data?.ratings && !Array.isArray(data.ratings) ? data.ratings : {});
      setLoading(false);
    });

    const onDownloadFinished = (e: any) => {
      const app = e.detail.app;
      if (app) {
        setInstalled((ids) => (ids.includes(app) ? ids : [...ids, app]));
      }
    };

    window.addEventListener("downloadFinished", onDownloadFinished);
    return () => {
      window.removeEventListener("downloadFinished", onDownloadFinished);
    };
  }, []);

  const install = (app: IStoreApp) => {
    const price = getPrice(app);
    if (balanceEnabled && price > 0 && !purchased.includes(app.id)) {
      setBuyTarget(app);
      return;
    }
    startDownload({ app: app.id });
  };

  const uninstall = (appId: string) => {
    setInstalled((ids) => ids.filter((id) => id !== appId));
    post("uninstallApp", { app: appId });
  };

  const isInstalling = (appId: string) =>
    downloads.filter((d: any) => d.app === appId).length > 0;

  const updateRatings = (newRatings: Record<string, IRatingSummary>) => {
    setRatings(newRatings && !Array.isArray(newRatings) ? newRatings : {});
  };

  if (flightMode) return <FlightModeActive />;

  const pages = [
    { name: "main", Element: Store },
    { name: "detail", Element: AppDetail },
  ];

  return (
    <StoreContext.Provider
      value={{
        apps,
        installed,
        purchased,
        balance,
        balanceEnabled,
        ratings,
        loading,
        install,
        uninstall,
        isInstalling,
        updateRatings,
      }}
    >
      <Pages page={page} pages={pages} setPage={setPage} />

      <BuyModal
        app={buyTarget}
        close={() => setBuyTarget(null)}
        balance={balance}
        onPurchased={(app: IStoreApp, newBalance: number) => {
          setBalance(newBalance);
          setPurchased((p) => (p.includes(app.id) ? p : [...p, app.id]));
          startDownload({ app: app.id });
          setBuyTarget(null);
        }}
        locales={locales}
      />
    </StoreContext.Provider>
  );
};

// Kauf-Dialog: App vom Handy-Guthaben kaufen
const BuyModal: FC<{
  app: IStoreApp | null;
  close: () => void;
  balance: number;
  onPurchased: (app: IStoreApp, newBalance: number) => void;
  locales: any;
}> = ({ app, close, balance, onPurchased, locales }) => {
  const [buying, setBuying] = useState(false);
  const [error, setError] = useState<string | null>(null);
  // letzte App merken, damit die Schliessen-Animation nicht leer rendert
  const [current, setCurrent] = useState<IStoreApp | null>(null);

  useEffect(() => {
    if (app) {
      setCurrent(app);
      setError(null);
      setBuying(false);
    }
  }, [app]);

  const shown = app || current;
  if (!shown) return null;

  const price = getPrice(shown);
  const remaining = balance - price;
  const insufficient = remaining < 0;

  const confirm = () => {
    if (buying || insufficient) return;
    setBuying(true);
    post("buyApp", { app: shown.id })
      .then((res: any) => {
        if (res?.success) {
          onPurchased(
            shown,
            typeof res.balance === "number" ? res.balance : balance - price
          );
        } else {
          setError(
            res?.reason === "insufficient"
              ? locales?.storeInsufficient || "Nicht genug Guthaben"
              : locales?.storePurchaseFailed || "Kauf fehlgeschlagen"
          );
          setBuying(false);
        }
      })
      .catch(() => {
        setError(locales?.storePurchaseFailed || "Kauf fehlgeschlagen");
        setBuying(false);
      });
  };

  return (
    <Modal isOpen={!!app} close={close}>
      <p className="font-medium select-none">
        {locales?.storeBuyTitle || "App kaufen"}
      </p>

      <div className="flex items-center gap-3 mt-3">
        <img
          src={`./apps/${shown.id}.svg`}
          className="w-12 h-12 rounded-xl shadow"
        />
        <div className="min-w-0">
          <p className="font-semibold truncate">{shown.name}</p>
          {shown.publisher && (
            <p className="text-xs opacity-60 truncate">{shown.publisher}</p>
          )}
        </div>
      </div>

      <div className="mt-3 space-y-1.5 text-sm">
        <div className="flex justify-between">
          <span className="opacity-60">{locales?.storePrice || "Preis"}</span>
          <span className="font-semibold">{formatCurrency(price)}</span>
        </div>
        <div className="flex justify-between">
          <span className="opacity-60">
            {locales?.storeYourBalance || "Dein Guthaben"}
          </span>
          <span>{formatCurrency(balance)}</span>
        </div>
        <hr className="border-black/10 dark:border-white/10" />
        <div className="flex justify-between">
          <span className="opacity-60">
            {locales?.storeAfterPurchase || "Nach dem Kauf"}
          </span>
          <span className={insufficient ? "text-red-500 font-semibold" : ""}>
            {formatCurrency(remaining)}
          </span>
        </div>
      </div>

      {(error || insufficient) && (
        <p className="text-red-500 text-xs mt-2">
          {error || locales?.storeInsufficient || "Nicht genug Guthaben"}
        </p>
      )}

      <button
        onClick={confirm}
        disabled={buying || insufficient}
        className="w-full mt-3 py-2 rounded-md bg-blue-500 hover:bg-blue-600 text-white font-medium text-sm transition-colors outline-none disabled:opacity-40 disabled:cursor-not-allowed select-none flex items-center justify-center gap-2"
      >
        {buying ? (
          <CircularProgress size="10pt" style={{ color: "white" }} />
        ) : (
          locales?.storeBuyConfirm || "Kauf bestätigen"
        )}
      </button>
    </Modal>
  );
};

export default AppStore;
