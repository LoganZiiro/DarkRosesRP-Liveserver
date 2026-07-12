import { FC, useEffect, useRef, useState } from "react";
import { AnimatePresence, motion } from "framer-motion";
import {
  FaAnchor,
  FaBell,
  FaBolt,
  FaBomb,
  FaCar,
  FaCrown,
  FaDice,
  FaFish,
  FaGem,
  FaGhost,
  FaKey,
  FaSkull,
} from "react-icons/fa";
import { post } from "../lib/post";

/*
 * Polizei-Befragung (Plug-App)
 * Wird von apps/plug/cl_plug.lua per NUI-Message gestartet und ausserhalb
 * des Handy-Rahmens mittig auf dem Bildschirm gerendert.
 *
 * Memory-Minispiel auf Zeit: Alle Paare finden -> mit etwas Glueck gibt der
 * Kunde Infos preis (z.B. Teile der Telefonnummer des Dealers).
 */

const ACCENT = "#4DA6FF";

const ICON_POOL = [
  FaCar,
  FaKey,
  FaDice,
  FaBolt,
  FaGem,
  FaSkull,
  FaAnchor,
  FaBell,
  FaBomb,
  FaCrown,
  FaFish,
  FaGhost,
];

interface IGameData {
  orderId: number;
  pairs: number;
  timeSeconds: number;
}

interface ICard {
  id: number;
  icon: number; // Index in ICON_POOL
  matched: boolean;
}

interface IInfo {
  type: "digits" | "item" | "none" | "fail";
  text?: string;
}

const shuffle = <T,>(list: T[]): T[] => {
  const arr = [...list];
  for (let i = arr.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [arr[i], arr[j]] = [arr[j], arr[i]];
  }
  return arr;
};

const buildDeck = (pairs: number): ICard[] => {
  const icons = shuffle(ICON_POOL.map((_, index) => index)).slice(0, pairs);
  const cards = [...icons, ...icons].map((icon, index) => ({
    id: index,
    icon,
    matched: false,
  }));
  return shuffle(cards);
};

type Phase = "playing" | "won" | "lost" | "result";

const PlugInterrogation = () => {
  const [visible, setVisible] = useState(false);
  const [game, setGame] = useState<IGameData | null>(null);
  const [deck, setDeck] = useState<ICard[]>([]);
  const [flipped, setFlipped] = useState<number[]>([]);
  const [phase, setPhase] = useState<Phase>("playing");
  const [timeLeft, setTimeLeft] = useState(0);
  const [info, setInfo] = useState<IInfo | null>(null);
  const deadline = useRef(0);
  const lock = useRef(false);

  /* NUI-Messages vom Client-Script */
  useEffect(() => {
    const listener = ({ data: msg }: MessageEvent) => {
      if (!msg || msg.type !== "plug:interrogate") return;

      const data: IGameData = msg.data;
      setGame(data);
      setDeck(buildDeck(Math.max(2, Math.min(12, data.pairs))));
      setFlipped([]);
      setInfo(null);
      setPhase("playing");
      setTimeLeft(data.timeSeconds);
      deadline.current = Date.now() + data.timeSeconds * 1000;
      lock.current = false;
      setVisible(true);
    };
    window.addEventListener("message", listener);
    return () => window.removeEventListener("message", listener);
  }, []);

  const close = () => {
    setVisible(false);
    post("plug:interrogationClose").catch(() => {});
  };

  /* Ergebnis an den Server melden */
  const finish = (success: boolean) => {
    setPhase(success ? "won" : "lost");
    post("plug:interrogationResult", { success })
      .then((res: any) => {
        setInfo(res?.info || { type: "fail" });
        setPhase("result");
      })
      .catch(() => {
        setInfo({ type: "fail" });
        setPhase("result");
      });
  };

  /* Timer */
  useEffect(() => {
    if (!visible || phase !== "playing") return;

    const timer = setInterval(() => {
      const left = Math.max(0, (deadline.current - Date.now()) / 1000);
      setTimeLeft(left);
      if (left <= 0) {
        clearInterval(timer);
        finish(false);
      }
    }, 100);
    return () => clearInterval(timer);
  }, [visible, phase]);

  /* Escape = abbrechen (zaehlt als Misserfolg, die Chance ist verbraucht) */
  useEffect(() => {
    if (!visible) return;
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") {
        if (phase === "playing") {
          finish(false);
        } else if (phase === "result") {
          close();
        }
      }
    };
    window.addEventListener("keyup", onKey);
    return () => window.removeEventListener("keyup", onKey);
  }, [visible, phase]);

  const flipCard = (index: number) => {
    if (phase !== "playing" || lock.current) return;
    if (deck[index].matched || flipped.includes(index)) return;

    const nowFlipped = [...flipped, index];
    setFlipped(nowFlipped);
    if (nowFlipped.length < 2) return;

    const [a, b] = nowFlipped;
    if (deck[a].icon === deck[b].icon) {
      const newDeck = deck.map((card, i) =>
        i === a || i === b ? { ...card, matched: true } : card
      );
      setDeck(newDeck);
      setFlipped([]);
      if (newDeck.every((card) => card.matched)) {
        finish(true);
      }
    } else {
      lock.current = true;
      setTimeout(() => {
        setFlipped([]);
        lock.current = false;
      }, 700);
    }
  };

  if (!visible || !game) return null;

  const total = game.timeSeconds || 1;
  const timerPct = Math.max(0, Math.min(100, (timeLeft / total) * 100));
  const critical = timeLeft <= total * 0.25;

  return (
    <AnimatePresence>
      <motion.div
        className="fixed inset-0 z-[70] flex items-center justify-center bg-black/50"
        initial={{ opacity: 0 }}
        animate={{ opacity: 1 }}
        exit={{ opacity: 0 }}
        transition={{ duration: 0.18 }}
      >
        <motion.div
          initial={{ scale: 0.92, opacity: 0 }}
          animate={{ scale: 1, opacity: 1 }}
          transition={{ duration: 0.18 }}
          className="relative w-[400px] max-w-[92vw] rounded-xl p-5 bg-[#070B10] border border-[#4DA6FF] border-opacity-25 text-white"
          style={{ boxShadow: "0 0 40px rgba(77,166,255,0.15)" }}
        >
          {/* Dezenter blauer Schimmer */}
          <div
            className="absolute inset-0 rounded-xl pointer-events-none"
            style={{
              background:
                "radial-gradient(circle at 50% 0%, rgba(77,166,255,0.10) 0%, transparent 60%)",
            }}
          />

          {/* Kopfzeile */}
          <div className="relative flex items-center justify-between mb-3 select-none">
            <div>
              <p
                className="font-mono text-sm tracking-[0.3em]"
                style={{ color: ACCENT }}
              >
                BEFRAGUNG
              </p>
              <p className="font-mono text-[9px] text-zinc-500 mt-0.5">
                Finde alle Paare, bevor der Zeuge dicht macht.
              </p>
            </div>
            {phase === "playing" && (
              <span
                className={`font-mono text-lg ${
                  critical ? "text-red-400" : "text-white"
                }`}
              >
                {Math.ceil(timeLeft)}s
              </span>
            )}
          </div>

          {/* Zeitbalken */}
          {phase === "playing" && (
            <div className="relative w-full h-1.5 rounded-full bg-[#0D141C] overflow-hidden mb-4">
              <div
                className="h-full rounded-full"
                style={{
                  width: `${timerPct}%`,
                  background: critical ? "#F87171" : ACCENT,
                  boxShadow: `0 0 8px ${critical ? "#F87171" : ACCENT}99`,
                  transition: "width 0.1s linear",
                }}
              />
            </div>
          )}

          {/* Spielfeld */}
          {phase !== "result" && (
            <div className="relative grid grid-cols-4 gap-2">
              {deck.map((card, index) => {
                const isOpen = card.matched || flipped.includes(index);
                const Icon = ICON_POOL[card.icon];
                return (
                  <div
                    key={card.id}
                    onClick={() => flipCard(index)}
                    className="aspect-square rounded-md cursor-pointer select-none"
                    style={{ perspective: "300px" }}
                  >
                    <div
                      className="relative w-full h-full"
                      style={{
                        transformStyle: "preserve-3d",
                        transition: "transform 0.25s",
                        transform: isOpen ? "rotateY(180deg)" : "rotateY(0deg)",
                      }}
                    >
                      {/* Rueckseite (verdeckt) */}
                      <div
                        className="absolute inset-0 rounded-md flex items-center justify-center bg-[#0D141C] border border-[#4DA6FF] border-opacity-20 hover:border-opacity-50"
                        style={{ backfaceVisibility: "hidden" }}
                      >
                        <span
                          className="font-mono text-[10px] opacity-30"
                          style={{ color: ACCENT }}
                        >
                          ?
                        </span>
                      </div>
                      {/* Vorderseite (aufgedeckt) */}
                      <div
                        className={`absolute inset-0 rounded-md flex items-center justify-center border ${
                          card.matched
                            ? "bg-[#4DA6FF] bg-opacity-20 border-[#4DA6FF] border-opacity-60"
                            : "bg-[#0D141C] border-[#4DA6FF] border-opacity-40"
                        }`}
                        style={{
                          backfaceVisibility: "hidden",
                          transform: "rotateY(180deg)",
                        }}
                      >
                        <Icon className="text-lg" style={{ color: ACCENT }} />
                      </div>
                    </div>
                  </div>
                );
              })}

              {/* Zwischenstatus, wenn das Ergebnis vom Server geladen wird */}
              {(phase === "won" || phase === "lost") && (
                <div className="absolute inset-0 flex items-center justify-center rounded-md bg-black/60">
                  <p className="font-mono text-xs text-zinc-300 animate-pulse">
                    {phase === "won" ? "Der Zeuge ueberlegt..." : "..."}
                  </p>
                </div>
              )}
            </div>
          )}

          {/* Ergebnis */}
          {phase === "result" && info && (
            <div className="relative py-6 text-center select-none">
              {info.type === "digits" && (
                <>
                  <p className="font-mono text-[10px] tracking-[0.25em] text-zinc-400 uppercase mb-3">
                    Der Zeuge erinnert sich an Teile der Nummer
                  </p>
                  <p
                    className="font-mono text-xl tracking-widest"
                    style={{ color: ACCENT, textShadow: `0 0 12px ${ACCENT}66` }}
                  >
                    {info.text}
                  </p>
                </>
              )}
              {info.type === "item" && (
                <>
                  <p className="font-mono text-[10px] tracking-[0.25em] text-zinc-400 uppercase mb-3">
                    Der Zeuge packt aus
                  </p>
                  <p className="font-mono text-base text-white">
                    Er wollte <span style={{ color: ACCENT }}>{info.text}</span>{" "}
                    kaufen.
                  </p>
                </>
              )}
              {info.type === "none" && (
                <p className="font-mono text-sm text-zinc-400">
                  Der Zeuge weiss nichts Verwertbares.
                </p>
              )}
              {info.type === "fail" && (
                <p className="font-mono text-sm text-zinc-400">
                  Der Zeuge schweigt.
                </p>
              )}
            </div>
          )}

          {/* Fusszeile */}
          <div className="relative flex justify-center mt-4">
            {phase === "result" ? (
              <div
                onClick={close}
                className="px-6 py-1.5 rounded-md font-mono text-xs cursor-pointer select-none bg-[#4DA6FF] text-black hover:bg-opacity-80"
              >
                Schliessen
              </div>
            ) : (
              <div
                onClick={() => phase === "playing" && finish(false)}
                className="px-4 py-1 rounded-md font-mono text-[10px] text-zinc-500 cursor-pointer select-none border border-[#4DA6FF] border-opacity-10 hover:border-opacity-30"
              >
                Abbrechen (ESC)
              </div>
            )}
          </div>
        </motion.div>
      </motion.div>
    </AnimatePresence>
  );
};

export default PlugInterrogation;
