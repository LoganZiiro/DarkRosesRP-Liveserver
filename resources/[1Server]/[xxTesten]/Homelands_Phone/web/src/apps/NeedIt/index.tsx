import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useRef,
  useState,
} from "react";
import { FiCreditCard, FiMessageCircle, FiPlus, FiSearch, FiUser } from "react-icons/fi";
import AppTemplate from "../../components/AppTemplate";
import { useNuiEvent } from "../../lib/hooks/useNuiEvent";
import { post } from "../../lib/post";
import Chat from "./Chat";
import Create from "./Create";
import Detail from "./Detail";
import Feed from "./Feed";
import Messages from "./Messages";
import My from "./My";
import Wallet from "./Wallet";
import { Toast } from "./components";
import { DEFAULT_CONFIG, NeedItConfig } from "./lib";

export type Page =
  | { page: "feed" }
  | { page: "detail"; id: number }
  | { page: "create" }
  | { page: "messages" }
  | { page: "chat"; id: number }
  | { page: "my" }
  | { page: "wallet" };

interface INeedItContext {
  setPage: (page: Page) => void;
  config: NeedItConfig;
  refreshTick: number;
  showToast: (text: string, error?: boolean) => void;
}

const NeedItContext = createContext<INeedItContext>({} as INeedItContext);
export const useNeedIt = () => useContext(NeedItContext);

const NeedIt = () => {
  const [page, setPage] = useState<Page>({ page: "feed" });
  const [config, setConfig] = useState<NeedItConfig>(DEFAULT_CONFIG);
  const [refreshTick, setRefreshTick] = useState(0);
  const [unread, setUnread] = useState(0);
  const [toast, setToast] = useState<{ text: string; error?: boolean } | null>(null);
  const toastTimer = useRef<any>(null);

  useEffect(() => {
    post("needit:getConfig")
      .then((data: any) => {
        if (data && Array.isArray(data.categories)) setConfig(data);
      })
      .catch(() => {});
  }, []);

  const loadUnread = () => {
    post("needit:getConversations")
      .then((data: any) => {
        if (Array.isArray(data)) {
          setUnread(data.reduce((sum: number, c: any) => sum + (c.unread || 0), 0));
        }
      })
      .catch(() => {});
  };

  useEffect(loadUnread, [refreshTick, page]);

  // Server-Push (neues Gebot, Verkauf, Nachricht, ...) -> Seiten neu laden
  useNuiEvent("needit:refresh", useCallback(() => {
    setRefreshTick((tick) => tick + 1);
  }, []));

  const showToast = (text: string, error?: boolean) => {
    setToast({ text, error });
    if (toastTimer.current) clearTimeout(toastTimer.current);
    toastTimer.current = setTimeout(() => setToast(null), 3000);
  };

  const tabs = [
    { id: "feed", icon: <FiSearch />, label: "Entdecken" },
    { id: "messages", icon: <FiMessageCircle />, label: "Nachrichten" },
    { id: "create", icon: <FiPlus />, label: "" },
    { id: "my", icon: <FiUser />, label: "Meins" },
    { id: "wallet", icon: <FiCreditCard />, label: "Guthaben" },
  ];

  return (
    <NeedItContext.Provider value={{ setPage, config, refreshTick, showToast }}>
      <AppTemplate className="flex flex-col overflow-hidden !bg-gray-100 dark:!bg-zinc-900">
        {/* Seiteninhalt */}
        <div className="flex-1 min-h-0 relative">
          {page.page === "feed" && <Feed />}
          {page.page === "detail" && <Detail id={page.id} />}
          {page.page === "create" && <Create />}
          {page.page === "messages" && <Messages />}
          {page.page === "chat" && <Chat id={page.id} />}
          {page.page === "my" && <My />}
          {page.page === "wallet" && <Wallet />}
        </div>

        <Toast toast={toast} />

        {/* Untere Navigation (im Chat ausgeblendet, dort ist das Eingabefeld) */}
        {page.page !== "chat" && (
          <nav className="shrink-0 flex items-center justify-around px-1 pb-5 pt-1.5 border-t border-black/10 dark:border-white/10 bg-white/70 dark:bg-zinc-900/80 backdrop-blur">
            {tabs.map((tab) => {
              const active = page.page === tab.id;

              if (tab.id === "create") {
                return (
                  <button
                    key={tab.id}
                    onClick={() => setPage({ page: "create" })}
                    className="w-11 h-11 -mt-4 rounded-full bg-emerald-500 hover:bg-emerald-400 text-white text-xl flex items-center justify-center shadow-lg shadow-emerald-500/30 transition-colors"
                  >
                    {tab.icon}
                  </button>
                );
              }

              return (
                <button
                  key={tab.id}
                  onClick={() => setPage({ page: tab.id } as Page)}
                  className={`relative flex flex-col items-center gap-0.5 px-2 py-1 text-lg transition-colors ${
                    active
                      ? "text-emerald-600 dark:text-emerald-400"
                      : "opacity-50 hover:opacity-80"
                  }`}
                >
                  {tab.icon}
                  <span className="text-[0.5rem] font-semibold">{tab.label}</span>

                  {tab.id === "messages" && unread > 0 && (
                    <span className="absolute -top-0.5 right-0 min-w-[14px] h-[14px] px-0.5 rounded-full bg-red-500 text-white text-[0.5rem] font-bold flex items-center justify-center">
                      {unread > 9 ? "9+" : unread}
                    </span>
                  )}
                </button>
              );
            })}
          </nav>
        )}
      </AppTemplate>
    </NeedItContext.Provider>
  );
};

export default NeedIt;
