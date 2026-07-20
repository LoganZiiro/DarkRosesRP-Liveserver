import { FC, useEffect, useRef, useState } from "react";
import { FaArrowLeft, FaCheck } from "react-icons/fa";
import { FiShare2, FiSmartphone } from "react-icons/fi";
import AppTemplate, { AppHeader } from "../../components/AppTemplate";
import { IPageElement } from "../../components/Pages";
import { useCore } from "../../providers/CoreProvider";
import { apiGetNearby, apiShareSend, INearbyDevice } from "./lib";

// Kontakt teilen (AirDrop-Stil): Handys in der Naehe suchen und die eigene
// Nummer + Handy-Namen an ein ausgewaehltes Geraet senden.
const SharePage: FC<IPageElement> = ({ setPage }) => {
  const { locales } = useCore();
  const [devices, setDevices] = useState<INearbyDevice[]>([]);
  const [deviceName, setDeviceName] = useState("");
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  // Sende-Status pro Geraet: "sending" | "sent" | Fehlertext
  const [sendState, setSendState] = useState<Record<number, string>>({});
  const pollRef = useRef<any>(null);

  const refresh = async () => {
    const res = await apiGetNearby();
    if (res.error) {
      setError(res.error);
    } else {
      setError(null);
      setDevices(res.devices || []);
      if (res.deviceName) setDeviceName(res.deviceName);
    }
    setLoading(false);
  };

  useEffect(() => {
    refresh();
    pollRef.current = setInterval(refresh, 3000);
    return () => clearInterval(pollRef.current);
  }, []);

  const send = async (device: INearbyDevice) => {
    if (sendState[device.id] === "sending" || sendState[device.id] === "sent")
      return;

    setSendState((s) => ({ ...s, [device.id]: "sending" }));
    const res = await apiShareSend(device.id);

    if (res.ok) {
      setSendState((s) => ({ ...s, [device.id]: "sent" }));
      // Nach kurzer Zeit wieder freigeben (erneutes Senden moeglich)
      setTimeout(
        () =>
          setSendState((s) => {
            const next = { ...s };
            delete next[device.id];
            return next;
          }),
        8000
      );
    } else {
      setSendState((s) => ({ ...s, [device.id]: res.error || "Fehler" }));
      setTimeout(
        () =>
          setSendState((s) => {
            const next = { ...s };
            delete next[device.id];
            return next;
          }),
        3000
      );
    }
  };

  return (
    <AppTemplate className="absolute px-4 pt-10 pb-6 flex flex-col">
      <AppHeader className="flex items-center gap-2 !mb-2">
        <button onClick={() => setPage("main")} className="back-btn">
          <FaArrowLeft />
        </button>
        <h1 className="text-xl font-bold">
          {locales?.shareContact || "Kontakt teilen"}
        </h1>
      </AppHeader>

      {/* Radar-Animation + eigene Sichtbarkeit */}
      <div className="flex flex-col items-center py-5 select-none">
        <div className="relative h-24 w-24 flex items-center justify-center">
          <span className="absolute h-24 w-24 rounded-full bg-blue-500/10 animate-ping" />
          <span
            className="absolute h-16 w-16 rounded-full bg-blue-500/20 animate-ping"
            style={{ animationDelay: "0.4s" }}
          />
          <div className="relative h-12 w-12 rounded-full bg-blue-500 text-white flex items-center justify-center shadow-lg">
            <FiShare2 size={20} />
          </div>
        </div>

        <p className="text-xs text-zinc-400 mt-3">
          {locales?.shareVisibleAs || "Sichtbar als"}
        </p>
        <p className="text-sm font-semibold">{deviceName || "..."}</p>
        <p className="text-[11px] text-zinc-400 mt-1 text-center px-6">
          {locales?.shareNameHint ||
            "Der Name deines Handys lässt sich in den Einstellungen ändern."}
        </p>
      </div>

      <p className="text-xs font-semibold uppercase tracking-wide text-zinc-400 mb-1.5">
        {locales?.shareNearbyDevices || "Geräte in der Nähe"}
      </p>

      <div className="flex-1 overflow-auto -mx-1 px-1 flex flex-col gap-1">
        {error ? (
          <div className="text-center text-sm text-red-400 py-8">{error}</div>
        ) : loading ? (
          <div className="text-center text-sm text-zinc-400 py-8 animate-pulse">
            {locales?.shareSearching || "Suche nach Handys..."}
          </div>
        ) : devices.length === 0 ? (
          <div className="flex flex-col items-center justify-center text-center text-zinc-400 gap-3 py-8">
            <div className="h-14 w-14 rounded-2xl bg-black/5 dark:bg-white/5 flex items-center justify-center">
              <FiSmartphone className="opacity-40" size={22} />
            </div>
            <div>
              <p className="text-sm font-medium">
                {locales?.shareNoDevices || "Keine Handys in der Nähe"}
              </p>
              <p className="text-xs opacity-70 mt-1 px-4">
                {locales?.shareNoDevicesDesc ||
                  "Andere Spieler müssen eine aktive SIM haben und in der Nähe sein."}
              </p>
            </div>
          </div>
        ) : (
          devices.map((device) => {
            const state = sendState[device.id];
            return (
              <button
                key={device.id}
                onClick={() => send(device)}
                className="group select-none flex items-center gap-3 rounded-2xl p-2.5 text-left hover:bg-black/5 dark:hover:bg-white/5 transition-colors"
              >
                <div className="h-11 w-11 flex-none rounded-full bg-gradient-to-br from-blue-400 to-blue-600 text-white flex items-center justify-center">
                  <FiSmartphone size={18} />
                </div>

                <div className="flex-1 min-w-0">
                  <p className="truncate text-[15px] font-medium">
                    {device.name}
                  </p>
                  <p className="text-[13px] text-zinc-500 dark:text-zinc-400">
                    ~{device.distance} m
                  </p>
                </div>

                <div className="flex-none text-xs font-semibold">
                  {state === "sending" ? (
                    <span className="text-zinc-400 animate-pulse">
                      {locales?.shareSending || "Senden..."}
                    </span>
                  ) : state === "sent" ? (
                    <span className="text-emerald-500 flex items-center gap-1">
                      <FaCheck size={10} />
                      {locales?.shareSent || "Gesendet"}
                    </span>
                  ) : state ? (
                    <span className="text-red-400">{state}</span>
                  ) : (
                    <span className="text-blue-500 opacity-0 group-hover:opacity-100">
                      Senden
                    </span>
                  )}
                </div>
              </button>
            );
          })
        )}
      </div>
    </AppTemplate>
  );
};

export default SharePage;
