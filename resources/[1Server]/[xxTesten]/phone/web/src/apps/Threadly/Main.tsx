import { FC, useEffect, useState } from "react";
import { FaAt, FaFeatherAlt, FaHome, FaSearch } from "react-icons/fa";
import AppTemplate from "../../components/AppTemplate";
import Avatar from "../../components/Avatar";
import { post } from "../../lib/post";
import Feed from "./Feed";
import { ProfileView } from "./Profile";
import Search from "./Search";
import { Wordmark } from "./Auth";
import { useThreadly } from "./index";

interface IMain {
  tab?: string;
}

const Main: FC<IMain> = ({ tab }) => {
  const { account, setPage } = useThreadly();
  const [activeTab, setActiveTab] = useState(tab || "home");
  const [badge, setBadge] = useState(0);

  useEffect(() => {
    post("threadly:getUnread")
      .then((count: any) => setBadge(typeof count === "number" ? count : 0))
      .catch(() => {});

    const listener = (e: any) => {
      if (e.data.type === "threadlyBadge") {
        setBadge(e.data.notifications || 0);
      }
    };

    window.addEventListener("message", listener);
    return () => {
      window.removeEventListener("message", listener);
    };
  }, []);

  // Beim Oeffnen des Mentions-Tabs als gelesen markieren
  useEffect(() => {
    if (activeTab === "mentions") {
      post("threadly:markRead").catch(() => {});
      setBadge(0);
    }
  }, [activeTab]);

  return (
    <AppTemplate className="flex flex-col pt-10">
      <header className="flex justify-between items-center px-4 pb-2">
        <div className="flex items-center gap-2">
          <div className="w-7 h-7 rounded-lg bg-gradient-to-tr from-violet-700 via-violet-500 to-fuchsia-500 flex items-center justify-center">
            <FaAt className="text-white text-sm" />
          </div>
          <Wordmark className="text-xl" />
        </div>
      </header>

      <div className="relative flex-1 overflow-hidden">
        {activeTab === "home" && <Feed />}
        {activeTab === "search" && <Search />}
        {activeTab === "mentions" && <Feed mentionsOnly />}
        {activeTab === "profile" && (
          <ProfileView username={account?.username} isTab />
        )}

        {/* Neuer Post Button */}
        {activeTab !== "profile" && (
          <button
            onClick={() => setPage({ page: "new" })}
            className="absolute bottom-4 right-4 w-12 h-12 rounded-full bg-violet-600 hover:bg-violet-500 text-white flex items-center justify-center shadow-lg transition-colors"
          >
            <FaFeatherAlt />
          </button>
        )}
      </div>

      <footer className="flex h-[7.5rem] pt-3 select-none border-t border-black dark:border-white !border-opacity-10 justify-between bottom-0 left-0 w-full bg-gray-200 dark:bg-zinc-900">
        <NavItem
          active={activeTab === "home"}
          onClick={() => setActiveTab("home")}
        >
          <FaHome />
        </NavItem>
        <NavItem
          active={activeTab === "search"}
          onClick={() => setActiveTab("search")}
        >
          <FaSearch />
        </NavItem>
        <NavItem
          active={activeTab === "mentions"}
          onClick={() => setActiveTab("mentions")}
        >
          <div className="relative">
            <FaAt />
            {badge > 0 && (
              <div className="flex px-1.5 select-none items-center justify-center text-white text-[0.6rem] rounded-full bg-red-500 absolute -top-2 -right-2.5">
                {badge}
              </div>
            )}
          </div>
        </NavItem>
        <NavItem
          active={activeTab === "profile"}
          onClick={() => setActiveTab("profile")}
        >
          <div
            className={`rounded-full ${
              activeTab === "profile" ? "ring-2 ring-violet-500" : ""
            }`}
          >
            <Avatar
              className="!w-6 !h-6 !text-[0.6rem]"
              name={account?.username}
              avatar={account?.avatar}
            />
          </div>
        </NavItem>
      </footer>
    </AppTemplate>
  );
};

interface INavItem {
  active: boolean;
  onClick: () => void;
}

const NavItem: FC<INavItem> = ({ active, onClick, children }) => (
  <div
    onClick={onClick}
    className={`flex flex-col items-center w-full cursor-pointer text-2xl transition-opacity ${
      active ? "opacity-100 text-violet-500" : "opacity-50 hover:opacity-80"
    }`}
  >
    {children}
  </div>
);

export default Main;
