import { AnimatePresence, motion } from "framer-motion";
import { FC, useEffect, useState } from "react";
import { format } from "date-fns";
import {
  FaArrowDown,
  FaArrowUp,
  FaCheck,
  FaCopy,
  FaPaperPlane,
} from "react-icons/fa";
import AppTemplate from "../../components/AppTemplate";
import FlightModeActive from "../../components/FlightModeActive";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";

// Wallet - geheime Krypto-App. Nicht auf dem Homescreen zu finden,
// nur ueber die #06#-Seite erreichbar. Design: dunkel + Gold.
const ACCENT = "#F7B32B";

interface WTransaction {
  amount: number;
  label: string;
  time: number;
}

interface WConfig {
  coinName: string;
  coinSymbol: string;
  coinPrice: number;
  buyFeePercent: number;
  sellFeePercent: number;
  minBuyAmount: number;
  minSellCoins: number;
  minTransferCoins: number;
}

interface WWallet {
  address: string;
  balance: number;
  transactions: WTransaction[];
  config: WConfig;
}

// 1.5000 -> "1,5", 2.0000 -> "2" (deutsches Dezimalkomma)
// Robust gegen Strings/undefined aus der Lua-Bruecke (DECIMAL kommt teils als String)
export const fmtCoins = (value: number | string): string => {
  const num = typeof value === "number" ? value : parseFloat(value as string);
  const safe = isNaN(num) ? 0 : num;
  const str = safe.toFixed(4).replace(/0+$/, "").replace(/\.$/, "");
  return str === "" || str === "-" ? "0" : str.replace(".", ",");
};

const fmtMoney = (value: number): string =>
  "$" + Math.floor(Number(value) || 0).toLocaleString("de-DE");

// FiveM/Lua serialisiert leere Tabellen als {} statt [] und DECIMAL-Werte
// teils als String -> Payload vor dem Rendern absichern, sonst crasht React
const normalizeWallet = (res: any): WWallet | null => {
  if (!res || !res.config || !res.address) return null;
  const txs = Array.isArray(res.transactions) ? res.transactions : [];
  return {
    address: res.address,
    balance: Number(res.balance) || 0,
    config: res.config,
    transactions: txs.map((tx: any) => ({
      amount: Number(tx.amount) || 0,
      label: tx.label || "",
      time: Number(tx.time) || 0,
    })),
  };
};

const Wallet = () => {
  const { flightMode } = useCore();
  const [wallet, setWallet] = useState<WWallet | null>(null);
  const [loaded, setLoaded] = useState(false);
  const [modal, setModal] = useState<"buy" | "sell" | "send" | null>(null);
  const [copied, setCopied] = useState(false);

  const loadWallet = () => {
    post("wallet:get")
      .then((res: any) => {
        setWallet(normalizeWallet(res));
        setLoaded(true);
      })
      .catch(() => setLoaded(true));
  };

  useEffect(() => {
    loadWallet();

    // Coins erhalten waehrend die App offen ist -> still aktualisieren
    const listener = ({ data }: any) => {
      if (data.type === "wallet:refresh") loadWallet();
    };
    window.addEventListener("message", listener);
    return () => window.removeEventListener("message", listener);
  }, []);

  if (flightMode) return <FlightModeActive />;

  const copyAddress = () => {
    if (!wallet) return;
    const textarea = document.createElement("textarea");
    textarea.value = wallet.address;
    document.body.appendChild(textarea);
    textarea.select();
    document.execCommand("copy");
    document.body.removeChild(textarea);
    setCopied(true);
    setTimeout(() => setCopied(false), 1500);
  };

  const cfg = wallet?.config;

  return (
    <AppTemplate className="!bg-[#050807] !text-white overflow-hidden">
      {/* Dezenter goldener Schimmer im Hintergrund */}
      <div
        className="absolute inset-0 pointer-events-none"
        style={{
          background:
            "radial-gradient(circle at 50% 10%, rgba(247,179,43,0.10) 0%, rgba(247,179,43,0.03) 35%, transparent 65%)",
        }}
      />

      <div className="relative h-full flex flex-col pt-[50px]">
        {/* Kopfzeile */}
        <div className="flex items-center justify-between px-4 pb-2 select-none">
          <div className="flex items-center gap-2">
            <span
              className="font-mono text-2xl"
              style={{ color: ACCENT, textShadow: `0 0 10px ${ACCENT}99` }}
            >
              &#9670;
            </span>
            <span className="font-mono text-lg tracking-[0.3em] text-white">
              GELDBÖRSE
            </span>
          </div>
          {cfg && (
            <span className="font-mono text-[9px] text-zinc-500 uppercase tracking-widest">
              {cfg.coinName}
            </span>
          )}
        </div>

        {/* Adresse */}
        <div className="px-4 pb-3">
          <div
            onClick={copyAddress}
            className="flex items-center justify-between gap-2 rounded-md px-3 py-2 cursor-pointer select-none bg-[#0C1210] border border-[#F7B32B] border-opacity-20 hover:border-opacity-50"
          >
            <span className="font-mono text-[11px] text-zinc-300 truncate">
              {wallet?.address || (loaded ? "---" : "...")}
            </span>
            {copied ? (
              <FaCheck className="text-[10px] shrink-0" style={{ color: ACCENT }} />
            ) : (
              <FaCopy className="text-[10px] text-zinc-500 shrink-0" />
            )}
          </div>
          <p className="font-mono text-[8px] text-zinc-600 mt-1 px-1">
            Deine einzigartige Adresse. Nur wer sie kennt, kann dir Coins
            senden.
          </p>
        </div>

        {/* Guthaben */}
        <div className="px-4 pb-4 select-none">
          <motion.div
            initial={{ opacity: 0, y: 8 }}
            animate={{ opacity: 1, y: 0 }}
            className="rounded-md p-4 bg-[#0C1210] border border-[#F7B32B] border-opacity-15 text-center"
            style={{ boxShadow: "0 0 25px rgba(247,179,43,0.08)" }}
          >
            <p className="font-mono text-[9px] tracking-[0.35em] text-zinc-500 uppercase mb-1">
              Guthaben
            </p>
            <p
              className="font-mono text-3xl"
              style={{ color: ACCENT, textShadow: `0 0 14px ${ACCENT}66` }}
            >
              {wallet ? fmtCoins(wallet.balance) : "..."}{" "}
              <span className="text-sm">{cfg?.coinSymbol || ""}</span>
            </p>
            {wallet && cfg && (
              <p className="font-mono text-[10px] text-zinc-500 mt-1">
                &asymp; {fmtMoney(wallet.balance * cfg.coinPrice)}
              </p>
            )}
          </motion.div>
        </div>

        {/* Aktionen */}
        <div className="flex gap-2 px-4 pb-3">
          <ActionButton
            icon={<FaArrowDown />}
            label="Kaufen"
            onClick={() => setModal("buy")}
          />
          <ActionButton
            icon={<FaArrowUp />}
            label="Auszahlen"
            onClick={() => setModal("sell")}
          />
          <ActionButton
            icon={<FaPaperPlane />}
            label="Senden"
            onClick={() => setModal("send")}
          />
        </div>

        <div className="h-[1px] mx-4 bg-[#F7B32B] opacity-10" />

        {/* Transaktionen */}
        <div className="flex-1 overflow-y-auto px-4 pt-2 pb-16">
          <p className="font-mono text-[9px] tracking-[0.3em] text-zinc-500 uppercase mb-2 select-none">
            Verlauf
          </p>

          {loaded && (!wallet || wallet.transactions.length < 1) && (
            <div className="flex flex-col items-center gap-2 pt-8 select-none opacity-40">
              <span className="font-mono text-2xl" style={{ color: ACCENT }}>
                &#9670;
              </span>
              <p className="font-mono text-[10px] text-zinc-400 text-center">
                Noch keine Transaktionen.
              </p>
            </div>
          )}

          {wallet?.transactions.map((tx, index) => (
            <TxRow key={index} tx={tx} symbol={cfg?.coinSymbol || ""} />
          ))}
        </div>
      </div>

      {wallet && cfg && (
        <>
          <BuyModal
            isOpen={modal === "buy"}
            close={() => setModal(null)}
            cfg={cfg}
            onDone={(w) => {
              setWallet(normalizeWallet(w) || wallet);
              setModal(null);
            }}
          />
          <SellModal
            isOpen={modal === "sell"}
            close={() => setModal(null)}
            cfg={cfg}
            balance={wallet.balance}
            onDone={(w) => {
              setWallet(normalizeWallet(w) || wallet);
              setModal(null);
            }}
          />
          <SendModal
            isOpen={modal === "send"}
            close={() => setModal(null)}
            cfg={cfg}
            balance={wallet.balance}
            onDone={(w) => {
              setWallet(normalizeWallet(w) || wallet);
              setModal(null);
            }}
          />
        </>
      )}
    </AppTemplate>
  );
};

const ActionButton: FC<{ icon: any; label: string; onClick: () => void }> = ({
  icon,
  label,
  onClick,
}) => (
  <div
    onClick={onClick}
    className="flex-1 flex flex-col items-center justify-center gap-1 py-2.5 rounded-md cursor-pointer select-none bg-[#0C1210] border border-[#F7B32B] border-opacity-20 hover:bg-[#141a12] hover:border-opacity-50"
    style={{ color: ACCENT }}
  >
    <span className="text-xs">{icon}</span>
    <span className="font-mono text-[10px]">{label}</span>
  </div>
);

const TxRow: FC<{ tx: WTransaction; symbol: string }> = ({ tx, symbol }) => (
  <div className="flex items-center gap-3 p-2.5 mb-1.5 rounded-md select-none bg-[#0C1210] border border-[#F7B32B] border-opacity-10">
    <span
      className={`text-[10px] shrink-0 ${
        tx.amount >= 0 ? "text-emerald-400" : "text-red-400"
      }`}
    >
      {tx.amount >= 0 ? <FaArrowDown /> : <FaArrowUp />}
    </span>
    <div className="flex-1 min-w-0">
      <p className="font-mono text-[11px] text-zinc-300 truncate">{tx.label}</p>
      <p className="font-mono text-[9px] text-zinc-600">
        {format(new Date(tx.time * 1000), "dd.MM.yyyy HH:mm")}
      </p>
    </div>
    <span
      className={`font-mono text-xs shrink-0 ${
        tx.amount >= 0 ? "text-emerald-400" : "text-red-400"
      }`}
    >
      {tx.amount >= 0 ? "+" : ""}
      {fmtCoins(tx.amount)} {symbol}
    </span>
  </div>
);

// --- Modals im Wallet-Design -----------------------------------------------------

export const WalletModal: FC<{
  isOpen: boolean;
  close: () => void;
  title: string;
}> = ({ isOpen, close, title, children }) => {
  const { animations } = useCore();

  return (
    <AnimatePresence>
      {isOpen && (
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
            className="bg-[#0C1210] border border-[#F7B32B] border-opacity-25 rounded-md p-4 w-full"
            style={{ boxShadow: "0 0 25px rgba(247,179,43,0.15)" }}
            onClick={(e) => e.stopPropagation()}
          >
            <p
              className="font-mono text-xs tracking-[0.25em] uppercase mb-3 select-none"
              style={{ color: ACCENT }}
            >
              {title}
            </p>
            {children}
          </motion.div>
        </motion.div>
      )}
    </AnimatePresence>
  );
};

export const WalletInput: FC<{
  value: string;
  onChange: (val: string) => void;
  placeholder: string;
  maxLength?: number;
  onEnter?: () => void;
}> = ({ value, onChange, placeholder, maxLength, onEnter }) => (
  <input
    value={value}
    onChange={(e) => onChange(e.target.value)}
    onKeyUp={(e) => e.key === "Enter" && onEnter && onEnter()}
    placeholder={placeholder}
    maxLength={maxLength}
    className="w-full bg-black bg-opacity-40 border border-[#F7B32B] border-opacity-20 focus:border-opacity-60 rounded-md px-3 py-2 mb-2 font-mono text-sm text-white placeholder-zinc-600 outline-none"
  />
);

export const WalletButton: FC<{
  label: string;
  onClick: () => void;
  disabled?: boolean;
}> = ({ label, onClick, disabled }) => (
  <div
    onClick={() => !disabled && onClick()}
    className={`w-full py-2 rounded-md text-center font-mono text-sm select-none ${
      disabled
        ? "bg-zinc-900 text-zinc-600 cursor-default"
        : "bg-[#F7B32B] text-black cursor-pointer hover:bg-opacity-80"
    }`}
  >
    {label}
  </div>
);

export const WalletError: FC<{ error: string }> = ({ error }) => (
  <>
    {error && (
      <p className="font-mono text-[11px] text-red-400 mb-2">! {error}</p>
    )}
  </>
);

// Betrag-Eingabe mit Zahl-Parsing ("1,5" und "1.5" erlaubt)
const parseAmount = (value: string): number => {
  const num = parseFloat(value.replace(",", "."));
  return isNaN(num) ? 0 : num;
};

const BuyModal: FC<{
  isOpen: boolean;
  close: () => void;
  cfg: WConfig;
  onDone: (wallet: WWallet) => void;
}> = ({ isOpen, close, cfg, onDone }) => {
  const [amount, setAmount] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    if (isOpen) {
      setAmount("");
      setError("");
    }
  }, [isOpen]);

  const dollars = Math.floor(parseAmount(amount));
  const coins = dollars > 0 ? (dollars * (1 - cfg.buyFeePercent / 100)) / cfg.coinPrice : 0;

  const buy = () => {
    if (busy) return;
    setBusy(true);
    setError("");
    post("wallet:buy", { amount: dollars })
      .then((res: any) => {
        setBusy(false);
        if (res?.error) return setError(res.error);
        onDone(res.wallet);
      })
      .catch(() => {
        setBusy(false);
        setError("Verbindung fehlgeschlagen");
      });
  };

  return (
    <WalletModal isOpen={isOpen} close={close} title="Coins kaufen">
      <WalletInput
        value={amount}
        onChange={setAmount}
        placeholder={`Betrag in $ (min. ${cfg.minBuyAmount})`}
        maxLength={10}
        onEnter={buy}
      />
      <p className="font-mono text-[9px] text-zinc-500 mb-3 leading-relaxed">
        Kurs: 1 {cfg.coinSymbol} = {fmtMoney(cfg.coinPrice)} &middot; Gebuehr:{" "}
        {cfg.buyFeePercent}%
        {dollars > 0 && (
          <>
            <br />
            Du erhaeltst ca.{" "}
            <span style={{ color: ACCENT }}>
              {fmtCoins(coins)} {cfg.coinSymbol}
            </span>
          </>
        )}
      </p>
      <WalletError error={error} />
      <WalletButton
        label={busy ? "..." : "Kaufen"}
        onClick={buy}
        disabled={dollars < cfg.minBuyAmount}
      />
    </WalletModal>
  );
};

const SellModal: FC<{
  isOpen: boolean;
  close: () => void;
  cfg: WConfig;
  balance: number;
  onDone: (wallet: WWallet) => void;
}> = ({ isOpen, close, cfg, balance, onDone }) => {
  const [amount, setAmount] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    if (isOpen) {
      setAmount("");
      setError("");
    }
  }, [isOpen]);

  const coins = parseAmount(amount);
  const payout = coins > 0 ? Math.floor(coins * cfg.coinPrice * (1 - cfg.sellFeePercent / 100)) : 0;

  const sell = () => {
    if (busy) return;
    setBusy(true);
    setError("");
    post("wallet:sell", { amount: coins })
      .then((res: any) => {
        setBusy(false);
        if (res?.error) return setError(res.error);
        onDone(res.wallet);
      })
      .catch(() => {
        setBusy(false);
        setError("Verbindung fehlgeschlagen");
      });
  };

  return (
    <WalletModal isOpen={isOpen} close={close} title="Coins auszahlen">
      <WalletInput
        value={amount}
        onChange={setAmount}
        placeholder={`Menge in ${cfg.coinSymbol}`}
        maxLength={12}
        onEnter={sell}
      />
      <p className="font-mono text-[9px] text-zinc-500 mb-3 leading-relaxed">
        Verfuegbar: {fmtCoins(balance)} {cfg.coinSymbol} &middot; Gebuehr:{" "}
        {cfg.sellFeePercent}%
        {coins > 0 && (
          <>
            <br />
            Du erhaeltst{" "}
            <span style={{ color: ACCENT }}>{fmtMoney(payout)}</span>
          </>
        )}
      </p>
      <WalletError error={error} />
      <WalletButton
        label={busy ? "..." : "Auszahlen"}
        onClick={sell}
        disabled={coins < cfg.minSellCoins || coins > balance}
      />
    </WalletModal>
  );
};

const SendModal: FC<{
  isOpen: boolean;
  close: () => void;
  cfg: WConfig;
  balance: number;
  onDone: (wallet: WWallet) => void;
}> = ({ isOpen, close, cfg, balance, onDone }) => {
  const [address, setAddress] = useState("");
  const [amount, setAmount] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    if (isOpen) {
      setAddress("");
      setAmount("");
      setError("");
    }
  }, [isOpen]);

  const coins = parseAmount(amount);

  const send = () => {
    if (busy) return;
    setBusy(true);
    setError("");
    post("wallet:send", { address, amount: coins })
      .then((res: any) => {
        setBusy(false);
        if (res?.error) return setError(res.error);
        onDone(res.wallet);
      })
      .catch(() => {
        setBusy(false);
        setError("Verbindung fehlgeschlagen");
      });
  };

  return (
    <WalletModal isOpen={isOpen} close={close} title="Coins senden">
      <WalletInput
        value={address}
        onChange={setAddress}
        placeholder="Empfaenger-Adresse"
        maxLength={30}
      />
      <WalletInput
        value={amount}
        onChange={setAmount}
        placeholder={`Menge in ${cfg.coinSymbol}`}
        maxLength={12}
        onEnter={send}
      />
      <p className="font-mono text-[9px] text-zinc-500 mb-3 leading-relaxed">
        Verfuegbar: {fmtCoins(balance)} {cfg.coinSymbol}. Transfers sind
        anonym und koennen nicht rueckgaengig gemacht werden.
      </p>
      <WalletError error={error} />
      <WalletButton
        label={busy ? "..." : "Senden"}
        onClick={send}
        disabled={coins <= 0 || coins > balance || address.trim().length < 4}
      />
    </WalletModal>
  );
};

export default Wallet;
