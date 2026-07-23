import { FC, useEffect, useState } from "react";
import { FaArrowLeft, FaCheckCircle, FaSimCard } from "react-icons/fa";
import AppTemplate, { AppHeader } from "../../components/AppTemplate";
import { IPageElement } from "../../components/Pages";
import { useNuiEvent } from "../../lib/hooks/useNuiEvent";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";

// Einstellungen -> SIM-Karten: alle SIMs des Handys ansehen + aktivieren
const SimCards: FC<IPageElement> = ({ setPage }) => {
  const { locales } = useCore();
  const [data, setData] = useState<any>(null);
  const [switching, setSwitching] = useState(false);

  const loadSims = () => {
    post("sim:getSims").then((res: any) => setData(res));
  };

  useEffect(() => {
    loadSims();
  }, []);

  // Server meldet neue/gewechselte SIMs (Item benutzt, Aufladung, ...)
  useNuiEvent("simsUpdated", loadSims);

  const sims: any[] = Array.isArray(data?.sims) ? data.sims : [];

  const activate = (simId: number, isActive: boolean) => {
    if (switching || isActive) return;
    setSwitching(true);

    post("sim:activate", { simId })
      .then((res: any) => {
        if (res?.success && Array.isArray(res?.sims)) {
          setData((d: any) => ({ ...d, sims: res.sims, activeSimId: simId }));
        } else {
          loadSims();
        }
      })
      .finally(() => setSwitching(false));
  };

  const formatCurrency = (amount: number) => {
    return new Intl.NumberFormat("de-DE", {
      style: "currency",
      currency: "USD",
    }).format(amount);
  };

  return (
    <AppTemplate className="pt-10 px-5 absolute w-full">
      <AppHeader className="flex gap-2">
        <button onClick={() => setPage("main")} className="back-btn">
          <FaArrowLeft />
        </button>
        <p>{locales?.simCards || "SIM-Karten"}</p>
      </AppHeader>

      <div className="mt-6 space-y-3 overflow-y-auto">
        {sims.length === 0 && (
          <div className="bg-yellow-500 !bg-opacity-10 rounded-lg p-4">
            <div className="flex gap-3">
              <FaSimCard className="text-yellow-600 flex-shrink-0 mt-1" />
              <p className="text-sm">
                {locales?.simNoSimsHint ||
                  "Keine SIM-Karte im Handy. Kaufe eine Prepaid-SIM im Laden und benutze sie."}
              </p>
            </div>
          </div>
        )}

        {sims.map((sim: any, index: number) => (
          <div
            key={sim.id}
            className={`bg-black dark:bg-white !bg-opacity-5 rounded-lg p-4 ${
              sim.active ? "ring-1 ring-green-500" : ""
            }`}
          >
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-3">
                <div
                  className={`p-2 rounded-md ${
                    sim.active ? "bg-green-500" : "bg-gray-500"
                  }`}
                >
                  <FaSimCard className="text-white" />
                </div>
                <div>
                  <p className="font-medium">SIM {index + 1}</p>
                  <p className="text-sm opacity-60">{sim.number}</p>
                  <p className="text-sm opacity-60">
                    {locales?.balance || "Guthaben"}:{" "}
                    {formatCurrency(sim.balance || 0)}
                  </p>
                </div>
              </div>

              {sim.active ? (
                <div className="flex items-center gap-1 text-green-500 text-sm font-medium">
                  <FaCheckCircle />
                  {locales?.simActive || "Aktiv"}
                </div>
              ) : (
                <button
                  onClick={() => activate(sim.id, sim.active)}
                  disabled={switching}
                  className="bg-blue-500 hover:bg-blue-600 disabled:opacity-50 text-white text-sm font-medium px-3 py-1.5 rounded-md"
                >
                  {locales?.simActivate || "Aktivieren"}
                </button>
              )}
            </div>
          </div>
        ))}

        {sims.length > 0 && (
          <p className="text-xs opacity-50 text-center pb-4">
            {sims.length} / {data?.maxSims || 5}
          </p>
        )}
      </div>
    </AppTemplate>
  );
};

export default SimCards;
