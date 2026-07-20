import { motion } from "framer-motion";
import { FC, useEffect, useRef, useState } from "react";
import { format } from "date-fns";
import {
  FaCrosshairs,
  FaHourglassHalf,
  FaLocationArrow,
  FaPowerOff,
  FaUserSecret,
} from "react-icons/fa";
import AppTemplate from "../../components/AppTemplate";
import FlightModeActive from "../../components/FlightModeActive";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";

// Plug - geheime Verkaufs-App. Nicht auf dem Homescreen zu finden,
// nur ueber die #06#-Seite erreichbar. Design: dunkel + Violett.
const ACCENT = "#B44DFF";

interface PlugItem {
  label: string;
  price: number;
  minAmount: number;
  maxAmount: number;
}

interface PlugConfig {
  enabled: boolean;
  currency: string;
  waitMinMinutes: number;
  waitMaxMinutes: number;
  expireMinutes: number;
  items: PlugItem[];
  levels: { minRep: number; label: string }[];
}

interface PlugOrder {
  id: number;
  status: "waiting" | "active";
  label: string;
  amount: number;
  price: number;
  expiresIn?: number;
  x?: number;
  y?: number;
}

interface PlugHistoryEntry {
  label: string;
  amount: number;
  price: number;
  status: "sold" | "expired" | "cancelled";
  created: number;
}

interface PlugState {
  rep: number;
  repMin: number;
  repMax: number;
  levelLabel: string;
  levelIndex: number;
  nextLevelRep: number | null;
  sales: number;
  failed: number;
  earned: number;
  order: PlugOrder | null;
  history: PlugHistoryEntry[];
}

export const fmtMoney = (value: number): string =>
  Math.round(value).toLocaleString("de-DE");

const Plug = () => {
  const { flightMode } = useCore();
  const [cfg, setCfg] = useState<PlugConfig | null>(null);
  const [state, setState] = useState<PlugState | null>(null);
  const [tab, setTab] = useState<"deal" | "prices">("deal");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");

  const loadState = () => {
    post("plug:getState")
      .then((res: any) => {
        if (res) setState(res);
      })
      .catch(() => {});
  };

  useEffect(() => {
    post("plug:getConfig")
      .then((res: any) => setCfg(res))
      .catch(() => {});
    loadState();

    // Kunde erschienen / abgelaufen / verkauft -> still aktualisieren
    const listener = ({ data }: any) => {
      if (data.type === "plug:refresh") loadState();
    };
    window.addEventListener("message", listener);
    return () => window.removeEventListener("message", listener);
  }, []);

  if (flightMode) return <FlightModeActive />;

  const applyResult = (res: any) => {
    setBusy(false);
    if (res?.error) return setError(res.error);
    setError("");
    if (res?.state) setState(res.state);
  };

  const start = () => {
    if (busy) return;
    setBusy(true);
    post("plug:start")
      .then(applyResult)
      .catch(() => setBusy(false));
  };

  const stop = () => {
    if (busy) return;
    setBusy(true);
    post("plug:stop")
      .then(applyResult)
      .catch(() => setBusy(false));
  };

  return (
    <AppTemplate className="!bg-[#070509] !text-white overflow-hidden">
      {/* Dezenter violetter Schimmer im Hintergrund */}
      <div
        className="absolute inset-0 pointer-events-none"
        style={{
          background:
            "radial-gradient(circle at 50% 10%, rgba(180,77,255,0.10) 0%, rgba(180,77,255,0.03) 35%, transparent 65%)",
        }}
      />

      <div className="relative h-full flex flex-col pt-[50px]">
        {/* Kopfzeile */}
        <div className="flex items-center justify-between px-4 pb-2 select-none">
          <div className="flex items-center gap-2">
            <FaUserSecret
              className="text-xl"
              style={{ color: ACCENT, filter: `drop-shadow(0 0 6px ${ACCENT}99)` }}
            />
            <span className="font-mono text-base tracking-[0.2em] text-white">
              PLUG
            </span>
          </div>
          {state && (
            <span
              className="font-mono text-[10px] px-2 py-1 rounded-full bg-[#100C14] border border-[#B44DFF] border-opacity-20"
              style={{ color: ACCENT }}
            >
              {state.levelLabel}
            </span>
          )}
        </div>

        {/* Tabs */}
        <div className="flex gap-2 px-4 pb-3">
          <TabButton
            label="Dienst"
            active={tab === "deal"}
            onClick={() => {
              setTab("deal");
              loadState();
            }}
          />
          <TabButton
            label="Preise"
            active={tab === "prices"}
            onClick={() => setTab("prices")}
          />
        </div>

        <div className="h-[1px] mx-4 bg-[#B44DFF] opacity-10" />

        {tab === "deal" && (
          <div className="flex-1 overflow-y-auto px-4 pt-3 pb-16">
            {cfg && (
              <StatusCard
                cfg={cfg}
                order={state?.order || null}
                busy={busy}
                onStart={start}
                onStop={stop}
                onExpired={loadState}
              />
            )}

            {error && (
              <p className="font-mono text-[11px] text-red-400 mt-2">! {error}</p>
            )}

            {state && <RepCard state={state} currency={cfg?.currency || "$"} />}

            {state && state.history.length > 0 && (
              <>
                <p className="font-mono text-[9px] tracking-[0.25em] text-zinc-500 uppercase mt-4 mb-2 select-none">
                  Letzte Kunden
                </p>
                {state.history.map((entry, index) => (
                  <HistoryRow
                    key={index}
                    entry={entry}
                    currency={cfg?.currency || "$"}
                  />
                ))}
              </>
            )}
          </div>
        )}

        {tab === "prices" && (
          <div className="flex-1 overflow-y-auto px-4 pt-3 pb-16">
            <p className="font-mono text-[9px] text-zinc-500 mb-3 leading-relaxed select-none">
              Das zahlen Kunden pro Stueck. Dein Ruf gibt Bonus - je hoeher
              dein Level, desto bessere Preise.
            </p>
            {(cfg?.items || []).map((item) => (
              <div
                key={item.label}
                className="flex items-center gap-3 p-3 mb-2 rounded-md select-none bg-[#100C14] border border-[#B44DFF] border-opacity-10"
              >
                <div className="flex-1 min-w-0">
                  <p className="font-mono text-sm text-white truncate">
                    {item.label}
                  </p>
                  <p className="font-mono text-[9px] text-zinc-500 mt-0.5">
                    Kunden nehmen {item.minAmount}-{item.maxAmount} Stk.
                  </p>
                </div>
                <span
                  className="font-mono text-xs shrink-0"
                  style={{ color: ACCENT }}
                >
                  {cfg?.currency}
                  {fmtMoney(item.price)}
                </span>
              </div>
            ))}
          </div>
        )}

        <p className="absolute bottom-14 w-full text-center font-mono text-[8px] tracking-widest text-white opacity-20 select-none pointer-events-none">
          KEINE NAMEN &middot; KEINE FRAGEN &middot; KEINE BULLEN
        </p>
      </div>
    </AppTemplate>
  );
};

// --- Status-Karte (offline / warten / Kunde aktiv) ---------------------------------

const StatusCard: FC<{
  cfg: PlugConfig;
  order: PlugOrder | null;
  busy: boolean;
  onStart: () => void;
  onStop: () => void;
  onExpired: () => void;
}> = ({ cfg, order, busy, onStart, onStop, onExpired }) => {
  if (!order) {
    return (
      <div className="p-4 rounded-md select-none bg-[#100C14] border border-[#B44DFF] border-opacity-20">
        <p className="font-mono text-xs text-zinc-400 mb-1">
          Du bist gerade nicht im Dienst.
        </p>
        <p className="font-mono text-[9px] text-zinc-600 mb-3 leading-relaxed">
          Nach dem Start meldet sich ein Kunde nach ca. {cfg.waitMinMinutes}-
          {cfg.waitMaxMinutes} Minuten. Du hast dann {cfg.expireMinutes} Minuten
          Zeit, ihn zu bedienen.
        </p>
        <div
          onClick={() => !busy && onStart()}
          className="w-full py-2 rounded-md text-center font-mono text-sm select-none bg-[#B44DFF] text-black cursor-pointer hover:bg-opacity-80"
        >
          {busy ? "..." : "Dienst starten"}
        </div>
      </div>
    );
  }

  if (order.status === "waiting") {
    return (
      <div className="p-4 rounded-md select-none bg-[#100C14] border border-[#B44DFF] border-opacity-25">
        <div className="flex items-center gap-2 mb-1">
          <motion.span
            animate={{ opacity: [1, 0.3, 1] }}
            transition={{ repeat: Infinity, duration: 1.6 }}
            style={{ color: ACCENT }}
          >
            <FaHourglassHalf />
          </motion.span>
          <p className="font-mono text-xs" style={{ color: ACCENT }}>
            WARTE AUF KUNDEN...
          </p>
        </div>
        <p className="font-mono text-[9px] text-zinc-600 mb-3 leading-relaxed">
          Ein Kunde meldet sich bei dir. Bleib erreichbar - der Standort kommt
          per Nachricht.
        </p>
        <div
          onClick={() => !busy && onStop()}
          className="flex items-center justify-center gap-2 w-full py-1.5 rounded-md font-mono text-[11px] text-zinc-400 cursor-pointer bg-[#070509] border border-[#B44DFF] border-opacity-20 hover:border-opacity-40"
        >
          <FaPowerOff className="text-[10px]" />
          Dienst beenden
        </div>
      </div>
    );
  }

  // Kunde steht am Standort
  return (
    <div
      className="p-4 rounded-md select-none bg-[#100C14] border border-[#B44DFF] border-opacity-40"
      style={{ boxShadow: "0 0 20px rgba(180,77,255,0.12)" }}
    >
      <div className="flex items-center justify-between mb-2">
        <div className="flex items-center gap-2">
          <motion.span
            animate={{ opacity: [1, 0.3, 1] }}
            transition={{ repeat: Infinity, duration: 1.2 }}
            style={{ color: ACCENT }}
          >
            <FaCrosshairs />
          </motion.span>
          <p className="font-mono text-xs" style={{ color: ACCENT }}>
            KUNDE WARTET
          </p>
        </div>
        <Countdown seconds={order.expiresIn || 0} onExpired={onExpired} />
      </div>

      <p className="font-mono text-lg text-white mb-0.5">
        {order.amount}x {order.label}
      </p>
      <p className="font-mono text-[11px] mb-3" style={{ color: ACCENT }}>
        Zahlt ${fmtMoney(order.price)}
      </p>

      <div
        onClick={() =>
          order.x !== undefined &&
          order.y !== undefined &&
          post("plug:setWaypoint", { x: order.x, y: order.y })
        }
        className="flex items-center justify-center gap-2 py-1.5 rounded-md cursor-pointer bg-[#B44DFF] bg-opacity-20 border border-[#B44DFF] border-opacity-40 hover:bg-opacity-25 mb-2"
        style={{ color: ACCENT }}
      >
        <FaLocationArrow className="text-[10px]" />
        <span className="font-mono text-[11px]">GPS-Marker setzen</span>
      </div>

      <div
        onClick={() => !busy && onStop()}
        className="flex items-center justify-center gap-2 w-full py-1.5 rounded-md font-mono text-[10px] text-zinc-500 cursor-pointer bg-[#070509] border border-[#B44DFF] border-opacity-10 hover:border-opacity-30"
      >
        <FaPowerOff className="text-[9px]" />
        Abbrechen (kostet Ruf)
      </div>
    </div>
  );
};

// Countdown bis der Kunde abhaut
const Countdown: FC<{ seconds: number; onExpired: () => void }> = ({
  seconds,
  onExpired,
}) => {
  const [left, setLeft] = useState(seconds);
  const deadline = useRef(Date.now() + seconds * 1000);
  const expiredNotified = useRef(false);

  useEffect(() => {
    deadline.current = Date.now() + seconds * 1000;
    expiredNotified.current = false;
    setLeft(seconds);

    const timer = setInterval(() => {
      const remaining = Math.max(
        0,
        Math.ceil((deadline.current - Date.now()) / 1000)
      );
      setLeft(remaining);
      if (remaining <= 0 && !expiredNotified.current) {
        expiredNotified.current = true;
        // Server raeumt den Auftrag im naechsten Tick ab -> kurz warten, dann neu laden
        setTimeout(onExpired, 5000);
      }
    }, 1000);
    return () => clearInterval(timer);
  }, [seconds]);

  const mins = Math.floor(left / 60);
  const secs = left % 60;
  const critical = left <= 120;

  return (
    <span
      className={`font-mono text-sm ${critical ? "text-red-400" : "text-white"}`}
    >
      {mins}:{`${secs}`.padStart(2, "0")}
    </span>
  );
};

// --- Ruf-Karte -----------------------------------------------------------------

const RepCard: FC<{ state: PlugState; currency: string }> = ({
  state,
  currency,
}) => {
  const range = Math.max(1, state.repMax - state.repMin);
  const progress = Math.min(
    100,
    Math.max(0, ((state.rep - state.repMin) / range) * 100)
  );

  return (
    <div className="p-3 mt-3 rounded-md select-none bg-[#100C14] border border-[#B44DFF] border-opacity-10">
      <div className="flex items-center justify-between mb-1.5">
        <p className="font-mono text-[9px] tracking-[0.25em] text-zinc-500 uppercase">
          Ruf
        </p>
        <p className="font-mono text-[10px] text-zinc-400">
          {state.rep} / {state.repMax}
          {state.nextLevelRep !== null && (
            <span className="text-zinc-600">
              {" "}
              &middot; naechstes Level ab {state.nextLevelRep}
            </span>
          )}
        </p>
      </div>

      <div className="w-full h-1.5 rounded-full bg-[#070509] overflow-hidden mb-3">
        <div
          className="h-full rounded-full"
          style={{
            width: `${progress}%`,
            background: ACCENT,
            boxShadow: `0 0 8px ${ACCENT}99`,
          }}
        />
      </div>

      <div className="flex justify-between font-mono text-center">
        <div className="flex-1">
          <p className="text-sm text-white">{state.sales}</p>
          <p className="text-[8px] text-zinc-600 uppercase tracking-wider">
            Verkaeufe
          </p>
        </div>
        <div className="flex-1">
          <p className="text-sm text-white">{state.failed}</p>
          <p className="text-[8px] text-zinc-600 uppercase tracking-wider">
            Verpatzt
          </p>
        </div>
        <div className="flex-1">
          <p className="text-sm" style={{ color: ACCENT }}>
            {currency}
            {fmtMoney(state.earned)}
          </p>
          <p className="text-[8px] text-zinc-600 uppercase tracking-wider">
            Verdient
          </p>
        </div>
      </div>
    </div>
  );
};

// --- Verlauf ------------------------------------------------------------------

const HISTORY_LABELS: Record<PlugHistoryEntry["status"], string> = {
  sold: "VERKAUFT",
  expired: "ABGEHAUEN",
  cancelled: "ABGEBROCHEN",
};

const HistoryRow: FC<{ entry: PlugHistoryEntry; currency: string }> = ({
  entry,
  currency,
}) => (
  <div className="flex items-center gap-2 p-2.5 mb-1.5 rounded-md select-none bg-[#100C14] border border-[#B44DFF] border-opacity-5">
    <div className="flex-1 min-w-0">
      <p className="font-mono text-[11px] text-white truncate">
        {entry.amount}x {entry.label}
      </p>
      <p className="font-mono text-[8px] text-zinc-600 mt-0.5">
        {format(new Date(entry.created * 1000), "dd.MM. HH:mm")} &middot;{" "}
        {currency}
        {fmtMoney(entry.price)}
      </p>
    </div>
    <span
      className="font-mono text-[8px] shrink-0"
      style={{
        color:
          entry.status === "sold"
            ? ACCENT
            : entry.status === "expired"
            ? "#F87171"
            : "#71717A",
      }}
    >
      {HISTORY_LABELS[entry.status]}
    </span>
  </div>
);

const TabButton: FC<{ label: string; active: boolean; onClick: () => void }> = ({
  label,
  active,
  onClick,
}) => (
  <div
    onClick={onClick}
    className={`flex-1 py-1.5 rounded-md text-center font-mono text-xs cursor-pointer select-none border ${
      active
        ? "bg-[#B44DFF] bg-opacity-20 border-[#B44DFF] border-opacity-50"
        : "bg-[#100C14] border-[#B44DFF] border-opacity-20 text-zinc-400 hover:border-opacity-40"
    }`}
    style={active ? { color: ACCENT } : undefined}
  >
    {label}
  </div>
);

export default Plug;
