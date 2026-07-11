import { FC, useEffect, useState } from "react";
import { FaCarSide, FaGavel, FaTag } from "react-icons/fa";
import { FiBox, FiClock } from "react-icons/fi";
import {
  Listing,
  formatCountdown,
  listingTypeLabel,
  money,
  statusLabel,
  timeAgo,
} from "./lib";

// Typ-Badge (Anzeige / Sofortkauf / Auktion)
export const TypeBadge: FC<{ type: Listing["type"]; small?: boolean }> = ({
  type,
  small,
}) => {
  const styles: { [key: string]: string } = {
    ad: "bg-sky-500/15 text-sky-600 dark:text-sky-400",
    direct: "bg-emerald-500/15 text-emerald-600 dark:text-emerald-400",
    auction: "bg-amber-500/15 text-amber-600 dark:text-amber-400",
  };

  return (
    <span
      className={`inline-flex items-center gap-1 rounded-full font-semibold ${
        small ? "text-[0.55rem] px-1.5 py-0.5" : "text-[0.65rem] px-2 py-0.5"
      } ${styles[type]}`}
    >
      {type === "auction" && <FaGavel />}
      {type === "direct" && <FaTag />}
      {listingTypeLabel(type)}
    </span>
  );
};

// Status-Badge fuer eigene Anzeigen / Kaeufe
export const StatusBadge: FC<{ listing: Listing }> = ({ listing }) => {
  const colors: { [key: string]: string } = {
    active: "bg-emerald-500/15 text-emerald-600 dark:text-emerald-400",
    reserved: "bg-amber-500/15 text-amber-600 dark:text-amber-400",
    sold: "bg-sky-500/15 text-sky-600 dark:text-sky-400",
    cancelled: "bg-zinc-500/15 text-zinc-500 dark:text-zinc-400",
    expired: "bg-red-500/15 text-red-500 dark:text-red-400",
  };

  return (
    <span
      className={`inline-block rounded-full text-[0.55rem] font-semibold px-1.5 py-0.5 ${
        colors[listing.status] || colors.cancelled
      }`}
    >
      {statusLabel(listing)}
    </span>
  );
};

// Live-Countdown fuer Auktionen (tickt sekuendlich)
export const Countdown: FC<{
  endsIn: number;
  loadedAt: number;
  onExpired?: () => void;
  className?: string;
}> = ({ endsIn, loadedAt, onExpired, className }) => {
  const remaining = () =>
    Math.max(0, endsIn - Math.floor((Date.now() - loadedAt) / 1000));
  const [seconds, setSeconds] = useState(remaining());

  useEffect(() => {
    setSeconds(remaining());
    const interval = setInterval(() => {
      const value = remaining();
      setSeconds(value);
      if (value <= 0) {
        clearInterval(interval);
        onExpired && onExpired();
      }
    }, 1000);
    return () => clearInterval(interval);
  }, [endsIn, loadedAt]);

  const urgent = seconds > 0 && seconds <= 120;

  return (
    <span
      className={`inline-flex items-center gap-1 font-semibold ${
        urgent ? "text-red-500 dark:text-red-400" : ""
      } ${className || ""}`}
    >
      <FiClock className="shrink-0" />
      {formatCountdown(seconds)}
    </span>
  );
};

// Vorschaubild bzw. Platzhalter-Icon
export const ListingImage: FC<{ listing: Listing; className?: string }> = ({
  listing,
  className,
}) => {
  const [broken, setBroken] = useState(false);

  if (listing.image && !broken) {
    return (
      <img
        src={listing.image}
        onError={() => setBroken(true)}
        className={`object-cover ${className || ""}`}
      />
    );
  }

  return (
    <div
      className={`flex items-center justify-center bg-emerald-500/10 text-emerald-500 dark:text-emerald-400 ${
        className || ""
      }`}
    >
      {listing.vehicle ? (
        <FaCarSide className="text-2xl" />
      ) : (
        <FiBox className="text-2xl" />
      )}
    </div>
  );
};

// Karte im Feed / in Listen
export const ListingCard: FC<{
  listing: Listing;
  loadedAt: number;
  onClick: () => void;
  showStatus?: boolean;
}> = ({ listing, loadedAt, onClick, showStatus }) => (
  <button
    onClick={onClick}
    className="w-full flex gap-2.5 items-stretch text-left rounded-xl p-2 bg-black/5 dark:bg-white/5 hover:bg-black/10 dark:hover:bg-white/10 transition-colors"
  >
    <ListingImage
      listing={listing}
      className="w-16 h-16 shrink-0 rounded-lg overflow-hidden"
    />

    <div className="flex-1 min-w-0 flex flex-col">
      <div className="flex items-center gap-1.5">
        <TypeBadge type={listing.type} small />
        {showStatus && <StatusBadge listing={listing} />}
        {listing.mine && !showStatus && (
          <span className="text-[0.55rem] font-semibold rounded-full px-1.5 py-0.5 bg-violet-500/15 text-violet-500 dark:text-violet-400">
            Meine
          </span>
        )}
      </div>

      <p className="text-sm font-semibold truncate mt-0.5">{listing.title}</p>

      <div className="mt-auto flex items-end justify-between gap-1">
        <div>
          {listing.type === "auction" ? (
            <>
              <p className="text-emerald-600 dark:text-emerald-400 font-bold text-sm leading-tight">
                {money(listing.highestBid ?? listing.price)}
              </p>
              <p className="text-[0.6rem] opacity-50 leading-tight">
                {listing.bidCount || 0} Gebote
              </p>
            </>
          ) : (
            <p className="text-emerald-600 dark:text-emerald-400 font-bold text-sm leading-tight">
              {listing.type === "ad" && listing.price === 0
                ? "VB"
                : money(listing.price)}
            </p>
          )}
        </div>

        {listing.type === "auction" && listing.status === "active" ? (
          <Countdown
            endsIn={listing.endsIn || 0}
            loadedAt={loadedAt}
            className="text-[0.65rem]"
          />
        ) : (
          <span className="text-[0.6rem] opacity-50">
            {timeAgo(listing.createdAt)}
          </span>
        )}
      </div>
    </div>
  </button>
);

// Kleiner Lade-Spinner
export const Spinner: FC<{ className?: string }> = ({ className }) => (
  <div className={`flex justify-center py-8 ${className || ""}`}>
    <div className="w-6 h-6 rounded-full border-2 border-emerald-500 border-t-transparent animate-spin" />
  </div>
);

// Fehler-/Erfolgs-Toast innerhalb der App
export const Toast: FC<{ toast: { text: string; error?: boolean } | null }> = ({
  toast,
}) => {
  if (!toast) return null;
  return (
    <div className="absolute left-3 right-3 bottom-16 z-40 pointer-events-none">
      <div
        className={`rounded-lg px-3 py-2 text-xs font-semibold text-white text-center shadow-lg ${
          toast.error ? "bg-red-500" : "bg-emerald-600"
        }`}
      >
        {toast.text}
      </div>
    </div>
  );
};
