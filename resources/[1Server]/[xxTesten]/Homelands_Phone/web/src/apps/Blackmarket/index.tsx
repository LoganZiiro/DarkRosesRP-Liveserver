import { AnimatePresence, motion } from "framer-motion";
import { FC, useEffect, useState } from "react";
import { format } from "date-fns";
import {
  FaBoxOpen,
  FaLocationArrow,
  FaMinus,
  FaPlus,
  FaSkull,
  FaTruck,
} from "react-icons/fa";
import AppTemplate from "../../components/AppTemplate";
import FlightModeActive from "../../components/FlightModeActive";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";
import { fmtCoins } from "../Wallet";

// Schwarzmarkt - geheime Bestell-App. Nicht auf dem Homescreen zu finden,
// nur ueber die #06#-Seite erreichbar. Design: dunkel + Rot.
const ACCENT = "#FF4D5E";

interface BMItem {
  name: string;
  label: string;
  price: number;
  category: string;
  maxAmount?: number;
  description?: string;
}

interface BMConfig {
  enabled: boolean;
  categories: { id: string; label: string }[];
  items: BMItem[];
  coinSymbol: string;
  deliveryMinMinutes: number;
  deliveryMaxMinutes: number;
}

interface BMOrder {
  id: number;
  label: string;
  amount: number;
  price: number;
  status: "pending" | "ready" | "collected";
  created: number;
  x?: number;
  y?: number;
}

const fmtHours = (minutes: number): string => {
  const hours = minutes / 60;
  const rounded = Math.round(hours * 10) / 10;
  return `${rounded}`.replace(".", ",");
};

const Blackmarket = () => {
  const { flightMode } = useCore();
  const [cfg, setCfg] = useState<BMConfig | null>(null);
  const [orders, setOrders] = useState<BMOrder[]>([]);
  const [balance, setBalance] = useState(0);
  const [loaded, setLoaded] = useState(false);
  const [tab, setTab] = useState<"market" | "orders">("market");
  const [category, setCategory] = useState<string>("alle");
  const [orderItem, setOrderItem] = useState<BMItem | null>(null);

  const loadOrders = () => {
    post("blackmarket:getOrders")
      .then((res: any) => {
        if (res) {
          setOrders(Array.isArray(res.orders) ? res.orders : []);
          setBalance(Number(res.balance) || 0);
        }
        setLoaded(true);
      })
      .catch(() => setLoaded(true));
  };

  useEffect(() => {
    post("blackmarket:getConfig")
      .then((res: any) => setCfg(res))
      .catch(() => {});
    loadOrders();

    // Lieferung eingetroffen / Kiste geleert -> still aktualisieren
    const listener = ({ data }: any) => {
      if (data.type === "blackmarket:refresh") loadOrders();
    };
    window.addEventListener("message", listener);
    return () => window.removeEventListener("message", listener);
  }, []);

  if (flightMode) return <FlightModeActive />;

  // Nur Kategorien anzeigen, in denen es auch Items gibt
  const usedCategories = (cfg?.categories || []).filter((cat) =>
    (cfg?.items || []).some((item) => item.category === cat.id)
  );
  const items = (cfg?.items || []).filter(
    (item) => category === "alle" || item.category === category
  );
  const openOrders = orders.filter((o) => o.status !== "collected").length;

  return (
    <AppTemplate className="!bg-[#050807] !text-white overflow-hidden">
      {/* Dezenter roter Schimmer im Hintergrund */}
      <div
        className="absolute inset-0 pointer-events-none"
        style={{
          background:
            "radial-gradient(circle at 50% 10%, rgba(255,77,94,0.10) 0%, rgba(255,77,94,0.03) 35%, transparent 65%)",
        }}
      />

      <div className="relative h-full flex flex-col pt-[50px]">
        {/* Kopfzeile */}
        <div className="flex items-center justify-between px-4 pb-2 select-none">
          <div className="flex items-center gap-2">
            <FaSkull
              className="text-xl"
              style={{ color: ACCENT, filter: `drop-shadow(0 0 6px ${ACCENT}99)` }}
            />
            <span className="font-mono text-base tracking-[0.2em] text-white">
              SCHWARZMARKT
            </span>
          </div>
          <span
            className="font-mono text-[10px] px-2 py-1 rounded-full bg-[#0C1210] border border-[#FF4D5E] border-opacity-20"
            style={{ color: ACCENT }}
          >
            {fmtCoins(balance)} {cfg?.coinSymbol || ""}
          </span>
        </div>

        {/* Tabs */}
        <div className="flex gap-2 px-4 pb-3">
          <TabButton
            label="Markt"
            active={tab === "market"}
            onClick={() => setTab("market")}
          />
          <TabButton
            label={`Bestellungen${openOrders > 0 ? ` (${openOrders})` : ""}`}
            active={tab === "orders"}
            onClick={() => {
              setTab("orders");
              loadOrders();
            }}
          />
        </div>

        <div className="h-[1px] mx-4 bg-[#FF4D5E] opacity-10" />

        {tab === "market" && (
          <>
            {/* Kategorien */}
            <div className="flex gap-1.5 px-4 py-2 overflow-x-auto shrink-0">
              <CategoryChip
                label="Alle"
                active={category === "alle"}
                onClick={() => setCategory("alle")}
              />
              {usedCategories.map((cat) => (
                <CategoryChip
                  key={cat.id}
                  label={cat.label}
                  active={category === cat.id}
                  onClick={() => setCategory(cat.id)}
                />
              ))}
            </div>

            {/* Angebot */}
            <div className="flex-1 overflow-y-auto px-4 pb-16">
              {cfg && items.length < 1 && (
                <EmptyState text="Kein Angebot in dieser Kategorie." />
              )}
              {items.map((item) => (
                <ItemRow
                  key={item.name}
                  item={item}
                  symbol={cfg?.coinSymbol || ""}
                  onClick={() => setOrderItem(item)}
                />
              ))}
            </div>
          </>
        )}

        {tab === "orders" && (
          <div className="flex-1 overflow-y-auto px-4 pt-2 pb-16">
            {loaded && orders.length < 1 && (
              <EmptyState text="Noch keine Bestellungen." />
            )}
            {orders.map((order) => (
              <OrderRow
                key={order.id}
                order={order}
                symbol={cfg?.coinSymbol || ""}
              />
            ))}
          </div>
        )}

        <p className="absolute bottom-14 w-full text-center font-mono text-[8px] tracking-widest text-white opacity-20 select-none pointer-events-none">
          KEINE NAMEN &middot; KEINE FRAGEN &middot; KEINE GARANTIE
        </p>
      </div>

      {cfg && (
        <OrderModal
          item={orderItem}
          close={() => setOrderItem(null)}
          cfg={cfg}
          balance={balance}
          onDone={(res) => {
            setOrders(Array.isArray(res.orders) ? res.orders : []);
            setBalance(Number(res.balance) || 0);
            setOrderItem(null);
            setTab("orders");
          }}
        />
      )}
    </AppTemplate>
  );
};

const TabButton: FC<{ label: string; active: boolean; onClick: () => void }> = ({
  label,
  active,
  onClick,
}) => (
  <div
    onClick={onClick}
    className={`flex-1 py-1.5 rounded-md text-center font-mono text-xs cursor-pointer select-none border ${
      active
        ? "bg-[#FF4D5E] bg-opacity-15 border-[#FF4D5E] border-opacity-50"
        : "bg-[#0C1210] border-[#FF4D5E] border-opacity-15 text-zinc-400 hover:border-opacity-40"
    }`}
    style={active ? { color: ACCENT } : undefined}
  >
    {label}
  </div>
);

const CategoryChip: FC<{
  label: string;
  active: boolean;
  onClick: () => void;
}> = ({ label, active, onClick }) => (
  <div
    onClick={onClick}
    className={`px-2.5 py-1 rounded-full font-mono text-[10px] whitespace-nowrap cursor-pointer select-none border ${
      active
        ? "bg-[#FF4D5E] bg-opacity-15 border-[#FF4D5E] border-opacity-50"
        : "bg-[#0C1210] border-[#FF4D5E] border-opacity-10 text-zinc-500 hover:border-opacity-40"
    }`}
    style={active ? { color: ACCENT } : undefined}
  >
    {label}
  </div>
);

const EmptyState: FC<{ text: string }> = ({ text }) => (
  <div className="flex flex-col items-center gap-2 pt-12 select-none opacity-40">
    <FaSkull className="text-2xl" style={{ color: ACCENT }} />
    <p className="font-mono text-[10px] text-zinc-400 text-center">{text}</p>
  </div>
);

const ItemRow: FC<{ item: BMItem; symbol: string; onClick: () => void }> = ({
  item,
  symbol,
  onClick,
}) => (
  <div
    onClick={onClick}
    className="flex items-center gap-3 p-3 mb-2 rounded-md cursor-pointer select-none bg-[#0C1210] border border-[#FF4D5E] border-opacity-10 hover:border-opacity-40"
  >
    <div className="flex-1 min-w-0">
      <p className="font-mono text-sm text-white truncate">{item.label}</p>
      {item.description && (
        <p className="font-mono text-[9px] text-zinc-500 truncate mt-0.5">
          {item.description}
        </p>
      )}
    </div>
    <span className="font-mono text-xs shrink-0" style={{ color: ACCENT }}>
      {fmtCoins(item.price)} {symbol}
    </span>
    <span
      className="w-6 h-6 flex items-center justify-center rounded-md text-[10px] shrink-0 bg-[#FF4D5E] bg-opacity-15"
      style={{ color: ACCENT }}
    >
      <FaPlus />
    </span>
  </div>
);

const OrderRow: FC<{ order: BMOrder; symbol: string }> = ({ order, symbol }) => {
  const setWaypoint = () => {
    if (order.x === undefined || order.y === undefined) return;
    post("blackmarket:setWaypoint", { x: order.x, y: order.y });
  };

  return (
    <div
      className={`p-3 mb-2 rounded-md select-none bg-[#0C1210] border border-[#FF4D5E] ${
        order.status === "collected" ? "border-opacity-5 opacity-50" : "border-opacity-15"
      }`}
    >
      <div className="flex items-center gap-2">
        <div className="flex-1 min-w-0">
          <p className="font-mono text-sm text-white truncate">
            {order.amount}x {order.label}
          </p>
          <p className="font-mono text-[9px] text-zinc-600 mt-0.5">
            {format(new Date(order.created * 1000), "dd.MM. HH:mm")} &middot;{" "}
            {fmtCoins(order.price)} {symbol}
          </p>
        </div>
        <StatusBadge status={order.status} />
      </div>

      {order.status === "ready" && (
        <div
          onClick={setWaypoint}
          className="flex items-center justify-center gap-2 mt-2 py-1.5 rounded-md cursor-pointer bg-[#FF4D5E] bg-opacity-15 border border-[#FF4D5E] border-opacity-40 hover:bg-opacity-25"
          style={{ color: ACCENT }}
        >
          <FaLocationArrow className="text-[10px]" />
          <span className="font-mono text-[11px]">GPS-Marker setzen</span>
        </div>
      )}
    </div>
  );
};

const StatusBadge: FC<{ status: BMOrder["status"] }> = ({ status }) => {
  if (status === "pending") {
    return (
      <span className="flex items-center gap-1.5 font-mono text-[9px] text-zinc-400 shrink-0">
        <motion.span
          animate={{ opacity: [1, 0.3, 1] }}
          transition={{ repeat: Infinity, duration: 1.6 }}
        >
          <FaTruck />
        </motion.span>
        UNTERWEGS
      </span>
    );
  }
  if (status === "ready") {
    return (
      <span
        className="flex items-center gap-1.5 font-mono text-[9px] shrink-0"
        style={{ color: ACCENT }}
      >
        <FaBoxOpen />
        ABHOLBEREIT
      </span>
    );
  }
  return (
    <span className="font-mono text-[9px] text-zinc-500 shrink-0">
      ABGEHOLT
    </span>
  );
};

// --- Bestell-Modal -----------------------------------------------------------------

const OrderModal: FC<{
  item: BMItem | null;
  close: () => void;
  cfg: BMConfig;
  balance: number;
  onDone: (res: { orders: BMOrder[]; balance: number }) => void;
}> = ({ item, close, cfg, balance, onDone }) => {
  const { animations } = useCore();
  const [amount, setAmount] = useState(1);
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    if (item) {
      setAmount(1);
      setError("");
    }
  }, [item]);

  const maxAmount = item?.maxAmount || 5;
  const total = item ? item.price * amount : 0;

  const order = () => {
    if (busy || !item) return;
    setBusy(true);
    setError("");
    post("blackmarket:order", { item: item.name, amount })
      .then((res: any) => {
        setBusy(false);
        if (res?.error) return setError(res.error);
        onDone(res);
      })
      .catch(() => {
        setBusy(false);
        setError("Verbindung fehlgeschlagen");
      });
  };

  return (
    <AnimatePresence>
      {item && (
        <motion.div
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          exit={{ opacity: 0 }}
          onClick={close}
          transition={{ type: "keyframes", duration: animations ? 0.15 : 0 }}
          className="absolute flex z-50 bg-black bg-opacity-70 items-center justify-center px-5 w-full h-full top-0 left-0"
        >
          <motion.div
            initial={{ y: -20, opacity: 0 }}
            animate={{ y: 0, opacity: 1 }}
            exit={{ y: 20, opacity: 0 }}
            transition={{ type: "keyframes", duration: animations ? 0.15 : 0 }}
            className="bg-[#0C1210] border border-[#FF4D5E] border-opacity-25 rounded-md p-4 w-full"
            style={{ boxShadow: "0 0 25px rgba(255,77,94,0.15)" }}
            onClick={(e) => e.stopPropagation()}
          >
            <p
              className="font-mono text-xs tracking-[0.25em] uppercase mb-1 select-none"
              style={{ color: ACCENT }}
            >
              Bestellen
            </p>
            <p className="font-mono text-sm text-white mb-3">{item.label}</p>

            {/* Stueckzahl */}
            <div className="flex items-center justify-center gap-4 mb-3 select-none">
              <Stepper
                icon={<FaMinus />}
                disabled={amount <= 1}
                onClick={() => setAmount(Math.max(1, amount - 1))}
              />
              <span className="font-mono text-xl text-white w-10 text-center">
                {amount}
              </span>
              <Stepper
                icon={<FaPlus />}
                disabled={amount >= maxAmount}
                onClick={() => setAmount(Math.min(maxAmount, amount + 1))}
              />
            </div>

            <div className="flex justify-between font-mono text-[11px] mb-1">
              <span className="text-zinc-500">Gesamt</span>
              <span style={{ color: ACCENT }}>
                {fmtCoins(total)} {cfg.coinSymbol}
              </span>
            </div>
            <div className="flex justify-between font-mono text-[11px] mb-3">
              <span className="text-zinc-500">Guthaben</span>
              <span className={total > balance ? "text-red-400" : "text-zinc-300"}>
                {fmtCoins(balance)} {cfg.coinSymbol}
              </span>
            </div>

            <p className="font-mono text-[9px] text-zinc-500 mb-3 leading-relaxed">
              Lieferzeit: {fmtHours(cfg.deliveryMinMinutes)} -{" "}
              {fmtHours(cfg.deliveryMaxMinutes)} Stunden. Der Drop-Standort
              kommt per Nachricht. Keine Rueckerstattung.
            </p>

            {error && (
              <p className="font-mono text-[11px] text-red-400 mb-2">
                ! {error}
              </p>
            )}

            <div
              onClick={() => !busy && total <= balance && order()}
              className={`w-full py-2 rounded-md text-center font-mono text-sm select-none ${
                total > balance
                  ? "bg-zinc-900 text-zinc-600 cursor-default"
                  : "bg-[#FF4D5E] text-black cursor-pointer hover:bg-opacity-80"
              }`}
            >
              {busy
                ? "..."
                : total > balance
                ? "Nicht genug Coins"
                : "Verbindlich bestellen"}
            </div>
          </motion.div>
        </motion.div>
      )}
    </AnimatePresence>
  );
};

const Stepper: FC<{ icon: any; disabled: boolean; onClick: () => void }> = ({
  icon,
  disabled,
  onClick,
}) => (
  <div
    onClick={() => !disabled && onClick()}
    className={`w-8 h-8 flex items-center justify-center rounded-md border text-xs ${
      disabled
        ? "border-zinc-800 text-zinc-700 cursor-default"
        : "border-[#FF4D5E] border-opacity-40 cursor-pointer hover:bg-[#FF4D5E] hover:bg-opacity-10"
    }`}
    style={!disabled ? { color: ACCENT } : undefined}
  >
    {icon}
  </div>
);

export default Blackmarket;
