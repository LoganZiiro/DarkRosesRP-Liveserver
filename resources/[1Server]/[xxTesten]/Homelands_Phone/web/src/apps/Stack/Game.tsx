import { motion } from "framer-motion";
import { FC, useEffect, useRef, useState } from "react";
import { FiAward, FiRefreshCw } from "react-icons/fi";
import { useCore } from "../../providers/CoreProvider";

// Eine Scheibe im Turm (Welt-Koordinaten, y = Oberkante der Scheibe)
interface Disc {
  x: number;
  y: number;
  r: number; // horizontaler Radius
  h: number; // Hoehe des Zylinder-Koerpers
  hue: number;
}

// Abgeschnittenes Stueck, das runterfaellt
interface Piece {
  x: number;
  y: number;
  r: number;
  vx: number;
  vy: number;
  hue: number;
  age: number;
}

// Ring-Effekt bei perfekter Platzierung
interface Flash {
  x: number;
  y: number;
  r: number;
  age: number;
}

interface IGame {
  best: number;
  onGameOver: (score: number) => void;
  onExit: () => void;
}

const MIN_RADIUS = 8; // kleiner geht nicht -> Game Over
const PERFECT_TOLERANCE = 5; // px Abweichung, die noch als "perfekt" zaehlt
const GROW_COMBO = 3; // ab so vielen perfekten Treffern in Folge waechst die Scheibe
const SQUASH = 0.32; // Ellipsen-Verhaeltnis (Hoehe/Breite) fuer die Draufsicht

const Game: FC<IGame> = ({ best, onGameOver, onExit }) => {
  const wrapRef = useRef<HTMLDivElement>(null);
  const canvasRef = useRef<HTMLCanvasElement>(null);

  // Solange das Handy weggesteckt/eingeklappt ist, friert der Mover ein,
  // damit die Partie beim Wiederoeffnen exakt so weitergeht wie verlassen.
  const { open: phoneOpen, half: phoneHalf } = useCore();
  const phoneActiveRef = useRef(true);
  useEffect(() => {
    phoneActiveRef.current = phoneOpen && !phoneHalf;
  }, [phoneOpen, phoneHalf]);

  const [score, setScore] = useState(0);
  const [over, setOver] = useState(false);
  const [started, setStarted] = useState(false);

  // Spielzustand lebt in einem Ref, damit der rAF-Loop nicht neu startet
  const state = useRef({
    width: 0,
    height: 0,
    baseR: 0,
    layerH: 24,
    discs: [] as Disc[],
    pieces: [] as Piece[],
    flashes: [] as Flash[],
    mover: { x: 0, y: 0, r: 0, hue: 0, dir: 1 },
    hue: 0,
    score: 0,
    combo: 0,
    camera: 0, // Screen-Offset (wird zu Welt-y addiert)
    over: false,
    running: true,
  });

  const spawnMover = () => {
    const s = state.current;
    const top = s.discs[s.discs.length - 1];
    const r = top.r;
    const fromLeft = s.discs.length % 2 === 0;
    s.hue = (s.hue + 9) % 360;
    s.mover = {
      x: fromLeft ? r + 6 : s.width - r - 6,
      y: top.y - s.layerH,
      r,
      hue: s.hue,
      dir: fromLeft ? 1 : -1,
    };
  };

  const reset = () => {
    const s = state.current;
    s.discs = [];
    s.pieces = [];
    s.flashes = [];
    s.score = 0;
    s.combo = 0;
    s.over = false;
    s.hue = Math.floor(Math.random() * 360);

    s.baseR = Math.min(s.width * 0.3, 105);
    s.layerH = Math.max(20, Math.round(s.width * 0.09));
    // Basis-Scheibe als hoher Sockel unten in der Mitte
    s.discs.push({
      x: s.width / 2,
      y: s.height * 0.78,
      r: s.baseR,
      h: s.height,
      hue: s.hue,
    });
    s.camera = 0;
    spawnMover();
    setScore(0);
    setOver(false);
    setStarted(false);
  };

  const drop = () => {
    const s = state.current;
    if (s.over) return;
    setStarted(true);

    const top = s.discs[s.discs.length - 1];
    const m = s.mover;
    const dx = m.x - top.x;
    const adx = Math.abs(dx);

    // Kompletter Fehlwurf -> ganze Scheibe faellt runter
    if (adx >= m.r + top.r) {
      s.pieces.push({ x: m.x, y: m.y, r: m.r, vx: dx > 0 ? 60 : -60, vy: -80, hue: m.hue, age: 0 });
      endGame();
      return;
    }

    let newX: number;
    let newR: number;

    if (adx <= PERFECT_TOLERANCE) {
      // Perfekt: einrasten, Combo zaehlen, ggf. wieder wachsen
      s.combo += 1;
      newX = top.x;
      newR = s.combo >= GROW_COMBO ? Math.min(m.r + 2, s.baseR) : m.r;
      s.flashes.push({ x: top.x, y: m.y, r: newR, age: 0 });
    } else {
      // Ueberstand abschneiden: Schnittbereich wird die neue Scheibe
      s.combo = 0;
      const left = Math.max(m.x - m.r, top.x - top.r);
      const right = Math.min(m.x + m.r, top.x + top.r);
      newX = (left + right) / 2;
      newR = (right - left) / 2;

      // Das abgeschnittene Stueck faellt zur Seite runter
      const cutR = (m.r * 2 - (right - left)) / 2;
      const cutX = dx > 0 ? right + cutR : left - cutR;
      s.pieces.push({
        x: cutX,
        y: m.y,
        r: Math.max(cutR, 3),
        vx: dx > 0 ? 50 : -50,
        vy: -60,
        hue: m.hue,
        age: 0,
      });
    }

    if (newR < MIN_RADIUS) {
      endGame();
      return;
    }

    // Neue Scheibe sitzt direkt auf dem Turm
    s.discs.push({ x: newX, y: top.y - s.layerH, r: newR, h: s.layerH, hue: m.hue });
    s.score += 1;
    setScore(s.score);
    spawnMover();
  };

  const endGame = () => {
    const s = state.current;
    s.over = true;
    onGameOver(s.score);
    // Overlay leicht verzoegert, damit man das Stueck fallen sieht
    setTimeout(() => setOver(true), 650);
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
      s.width = wrap.clientWidth;
      s.height = wrap.clientHeight;
      canvas.width = s.width * dpr;
      canvas.height = s.height * dpr;
      canvas.style.width = s.width + "px";
      canvas.style.height = s.height + "px";
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    };

    resize();
    reset();

    // Zeichnet eine Scheibe (Zylinder von schraeg oben: Koerper + ovaler Deckel)
    const drawDisc = (x: number, y: number, r: number, h: number, hue: number, alpha = 1) => {
      const ry = Math.max(r * SQUASH, 4);
      ctx.globalAlpha = alpha;

      // Zylinder-Koerper mit Licht von links
      const grad = ctx.createLinearGradient(x - r, 0, x + r, 0);
      grad.addColorStop(0, `hsl(${hue}, 62%, 52%)`);
      grad.addColorStop(0.55, `hsl(${hue}, 60%, 44%)`);
      grad.addColorStop(1, `hsl(${hue}, 58%, 35%)`);
      ctx.fillStyle = grad;
      ctx.beginPath();
      ctx.moveTo(x - r, y);
      ctx.lineTo(x - r, y + h);
      ctx.ellipse(x, y + h, r, ry, 0, Math.PI, 0, true);
      ctx.lineTo(x + r, y);
      ctx.closePath();
      ctx.fill();

      // Ovaler Deckel (Draufsicht)
      ctx.fillStyle = `hsl(${hue}, 72%, 58%)`;
      ctx.beginPath();
      ctx.ellipse(x, y, r, ry, 0, 0, Math.PI * 2);
      ctx.fill();

      // dezenter Glanz auf dem Deckel
      ctx.fillStyle = "rgba(255,255,255,0.12)";
      ctx.beginPath();
      ctx.ellipse(x - r * 0.25, y - ry * 0.25, r * 0.5, ry * 0.45, 0, 0, Math.PI * 2);
      ctx.fill();

      ctx.globalAlpha = 1;
    };

    let last = performance.now();
    let raf = 0;

    const loop = (now: number) => {
      if (!s.running) return;
      const dt = Math.min((now - last) / 1000, 0.04);
      last = now;

      // Mover hin- und herpendeln lassen (wird mit dem Score schneller)
      if (!s.over && phoneActiveRef.current) {
        const speed = Math.min(150 + s.score * 5, 460);
        s.mover.x += s.mover.dir * speed * dt;
        if (s.mover.x + s.mover.r > s.width - 4) {
          s.mover.x = s.width - 4 - s.mover.r;
          s.mover.dir = -1;
        }
        if (s.mover.x - s.mover.r < 4) {
          s.mover.x = 4 + s.mover.r;
          s.mover.dir = 1;
        }
      }

      // Kamera folgt sanft der obersten Scheibe
      const top = s.discs[s.discs.length - 1];
      const targetCam = s.height * 0.55 - top.y;
      s.camera += (targetCam - s.camera) * Math.min(1, dt * 5);
      if (s.camera < 0) s.camera = 0;

      // Fallende Stuecke animieren
      for (const p of s.pieces) {
        p.age += dt;
        p.vy += 900 * dt;
        p.x += p.vx * dt;
        p.y += p.vy * dt;
      }
      s.pieces = s.pieces.filter((p) => p.age < 2);

      for (const f of s.flashes) f.age += dt;
      s.flashes = s.flashes.filter((f) => f.age < 0.5);

      // Hintergrund-Verlauf passend zur aktuellen Farbe
      const bg = ctx.createLinearGradient(0, 0, 0, s.height);
      bg.addColorStop(0, `hsl(${(s.hue + 40) % 360}, 40%, 16%)`);
      bg.addColorStop(1, `hsl(${s.hue}, 45%, 9%)`);
      ctx.fillStyle = bg;
      ctx.fillRect(0, 0, s.width, s.height);

      // Turm von unten nach oben zeichnen (nur sichtbare Scheiben)
      for (const d of s.discs) {
        const sy = d.y + s.camera;
        if (sy > s.height + 80 || sy + d.h + 80 < 0) continue;
        drawDisc(d.x, sy, d.r, d.h, d.hue);
      }

      // Fallende Stuecke
      for (const p of s.pieces) {
        drawDisc(p.x, p.y + s.camera, p.r, s.layerH, p.hue, Math.max(0, 1 - p.age / 1.6));
      }

      // Mover
      if (!s.over) {
        drawDisc(s.mover.x, s.mover.y + s.camera, s.mover.r, s.layerH, s.mover.hue);
      }

      // Perfekt-Ringe (oval, passend zur Draufsicht)
      for (const f of s.flashes) {
        const t = f.age / 0.5;
        const rr = f.r + t * 26;
        ctx.globalAlpha = 1 - t;
        ctx.strokeStyle = "#ffffff";
        ctx.lineWidth = 3;
        ctx.beginPath();
        ctx.ellipse(f.x, f.y + s.camera, rr, rr * SQUASH + t * 6, 0, 0, Math.PI * 2);
        ctx.stroke();
        ctx.globalAlpha = 1;
      }

      raf = requestAnimationFrame(loop);
    };

    raf = requestAnimationFrame(loop);

    return () => {
      s.running = false;
      cancelAnimationFrame(raf);
    };
  }, []);

  // Leertaste stapelt (statt auf das Display zu tippen)
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (e.code !== "Space" && e.key !== " ") return;
      e.preventDefault(); // verhindert Scrollen der Seite durch die Leertaste
      if (!state.current.over) drop();
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, []);

  return (
    <div
      ref={wrapRef}
      className="absolute top-0 left-0 w-full h-full overflow-hidden select-none cursor-pointer"
      onMouseDown={() => !state.current.over && drop()}
    >
      <canvas ref={canvasRef} />

      {/* HUD */}
      <div className="absolute top-12 left-0 w-full flex flex-col items-center pointer-events-none text-white">
        <span className="text-5xl font-bold drop-shadow-lg">{score}</span>
        <span className="text-xs opacity-60 mt-1">Rekord: {Math.max(best, score)}</span>
      </div>

      {!started && !over && (
        <div className="absolute bottom-16 left-0 w-full flex justify-center pointer-events-none">
          <motion.span
            animate={{ opacity: [0.4, 1, 0.4] }}
            transition={{ repeat: Infinity, duration: 1.6 }}
            className="text-white text-sm tracking-wide"
          >
            Leertaste zum Stapeln
          </motion.span>
        </div>
      )}

      {/* Game Over Overlay */}
      {over && (
        <motion.div
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          className="absolute top-0 left-0 w-full h-full bg-black bg-opacity-60 flex items-center justify-center px-6 cursor-default"
          onMouseDown={(e) => e.stopPropagation()}
        >
          <div className="w-full bg-zinc-900 bg-opacity-90 rounded-2xl p-5 text-white text-center shadow-xl">
            <span className="text-lg font-semibold opacity-80">Spiel vorbei</span>
            <div className="text-6xl font-bold my-3">{score}</div>
            {score > best ? (
              <div className="text-cyan-300 text-sm mb-4 font-semibold">
                🎉 Neuer Rekord!
              </div>
            ) : (
              <div className="text-sm opacity-60 mb-4">Rekord: {best}</div>
            )}

            <button
              onMouseDown={() => reset()}
              className="w-full py-3 mb-2 rounded-xl bg-cyan-500 hover:bg-cyan-400 transition-colors font-semibold flex items-center justify-center gap-2"
            >
              <FiRefreshCw /> Nochmal spielen
            </button>
            <button
              onMouseDown={() => onExit()}
              className="w-full py-3 rounded-xl bg-white bg-opacity-10 hover:bg-opacity-20 transition-colors font-semibold flex items-center justify-center gap-2"
            >
              <FiAward /> Bestenliste
            </button>
          </div>
        </motion.div>
      )}
    </div>
  );
};

export default Game;
