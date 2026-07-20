import { CircularProgress } from "@mui/material";
import { FC } from "react";
import { FaRegStar, FaStar, FaStarHalfAlt, FaWallet } from "react-icons/fa";
import { useCore } from "../../providers/CoreProvider";
import { formatCurrency, getPrice, IStoreApp } from "./lib";
import { useStore } from "./index";

// Sterne-Anzeige (mit halben Sternen)
export const Stars: FC<{ value: number; className?: string }> = ({
  value,
  className,
}) => (
  <div className={`flex items-center gap-[1px] ${className || ""}`}>
    {[1, 2, 3, 4, 5].map((i) => {
      if (value >= i - 0.25) return <FaStar key={i} />;
      if (value >= i - 0.75) return <FaStarHalfAlt key={i} />;
      return <FaRegStar key={i} />;
    })}
  </div>
);

// Sterne-Auswahl fuer eigene Bewertung
export const StarPicker: FC<{
  value: number;
  onChange: (value: number) => void;
}> = ({ value, onChange }) => (
  <div className="flex justify-center gap-2 py-2 text-3xl">
    {[1, 2, 3, 4, 5].map((i) => (
      <button
        key={i}
        onClick={() => onChange(i)}
        className={`transition-all outline-none hover:scale-110 ${
          i <= value ? "text-amber-400" : "opacity-20"
        }`}
      >
        <FaStar />
      </button>
    ))}
  </div>
);

// Guthaben-Chip im Header
export const BalanceChip: FC = () => {
  const { balance, balanceEnabled } = useStore();

  if (!balanceEnabled) return null;

  return (
    <div className="flex items-center gap-1.5 bg-black/5 dark:bg-white/10 rounded-full px-3 py-1 text-xs font-semibold select-none">
      <FaWallet className="text-blue-500" />
      {formatCurrency(balance)}
    </div>
  );
};

// Laden / Preis / Installiert Button (Apple-Style Pill)
export const PillButton: FC<{ app: IStoreApp }> = ({ app }) => {
  const { locales } = useCore();
  const { installed, purchased, balanceEnabled, install, isInstalling } =
    useStore();

  const price = getPrice(app);
  const isInstalled = installed.includes(app.id);
  const installing = isInstalling(app.id);
  const paid = balanceEnabled && price > 0 && !purchased.includes(app.id);

  if (installing) {
    return (
      <span className="flex items-center justify-center w-[4.5rem] h-7 shrink-0">
        <CircularProgress size="14pt" />
      </span>
    );
  }

  if (isInstalled) {
    return (
      <span className="flex items-center justify-center min-w-[4.5rem] h-7 px-3 shrink-0 rounded-full bg-black/5 dark:bg-white/10 text-[0.65rem] font-bold uppercase tracking-wide opacity-60 select-none">
        {locales?.storeInstalled || "Installiert"}
      </span>
    );
  }

  return (
    <button
      onClick={(e) => {
        e.stopPropagation();
        install(app);
      }}
      className="flex items-center justify-center min-w-[4.5rem] h-7 px-3 shrink-0 rounded-full bg-blue-500 hover:bg-blue-600 text-white text-[0.7rem] font-bold uppercase tracking-wide transition-colors outline-none select-none"
    >
      {paid ? formatCurrency(price) : locales?.install || "Laden"}
    </button>
  );
};
