import { createContext, useContext, useEffect, useState } from "react";
import { useLocation } from "react-router-dom";
import AppTemplate from "../../components/AppTemplate";
import FlightModeActive from "../../components/FlightModeActive";
import { Pages } from "../../components/Pages";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";
import Auth from "./Auth";
import Comments from "./Comments";
import Main from "./Main";
import NewPost from "./NewPost";
import { ProfilePage } from "./Profile";
import SettingsPage from "./Settings";

const ThreadlyContext = createContext<any>(null);

export const useThreadly = () => useContext(ThreadlyContext);

const Threadly = () => {
  const location: any = useLocation();
  const { flightMode } = useCore();
  const [page, setPage] = useState<any>({ page: "loading" });
  const [account, setAccount] = useState<any>(null);

  useEffect(() => {
    post("threadly:getAccount")
      .then((acc: any) => {
        if (acc) {
          setAccount(acc);

          // Rueckkehr von der Kamera: Entwurf wiederherstellen
          if (location?.state?.images) {
            setPage({
              page: "new",
              images: location.state.images,
              ...(location.state.data || {}),
            });
            location.state = null;
          } else {
            setPage({ page: "main" });
          }
        } else {
          setPage({ page: "auth" });
        }
      })
      .catch(() => setPage({ page: "auth" }));
  }, []);

  if (flightMode) return <FlightModeActive />;

  const logout = async () => {
    await post("threadly:logout");
    setAccount(null);
    setPage({ page: "auth" });
  };

  const pages = [
    { name: "auth", Element: () => <Auth /> },
    { name: "loading", Element: () => <AppTemplate /> },
    { name: "main", Element: () => <Main tab={page.tab} /> },
    {
      name: "new",
      Element: () => (
        <NewPost initialImages={page.images} initialContent={page.content} />
      ),
    },
    {
      name: "comments",
      Element: () => <Comments post={page.post} back={page.back} />,
    },
    {
      name: "profile",
      Element: () => <ProfilePage username={page.username} back={page.back} />,
    },
    { name: "settings", Element: () => <SettingsPage /> },
  ];

  return (
    <AppTemplate>
      <ThreadlyContext.Provider
        value={{ account, setAccount, page, setPage, logout }}
      >
        <Pages page={page} setPage={setPage} pages={pages} />
      </ThreadlyContext.Provider>
    </AppTemplate>
  );
};

export default Threadly;
