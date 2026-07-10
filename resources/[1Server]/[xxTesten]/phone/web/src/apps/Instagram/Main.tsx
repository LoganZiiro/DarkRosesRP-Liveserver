import { FC, useEffect, useState } from "react";
import {
  FaHome,
  FaRegPlusSquare,
  FaSearch,
} from "react-icons/fa";
import AppTemplate from "../../components/AppTemplate";
import Avatar from "../../components/Avatar";
import { post } from "../../lib/post";
import Feed from "./Feed";
import { ProfileView } from "./Profile";
import Search from "./Search";
import { useInstagram } from "./index";

interface IMain {
  tab?: string;
}

const Main: FC<IMain> = ({ tab }) => {
  const { account, setPage } = useInstagram();
  const [activeTab, setActiveTab] = useState(tab || "home");

  useEffect(() => {
    post("instagram:markRead");
  }, []);

  return (
    <AppTemplate className="flex flex-col pt-10">
      {activeTab === "home" && (
        <header className="flex justify-between items-center px-4 pb-2">
          <p className="font-['Pacifico'] text-2xl select-none">Instagram</p>
          <button
            onClick={() => setPage({ page: "new", mode: "post" })}
            className="text-2xl opacity-90 hover:opacity-100 transition-opacity"
          >
            <FaRegPlusSquare />
          </button>
        </header>
      )}

      <div className="relative flex-1 overflow-hidden">
        {activeTab === "home" && <Feed />}
        {activeTab === "search" && <Search />}
        {activeTab === "profile" && (
          <ProfileView username={account?.username} isTab />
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
          active={false}
          onClick={() => setPage({ page: "new", mode: "post" })}
        >
          <FaRegPlusSquare />
        </NavItem>
        <NavItem
          active={activeTab === "profile"}
          onClick={() => setActiveTab("profile")}
        >
          <div
            className={`rounded-full ${
              activeTab === "profile"
                ? "ring-2 ring-zinc-900 dark:ring-white"
                : ""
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
      active ? "opacity-100" : "opacity-50 hover:opacity-80"
    }`}
  >
    {children}
  </div>
);

export default Main;
