import { useCallback, useEffect, useRef, useState } from "react";
import { FaCheck, FaUserPlus } from "react-icons/fa";
import Avatar from "./Avatar";
import { useNuiEvent } from "../lib/hooks/useNuiEvent";
import { useCore } from "../providers/CoreProvider";
import { apiShareRespond } from "../apps/Contacts/lib";

interface IIncomingShare {
  name: string;
  number: string;
  avatar?: string | null;
  timeout?: number;
}

// Eingehende Kontakt-Freigabe (AirDrop-Stil): Overlay mit Name + Nummer des
// Absenders, Kontakt wird mit einem Klick uebernommen. Kommt die Anfrage bei
// geschlossenem Handy an, bleibt sie bis zum Ablauf gespeichert und erscheint
// beim naechsten Oeffnen.
const ContactShare = () => {
  const { locales, open, half, device } = useCore();
  const [request, setRequest] = useState<IIncomingShare | null>(null);
  const [expiresAt, setExpiresAt] = useState(0);
  const [progress, setProgress] = useState(1);
  const [busy, setBusy] = useState(false);
  const [result, setResult] = useState<{ ok?: boolean; error?: string } | null>(
    null
  );
  const tickRef = useRef<any>(null);

  const clear = useCallback(() => {
    setRequest(null);
    setResult(null);
    setBusy(false);
  }, []);

  useNuiEvent("contactshare:incoming", (data: IIncomingShare) => {
    setRequest(data);
    setResult(null);
    setBusy(false);
    setExpiresAt(Date.now() + (data.timeout || 60) * 1000);
  });

  // Ablauf-Countdown (duenner Fortschrittsbalken)
  useEffect(() => {
    if (!request) return;

    tickRef.current = setInterval(() => {
      const remaining = expiresAt - Date.now();
      if (remaining <= 0) {
        clear();
      } else {
        const total = (request.timeout || 60) * 1000;
        setProgress(Math.max(0, remaining / total));
      }
    }, 250);

    return () => clearInterval(tickRef.current);
  }, [request, expiresAt, clear]);

  const respond = async (accepted: boolean) => {
    if (busy) return;
    setBusy(true);

    const res = await apiShareRespond(accepted);

    if (!accepted) {
      clear();
      return;
    }

    if (res.ok) {
      setResult({ ok: true });
      setTimeout(clear, 1500);
    } else {
      setResult({ error: res.error || "Fehler" });
      setTimeout(clear, 2500);
    }
  };

  // Nur anzeigen, wenn das Handy komplett offen ist (nicht halb/geschlossen).
  // Kontakt-Freigabe ist SIM-gebunden -> nicht auf dem Tablet (Anfrage
  // bleibt gespeichert und erscheint beim naechsten Handy-Oeffnen).
  if (!request || !open || half || device === "tablet") return null;

  return (
    <div className="absolute inset-0 z-[95] flex items-center justify-center bg-black !bg-opacity-60 p-5">
      <div className="w-full bg-white dark:bg-neutral-900 text-black dark:text-white rounded-2xl shadow-xl overflow-hidden">
        {/* Ablauf-Balken */}
        <div className="h-1 w-full bg-black/10 dark:bg-white/10">
          <div
            className="h-full bg-blue-500 transition-[width] duration-300"
            style={{ width: `${progress * 100}%` }}
          />
        </div>

        <div className="p-4 flex flex-col items-center text-center">
          {result?.ok ? (
            <>
              <div className="h-14 w-14 rounded-full bg-emerald-500 text-white flex items-center justify-center mb-3">
                <FaCheck size={20} />
              </div>
              <p className="font-semibold">
                {locales?.shareSaved || "Kontakt gespeichert"}
              </p>
              <p className="text-sm opacity-60 mt-0.5">{request.name}</p>
            </>
          ) : (
            <>
              <Avatar
                name={request.name}
                avatar={request.avatar}
                className="!w-14 !h-14 !text-lg mb-2"
              />
              <p className="text-xs text-zinc-400">
                {locales?.shareIncomingTitle || "Kontakt-Freigabe"}
              </p>
              <p className="font-semibold text-lg leading-tight mt-0.5">
                {request.name}
              </p>
              <p className="text-sm text-blue-500 font-medium mt-0.5">
                {request.number}
              </p>

              {result?.error && (
                <p className="text-sm text-red-400 mt-2">{result.error}</p>
              )}

              <div className="grid gap-1.5 w-full mt-4">
                <button
                  onClick={() => respond(true)}
                  disabled={busy}
                  className="w-full py-2 rounded-xl bg-blue-500 hover:bg-blue-400 disabled:opacity-50 text-white text-sm font-semibold flex items-center justify-center gap-2 transition-all active:scale-[0.98]"
                >
                  <FaUserPlus size={13} />
                  {locales?.shareAddContact || "Zu Kontakten hinzufügen"}
                </button>
                <button
                  onClick={() => respond(false)}
                  disabled={busy}
                  className="w-full py-2 rounded-xl bg-black/5 dark:bg-white/5 hover:bg-black/10 dark:hover:bg-white/10 disabled:opacity-50 text-sm font-medium transition-all"
                >
                  {locales?.shareDecline || "Ablehnen"}
                </button>
              </div>
            </>
          )}
        </div>
      </div>
    </div>
  );
};

export default ContactShare;
