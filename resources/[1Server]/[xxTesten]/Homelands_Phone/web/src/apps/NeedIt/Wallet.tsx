import { useEffect, useState } from "react";
import { FiArrowDownCircle, FiArrowUpCircle, FiCreditCard } from "react-icons/fi";
import { post } from "../../lib/post";
import { Spinner } from "./components";
import { asArray, money, timeAgo } from "./lib";
import { useNeedIt } from "./index";

interface WalletEntry {
  amount: number;
  label: string;
  time: number;
}

const Wallet = () => {
  const { refreshTick, showToast } = useNeedIt();

  const [balance, setBalance] = useState(0);
  const [log, setLog] = useState<WalletEntry[]>([]);
  const [loading, setLoading] = useState(true);
  const [amount, setAmount] = useState("");
  const [busy, setBusy] = useState(false);

  const load = (silent?: boolean) => {
    if (!silent) setLoading(true);
    post("needit:getWallet")
      .then((result: any) => {
        if (result) {
          setBalance(result.balance || 0);
          setLog(asArray<WalletEntry>(result.log));
        }
      })
      .catch(() => {})
      .finally(() => setLoading(false));
  };

  useEffect(() => load(), []);
  useEffect(() => load(true), [refreshTick]);

  const withdraw = () => {
    const value = Math.floor(Number(amount) || 0);
    if (value < 1 || busy) return;
    setBusy(true);
    post("needit:withdraw", { amount: value })
      .then((result: any) => {
        if (result?.error) {
          showToast(result.error, true);
        } else {
          showToast(`${money(value)} aufs Bankkonto überwiesen!`);
          setAmount("");
        }
        load(true);
      })
      .catch(() => showToast("Etwas ist schiefgelaufen.", true))
      .finally(() => setBusy(false));
  };

  return (
    <div className="absolute inset-0 flex flex-col">
      <div className="shrink-0 px-3 pt-8 pb-2">
        <h1 className="text-lg font-extrabold">Guthaben</h1>
      </div>

      <div className="flex-1 overflow-y-auto scrollbar-hide px-3 pb-3 space-y-2.5">
        {/* Guthaben-Karte */}
        <div className="rounded-2xl p-4 bg-gradient-to-br from-emerald-500 to-emerald-700 text-white shadow-lg shadow-emerald-500/20">
          <div className="flex items-center gap-2 opacity-80">
            <FiCreditCard />
            <span className="text-[0.65rem] font-semibold uppercase tracking-wider">
              Need it ? Guthaben
            </span>
          </div>
          <p className="text-3xl font-extrabold mt-2">{money(balance)}</p>
          <p className="text-[0.6rem] opacity-70 mt-1">
            Verkaufserlöse landen hier – zum Weiterkaufen oder Auszahlen.
          </p>
        </div>

        {/* Auszahlen */}
        <div className="rounded-xl p-2.5 bg-black/5 dark:bg-white/5">
          <p className="text-[0.65rem] font-bold opacity-50 uppercase tracking-wider mb-1.5">
            Aufs Bankkonto auszahlen
          </p>
          <div className="flex gap-1.5">
            <input
              type="number"
              value={amount}
              onChange={(e) => setAmount(e.target.value)}
              placeholder="Betrag in $"
              className="input !rounded-lg text-sm"
            />
            <button
              disabled={busy || !amount || Number(amount) < 1 || Number(amount) > balance}
              onClick={withdraw}
              className="btn-2 !w-auto shrink-0 px-3 !py-1.5 text-sm font-bold bg-emerald-500 hover:bg-emerald-400 text-white disabled:opacity-40"
            >
              Auszahlen
            </button>
          </div>
          {balance > 0 && (
            <button
              onClick={() => setAmount(String(balance))}
              className="text-[0.6rem] font-semibold text-emerald-600 dark:text-emerald-400 mt-1"
            >
              Alles auszahlen ({money(balance)})
            </button>
          )}
        </div>

        {/* Verlauf */}
        <div className="rounded-xl p-2.5 bg-black/5 dark:bg-white/5">
          <p className="text-[0.65rem] font-bold opacity-50 uppercase tracking-wider mb-1">
            Verlauf
          </p>

          {loading ? (
            <Spinner className="!py-3" />
          ) : log.length === 0 ? (
            <p className="text-xs opacity-50 py-2">Noch keine Bewegungen.</p>
          ) : (
            log.map((entry, index) => (
              <div key={index} className="flex items-center gap-2 py-1.5">
                {entry.amount >= 0 ? (
                  <FiArrowDownCircle className="shrink-0 text-emerald-500" />
                ) : (
                  <FiArrowUpCircle className="shrink-0 text-red-400" />
                )}
                <div className="flex-1 min-w-0">
                  <p className="text-xs font-medium truncate">{entry.label}</p>
                  <p className="text-[0.55rem] opacity-40">{timeAgo(entry.time)}</p>
                </div>
                <span
                  className={`text-xs font-bold ${
                    entry.amount >= 0 ? "text-emerald-500" : "text-red-400"
                  }`}
                >
                  {entry.amount >= 0 ? "+" : "-"}
                  {money(Math.abs(entry.amount))}
                </span>
              </div>
            ))
          )}
        </div>
      </div>
    </div>
  );
};

export default Wallet;
