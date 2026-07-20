import { FC, useEffect, useState } from "react";
import { FaComment, FaFire, FaHeart, FaUser } from "react-icons/fa";
import AppTemplate from "../../components/AppTemplate";
import { post } from "../../lib/post";
import Likes from "./Likes";
import Matches from "./Matches";
import Profile from "./Profile";
import Swipe from "./Swipe";
import { Wordmark } from "./components";

interface IMain {
  tab?: string;
}

const Main: FC<IMain> = ({ tab }) => {
  const [activeTab, setActiveTab] = useState(tab || "swipe");
  const [badge, setBadge] = useState<any>({ messages: 0, likes: 0 });

  const refreshBadge = () => {
    post("lovely:getBadge")
      .then((data: any) => {
        if (data) setBadge(data);
      })
      .catch(() => {});
  };

  useEffect(() => {
    refreshBadge();

    const listener = (e: any) => {
      if (e.data.type === "lovelyBadge" && e.data.badge) {
        setBadge(e.data.badge);
      } else if (e.data.type === "lovelyRefresh") {
        refreshBadge();
      }
    };

    window.addEventListener("message", listener);
    return () => {
      window.removeEventListener("message", listener);
    };
  }, []);

  return (
    <AppTemplate className="flex flex-col pt-10">
      <header className="flex justify-between items-center px-4 pb-1">
        <div className="flex items-center gap-2">
          <div className="w-7 h-7 rounded-lg bg-gradient-to-tr from-rose-600 via-pink-500 to-orange-400 flex items-center justify-center">
            <FaHeart className="text-white text-sm" />
          </div>
          <Wordmark className="text-2xl -mt-1" />
        </div>
      </header>

      <div className="relative flex-1 overflow-hidden">
        {activeTab === "swipe" && <Swipe />}
        {activeTab === "likes" && <Likes onSeen={refreshBadge} />}
        {activeTab === "matches" && <Matches />}
        {activeTab === "profile" && <Profile />}
      </div>

      <footer className="flex h-[7.5rem] pt-3 select-none border-t border-black dark:border-white !border-opacity-10 justify-between bottom-0 left-0 w-full bg-gray-200 dark:bg-zinc-900">
        <NavItem
          active={activeTab === "swipe"}
          onClick={() => setActiveTab("swipe")}
        >
          <FaFire />
        </NavItem>
        <NavItem
          active={activeTab === "likes"}
          onClick={() => setActiveTab("likes")}
        >
          <div className="relative">
            <FaHeart />
            {badge.likes > 0 && <Badge count={badge.likes} />}
          </div>
        </NavItem>
        <NavItem
          active={activeTab === "matches"}
          onClick={() => setActiveTab("matches")}
        >
          <div className="relative">
            <FaComment />
            {badge.messages > 0 && <Badge count={badge.messages} />}
          </div>
        </NavItem>
        <NavItem
          active={activeTab === "profile"}
          onClick={() => setActiveTab("profile")}
        >
          <FaUser />
        </NavItem>
      </footer>
    </AppTemplate>
  );
};

const Badge: FC<{ count: number }> = ({ count }) => (
  <div className="flex px-1.5 select-none items-center justify-center text-white text-[0.6rem] rounded-full bg-rose-500 absolute -top-2 -right-2.5">
    {count}
  </div>
);

interface INavItem {
  active: boolean;
  onClick: () => void;
}

const NavItem: FC<INavItem> = ({ active, onClick, children }) => (
  <div
    onClick={onClick}
    className={`flex flex-col items-center w-full cursor-pointer text-2xl transition-opacity ${
      active ? "opacity-100 text-rose-500" : "opacity-50 hover:opacity-80"
    }`}
  >
    {children}
  </div>
);

export default Main;
