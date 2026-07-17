import { useState } from "react";
import { FaSimCard, FaTimes } from "react-icons/fa";
import { useNuiEvent } from "../lib/hooks/useNuiEvent";
import { post } from "../lib/post";
import { useCore } from "../providers/CoreProvider";

// Aufladekarte benutzt: Overlay zum Auswaehlen der SIM, die Guthaben bekommt
const SimTopup = () => {
  const { locales, device } = useCore();
  const [topup, setTopup] = useState<any>(null); // { label, credit }
  const [sims, setSims] = useState<any[]>([]);
  const [busy, setBusy] = useState(false);

  useNuiEvent("openSimTopup", (data: any) => {
    setTopup(data);
    setBusy(false);
    post("sim:getSims").then((res: any) =>
      setSims(Array.isArray(res?.sims) ? res.sims : [])
    );
  });

  const formatCurrency = (amount: number) => {
    return new Intl.NumberFormat("en-US", {
      style: "currency",
      currency: "USD",
    }).format(amount);
  };

  const choose = (simId: number) => {
    if (busy) return;
    setBusy(true);
    post("sim:topup", { simId }).finally(() => {
      setTopup(null);
      setBusy(false);
    });
  };

  const cancel = () => {
    post("sim:cancelTopup");
    setTopup(null);
  };

  // SIM-Aufladung ist Handy-Sache — nicht im Tablet-Rahmen anzeigen
  if (!topup || device === "tablet") return null;

  return (
    <div className="absolute inset-0 z-[90] flex items-center justify-center bg-black !bg-opacity-60 p-5">
      <div className="w-full bg-white dark:bg-neutral-900 text-black dark:text-white rounded-xl p-4 shadow-xl">
        <div className="flex items-center justify-between mb-1">
          <h1 className="font-semibold">
            {locales?.simTopupTitle || "Guthaben aufladen"}
          </h1>
          <button onClick={cancel} className="opacity-60 hover:opacity-100">
            <FaTimes />
          </button>
        </div>

        <p className="text-sm opacity-60 mb-3">
          {topup?.label} (+{formatCurrency(topup?.credit || 0)})
          <br />
          {locales?.simTopupChoose ||
            "Wähle die SIM-Karte, die aufgeladen werden soll"}
        </p>

        <div className="space-y-2 max-h-64 overflow-y-auto">
          {sims.map((sim: any, index: number) => (
            <button
              key={sim.id}
              onClick={() => choose(sim.id)}
              disabled={busy}
              className="flex w-full items-center gap-3 bg-black dark:bg-white !bg-opacity-5 hover:!bg-opacity-10 disabled:opacity-50 rounded-md p-3 text-left"
            >
              <div
                className={`p-2 rounded-md ${
                  sim.active ? "bg-green-500" : "bg-gray-500"
                }`}
              >
                <FaSimCard className="text-white" />
              </div>
              <div>
                <p className="font-medium text-sm">
                  SIM {index + 1}
                  {sim.active && (
                    <span className="text-green-500">
                      {" "}
                      • {locales?.simActive || "Aktiv"}
                    </span>
                  )}
                </p>
                <p className="text-xs opacity-60">
                  {sim.number} — {locales?.balance || "Guthaben"}:{" "}
                  {formatCurrency(sim.balance || 0)}
                </p>
              </div>
            </button>
          ))}
        </div>

        <button
          onClick={cancel}
          className="w-full mt-3 py-2 rounded-md bg-black dark:bg-white !bg-opacity-5 hover:!bg-opacity-10 text-sm"
        >
          {locales?.simCancel || "Abbrechen"}
        </button>
      </div>
    </div>
  );
};

export default SimTopup;
