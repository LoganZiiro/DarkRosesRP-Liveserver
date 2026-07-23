import { AnimatePresence, motion } from "framer-motion";
import { FC } from "react";
import { FaHeart } from "react-icons/fa";
import { GRADIENT, LProfile } from "./lib";
import { useLovely } from "./index";

interface IMatchOverlay {
  match: { matchId: number; profile: LProfile } | null;
  onClose: () => void;
}

const MatchOverlay: FC<IMatchOverlay> = ({ match, onClose }) => {
  const { profile, setPage } = useLovely();

  const openChat = () => {
    if (!match) return;
    setPage({ page: "chat", matchId: match.matchId, profile: match.profile });
    onClose();
  };

  return (
    <AnimatePresence>
      {match && (
        <motion.div
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          exit={{ opacity: 0 }}
          className={`absolute inset-0 z-50 ${GRADIENT} flex flex-col items-center justify-center px-6 overflow-hidden`}
        >
          {/* Schwebende Herzen im Hintergrund */}
          {[...Array(8)].map((_, index) => (
            <motion.div
              key={index}
              initial={{ y: 700, opacity: 0 }}
              animate={{ y: -100, opacity: [0, 0.5, 0] }}
              transition={{
                duration: 3 + (index % 3),
                repeat: Infinity,
                delay: index * 0.4,
              }}
              className="absolute text-white"
              style={{
                left: `${8 + index * 11}%`,
                fontSize: `${14 + (index % 4) * 8}px`,
              }}
            >
              <FaHeart />
            </motion.div>
          ))}

          <motion.p
            initial={{ scale: 0.3, opacity: 0 }}
            animate={{ scale: 1, opacity: 1 }}
            transition={{ type: "spring", stiffness: 200, damping: 12 }}
            className="text-white text-5xl mb-8 select-none"
            style={{ fontFamily: "Pacifico, cursive" }}
          >
            Es ist ein Match!
          </motion.p>

          {/* Beide Profilbilder */}
          <div className="flex items-center mb-3">
            <motion.div
              initial={{ x: -120, opacity: 0 }}
              animate={{ x: 0, opacity: 1 }}
              transition={{ type: "spring", stiffness: 150, damping: 14, delay: 0.15 }}
              className="w-24 h-24 rounded-full border-4 border-white bg-cover bg-center bg-zinc-700 shadow-xl"
              style={{
                backgroundImage: profile?.photos?.[0]
                  ? `url(${profile.photos[0]})`
                  : undefined,
              }}
            />
            <motion.div
              initial={{ scale: 0 }}
              animate={{ scale: 1 }}
              transition={{ type: "spring", stiffness: 300, delay: 0.45 }}
              className="w-10 h-10 rounded-full bg-white flex items-center justify-center text-rose-500 -mx-3 z-10 shadow-lg"
            >
              <FaHeart />
            </motion.div>
            <motion.div
              initial={{ x: 120, opacity: 0 }}
              animate={{ x: 0, opacity: 1 }}
              transition={{ type: "spring", stiffness: 150, damping: 14, delay: 0.15 }}
              className="w-24 h-24 rounded-full border-4 border-white bg-cover bg-center bg-zinc-700 shadow-xl"
              style={{
                backgroundImage: match.profile?.photos?.[0]
                  ? `url(${match.profile.photos[0]})`
                  : undefined,
              }}
            />
          </div>

          <motion.p
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            transition={{ delay: 0.5 }}
            className="text-white text-sm font-normal text-center mb-10"
          >
            Du und <span className="font-bold">{match.profile?.name}</span>{" "}
            habt euch geliked!
          </motion.p>

          <motion.div
            initial={{ y: 40, opacity: 0 }}
            animate={{ y: 0, opacity: 1 }}
            transition={{ delay: 0.6 }}
            className="w-full grid gap-2"
          >
            <button
              onClick={openChat}
              className="btn-2 bg-white text-rose-500 !p-3"
            >
              Nachricht senden 💬
            </button>
            <button
              onClick={onClose}
              className="btn-2 border border-white text-white !p-3"
            >
              Weiter swipen
            </button>
          </motion.div>
        </motion.div>
      )}
    </AnimatePresence>
  );
};

export default MatchOverlay;
