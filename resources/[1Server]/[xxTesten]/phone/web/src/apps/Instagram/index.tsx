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
import PostDetail from "./PostDetail";
import { ProfilePage } from "./Profile";
import SettingsPage from "./Settings";
import StoryViewer from "./StoryViewer";
import { IGStoryGroup } from "./lib";

const InstagramContext = createContext<any>(null);

export const useInstagram = () => useContext(InstagramContext);

const Instagram = () => {
  const location: any = useLocation();
  const { flightMode } = useCore();
  const [page, setPage] = useState<any>({ page: "loading" });
  const [account, setAccount] = useState<any>(null);
  const [storyState, setStoryState] = useState<any>(null);

  useEffect(() => {
    post("instagram:getAccount").then((acc: any) => {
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
    });
  }, []);

  if (flightMode) return <FlightModeActive />;

  const logout = async () => {
    await post("instagram:logout");
    setAccount(null);
    setPage({ page: "auth" });
  };

  const openStories = (groups: IGStoryGroup[], index: number) => {
    setStoryState({ groups, index });
  };

  const pages = [
    { name: "auth", Element: () => <Auth /> },
    { name: "loading", Element: () => <AppTemplate /> },
    { name: "main", Element: () => <Main tab={page.tab} /> },
    {
      name: "new",
      Element: () => (
        <NewPost
          initialMode={page.mode}
          initialImages={page.images}
          initialCaption={page.caption}
        />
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
    {
      name: "postDetail",
      Element: () => <PostDetail post={page.post} back={page.back} />,
    },
    { name: "settings", Element: () => <SettingsPage /> },
  ];

  return (
    <AppTemplate>
      <InstagramContext.Provider
        value={{ account, setAccount, page, setPage, logout, openStories }}
      >
        <Pages page={page} setPage={setPage} pages={pages} />

        {storyState && (
          <StoryViewer
            groups={storyState.groups}
            startIndex={storyState.index}
            close={() => setStoryState(null)}
          />
        )}
      </InstagramContext.Provider>
    </AppTemplate>
  );
};

export default Instagram;
