import { motion } from "framer-motion";
import { FC, useEffect, useState } from "react";
import { FiAward, FiChevronLeft, FiPlay } from "react-icons/fi";
import AppTemplate from "../../components/AppTemplate";
import { post } from "../../lib/post";
import Game from "./Game";

export interface Entry {
  rank: number;
  name: string;
  points: number;
  wins: number;
  // Kommt vom Lua-Server: bei 0 Siegen fehlt der Key komplett (undefined statt null)
  avg?: number | null;
  me?: boolean;
}

export interface GuessItData {
  points: number;
  wins: number;
  losses: number;
  best: number;
  avg?: number | null;
  rank?: number | null;
  leaderboard: Entry[];
}

const EMPTY: GuessItData = {
  points: 0,
  wins: 0,
  losses: 0,
  best: 0,
  avg: null,
  rank: null,
  leaderboard: [],
};

// Mock-Daten, damit die App im Dev-Browser (ohne FiveM) testbar ist
const DEV_MOCK: GuessItData = {
  points: 14,
  wins: 4,
  losses: 1,
  best: 2,
  avg: 3.5,
  rank: 2,
  leaderboard: [
    { rank: 1, name: "Maria Lopez", points: 22, wins: 6, avg: 3.2 },
    { rank: 2, name: "Du Selbst", points: 14, wins: 4, avg: 3.5, me: true },
    { rank: 3, name: "Jack Miller", points: 9, wins: 3, avg: 4.0 },
    // Ohne avg-Key: so liefert es der Lua-Server bei 0 Siegen (nil verschwindet im JSON)
    { rank: 4, name: "Tommy Vercetti", points: 0, wins: 0 },
  ],
};

type Page = "menu" | "game" | "board";

const GuessIt = () => {
  const [page, setPage] = useState<Page>("menu");
  const [data, setData] = useState<GuessItData>(EMPTY);

  const loadData = () => {
    post("guessit:getData")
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

  return (
    <AppTemplate>
      {page === "menu" && (
        <Menu data={data} onPlay={() => setPage("game")} onBoard={() => setPage("board")} />
      )}
      {page === "game" && (
        <Game
          onData={(d: GuessItData) => setData(d)}
          onExit={() => setPage("menu")}
          onBoard={() => setPage("board")}
        />
      )}
      {page === "board" && <Leaderboard data={data} onBack={() => setPage("menu")} />}
    </AppTemplate>
  );
};

// Hauptmenue ------------------------------------------------------------------

// Mini-Logo: Kacheln wie im Spiel
const LOGO_TILES: { letter: string; color: string }[] = [
  { letter: "G", color: "bg-emerald-500" },
  { letter: "U", color: "bg-zinc-700" },
  { letter: "E", color: "bg-amber-400 text-amber-950" },
  { letter: "S", color: "bg-zinc-700" },
  { letter: "S", color: "bg-emerald-500" },
];

const Menu: FC<{ data: GuessItData; onPlay: () => void; onBoard: () => void }> = ({
  data,
  onPlay,
  onBoard,
}) => (
  <div className="absolute top-0 left-0 w-full h-full overflow-hidden bg-gradient-to-b from-emerald-950 via-slate-900 to-slate-950 text-white flex flex-col items-center px-6 pt-16 pb-8 select-none">
    {/* Deko-Kreise im Hintergrund */}
    <div className="absolute -top-10 -right-14 w-44 h-44 rounded-full bg-emerald-400 opacity-10 pointer-events-none" />
    <div className="absolute top-32 -left-16 w-36 h-36 rounded-full bg-amber-400 opacity-10 pointer-events-none" />
    <div className="absolute -bottom-16 right-0 w-52 h-52 rounded-full bg-teal-400 opacity-10 pointer-events-none" />

    {/* Logo: Buchstaben-Kacheln */}
    <motion.div
      initial={{ y: -12, opacity: 0 }}
      animate={{ y: 0, opacity: 1 }}
      className="flex gap-1.5 mt-2"
    >
      {LOGO_TILES.map((tile, i) => (
        <motion.div
          key={i}
          initial={{ rotateX: 90 }}
          animate={{ rotateX: 0 }}
          transition={{ delay: 0.15 + i * 0.1 }}
          className={`w-9 h-9 rounded-md flex items-center justify-center text-lg font-bold ${tile.color}`}
        >
          {tile.letter}
        </motion.div>
      ))}
    </motion.div>

    <h1 className="text-4xl font-bold mt-4 tracking-wide">
      Guess it <span className="text-emerald-400">?</span>
    </h1>
    <p className="text-xs opacity-60 mt-1 text-center">
      Errate das Wort in 6 Versuchen!
    </p>

    <div className="flex gap-3 mt-6 w-full">
      <div className="flex-1 bg-white bg-opacity-5 rounded-xl py-3 text-center">
        <div className="text-2xl font-bold">{data.points}</div>
        <div className="text-[0.65rem] opacity-60 uppercase tracking-wider">Punkte</div>
      </div>
      <div className="flex-1 bg-white bg-opacity-5 rounded-xl py-3 text-center">
        <div className="text-2xl font-bold">{data.rank ? `#${data.rank}` : "–"}</div>
        <div className="text-[0.65rem] opacity-60 uppercase tracking-wider">Platz</div>
      </div>
      <div className="flex-1 bg-white bg-opacity-5 rounded-xl py-3 text-center">
        <div className="text-2xl font-bold">{data.wins}</div>
        <div className="text-[0.65rem] opacity-60 uppercase tracking-wider">Siege</div>
      </div>
    </div>

    {data.avg != null && (
      <p className="text-xs opacity-50 mt-3">
        Ø {data.avg.toFixed(1)} Versuche pro Sieg
        {data.best > 0 && <> · Bestwert: {data.best}</>}
      </p>
    )}

    <div className="flex-1" />

    <button
      onClick={onPlay}
      className="w-full py-4 rounded-2xl bg-emerald-500 hover:bg-emerald-400 transition-colors text-lg font-bold flex items-center justify-center gap-2 shadow-lg"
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

const Leaderboard: FC<{ data: GuessItData; onBack: () => void }> = ({ data, onBack }) => {
  const inTop = data.leaderboard.some((e) => e.me);

  return (
    <div className="absolute top-0 left-0 w-full h-full overflow-hidden bg-gradient-to-b from-slate-950 via-emerald-950 to-slate-950 text-white flex flex-col px-4 pt-12 pb-6 select-none">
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
                ? "bg-emerald-500 bg-opacity-20 ring-1 ring-emerald-400"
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
            <span className="flex-1 min-w-0">
              <span className="block truncate text-sm font-medium">
                {entry.name}
                {entry.me && <span className="opacity-60 text-xs"> (Du)</span>}
              </span>
              <span className="block text-[0.7rem] opacity-60">
                {entry.wins} {entry.wins === 1 ? "Sieg" : "Siege"}
                {entry.avg != null && <> · Ø {entry.avg.toFixed(1)} Versuche</>}
              </span>
            </span>
            <span className="text-right shrink-0">
              <span className="block font-bold">{entry.points}</span>
              <span className="block text-[0.65rem] opacity-60 uppercase">Punkte</span>
            </span>
          </motion.div>
        ))}
      </div>

      {/* Eigene Platzierung, falls nicht in den Top 10 */}
      {!inTop && data.rank && (
        <div className="mt-3 flex items-center gap-3 rounded-xl px-3 py-2.5 bg-emerald-500 bg-opacity-20 ring-1 ring-emerald-400">
          <span className="w-8 h-8 shrink-0 rounded-full flex items-center justify-center text-sm font-bold bg-white bg-opacity-10">
            {data.rank}
          </span>
          <span className="flex-1 min-w-0">
            <span className="block text-sm font-medium">Du</span>
            <span className="block text-[0.7rem] opacity-60">
              {data.wins} {data.wins === 1 ? "Sieg" : "Siege"}
              {data.avg != null && <> · Ø {data.avg.toFixed(1)} Versuche</>}
            </span>
          </span>
          <span className="text-right shrink-0">
            <span className="block font-bold">{data.points}</span>
            <span className="block text-[0.65rem] opacity-60 uppercase">Punkte</span>
          </span>
        </div>
      )}
    </div>
  );
};

export default GuessIt;
