import { motion } from "framer-motion";
import { FC, useEffect, useState } from "react";
import { FiAward, FiChevronLeft, FiPlay } from "react-icons/fi";
import AppTemplate from "../../components/AppTemplate";
import { post } from "../../lib/post";
import Game from "./Game";

interface Entry {
  rank: number;
  name: string;
  score: number;
  me?: boolean;
}

interface SneakyData {
  best: number;
  games: number;
  rank: number | null;
  leaderboard: Entry[];
}

const EMPTY: SneakyData = { best: 0, games: 0, rank: null, leaderboard: [] };

// Mock-Daten, damit das Spiel im Dev-Browser (ohne FiveM) testbar ist
const DEV_MOCK: SneakyData = {
  best: 18,
  games: 5,
  rank: 2,
  leaderboard: [
    { rank: 1, name: "Maria Lopez", score: 41 },
    { rank: 2, name: "Du Selbst", score: 18, me: true },
    { rank: 3, name: "Jack Miller", score: 12 },
    { rank: 4, name: "Tommy Vercetti", score: 6 },
  ],
};

type Page = "menu" | "game" | "board";

const Sneaky = () => {
  const [page, setPage] = useState<Page>("menu");
  const [data, setData] = useState<SneakyData>(EMPTY);

  const loadData = () => {
    post("sneaky:getData")
      .then((result: any) => {
        if (result && result.leaderboard) setData(result);
      })
      .catch(() => {
        if (process.env.NODE_ENV === "development") setData(DEV_MOCK);
      });
  };

  useEffect(() => {
    loadData();
  }, []);

  const submitScore = (score: number) => {
    if (score <= 0) return;
    post("sneaky:submitScore", { score })
      .then((result: any) => {
        if (result && result.leaderboard) setData(result);
      })
      .catch(() => {
        if (process.env.NODE_ENV === "development") {
          setData((d) => ({ ...d, best: Math.max(d.best, score) }));
        }
      });
  };

  return (
    <AppTemplate>
      {page === "menu" && (
        <Menu data={data} onPlay={() => setPage("game")} onBoard={() => setPage("board")} />
      )}
      {page === "game" && (
        <Game best={data.best} onGameOver={submitScore} onExit={() => setPage("board")} />
      )}
      {page === "board" && <Leaderboard data={data} onBack={() => setPage("menu")} />}
    </AppTemplate>
  );
};

// Hauptmenue ------------------------------------------------------------------

const Menu: FC<{ data: SneakyData; onPlay: () => void; onBoard: () => void }> = ({
  data,
  onPlay,
  onBoard,
}) => (
  <div className="absolute top-0 left-0 w-full h-full overflow-hidden bg-gradient-to-b from-green-950 via-green-900 to-slate-900 text-white flex flex-col items-center px-6 pt-16 pb-8 select-none">
    {/* Deko-Kreise im Hintergrund */}
    <div className="absolute -top-10 -right-14 w-44 h-44 rounded-full bg-lime-400 opacity-10 pointer-events-none" />
    <div className="absolute top-32 -left-16 w-36 h-36 rounded-full bg-emerald-400 opacity-10 pointer-events-none" />
    <div className="absolute -bottom-16 right-0 w-52 h-52 rounded-full bg-green-400 opacity-10 pointer-events-none" />

    {/* Mini-Schlange als Logo */}
    <motion.div
      initial={{ y: -12, opacity: 0 }}
      animate={{ y: 0, opacity: 1 }}
      className="flex items-center gap-1 mt-2"
    >
      <div className="w-7 h-7 rounded-md bg-green-400" />
      <div className="w-7 h-7 rounded-md bg-green-500 opacity-90" />
      <div className="w-7 h-7 rounded-md bg-green-600 opacity-80" />
      <div className="w-7 h-7 rounded-full bg-gray-300 flex items-center justify-center text-[0.6rem]">
        🪚
      </div>
    </motion.div>

    <h1 className="text-4xl font-bold mt-4 tracking-wide">Sneaky</h1>
    <p className="text-xs opacity-60 mt-1 text-center">
      Friss dich lang – aber meide die Kreissägeblätter!
    </p>

    <div className="flex gap-3 mt-6 w-full">
      <div className="flex-1 bg-white bg-opacity-5 rounded-xl py-3 text-center">
        <div className="text-2xl font-bold">{data.best}</div>
        <div className="text-[0.65rem] opacity-60 uppercase tracking-wider">Rekord</div>
      </div>
      <div className="flex-1 bg-white bg-opacity-5 rounded-xl py-3 text-center">
        <div className="text-2xl font-bold">{data.rank ? `#${data.rank}` : "–"}</div>
        <div className="text-[0.65rem] opacity-60 uppercase tracking-wider">Platz</div>
      </div>
      <div className="flex-1 bg-white bg-opacity-5 rounded-xl py-3 text-center">
        <div className="text-2xl font-bold">{data.games}</div>
        <div className="text-[0.65rem] opacity-60 uppercase tracking-wider">Spiele</div>
      </div>
    </div>

    <div className="flex-1" />

    <button
      onClick={onPlay}
      className="w-full py-4 rounded-2xl bg-green-500 hover:bg-green-400 transition-colors text-lg font-bold flex items-center justify-center gap-2 shadow-lg"
    >
      <FiPlay /> Spielen
    </button>
    <button
      onClick={onBoard}
      className="w-full py-3 mt-3 rounded-2xl bg-white bg-opacity-10 hover:bg-opacity-20 transition-colors font-semibold flex items-center justify-center gap-2"
    >
      <FiAward /> Bestenliste
    </button>
  </div>
);

// Leaderboard -----------------------------------------------------------------

const RANK_STYLES: { [rank: number]: string } = {
  1: "bg-yellow-400 text-yellow-900",
  2: "bg-gray-300 text-gray-800",
  3: "bg-amber-600 text-amber-100",
};

const Leaderboard: FC<{ data: SneakyData; onBack: () => void }> = ({ data, onBack }) => {
  const inTop = data.leaderboard.some((e) => e.me);

  return (
    <div className="absolute top-0 left-0 w-full h-full overflow-hidden bg-gradient-to-b from-slate-900 via-green-950 to-slate-900 text-white flex flex-col px-4 pt-12 pb-6 select-none">
      <div className="flex items-center gap-2 mb-4">
        <button
          onClick={onBack}
          className="p-2 rounded-full bg-white bg-opacity-10 hover:bg-opacity-20 transition-colors"
        >
          <FiChevronLeft />
        </button>
        <h2 className="text-xl font-bold flex items-center gap-2">
          <FiAward className="text-yellow-400" /> Bestenliste
        </h2>
      </div>

      <div className="flex-1 overflow-y-auto space-y-2 pr-1">
        {data.leaderboard.length === 0 && (
          <div className="text-center opacity-50 text-sm mt-16">
            Noch keine Einträge.
            <br />
            Sei der Erste auf dem Thron! 👑
          </div>
        )}

        {data.leaderboard.map((entry) => (
          <motion.div
            key={entry.rank}
            initial={{ opacity: 0, y: 8 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: entry.rank * 0.04 }}
            className={`flex items-center gap-3 rounded-xl px-3 py-2.5 ${
              entry.me
                ? "bg-green-500 bg-opacity-20 ring-1 ring-green-400"
                : "bg-white bg-opacity-5"
            }`}
          >
            <span
              className={`w-8 h-8 shrink-0 rounded-full flex items-center justify-center text-sm font-bold ${
                RANK_STYLES[entry.rank] || "bg-white bg-opacity-10"
              }`}
            >
              {entry.rank}
            </span>
            <span className="flex-1 truncate text-sm font-medium">
              {entry.name}
              {entry.me && <span className="opacity-60 text-xs"> (Du)</span>}
            </span>
            <span className="font-bold">{entry.score}</span>
          </motion.div>
        ))}
      </div>

      {/* Eigene Platzierung, falls nicht in den Top 10 */}
      {!inTop && data.rank && (
        <div className="mt-3 flex items-center gap-3 rounded-xl px-3 py-2.5 bg-green-500 bg-opacity-20 ring-1 ring-green-400">
          <span className="w-8 h-8 shrink-0 rounded-full flex items-center justify-center text-sm font-bold bg-white bg-opacity-10">
            {data.rank}
          </span>
          <span className="flex-1 text-sm font-medium">Du</span>
          <span className="font-bold">{data.best}</span>
        </div>
      )}
    </div>
  );
};

export default Sneaky;
