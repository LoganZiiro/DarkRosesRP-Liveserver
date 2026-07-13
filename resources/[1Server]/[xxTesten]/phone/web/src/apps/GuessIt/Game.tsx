import { AnimatePresence, motion } from "framer-motion";
import { FC, useEffect, useRef, useState } from "react";
import { FiAward, FiChevronLeft, FiDelete, FiRefreshCw } from "react-icons/fi";
import { post } from "../../lib/post";
import { GuessItData } from ".";

type Mark = "hit" | "near" | "miss";

interface Row {
  word: string;
  marks: Mark[];
}

const WORD_LENGTH = 5;
const MAX_TRIES = 6;

// QWERTZ-Tastatur
const KEY_ROWS: string[][] = [
  ["Q", "W", "E", "R", "T", "Z", "U", "I", "O", "P"],
  ["A", "S", "D", "F", "G", "H", "J", "K", "L"],
  ["ENTER", "Y", "X", "C", "V", "B", "N", "M", "BACK"],
];

// Fallback-Woerter, damit das Spiel im Dev-Browser (ohne FiveM) testbar ist
const DEV_WORDS = ["APFEL", "TISCH", "BLUME", "KATZE", "STERN", "WOLKE", "PIZZA", "GEIST"];

const IS_DEV = process.env.NODE_ENV === "development";

// Gleiche Bewertung wie auf dem Server (nur fuer den Dev-Fallback)
const evalGuess = (solution: string, guess: string): Mark[] => {
  const marks: Mark[] = Array(WORD_LENGTH).fill("miss");
  const remaining: { [c: string]: number } = {};
  for (let i = 0; i < WORD_LENGTH; i++) {
    if (guess[i] === solution[i]) marks[i] = "hit";
    else remaining[solution[i]] = (remaining[solution[i]] || 0) + 1;
  }
  for (let i = 0; i < WORD_LENGTH; i++) {
    if (marks[i] !== "hit" && remaining[guess[i]] > 0) {
      marks[i] = "near";
      remaining[guess[i]]--;
    }
  }
  return marks;
};

const TILE_COLORS: { [m in Mark]: string } = {
  hit: "bg-emerald-500 border-emerald-500",
  near: "bg-amber-400 border-amber-400 text-amber-950",
  miss: "bg-zinc-700 border-zinc-700",
};

const KEY_COLORS: { [m in Mark]: string } = {
  hit: "bg-emerald-500",
  near: "bg-amber-400 text-amber-950",
  miss: "bg-zinc-800 text-zinc-500",
};

interface IGame {
  onData: (data: GuessItData) => void;
  onExit: () => void;
  onBoard: () => void;
}

const Game: FC<IGame> = ({ onData, onExit, onBoard }) => {
  const [rows, setRows] = useState<Row[]>([]);
  const [current, setCurrent] = useState("");
  const [status, setStatus] = useState<"loading" | "playing" | "won" | "lost">("loading");
  const [solution, setSolution] = useState<string | null>(null);
  const [earned, setEarned] = useState(0);
  const [shaking, setShaking] = useState(false);

  // Refs spiegeln den State fuer den Tastatur-Handler, damit schnelle
  // Eingaben (Hardware-Tastatur) keine veralteten Closure-Werte sehen.
  const currentRef = useRef("");
  const rowsRef = useRef<Row[]>([]);
  const statusRef = useRef<"loading" | "playing" | "won" | "lost">("loading");
  const busyRef = useRef(false);
  const devWord = useRef<string | null>(null);

  const updateCurrent = (next: string) => {
    currentRef.current = next;
    setCurrent(next);
  };

  const updateRows = (next: Row[]) => {
    rowsRef.current = next;
    setRows(next);
  };

  const updateStatus = (next: "loading" | "playing" | "won" | "lost") => {
    statusRef.current = next;
    setStatus(next);
  };

  const startGame = () => {
    updateRows([]);
    updateCurrent("");
    setSolution(null);
    setEarned(0);
    updateStatus("loading");

    post("guessit:start")
      .then((res: any) => {
        if (!res || !res.maxTries) return;
        updateRows(res.guesses || []);
        updateStatus("playing");
      })
      .catch(() => {
        if (IS_DEV) {
          devWord.current = DEV_WORDS[Math.floor(Math.random() * DEV_WORDS.length)];
          updateStatus("playing");
        }
      });
  };

  useEffect(() => {
    startGame();
  }, []);

  // Solange das Spielfeld offen ist, die Spielsteuerung sperren, damit die
  // Buchstaben-Eingabe den Charakter nicht laufen laesst (SetNuiFocusKeepInput(false)).
  // Beim Verlassen wird ueber "unfocus" wieder freigegeben.
  useEffect(() => {
    post("focus").catch(() => {});
    return () => {
      post("unfocus").catch(() => {});
    };
  }, []);

  const applyResult = (word: string, res: any) => {
    updateRows([...rowsRef.current, { word, marks: res.marks }]);
    updateCurrent("");

    if (res.won || res.lost) {
      setSolution(res.solution || word);
      setEarned(res.points || 0);
      if (res.data) onData(res.data);
      // Erst nach der Flip-Animation aufloesen
      setTimeout(() => {
        updateStatus(res.won ? "won" : "lost");
        busyRef.current = false;
      }, 1300);
    } else {
      setTimeout(() => {
        busyRef.current = false;
      }, 500);
    }
  };

  const submit = () => {
    const word = currentRef.current;
    if (word.length !== WORD_LENGTH) {
      setShaking(true);
      setTimeout(() => setShaking(false), 450);
      return;
    }

    busyRef.current = true;

    post("guessit:guess", { word })
      .then((res: any) => {
        if (!res || !res.ok) {
          busyRef.current = false;
          return;
        }
        applyResult(word, res);
      })
      .catch(() => {
        if (IS_DEV && devWord.current) {
          const marks = evalGuess(devWord.current, word);
          const tries = rowsRef.current.length + 1;
          const won = word === devWord.current;
          const lost = !won && tries >= MAX_TRIES;
          applyResult(word, {
            ok: true,
            marks,
            won,
            lost,
            solution: devWord.current,
            points: won ? MAX_TRIES + 1 - tries : 0,
          });
        } else {
          busyRef.current = false;
        }
      });
  };

  const onKey = (key: string) => {
    if (busyRef.current || statusRef.current !== "playing") return;
    if (key === "ENTER") {
      submit();
    } else if (key === "BACK") {
      updateCurrent(currentRef.current.slice(0, -1));
    } else if (currentRef.current.length < WORD_LENGTH) {
      updateCurrent(currentRef.current + key);
    }
  };

  // Physische Tastatur (Desktop / Dev)
  useEffect(() => {
    const handler = (e: KeyboardEvent) => {
      if (e.key === "Enter") onKey("ENTER");
      else if (e.key === "Backspace") onKey("BACK");
      else if (/^[a-zA-Z]$/.test(e.key)) onKey(e.key.toUpperCase());
    };
    window.addEventListener("keydown", handler);
    return () => window.removeEventListener("keydown", handler);
  });

  // Beste bekannte Markierung pro Buchstabe fuer die Tastatur-Faerbung
  const keyState: { [k: string]: Mark } = {};
  rows.forEach((row) => {
    row.word.split("").forEach((ch, i) => {
      const m = row.marks[i];
      const prev = keyState[ch];
      if (m === "hit" || (m === "near" && prev !== "hit") || (m === "miss" && !prev)) {
        keyState[ch] = m;
      }
    });
  });

  return (
    <div className="absolute top-0 left-0 w-full h-full overflow-hidden bg-gradient-to-b from-slate-950 via-emerald-950 to-slate-950 text-white flex flex-col px-4 pt-12 pb-4 select-none">
      {/* Header */}
      <div className="flex items-center gap-2 mb-3">
        <button
          onClick={onExit}
          className="p-2 rounded-full bg-white bg-opacity-10 hover:bg-opacity-20 transition-colors"
        >
          <FiChevronLeft />
        </button>
        <h2 className="text-lg font-bold flex-1">
          Guess it <span className="text-emerald-400">?</span>
        </h2>
        <span className="text-xs opacity-60">
          Versuch {Math.min(rows.length + 1, MAX_TRIES)}/{MAX_TRIES}
        </span>
      </div>

      {/* Raster */}
      <div className="flex-1 flex items-center justify-center">
        <div className="w-full max-w-[280px] space-y-1.5">
          {Array.from({ length: MAX_TRIES }).map((_, rowIdx) => {
            const done = rows[rowIdx];
            const isCurrent = rowIdx === rows.length && status === "playing";

            return (
              <motion.div
                key={rowIdx}
                animate={isCurrent && shaking ? "shake" : "idle"}
                variants={{
                  shake: { x: [0, -8, 8, -6, 6, -3, 0], transition: { duration: 0.4 } },
                  idle: { x: 0 },
                }}
                className="grid grid-cols-5 gap-1.5"
              >
                {Array.from({ length: WORD_LENGTH }).map((_, colIdx) => {
                  const letter = done ? done.word[colIdx] : isCurrent ? current[colIdx] : undefined;

                  if (done) {
                    return (
                      <motion.div
                        key={colIdx}
                        initial={{ rotateX: 90 }}
                        animate={{ rotateX: 0 }}
                        transition={{ delay: colIdx * 0.18, duration: 0.25 }}
                        className={`aspect-square rounded-md border-2 flex items-center justify-center text-2xl font-bold ${TILE_COLORS[done.marks[colIdx]]}`}
                      >
                        {done.word[colIdx]}
                      </motion.div>
                    );
                  }

                  return (
                    <motion.div
                      key={colIdx}
                      animate={{ scale: letter ? [1.15, 1] : 1 }}
                      transition={{ duration: 0.12 }}
                      className={`aspect-square rounded-md border-2 flex items-center justify-center text-2xl font-bold ${
                        letter ? "border-white border-opacity-50" : "border-white border-opacity-15"
                      }`}
                    >
                      {letter}
                    </motion.div>
                  );
                })}
              </motion.div>
            );
          })}
        </div>
      </div>

      {/* Tastatur */}
      <div className="space-y-1.5 mt-3">
        {KEY_ROWS.map((keyRow, i) => (
          <div key={i} className="flex gap-1 justify-center">
            {keyRow.map((key) => {
              const special = key === "ENTER" || key === "BACK";
              const color = !special && keyState[key] ? KEY_COLORS[keyState[key]] : "bg-white bg-opacity-10";

              return (
                <button
                  key={key}
                  onClick={() => onKey(key)}
                  className={`${special ? "flex-[1.6]" : "flex-1"} h-11 rounded-md font-bold text-sm flex items-center justify-center transition-colors active:bg-opacity-30 ${color}`}
                >
                  {key === "ENTER" ? (
                    <span className="text-[0.6rem]">ENTER</span>
                  ) : key === "BACK" ? (
                    <FiDelete />
                  ) : (
                    key
                  )}
                </button>
              );
            })}
          </div>
        ))}
      </div>

      {/* Ergebnis-Overlay */}
      <AnimatePresence>
        {(status === "won" || status === "lost") && (
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            className="absolute inset-0 z-40 bg-black bg-opacity-70 flex items-center justify-center px-6"
          >
            <motion.div
              initial={{ y: 30, opacity: 0 }}
              animate={{ y: 0, opacity: 1 }}
              className="w-full bg-zinc-900 rounded-2xl p-5 text-center shadow-xl"
            >
              <div className="text-4xl">{status === "won" ? "🎉" : "😵"}</div>
              <h3 className="text-xl font-bold mt-2">
                {status === "won" ? "Stark geraten!" : "Verloren!"}
              </h3>

              {/* Loesungswort */}
              {solution && (
                <div className="flex gap-1 justify-center mt-3">
                  {solution.split("").map((ch, i) => (
                    <motion.div
                      key={i}
                      initial={{ rotateX: 90 }}
                      animate={{ rotateX: 0 }}
                      transition={{ delay: 0.2 + i * 0.08 }}
                      className={`w-9 h-9 rounded-md flex items-center justify-center text-lg font-bold ${
                        status === "won" ? "bg-emerald-500" : "bg-zinc-700"
                      }`}
                    >
                      {ch}
                    </motion.div>
                  ))}
                </div>
              )}

              <p className="text-sm opacity-60 mt-3">
                {status === "won" ? (
                  <>
                    Gelöst in {rows.length} {rows.length === 1 ? "Versuch" : "Versuchen"} · +{earned}{" "}
                    {earned === 1 ? "Punkt" : "Punkte"}
                  </>
                ) : (
                  <>Alle {MAX_TRIES} Versuche verbraucht.</>
                )}
              </p>

              <button
                onClick={startGame}
                className="w-full py-3 mt-4 rounded-xl bg-emerald-500 hover:bg-emerald-400 transition-colors font-bold flex items-center justify-center gap-2"
              >
                <FiRefreshCw /> Nochmal spielen
              </button>
              <button
                onClick={onBoard}
                className="w-full py-2.5 mt-2 rounded-xl bg-white bg-opacity-10 hover:bg-opacity-20 transition-colors font-semibold flex items-center justify-center gap-2"
              >
                <FiAward /> Leaderboard
              </button>
            </motion.div>
          </motion.div>
        )}
      </AnimatePresence>
    </div>
  );
};

export default Game;
