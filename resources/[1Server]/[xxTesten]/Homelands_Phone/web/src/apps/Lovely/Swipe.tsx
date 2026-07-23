import {
  animate,
  motion,
  useMotionValue,
  useTransform,
} from "framer-motion";
import { FC, useEffect, useState } from "react";
import {
  FaBriefcase,
  FaChevronDown,
  FaChevronUp,
  FaHeart,
  FaHeartBroken,
  FaStar,
  FaTimes,
  FaUndo,
} from "react-icons/fa";
import { post } from "../../lib/post";
import MatchOverlay from "./MatchOverlay";
import { InterestChips } from "./components";
import { GRADIENT, LProfile } from "./lib";
import { useLovely } from "./index";

const Swipe = () => {
  const { profile } = useLovely();
  const [deck, setDeck] = useState<LProfile[] | null>(null);
  const [superlikes, setSuperlikes] = useState<number>(
    profile?.superlikesLeft ?? 0
  );
  const [lastSwiped, setLastSwiped] = useState<LProfile | null>(null);
  const [match, setMatch] = useState<any>(null);
  const [requested, setRequested] = useState<string | null>(null);
  const [toast, setToast] = useState("");

  const loadDeck = () => {
    setDeck(null);
    post("lovely:getDeck")
      .then((data: any) => setDeck(Array.isArray(data) ? data : []))
      .catch(() => setDeck([]));
  };

  useEffect(loadDeck, []);

  useEffect(() => {
    if (!toast) return;
    const timeout = setTimeout(() => setToast(""), 2500);
    return () => clearTimeout(timeout);
  }, [toast]);

  const commitSwipe = (target: LProfile, action: string) => {
    setRequested(null);
    setDeck((d) => (d || []).filter((p) => p.id !== target.id));
    setLastSwiped(target);

    post("lovely:swipe", { targetId: target.id, action })
      .then((result: any) => {
        if (!result) return;
        if (typeof result.superlikesLeft === "number") {
          setSuperlikes(result.superlikesLeft);
        }
        if (result.error) setToast(result.error);
        if (result.match) setMatch(result.match);
      })
      .catch(() => {});
  };

  const requestSwipe = (action: string) => {
    if (!deck || deck.length < 1 || requested) return;
    if (action === "superlike" && superlikes <= 0) {
      setToast("Keine Super-Likes mehr für heute ⭐");
      return;
    }
    setRequested(action);
  };

  const rewind = async () => {
    if (!lastSwiped) return;
    const target = lastSwiped;

    const result = await post("lovely:rewind", { targetId: target.id }).catch(
      () => false
    );

    if (result) {
      setDeck((d) => [target, ...(d || [])]);
      setLastSwiped(null);

      // Super-Like ggf. zurueckerstatten
      post("lovely:getProfile")
        .then((p: any) => {
          if (typeof p?.superlikesLeft === "number") {
            setSuperlikes(p.superlikesLeft);
          }
        })
        .catch(() => {});
    } else {
      setToast("Rewind nicht möglich");
    }
  };

  const top = deck && deck.length > 0 ? deck[0] : null;
  const second = deck && deck.length > 1 ? deck[1] : null;

  return (
    <div className="w-full h-full flex flex-col px-3 pt-1 pb-2">
      {/* Karten-Stapel */}
      <div className="relative flex-1">
        {deck === null ? (
          <EmptyState loading />
        ) : deck.length < 1 ? (
          <EmptyState onRefresh={loadDeck} />
        ) : (
          <>
            {second && (
              <div className="absolute inset-0 scale-[0.96] translate-y-2">
                <StaticCard profile={second} />
              </div>
            )}
            <Card
              key={top!.id}
              profile={top!}
              requested={requested}
              superlikeAllowed={superlikes > 0}
              onCommit={(action) => commitSwipe(top!, action)}
              onBlockedSuperlike={() =>
                setToast("Keine Super-Likes mehr für heute ⭐")
              }
            />
          </>
        )}

        {/* Toast */}
        {toast && (
          <div className="absolute top-2 left-1/2 -translate-x-1/2 z-30 px-3 py-1.5 rounded-full bg-black bg-opacity-80 text-white text-xs whitespace-nowrap">
            {toast}
          </div>
        )}
      </div>

      {/* Aktions-Buttons */}
      <div className="flex items-center justify-center gap-3 pt-3 pb-1">
        <ActionButton
          onClick={rewind}
          disabled={!lastSwiped}
          className="w-10 h-10 text-yellow-500 text-base"
        >
          <FaUndo />
        </ActionButton>
        <ActionButton
          onClick={() => requestSwipe("nope")}
          disabled={!top}
          className="w-14 h-14 text-red-500 text-2xl"
        >
          <FaTimes />
        </ActionButton>
        <ActionButton
          onClick={() => requestSwipe("superlike")}
          disabled={!top}
          className="w-10 h-10 text-sky-500 text-base relative"
        >
          <FaStar />
          <span className="absolute -top-1 -right-1 w-4 h-4 flex items-center justify-center rounded-full bg-sky-500 text-white text-[0.55rem]">
            {superlikes}
          </span>
        </ActionButton>
        <ActionButton
          onClick={() => requestSwipe("like")}
          disabled={!top}
          className="w-14 h-14 text-emerald-500 text-2xl"
        >
          <FaHeart />
        </ActionButton>
      </div>

      <MatchOverlay
        match={match}
        onClose={() => setMatch(null)}
      />
    </div>
  );
};

// Oberste Karte mit Drag-Gesten
interface ICard {
  profile: LProfile;
  requested: string | null;
  superlikeAllowed: boolean;
  onCommit: (action: string) => void;
  onBlockedSuperlike: () => void;
}

const Card: FC<ICard> = ({
  profile,
  requested,
  superlikeAllowed,
  onCommit,
  onBlockedSuperlike,
}) => {
  const x = useMotionValue(0);
  const y = useMotionValue(0);
  const rotate = useTransform(x, [-200, 200], [-18, 18]);
  const likeOpacity = useTransform(x, [30, 110], [0, 1]);
  const nopeOpacity = useTransform(x, [-110, -30], [1, 0]);
  const superOpacity = useTransform(y, [-130, -50], [1, 0]);
  const [details, setDetails] = useState(false);
  const [flying, setFlying] = useState(false);

  const flyOut = (action: string) => {
    if (flying) return;
    setFlying(true);

    if (action === "superlike") {
      animate(x, 0, { duration: 0.3 });
      animate(y, -750, {
        duration: 0.35,
        onComplete: () => onCommit(action),
      });
    } else {
      const targetX = action === "like" ? 550 : -550;
      animate(y, y.get() * 1.5, { duration: 0.3 });
      animate(x, targetX, {
        duration: 0.3,
        onComplete: () => onCommit(action),
      });
    }
  };

  // Button-Aktionen aus dem Parent
  useEffect(() => {
    if (requested) flyOut(requested);
  }, [requested]);

  const handleDragEnd = (_: any, info: any) => {
    if (info.offset.x > 100) {
      flyOut("like");
    } else if (info.offset.x < -100) {
      flyOut("nope");
    } else if (info.offset.y < -110) {
      if (superlikeAllowed) {
        flyOut("superlike");
      } else {
        onBlockedSuperlike();
        snapBack();
      }
    } else {
      snapBack();
    }
  };

  const snapBack = () => {
    animate(x, 0, { type: "spring", stiffness: 400, damping: 25 });
    animate(y, 0, { type: "spring", stiffness: 400, damping: 25 });
  };

  return (
    <motion.div
      drag={!details && !flying}
      onDragEnd={handleDragEnd}
      style={{ x, y, rotate }}
      className="absolute inset-0 cursor-grab active:cursor-grabbing z-10"
    >
      <StaticCard
        profile={profile}
        details={details}
        setDetails={setDetails}
        interactive
      />

      {/* Stempel */}
      <motion.div
        style={{ opacity: likeOpacity }}
        className="absolute top-6 left-4 border-4 border-emerald-400 text-emerald-400 text-3xl font-bold px-3 py-1 rounded-lg -rotate-[15deg] select-none"
      >
        MAG ICH
      </motion.div>
      <motion.div
        style={{ opacity: nopeOpacity }}
        className="absolute top-6 right-4 border-4 border-red-500 text-red-500 text-3xl font-bold px-3 py-1 rounded-lg rotate-[15deg] select-none"
      >
        NEIN
      </motion.div>
      <motion.div
        style={{ opacity: superOpacity }}
        className="absolute bottom-24 left-1/2 -translate-x-1/2 border-4 border-sky-400 text-sky-400 text-2xl font-bold px-3 py-1 rounded-lg -rotate-[10deg] select-none whitespace-nowrap"
      >
        SUPER-LIKE
      </motion.div>
    </motion.div>
  );
};

// Karten-Optik (auch fuer die Karte darunter)
interface IStaticCard {
  profile: LProfile;
  details?: boolean;
  setDetails?: (open: boolean) => void;
  interactive?: boolean;
}

export const StaticCard: FC<IStaticCard> = ({
  profile,
  details,
  setDetails,
  interactive,
}) => {
  const [photoIndex, setPhotoIndex] = useState(0);
  const photos = profile.photos || [];
  const photo = photos[photoIndex];

  const prevPhoto = (e: any) => {
    e.stopPropagation();
    setPhotoIndex((i) => Math.max(0, i - 1));
  };

  const nextPhoto = (e: any) => {
    e.stopPropagation();
    setPhotoIndex((i) => Math.min(photos.length - 1, i + 1));
  };

  return (
    <div className="w-full h-full rounded-2xl overflow-hidden shadow-xl relative bg-zinc-800 select-none">
      {/* Foto */}
      {photo ? (
        <div
          className="absolute inset-0 bg-cover bg-center"
          style={{ backgroundImage: `url(${photo})` }}
        />
      ) : (
        <div
          className={`absolute inset-0 ${GRADIENT} flex items-center justify-center`}
        >
          <p className="text-white text-7xl font-bold opacity-80">
            {profile.name?.[0]?.toUpperCase()}
          </p>
        </div>
      )}

      {/* Foto-Fortschritt */}
      {photos.length > 1 && (
        <div className="absolute top-2 left-2 right-2 flex gap-1 z-10">
          {photos.map((_, index) => (
            <div
              key={index}
              className={`flex-1 h-1 rounded-full ${
                index === photoIndex ? "bg-white" : "bg-white bg-opacity-30"
              }`}
            />
          ))}
        </div>
      )}

      {/* Tap-Zonen zum Foto-Wechseln */}
      {interactive && photos.length > 1 && !details && (
        <>
          <div className="absolute top-0 left-0 w-1/2 h-2/3" onClick={prevPhoto} />
          <div className="absolute top-0 right-0 w-1/2 h-2/3" onClick={nextPhoto} />
        </>
      )}

      {/* Super-Like Hinweis */}
      {profile.superliked_me && (
        <div className="absolute top-6 left-1/2 -translate-x-1/2 z-10 flex items-center gap-1 px-2.5 py-1 rounded-full bg-sky-500 text-white text-xs shadow-md whitespace-nowrap">
          <FaStar className="text-[0.6rem]" /> Hat dir ein Super-Like geschickt
        </div>
      )}

      {/* Unterer Verlauf mit Infos */}
      <div className="absolute bottom-0 left-0 right-0 bg-gradient-to-t from-black via-black/60 to-transparent pt-16 pb-3 px-4 text-white">
        <div className="flex items-end justify-between">
          <div className="min-w-0">
            <p className="text-2xl font-bold truncate">
              {profile.name}, {profile.age}
              {profile.online && (
                <span className="inline-block w-2.5 h-2.5 rounded-full bg-emerald-400 ml-2 mb-0.5" />
              )}
            </p>
            {profile.job && (
              <p className="text-xs opacity-80 font-normal flex items-center gap-1.5 mt-0.5 truncate">
                <FaBriefcase className="flex-none" /> {profile.job}
              </p>
            )}
            {profile.interests?.length > 0 && !details && (
              <div className="mt-1.5">
                <InterestChips interests={profile.interests.slice(0, 3)} light />
              </div>
            )}
          </div>

          {interactive && setDetails && (
            <button
              onClick={(e) => {
                e.stopPropagation();
                setDetails(!details);
              }}
              className="flex-none w-8 h-8 rounded-full bg-white bg-opacity-20 flex items-center justify-center text-sm ml-2"
            >
              {details ? <FaChevronDown /> : <FaChevronUp />}
            </button>
          )}
        </div>
      </div>

      {/* Detail-Ansicht */}
      {details && (
        <div className="absolute inset-x-0 bottom-0 top-1/3 bg-white dark:bg-zinc-900 text-zinc-900 dark:text-white rounded-t-2xl p-4 overflow-y-auto scrollbar-hide z-20">
          <p className="text-xl font-bold">
            {profile.name}, {profile.age}
          </p>
          {profile.job && (
            <p className="text-sm opacity-70 font-normal flex items-center gap-1.5 mt-1">
              <FaBriefcase /> {profile.job}
            </p>
          )}
          {profile.bio && (
            <>
              <p className="text-sm mt-3 mb-1 opacity-50">Über mich</p>
              <p className="text-sm font-normal whitespace-pre-wrap">
                {profile.bio}
              </p>
            </>
          )}
          {profile.interests?.length > 0 && (
            <>
              <p className="text-sm mt-3 mb-1.5 opacity-50">Interessen</p>
              <InterestChips interests={profile.interests} />
            </>
          )}
        </div>
      )}
    </div>
  );
};

const ActionButton: FC<{
  onClick: () => void;
  disabled?: boolean;
  className?: string;
}> = ({ onClick, disabled, className, children }) => (
  <button
    onClick={onClick}
    disabled={disabled}
    className={`rounded-full bg-white dark:bg-zinc-800 shadow-lg flex items-center justify-center transition-all hover:scale-110 active:scale-95 disabled:opacity-30 disabled:hover:scale-100 ${className}`}
  >
    {children}
  </button>
);

const EmptyState: FC<{ loading?: boolean; onRefresh?: () => void }> = ({
  loading,
  onRefresh,
}) => (
  <div className="w-full h-full rounded-2xl border-2 border-dashed border-black dark:border-white !border-opacity-10 flex flex-col items-center justify-center gap-3 px-6">
    {loading ? (
      <motion.div
        animate={{ scale: [1, 1.2, 1] }}
        transition={{ repeat: Infinity, duration: 1 }}
        className="text-rose-500 text-4xl"
      >
        <FaHeart />
      </motion.div>
    ) : (
      <>
        <FaHeartBroken className="text-4xl opacity-30" />
        <p className="text-sm opacity-60 font-normal text-center">
          Gerade niemand Neues in deiner Nähe. Schau später wieder vorbei oder
          passe deine Suchfilter an.
        </p>
        <button
          onClick={onRefresh}
          className={`btn-2 ${GRADIENT} text-white !w-fit !px-5 !py-2 text-sm`}
        >
          Erneut suchen
        </button>
      </>
    )}
  </div>
);

export default Swipe;
