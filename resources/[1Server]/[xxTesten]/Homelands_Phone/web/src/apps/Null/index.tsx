import { createContext, useContext, useEffect, useState } from "react";
import AppTemplate from "../../components/AppTemplate";
import FlightModeActive from "../../components/FlightModeActive";
import { Pages } from "../../components/Pages";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";
import Chat from "./Chat";
import Groups from "./Groups";

const NullContext = createContext<any>(null);

export const useNull = () => useContext(NullContext);

// Null - versteckter, anonymer Gruppenchat.
// Nicht auf dem Homescreen zu finden, nur ueber die #06#-Seite erreichbar.
const NullApp = () => {
  const { flightMode } = useCore();
  const [page, setPage] = useState<any>({ page: "loading" });
  const [identity, setIdentity] = useState<any>(null);

  useEffect(() => {
    post("nullchat:getIdentity")
      .then((res: any) => {
        setIdentity(res);
        setPage({ page: "main" });
      })
      .catch(() => setPage({ page: "main" }));
  }, []);

  if (flightMode) return <FlightModeActive />;

  const pages = [
    { name: "loading", Element: () => <div /> },
    { name: "main", Element: () => <Groups /> },
    { name: "chat", Element: () => <Chat group={page.group} /> },
  ];

  return (
    <AppTemplate className="!bg-[#050807] !text-white">
      <NullContext.Provider value={{ identity, setIdentity, page, setPage }}>
        <Pages page={page} setPage={setPage} pages={pages} />
      </NullContext.Provider>
    </AppTemplate>
  );
};

export default NullApp;
