import { FC } from "react";
import { FiStar } from "react-icons/fi";
import { IBusinessSummary, IHours, accentOf, isOpenNow } from "./lib";

// Firmen-Logo oder farbiger Buchstaben-Avatar
export const BusinessAvatar: FC<{
  business: { label: string; color: string; logo?: string | null };
  size?: string;
  textSize?: string;
}> = ({ business, size = "h-12 w-12", textSize = "text-lg" }) => {
  const accent = accentOf(business.color);
  if (business.logo) {
    return (
      <img
        src={business.logo}
        className={`${size} rounded-xl object-cover shrink-0 ring-1 ring-black/5 dark:ring-white/10`}
      />
    );
  }
  return (
    <div
      className={`${size} rounded-xl bg-gradient-to-br ${accent.grad} flex items-center justify-center shrink-0 shadow-sm`}
    >
      <span className={`${textSize} font-bold text-white select-none`}>
        {business.label.slice(0, 1).toUpperCase()}
      </span>
    </div>
  );
};

// Sterne-Anzeige (halbe Sterne ueber Fuellung)
export const Stars: FC<{ rating: number; size?: number; className?: string }> = ({
  rating,
  size = 12,
  className = "",
}) => (
  <span className={`inline-flex items-center gap-[1px] ${className}`}>
    {[1, 2, 3, 4, 5].map((i) => {
      const fill = Math.max(0, Math.min(1, rating - (i - 1)));
      return (
        <span key={i} className="relative inline-flex" style={{ width: size, height: size }}>
          <FiStar size={size} className="absolute inset-0 text-zinc-300 dark:text-zinc-600" />
          <span
            className="absolute inset-0 overflow-hidden"
            style={{ width: `${fill * 100}%` }}
          >
            <FiStar size={size} className="text-amber-400 fill-amber-400" />
          </span>
        </span>
      );
    })}
  </span>
);

// Gruener Puls-Punkt fuer besetzte Leitstellen
export const DutyDot: FC<{ active: boolean }> = ({ active }) => (
  <span className="relative inline-flex h-2 w-2">
    {active && (
      <span className="animate-ping absolute inline-flex h-full w-full rounded-full bg-emerald-400 opacity-75" />
    )}
    <span
      className={`relative inline-flex rounded-full h-2 w-2 ${
        active ? "bg-emerald-500" : "bg-zinc-400 dark:bg-zinc-600"
      }`}
    />
  </span>
);

// "Geoeffnet"/"Geschlossen"-Chip aus den Oeffnungszeiten
export const OpenBadge: FC<{ hours?: IHours | null }> = ({ hours }) => {
  const open = isOpenNow(hours);
  if (open === null) return null;
  return (
    <span
      className={`text-[10px] font-semibold px-2 py-0.5 rounded-full ${
        open
          ? "bg-emerald-500/10 text-emerald-500"
          : "bg-red-500/10 text-red-500"
      }`}
    >
      {open ? "Geöffnet" : "Geschlossen"}
    </span>
  );
};

// Leitstellen-Status als Text-Chip
export const DutyBadge: FC<{ business: IBusinessSummary }> = ({ business }) => {
  const active = business.dutyCount > 0;
  return (
    <span
      className={`inline-flex items-center gap-1.5 text-[10px] font-semibold px-2 py-0.5 rounded-full ${
        active
          ? "bg-emerald-500/10 text-emerald-500"
          : "bg-black/5 dark:bg-white/10 text-zinc-400"
      }`}
    >
      <DutyDot active={active} />
      {active
        ? `${business.dispatchLabel} besetzt`
        : `${business.dispatchLabel} nicht besetzt`}
    </span>
  );
};
