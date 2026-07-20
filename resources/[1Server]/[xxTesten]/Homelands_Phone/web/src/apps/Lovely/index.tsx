import { createContext, useContext, useEffect, useState } from "react";
import { useLocation } from "react-router-dom";
import AppTemplate from "../../components/AppTemplate";
import FlightModeActive from "../../components/FlightModeActive";
import { Pages } from "../../components/Pages";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";
import Chat from "./Chat";
import EditProfile from "./EditProfile";
import Main from "./Main";
import Onboarding from "./Onboarding";
import ProfileView from "./ProfileView";
import { LProfile } from "./lib";

const LovelyContext = createContext<any>(null);

export const useLovely = () => useContext(LovelyContext);

const Lovely = () => {
  const location: any = useLocation();
  const { flightMode } = useCore();
  const [page, setPage] = useState<any>({ page: "loading" });
  const [profile, setProfile] = useState<LProfile | null>(null);

  useEffect(() => {
    post("lovely:getProfile")
      .then((result: any) => {
        const cameraState = location?.state;

        if (result && result.id) {
          setProfile(result);

          // Rueckkehr von der Kamera: Entwurf wiederherstellen
          if (cameraState?.images) {
            setPage({
              page: cameraState.data?.page || "edit",
              images: cameraState.images,
              draft: cameraState.data?.draft,
            });
            location.state = null;
          } else {
            setPage({ page: "main" });
          }
        } else {
          // Noch kein Profil -> Onboarding (ggf. mit Kamera-Bildern)
          if (cameraState?.images) {
            setPage({
              page: "onboarding",
              images: cameraState.images,
              draft: cameraState.data?.draft,
            });
            location.state = null;
          } else {
            setPage({ page: "onboarding" });
          }
        }
      })
      .catch(() => setPage({ page: "onboarding" }));
  }, []);

  if (flightMode) return <FlightModeActive />;

  const pages = [
    { name: "loading", Element: () => <AppTemplate /> },
    {
      name: "onboarding",
      Element: () => (
        <Onboarding initialImages={page.images} initialDraft={page.draft} />
      ),
    },
    { name: "main", Element: () => <Main tab={page.tab} /> },
    {
      name: "edit",
      Element: () => (
        <EditProfile initialImages={page.images} initialDraft={page.draft} />
      ),
    },
    {
      name: "chat",
      Element: () => <Chat matchId={page.matchId} profile={page.profile} />,
    },
    {
      name: "view",
      Element: () => <ProfileView profile={page.profile} back={page.back} />,
    },
  ];

  return (
    <AppTemplate>
      <LovelyContext.Provider value={{ profile, setProfile, page, setPage }}>
        <Pages page={page} setPage={setPage} pages={pages} />
      </LovelyContext.Provider>
    </AppTemplate>
  );
};

export default Lovely;
