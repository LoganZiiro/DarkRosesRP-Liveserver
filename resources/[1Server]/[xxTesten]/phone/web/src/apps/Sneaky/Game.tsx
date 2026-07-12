import { motion } from "framer-motion";
import { FC, useEffect, useRef, useState } from "react";
import {
  FiArrowDown,
  FiArrowLeft,
  FiArrowRight,
  FiArrowUp,
  FiAward,
  FiRefreshCw,
} from "react-icons/fi";
import { useCore } from "../../providers/CoreProvider";

type Dir = "up" | "down" | "left" | "right";
interface Cell {
  x: number;
  y: number;
}

interface IGame {
  best: number;
  onGameOver: (score: number) => void;
  onExit: () => void;
}

const COLS = 15;
const START_TICK = 155; // ms zwischen Zuegen
const MIN_TICK = 75;
const SAW_MIN_DELAY = 5000; // ms bis das naechste Sägeblatt spawnt
const SAW_MAX_DELAY = 9000;
const SAW_LIFETIME = 6000; // ms bis das Sägeblatt wieder verschwindet

const OPPOSITE: { [k in Dir]: Dir } = {
  up: "down",
  down: "up",
  left: "right",
  right: "left",
};

const STEP: { [k in Dir]: Cell } = {
  up: { x: 0, y: -1 },
  down: { x: 0, y: 1 },
  left: { x: -1, y: 0 },
  right: { x: 1, y: 0 },
};

const Game: FC<IGame> = ({ best, onGameOver, onExit }) => {
  const wrapRef = useRef<HTMLDivElement>(null);
  const canvasRef = useRef<HTMLCanvasElement>(null);

  // Solange das Handy weggesteckt/eingeklappt ist, pausiert die Schlange,
  // sonst waere sie beim Wiederoeffnen laengst gegen die Wand gelaufen.
  const { open: phoneOpen, half: phoneHalf } = useCore();
  const phoneActiveRef = useRef(true);
  useEffect(() => {
    phoneActiveRef.current = phoneOpen && !phoneHalf;
  }, [phoneOpen, phoneHalf]);

  const [score, setScore] = useState(0);
  const [over, setOver] = useState(false);
  const [started, setStarted] = useState(false);
  const [deathBySaw, setDeathBySaw] = useState(false);

  const state = useRef({
    cell: 0,
    cols: COLS,
    rows: 20,
    snake: [] as Cell[],
    dir: "right" as Dir,
    nextDir: "right" as Dir,
    food: { x: 0, y: 0 } as Cell,
    saw: null as Cell | null,
    sawSpawnIn: 0,
    sawLifeLeft: 0,
    acc: 0,
    tick: START_TICK,
    score: 0,
    over: false,
    started: false,
    running: true,
    frame: 0,
  });

  const randDelay = (min: number, max: number) => min + Math.random() * (max - min);

  const randomFreeCell = (): Cell => {
    const s = state.current;
    while (true) {
      const c = {
        x: Math.floor(Math.random() * s.cols),
        y: Math.floor(Math.random() * s.rows),
      };
      const onSnake = s.snake.some((seg) => seg.x === c.x && seg.y === c.y);
      const onFood = s.food && s.food.x === c.x && s.food.y === c.y;
      if (!onSnake && !onFood) return c;
    }
  };

  const reset = () => {
    const s = state.current;
    const midY = Math.floor(s.rows / 2);
    s.snake = [
      { x: 4, y: midY },
      { x: 3, y: midY },
      { x: 2, y: midY },
    ];
    s.dir = "right";
    s.nextDir = "right";
    s.saw = null;
    s.sawSpawnIn = randDelay(SAW_MIN_DELAY, SAW_MAX_DELAY);
    s.sawLifeLeft = 0;
    s.acc = 0;
    s.tick = START_TICK;
    s.score = 0;
    s.over = false;
    s.started = false;
    s.food = randomFreeCell();
    setScore(0);
    setOver(false);
    setStarted(false);
    setDeathBySaw(false);
  };

  const setDirection = (d: Dir) => {
    const s = state.current;
    if (s.over) return;
    if (OPPOSITE[d] === s.dir) return;
    s.nextDir = d;
    if (!s.started) {
      s.started = true;
      setStarted(true);
    }
  };

  const endGame = (bySaw = false) => {
    const s = state.current;
    s.over = true;
    onGameOver(s.score);
    setTimeout(() => {
      setDeathBySaw(bySaw);
      setOver(true);
    }, 250);
  };

  const step = () => {
    const s = state.current;
    if (s.over) return;
    s.dir = s.nextDir;
    const d = STEP[s.dir];
    const head = s.snake[0];
    const newHead: Cell = { x: head.x + d.x, y: head.y + d.y };

    if (newHead.x < 0 || newHead.x >= s.cols || newHead.y < 0 || newHead.y >= s.rows) {
      endGame(false);
      return;
    }
    if (s.snake.some((seg) => seg.x === newHead.x && seg.y === newHead.y)) {
      endGame(false);
      return;
    }
    if (s.saw && s.saw.x === newHead.x && s.saw.y === newHead.y) {
      s.snake.unshift(newHead);
      endGame(true);
      return;
    }

    s.snake.unshift(newHead);

    if (newHead.x === s.food.x && newHead.y === s.food.y) {
      s.score += 1;
      setScore(s.score);
      s.tick = Math.max(MIN_TICK, START_TICK - s.score * 3);
      s.food = randomFreeCell();
    } else {
      s.snake.pop();
    }
  };

  useEffect(() => {
    const wrap = wrapRef.current;
    const canvas = canvasRef.current;
    if (!wrap || !canvas) return;

    const ctx = canvas.getContext("2d");
    if (!ctx) return;

    const s = state.current;
    const dpr = Math.min(window.devicePixelRatio || 1, 2);

    const resize = () => {
      const w = wrap.clientWidth;
      const h = wrap.clientHeight;
      s.cell = Math.floor(w / COLS);
      s.cols = COLS;
      s.rows = Math.floor(h / s.cell);
      canvas.width = s.cols * s.cell * dpr;
      canvas.height = s.rows * s.cell * dpr;
      canvas.style.width = s.cols * s.cell + "px";
      canvas.style.height = s.rows * s.cell + "px";
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    };

    resize();
    reset();

    const drawRounded = (x: number, y: number, size: number, r: number, color: string, inset = 1) => {
      const px = x * s.cell + inset;
      const py = y * s.cell + inset;
      const sz = s.cell - inset * 2;
      ctx.fillStyle = color;
      ctx.beginPath();
      // @ts-ignore roundRect ist in modernen Canvas-Implementierungen verfuegbar
      if (ctx.roundRect) {
        // @ts-ignore
        ctx.roundRect(px, py, sz, sz, r);
      } else {
        ctx.rect(px, py, sz, sz);
      }
      ctx.fill();
    };

    const drawSaw = (cx: number, cy: number, radius: number, angle: number) => {
      ctx.save();
      ctx.translate(cx, cy);
      ctx.rotate(angle);
      ctx.fillStyle = "#cbd5e1";
      ctx.beginPath();
      const teeth = 10;
      for (let i = 0; i < teeth; i++) {
        const a0 = (i / teeth) * Math.PI * 2;
        const a1 = a0 + (Math.PI * 2) / teeth / 2;
        ctx.lineTo(Math.cos(a0) * radius, Math.sin(a0) * radius);
        ctx.lineTo(Math.cos(a1) * radius * 1.35, Math.sin(a1) * radius * 1.35);
      }
      ctx.closePath();
      ctx.fill();
      ctx.fillStyle = "#64748b";
      ctx.beginPath();
      ctx.arc(0, 0, radius * 0.55, 0, Math.PI * 2);
      ctx.fill();
      ctx.fillStyle = "#1e293b";
      ctx.beginPath();
      ctx.arc(0, 0, radius * 0.18, 0, Math.PI * 2);
      ctx.fill();
      ctx.restore();
    };

    let last = performance.now();
    let raf = 0;

    const loop = (now: number) => {
      if (!s.running) return;
      const dt = Math.min(now - last, 50);
      last = now;
      s.frame += dt;

      if (!s.over && s.started && phoneActiveRef.current) {
        s.acc += dt;
        while (s.acc >= s.tick) {
          s.acc -= s.tick;
          step();
        }

        // Sägeblatt-Timing
        if (s.saw) {
          s.sawLifeLeft -= dt;
          if (s.sawLifeLeft <= 0) {
            s.saw = null;
            s.sawSpawnIn = randDelay(SAW_MIN_DELAY, SAW_MAX_DELAY);
          }
        } else {
          s.sawSpawnIn -= dt;
          if (s.sawSpawnIn <= 0) {
            s.saw = randomFreeCell();
            s.sawLifeLeft = SAW_LIFETIME;
          }
        }
      }

      // Hintergrund
      ctx.fillStyle = "#052e16";
      ctx.fillRect(0, 0, s.cols * s.cell, s.rows * s.cell);
      ctx.strokeStyle = "rgba(255,255,255,0.03)";
      for (let x = 0; x <= s.cols; x++) {
        ctx.beginPath();
        ctx.moveTo(x * s.cell, 0);
        ctx.lineTo(x * s.cell, s.rows * s.cell);
        ctx.stroke();
      }
      for (let y = 0; y <= s.rows; y++) {
        ctx.beginPath();
        ctx.moveTo(0, y * s.cell);
        ctx.lineTo(s.cols * s.cell, y * s.cell);
        ctx.stroke();
      }

      // Futter (Apfel)
      const fx = s.food.x * s.cell + s.cell / 2;
      const fy = s.food.y * s.cell + s.cell / 2;
      ctx.fillStyle = "#f87171";
      ctx.beginPath();
      ctx.arc(fx, fy, s.cell * 0.32, 0, Math.PI * 2);
      ctx.fill();
      ctx.fillStyle = "#4ade80";
      ctx.fillRect(fx - 1.5, fy - s.cell * 0.5, 3, s.cell * 0.22);

      // Sägeblatt
      if (s.saw) {
        const warn = s.sawLifeLeft < 1500 && Math.floor(s.frame / 150) % 2 === 0;
        if (!warn) {
          drawSaw(
            s.saw.x * s.cell + s.cell / 2,
            s.saw.y * s.cell + s.cell / 2,
            s.cell * 0.46,
            s.frame / 120
          );
        }
      }

      // Schlange
      s.snake.forEach((seg, i) => {
        const t = i / Math.max(1, s.snake.length - 1);
        const shade = i === 0 ? "#4ade80" : `hsl(142, 60%, ${38 - t * 12}%)`;
        drawRounded(seg.x, seg.y, s.cell, 5, shade);
      });
      if (s.snake.length) {
        const head = s.snake[0];
        const d = STEP[s.dir];
        const eye1x = head.x * s.cell + s.cell * (0.5 + d.x * 0.18 - d.y * 0.18);
        const eye1y = head.y * s.cell + s.cell * (0.5 + d.y * 0.18 + d.x * 0.18);
        const eye2x = head.x * s.cell + s.cell * (0.5 + d.x * 0.18 + d.y * 0.18);
        const eye2y = head.y * s.cell + s.cell * (0.5 + d.y * 0.18 - d.x * 0.18);
        ctx.fillStyle = "#052e16";
        ctx.beginPath();
        ctx.arc(eye1x, eye1y, s.cell * 0.08, 0, Math.PI * 2);
        ctx.arc(eye2x, eye2y, s.cell * 0.08, 0, Math.PI * 2);
        ctx.fill();
      }

      raf = requestAnimationFrame(loop);
    };

    raf = requestAnimationFrame(loop);

    return () => {
      s.running = false;
      cancelAnimationFrame(raf);
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  // Tastatur-Steuerung (Desktop-Test)
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "ArrowUp" || e.key === "w") setDirection("up");
      else if (e.key === "ArrowDown" || e.key === "s") setDirection("down");
      else if (e.key === "ArrowLeft" || e.key === "a") setDirection("left");
      else if (e.key === "ArrowRight" || e.key === "d") setDirection("right");
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, []);

  // Swipe-Steuerung
  const touch = useRef<{ x: number; y: number } | null>(null);
  const onPointerDown = (e: React.PointerEvent) => {
    touch.current = { x: e.clientX, y: e.clientY };
  };
  const onPointerUp = (e: React.PointerEvent) => {
    if (!touch.current) return;
    const dx = e.clientX - touch.current.x;
    const dy = e.clientY - touch.current.y;
    touch.current = null;
    if (Math.max(Math.abs(dx), Math.abs(dy)) < 18) return;
    if (Math.abs(dx) > Math.abs(dy)) setDirection(dx > 0 ? "right" : "left");
    else setDirection(dy > 0 ? "down" : "up");
  };

  return (
    <div
      ref={wrapRef}
      className="absolute top-0 left-0 w-full h-full overflow-hidden select-none bg-green-950 flex items-center justify-center"
      onPointerDown={onPointerDown}
      onPointerUp={onPointerUp}
    >
      <canvas ref={canvasRef} className="touch-none" />

      {/* HUD */}
      <div className="absolute top-12 left-0 w-full flex flex-col items-center pointer-events-none text-white">
        <span className="text-5xl font-bold drop-shadow-lg">{score}</span>
        <span className="text-xs opacity-60 mt-1">Rekord: {Math.max(best, score)}</span>
      </div>

      {!started && !over && (
        <div className="absolute bottom-32 left-0 w-full flex justify-center pointer-events-none px-8">
          <motion.span
            animate={{ opacity: [0.4, 1, 0.4] }}
            transition={{ repeat: Infinity, duration: 1.6 }}
            className="text-white text-sm tracking-wide text-center"
          >
            Wische oder nutze das Steuerkreuz
          </motion.span>
        </div>
      )}

      {/* D-Pad */}
      {!over && (
        <div className="absolute bottom-4 right-4 grid grid-cols-3 grid-rows-3 gap-1 w-32 h-32">
          <button
            onPointerDown={(e) => {
              e.stopPropagation();
              setDirection("up");
            }}
            className="col-start-2 row-start-1 bg-white bg-opacity-10 active:bg-opacity-30 rounded-lg flex items-center justify-center text-white"
          >
            <FiArrowUp />
          </button>
          <button
            onPointerDown={(e) => {
              e.stopPropagation();
              setDirection("left");
            }}
            className="col-start-1 row-start-2 bg-white bg-opacity-10 active:bg-opacity-30 rounded-lg flex items-center justify-center text-white"
          >
            <FiArrowLeft />
          </button>
          <button
            onPointerDown={(e) => {
              e.stopPropagation();
              setDirection("right");
            }}
            className="col-start-3 row-start-2 bg-white bg-opacity-10 active:bg-opacity-30 rounded-lg flex items-center justify-center text-white"
          >
            <FiArrowRight />
          </button>
          <button
            onPointerDown={(e) => {
              e.stopPropagation();
              setDirection("down");
            }}
            className="col-start-2 row-start-3 bg-white bg-opacity-10 active:bg-opacity-30 rounded-lg flex items-center justify-center text-white"
          >
            <FiArrowDown />
          </button>
        </div>
      )}

      {/* Game Over Overlay */}
      {over && (
        <motion.div
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          className="absolute top-0 left-0 w-full h-full bg-black bg-opacity-60 flex items-center justify-center px-6 cursor-default"
        >
          <div className="w-full bg-zinc-900 bg-opacity-90 rounded-2xl p-5 text-white text-center shadow-xl">
            <span className="text-lg font-semibold opacity-80">
              {deathBySaw ? "🪚 Vom Sägeblatt erwischt!" : "Game Over"}
            </span>
            <div className="text-6xl font-bold my-3">{score}</div>
            {score > best ? (
              <div className="text-green-300 text-sm mb-4 font-semibold">🎉 Neuer Rekord!</div>
            ) : (
              <div className="text-sm opacity-60 mb-4">Rekord: {best}</div>
            )}

            <button
              onClick={() => reset()}
              className="w-full py-3 mb-2 rounded-xl bg-green-500 hover:bg-green-400 transition-colors font-semibold flex items-center justify-center gap-2"
            >
              <FiRefreshCw /> Nochmal spielen
            </button>
            <button
              onClick={() => onExit()}
              className="w-full py-3 rounded-xl bg-white bg-opacity-10 hover:bg-opacity-20 transition-colors font-semibold flex items-center justify-center gap-2"
            >
              <FiAward /> Leaderboard
            </button>
          </div>
        </motion.div>
      )}
    </div>
  );
};

export default Game;
