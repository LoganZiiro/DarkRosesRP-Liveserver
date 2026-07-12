import { FC, useEffect, useState } from "react";
import { FiClock, FiGrid } from "react-icons/fi";
import { Pages } from "../../components/Pages";
import AppTemplate from "../../components/AppTemplate";
import DialPage from "./Dial";
import HistoryPage from "./History";
import { post } from "../../lib/post";
import FlightModeActive from "../../components/FlightModeActive";
import { useCore } from "../../providers/CoreProvider";

const Phone = () => {
  const [page, setPage] = useState({ page: "main" });
  const { flightMode } = useCore();

  const pages = [
    { name: "main", Element: DialPage },
    { name: "history", Element: HistoryPage },
  ];

  if (flightMode) return <FlightModeActive />;

  return (
    <AppTemplate>
      <Pages page={page} pages={pages} setPage={setPage} />
      <Footer page={page.page} setPage={setPage} />
    </AppTemplate>
  );
};

interface IFooter {
  page: string;
  setPage: any;
}

const Footer: FC<IFooter> = ({ setPage, page }) => {
  const [calls, setCalls] = useState(0);
  const { locales } = useCore();

  useEffect(() => {
    post("getMissedCalls")
      .then((calls: any) => {
        setCalls(typeof calls === "number" ? calls : 0);
      })
      .catch(() => {});
  }, [page]);

  const tabs = [
    { id: "main", label: locales?.dial, Icon: FiGrid },
    { id: "history", label: locales?.recentCalls, Icon: FiClock, badge: calls },
  ];

  return (
    <div className="absolute bottom-0 left-0 w-full px-4 pb-5 pt-2 select-none">
      <div className="flex gap-1 rounded-2xl bg-black/5 dark:bg-white/5 backdrop-blur-md p-1">
        {tabs.map(({ id, label, Icon, badge }) => {
          const active = page === id;
          return (
            <button
              key={id}
              onClick={() => setPage({ page: id })}
              className={`relative flex-1 flex flex-col items-center gap-0.5 rounded-xl py-2 cursor-pointer transition-all ${
                active
                  ? "bg-white dark:bg-zinc-800 text-blue-500 shadow"
                  : "text-zinc-500 dark:text-zinc-400 hover:text-zinc-700 dark:hover:text-zinc-200"
              }`}
            >
              <div className="relative">
                <Icon size={17} />
                {!!badge && badge > 0 && (
                  <span className="absolute -right-2.5 -top-1.5 flex min-w-[1rem] h-4 px-1 items-center justify-center text-white text-[10px] font-bold rounded-full bg-red-500">
                    {badge}
                  </span>
                )}
              </div>
              <p className="text-[10px] font-medium">{label}</p>
            </button>
          );
        })}
      </div>
    </div>
  );
};

export default Phone;
