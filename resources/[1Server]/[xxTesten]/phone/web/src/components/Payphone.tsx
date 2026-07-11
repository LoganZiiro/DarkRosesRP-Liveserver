import { useEffect, useRef, useState } from "react";
import { AnimatePresence, motion } from "framer-motion";
import { FaPhoneAlt, FaVolumeUp } from "react-icons/fa";
import { post } from "../lib/post";

/*
 * Telefonzellen-UI (Payphone)
 * Wird von apps/payphone/cl_payphone.lua per NUI-Message gesteuert und
 * ausserhalb des Handy-Rahmens mittig auf dem Bildschirm gerendert.
 */

interface IPayphoneData {
  number: string;
  credit: number;
  incoming?: boolean;
  currency: string;
  costPerMinute: number;
  insertAmounts: number[];
  maxCredit: number;
  refund?: boolean;
}

type Mode = "idle" | "incoming" | "calling" | "connected" | "ended";

/* ========== WebAudio: DTMF, Freizeichen, Besetzt, Muenze, Glocke ========== */

let audioCtx: AudioContext | null = null;
const getCtx = (): AudioContext => {
  if (!audioCtx) {
    audioCtx = new (window.AudioContext || (window as any).webkitAudioContext)();
  }
  if (audioCtx.state === "suspended") {
    audioCtx.resume();
  }
  return audioCtx;
};

const playTone = (freq: number, duration: number, volume: number, delay = 0) => {
  try {
    const ctx = getCtx();
    const t = ctx.currentTime + delay;
    const osc = ctx.createOscillator();
    const gain = ctx.createGain();
    osc.type = "sine";
    osc.frequency.value = freq;
    gain.gain.setValueAtTime(0, t);
    gain.gain.linearRampToValueAtTime(volume, t + 0.01);
    gain.gain.setValueAtTime(volume, t + duration - 0.02);
    gain.gain.linearRampToValueAtTime(0, t + duration);
    osc.connect(gain);
    gain.connect(ctx.destination);
    osc.start(t);
    osc.stop(t + duration + 0.05);
  } catch (e) {}
};

const DTMF: Record<string, [number, number]> = {
  "1": [697, 1209], "2": [697, 1336], "3": [697, 1477],
  "4": [770, 1209], "5": [770, 1336], "6": [770, 1477],
  "7": [852, 1209], "8": [852, 1336], "9": [852, 1477],
  "0": [941, 1336],
};

const playDtmf = (digit: string) => {
  const freqs = DTMF[digit];
  if (!freqs) return;
  playTone(freqs[0], 0.09, 0.05);
  playTone(freqs[1], 0.09, 0.05);
};

// Freizeichen: 425 Hz, 1s an / 4s aus
let ringbackTimer: any = null;
const startRingback = () => {
  stopRingback();
  const beep = () => playTone(425, 1.0, 0.09);
  beep();
  ringbackTimer = setInterval(beep, 5000);
};
const stopRingback = () => {
  if (ringbackTimer) {
    clearInterval(ringbackTimer);
    ringbackTimer = null;
  }
};

// Besetztzeichen
const playBusy = () => {
  for (let i = 0; i < 4; i++) {
    playTone(425, 0.45, 0.09, i * 0.95);
  }
};

// Muenzeinwurf: Klack + Scheppern
const playCoin = () => {
  try {
    const ctx = getCtx();
    const t = ctx.currentTime;
    const buffer = ctx.createBuffer(1, ctx.sampleRate * 0.18, ctx.sampleRate);
    const chan = buffer.getChannelData(0);
    for (let i = 0; i < chan.length; i++) {
      chan[i] = (Math.random() * 2 - 1) * Math.pow(1 - i / chan.length, 2.5);
    }
    const src = ctx.createBufferSource();
    src.buffer = buffer;
    const filter = ctx.createBiquadFilter();
    filter.type = "bandpass";
    filter.frequency.value = 2600;
    filter.Q.value = 1.2;
    const gain = ctx.createGain();
    gain.gain.value = 0.35;
    src.connect(filter);
    filter.connect(gain);
    gain.connect(ctx.destination);
    src.start(t);
    playTone(190, 0.09, 0.18, 0.05); // dumpfer Aufprall
  } catch (e) {}
};

// Glocke einer klingelnden Zelle in der Naehe (Lautstaerke = Entfernung)
interface IBell {
  master: GainNode;
  nodes: AudioNode[];
  oscs: OscillatorNode[];
  patternTimer: any;
}
const bells: Record<string, IBell> = {};

const startBell = (id: string | number, volume: number) => {
  try {
    const key = String(id);
    const ctx = getCtx();
    const vol = Math.max(0, Math.min(1, volume)) * 0.5;

    if (bells[key]) {
      bells[key].master.gain.value = vol;
      return;
    }

    const master = ctx.createGain();
    master.gain.value = vol;
    master.connect(ctx.destination);

    const gate = ctx.createGain();
    gate.gain.value = 0;
    gate.connect(master);

    // Tremolo (schnelles Schlagen des Klingelhammers)
    const trem = ctx.createGain();
    trem.gain.value = 0.5;
    trem.connect(gate);
    const lfo = ctx.createOscillator();
    lfo.type = "square";
    lfo.frequency.value = 18;
    const lfoGain = ctx.createGain();
    lfoGain.gain.value = 0.5;
    lfo.connect(lfoGain);
    lfoGain.connect(trem.gain);

    const oscGain = ctx.createGain();
    oscGain.gain.value = 0.5;
    oscGain.connect(trem);
    const osc1 = ctx.createOscillator();
    osc1.type = "triangle";
    osc1.frequency.value = 1568;
    const osc2 = ctx.createOscillator();
    osc2.type = "triangle";
    osc2.frequency.value = 2093;
    osc1.connect(oscGain);
    osc2.connect(oscGain);

    osc1.start();
    osc2.start();
    lfo.start();

    // Klingelmuster: 2s an, 4s aus
    const pattern = () => {
      const t = ctx.currentTime;
      gate.gain.setValueAtTime(1, t);
      gate.gain.setValueAtTime(0, t + 2.0);
    };
    pattern();
    const patternTimer = setInterval(pattern, 6000);

    bells[key] = {
      master,
      nodes: [gate, trem, lfoGain, oscGain],
      oscs: [osc1, osc2, lfo],
      patternTimer,
    };
  } catch (e) {}
};

const stopBell = (id: string | number) => {
  const key = String(id);
  const bell = bells[key];
  if (!bell) return;
  clearInterval(bell.patternTimer);
  try {
    bell.oscs.forEach((o) => o.stop());
    bell.oscs.forEach((o) => o.disconnect());
    bell.nodes.forEach((n) => n.disconnect());
    bell.master.disconnect();
  } catch (e) {}
  delete bells[key];
};

/* ========== Komponente ========== */

const formatTime = (secs: number) => {
  const m = Math.floor(secs / 60);
  const s = secs % 60;
  return `${String(m).padStart(2, "0")}:${String(s).padStart(2, "0")}`;
};

const END_REASONS: Record<string, string> = {
  ended: "GESPRAECH BEENDET",
  noanswer: "KEINE ANTWORT",
  nocredit: "GUTHABEN LEER",
};

const Payphone = () => {
  const [visible, setVisible] = useState(false);
  const [data, setData] = useState<IPayphoneData | null>(null);
  const [mode, setMode] = useState<Mode>("idle");
  const [credit, setCredit] = useState(0);
  const [input, setInput] = useState("");
  const [flash, setFlash] = useState("");
  const [endText, setEndText] = useState("");
  const [seconds, setSeconds] = useState(0);
  const [speaker, setSpeaker] = useState(false);

  const inputRef = useRef<HTMLInputElement>(null);
  const modeRef = useRef<Mode>(mode);
  modeRef.current = mode;
  const flashTimer = useRef<any>(null);
  const endedTimer = useRef<any>(null);

  const flashStatus = (text: string) => {
    setFlash(text);
    clearTimeout(flashTimer.current);
    flashTimer.current = setTimeout(() => setFlash(""), 2500);
  };

  const cleanup = () => {
    stopRingback();
    clearTimeout(endedTimer.current);
    clearTimeout(flashTimer.current);
    setVisible(false);
    setMode("idle");
    setInput("");
    setFlash("");
    setEndText("");
    setSeconds(0);
    setSpeaker(false);
  };

  /* NUI-Messages vom Client-Script */
  useEffect(() => {
    const listener = ({ data: msg }: MessageEvent) => {
      if (!msg || !msg.type) return;

      if (msg.type === "payphone:open") {
        const d: IPayphoneData = msg.data;
        setData(d);
        setCredit(d.credit || 0);
        setInput("");
        setFlash("");
        setEndText("");
        setSeconds(0);
        setSpeaker(false);
        setMode(d.incoming ? "incoming" : "idle");
        setVisible(true);
      } else if (msg.type === "payphone:close") {
        cleanup();
      } else if (msg.type === "payphone:connected") {
        stopRingback();
        clearTimeout(endedTimer.current);
        setSeconds(0);
        setMode("connected");
      } else if (msg.type === "payphone:callEnded") {
        stopRingback();
        if (typeof msg.credit === "number") setCredit(msg.credit);
        setSpeaker(false);
        setEndText(END_REASONS[msg.reason] || END_REASONS.ended);
        setMode("ended");
        if (msg.reason === "nocredit" || msg.reason === "noanswer") playBusy();
        clearTimeout(endedTimer.current);
        endedTimer.current = setTimeout(() => {
          setMode((m) => (m === "ended" ? "idle" : m));
          setEndText("");
        }, 3500);
      } else if (msg.type === "payphone:updateCredit") {
        setCredit(msg.credit);
      } else if (msg.type === "payphone:ringSound") {
        // Klingeln in der Naehe - unabhaengig davon, ob das UI offen ist
        if (msg.state) {
          startBell(msg.id, msg.volume ?? 1);
        } else {
          stopBell(msg.id);
        }
      }
    };

    window.addEventListener("message", listener);
    return () => window.removeEventListener("message", listener);
  }, []);

  /* ESC schliesst (und legt serverseitig auf) */
  useEffect(() => {
    if (!visible) return;
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") closeUi();
    };
    window.addEventListener("keyup", onKey);
    return () => window.removeEventListener("keyup", onKey);
  }, [visible]);

  /* Gespraechs-Timer */
  useEffect(() => {
    if (mode !== "connected") return;
    const t = setInterval(() => setSeconds((s) => s + 1), 1000);
    return () => clearInterval(t);
  }, [mode]);

  /* Eingabefeld fokussieren */
  useEffect(() => {
    if (visible && mode === "idle") {
      setTimeout(() => inputRef.current?.focus(), 150);
    }
  }, [visible, mode]);

  const closeUi = () => {
    post("payphone:close").catch(() => {});
    cleanup();
  };

  const onInput = (e: any) => {
    const value = String(e.target.value).replace(/\D/g, "").slice(0, 10);
    if (value.length > input.length) {
      playDtmf(value[value.length - 1]);
    }
    setInput(value);
  };

  const insert = async (amount: number) => {
    try {
      const res: any = await post("payphone:insertMoney", { amount });
      if (!res) return;
      if (res.error) {
        if (typeof res.credit === "number") setCredit(res.credit);
        flashStatus(res.error === "nocash" ? "KEIN BARGELD" : res.error === "max" ? "VOLL" : "FEHLER");
        return;
      }
      playCoin();
      setCredit(res.credit);
    } catch (e) {}
  };

  const answer = async () => {
    try {
      const res: any = await post("payphone:answer");
      if (res && res.error) {
        flashStatus("FEHLER");
        setMode("idle");
      }
      // "connected" kommt als Event vom Server
    } catch (e) {}
  };

  const startCall = async () => {
    if (mode === "incoming") return answer();
    if (mode !== "idle" && mode !== "ended") return;

    const number = input.replace(/\D/g, "");
    if (number.length < 2) {
      flashStatus("NUMMER EINGEBEN");
      return;
    }

    try {
      const res: any = await post("payphone:call", { number });
      if (!res) return;
      if (res.error) {
        const map: Record<string, string> = {
          nocredit: "GELD EINWERFEN",
          busy: "BESETZT",
          unavailable: "KEIN ANSCHLUSS",
          self: "UNGUELTIG",
          oncall: "BESETZT",
          invalid: "NUMMER EINGEBEN",
        };
        flashStatus(map[res.error] || "FEHLER");
        if (res.error === "busy" || res.error === "unavailable") playBusy();
        return;
      }
      clearTimeout(endedTimer.current);
      setEndText("");
      setMode("calling");
      startRingback();
    } catch (e) {}
  };

  const hangup = () => {
    if (mode !== "calling" && mode !== "connected" && mode !== "incoming") return;
    stopRingback();
    post("payphone:hangup").catch(() => {});
    // Der Server schickt "payphone:callEnded" zurueck
  };

  const toggleSpeaker = () => {
    if (mode !== "connected") return;
    const next = !speaker;
    setSpeaker(next);
    post("payphone:toggleSpeaker", { state: next }).catch(() => {});
  };

  /* Displayzeile */
  const displayMain = () => {
    if (flash) return { text: flash, blink: true };
    if (mode === "incoming") return { text: "ANRUF KOMMT", blink: true };
    if (mode === "calling") return { text: (input || "") + "  RUFT", blink: true };
    if (mode === "connected") return { text: "VERBUNDEN " + formatTime(seconds), blink: false };
    if (mode === "ended") return { text: endText || "GESPRAECH BEENDET", blink: false };
    return { text: input || "NUMMER WAEHLEN", blink: false };
  };

  const main = displayMain();
  const lowCredit = credit < (data?.costPerMinute || 1);
  const greenEnabled = mode === "incoming" || mode === "idle" || mode === "ended";
  const redEnabled = mode === "calling" || mode === "connected" || mode === "incoming";

  return (
    <>
      <style>{`
        .pp-frame {
          background: linear-gradient(158deg, #4c5158 0%, #33373c 38%, #24272b 74%, #1d2023 100%);
          border: 1px solid #0e1013;
          border-radius: 14px;
          box-shadow: inset 0 1px 0 rgba(255,255,255,.14), inset 0 -3px 8px rgba(0,0,0,.65), 0 24px 70px rgba(0,0,0,.75);
          position: relative;
          overflow: hidden;
        }
        .pp-grime {
          position: absolute; inset: 0; pointer-events: none;
          background-image:
            radial-gradient(120px 60px at 12% 92%, rgba(30,20,8,.5), transparent 70%),
            radial-gradient(90px 50px at 88% 12%, rgba(20,14,6,.42), transparent 70%),
            radial-gradient(60px 90px at 96% 68%, rgba(15,10,5,.4), transparent 70%),
            url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='140' height='140'><filter id='n'><feTurbulence type='fractalNoise' baseFrequency='0.85' numOctaves='2'/><feColorMatrix type='saturate' values='0'/></filter><rect width='140' height='140' filter='url(%23n)' opacity='0.5'/></svg>");
          mix-blend-mode: multiply;
          opacity: .45;
        }
        .pp-frame-scratches {
          position: absolute; inset: 0; pointer-events: none; opacity: .5;
          background:
            linear-gradient(64deg, transparent 22.2%, rgba(255,255,255,.13) 22.4%, transparent 22.7%),
            linear-gradient(-38deg, transparent 61.1%, rgba(255,255,255,.09) 61.3%, transparent 61.6%),
            linear-gradient(80deg, transparent 78.4%, rgba(255,255,255,.11) 78.5%, transparent 78.8%);
        }
        .pp-rivet {
          position: absolute; width: 10px; height: 10px; border-radius: 50%;
          background: radial-gradient(circle at 35% 30%, #8b9199, #43474d 55%, #1a1c1f);
          box-shadow: inset 0 -1px 2px rgba(0,0,0,.8), 0 1px 1px rgba(255,255,255,.12);
        }
        .pp-plate {
          background: linear-gradient(180deg, #5c626a, #40454b);
          border: 1px solid #17191c;
          border-radius: 6px;
          box-shadow: inset 0 1px 0 rgba(255,255,255,.22), inset 0 -2px 4px rgba(0,0,0,.5);
          text-shadow: 0 1px 0 rgba(255,255,255,.18), 0 -1px 1px rgba(0,0,0,.75);
          letter-spacing: .35em;
        }
        .pp-lcd {
          position: relative;
          background: radial-gradient(ellipse at 30% 15%, #2b1c04 0%, #1c1203 55%, #120b02 100%);
          border: 3px solid #0a0b0d;
          border-radius: 6px;
          box-shadow: inset 0 3px 12px rgba(0,0,0,.9), inset 0 0 40px rgba(0,0,0,.45), 0 1px 0 rgba(255,255,255,.08);
          font-family: 'Consolas', 'Courier New', monospace;
          color: #ffb84d;
          overflow: hidden;
        }
        .pp-lcd-text {
          text-shadow: 0 0 7px rgba(255,150,30,.65), 0 0 2px rgba(255,190,90,.9);
          animation: ppFlicker 7s infinite;
          font-variant-numeric: tabular-nums;
        }
        .pp-scanlines {
          position: absolute; inset: 0; pointer-events: none;
          background: repeating-linear-gradient(0deg, rgba(0,0,0,.28) 0px, rgba(0,0,0,.28) 1px, transparent 1px, transparent 3px);
        }
        .pp-lcd-glare {
          position: absolute; inset: 0; pointer-events: none;
          background: linear-gradient(112deg, transparent 30%, rgba(255,255,255,.07) 42%, rgba(255,255,255,.02) 55%, transparent 65%);
        }
        .pp-lcd-scratches {
          position: absolute; inset: 0; pointer-events: none; opacity: .8;
          background:
            linear-gradient(74deg, transparent 30.5%, rgba(255,255,255,.22) 30.7%, transparent 31.1%),
            linear-gradient(-58deg, transparent 55.2%, rgba(255,255,255,.13) 55.4%, transparent 55.7%),
            linear-gradient(84deg, transparent 81.3%, rgba(255,255,255,.17) 81.4%, transparent 81.7%),
            radial-gradient(5px 4px at 86% 22%, rgba(255,255,255,.28), transparent 75%);
        }
        .pp-dead-pixels {
          position: absolute; pointer-events: none;
          width: 3px; height: 2px; left: 18%; top: 62%;
          background: rgba(0,0,0,.85);
          box-shadow: 34px -8px 0 rgba(0,0,0,.8), 110px 12px 0 rgba(0,0,0,.7);
        }
        .pp-input {
          background: linear-gradient(180deg, #101214, #1b1e22);
          border: 1px solid #0b0d0f;
          border-radius: 4px;
          box-shadow: inset 0 2px 6px rgba(0,0,0,.85), 0 1px 0 rgba(255,255,255,.09);
          color: #e8e4d8;
          font-family: 'Consolas', 'Courier New', monospace;
          letter-spacing: .28em;
          outline: none;
        }
        .pp-input::placeholder { color: #5d564a; letter-spacing: .12em; }
        .pp-input:focus { border-color: #6b5320; box-shadow: inset 0 2px 6px rgba(0,0,0,.85), 0 0 0 1px rgba(190,140,40,.35); }
        .pp-input:disabled { opacity: .45; }
        .pp-btn {
          width: 58px; height: 58px; border-radius: 50%;
          display: flex; align-items: center; justify-content: center;
          font-size: 20px; color: rgba(255,255,255,.9);
          border: 1px solid rgba(0,0,0,.7);
          box-shadow: inset 0 2px 3px rgba(255,255,255,.28), inset 0 -4px 6px rgba(0,0,0,.45), 0 3px 6px rgba(0,0,0,.55);
          transition: transform .06s, filter .12s;
          position: relative;
        }
        .pp-btn:active:not(:disabled) { transform: translateY(2px); box-shadow: inset 0 2px 6px rgba(0,0,0,.6); }
        .pp-btn:disabled { filter: grayscale(.75) brightness(.6); cursor: default; }
        .pp-btn-green { background: radial-gradient(circle at 34% 28%, #55a558, #2e7031 60%, #1d4a20); }
        .pp-btn-red { background: radial-gradient(circle at 34% 28%, #c05045, #93291f 60%, #641712); }
        .pp-btn-gray { background: radial-gradient(circle at 34% 28%, #7b828b, #4d5259 60%, #33373c); }
        .pp-btn-active { box-shadow: inset 0 2px 6px rgba(0,0,0,.6), 0 0 12px rgba(120,190,255,.55); color: #cfe8ff; }
        .pp-coin-btn {
          background: linear-gradient(180deg, #6a6f77, #43474d);
          border: 1px solid #131518;
          border-radius: 5px;
          color: #e8e4d8;
          font-family: 'Consolas', 'Courier New', monospace;
          box-shadow: inset 0 1px 0 rgba(255,255,255,.25), inset 0 -2px 4px rgba(0,0,0,.5), 0 2px 4px rgba(0,0,0,.45);
          transition: transform .06s;
        }
        .pp-coin-btn:active { transform: translateY(1px); box-shadow: inset 0 2px 5px rgba(0,0,0,.6); }
        .pp-slot {
          width: 46px; height: 30px; border-radius: 5px;
          background: linear-gradient(180deg, #55595f, #303439);
          border: 1px solid #101214;
          box-shadow: inset 0 1px 0 rgba(255,255,255,.2), inset 0 -2px 4px rgba(0,0,0,.55);
          display: flex; align-items: center; justify-content: center;
        }
        .pp-slot-hole {
          width: 5px; height: 20px; border-radius: 3px;
          background: #000;
          box-shadow: inset 0 0 4px rgba(0,0,0,1), 0 1px 0 rgba(255,255,255,.14);
        }
        .pp-sticker {
          background: linear-gradient(180deg, #d8c064, #b89a3e);
          color: #3a2c08;
          border: 1px dashed rgba(60,44,10,.6);
          transform: rotate(-3.5deg);
          box-shadow: 0 2px 5px rgba(0,0,0,.5);
          opacity: .92;
          font-weight: 700;
        }
        .pp-engraved {
          color: rgba(255,255,255,.4);
          text-shadow: 0 1px 0 rgba(0,0,0,.9);
          letter-spacing: .18em;
          font-family: 'Consolas', 'Courier New', monospace;
        }
        .pp-blink { animation: ppBlink 1.05s steps(1) infinite; }
        @keyframes ppBlink { 50% { opacity: .12; } }
        @keyframes ppFlicker {
          0%, 100% { opacity: 1; }
          91% { opacity: 1; } 92% { opacity: .72; } 93% { opacity: 1; }
          96% { opacity: .88; } 97% { opacity: 1; }
        }
      `}</style>

      <AnimatePresence>
        {visible && data && (
          <motion.div
            className="fixed inset-0 z-[70] flex items-center justify-center bg-black/40"
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            transition={{ duration: 0.18 }}
          >
            <motion.div
              className="pp-frame w-[430px] p-6 select-none"
              initial={{ scale: 0.93, y: 16 }}
              animate={{ scale: 1, y: 0 }}
              exit={{ scale: 0.95, y: 10, opacity: 0 }}
              transition={{ type: "keyframes", duration: 0.2 }}
            >
              {/* Nieten */}
              <div className="pp-rivet" style={{ top: 9, left: 9 }} />
              <div className="pp-rivet" style={{ top: 9, right: 9 }} />
              <div className="pp-rivet" style={{ bottom: 9, left: 9 }} />
              <div className="pp-rivet" style={{ bottom: 9, right: 9 }} />

              {/* Kopfplatte */}
              <div className="pp-plate py-2 px-3 text-center text-[13px] font-bold text-zinc-300 mb-4">
                LS TELECOM &nbsp;&middot;&nbsp; MÜNZFERNSPRECHER
              </div>

              {/* Analog-Display */}
              <div className="pp-lcd px-4 py-3 mb-4 h-[92px]">
                <div className="pp-lcd-text flex justify-between text-[13px] opacity-90">
                  <span>GUTHABEN</span>
                  <span className={lowCredit && mode === "connected" ? "pp-blink" : ""}>
                    {data.currency} {String(credit).padStart(3, "0")}
                  </span>
                </div>
                <div
                  className={`pp-lcd-text mt-3 text-center text-[21px] tracking-[0.14em] whitespace-nowrap overflow-hidden ${
                    main.blink ? "pp-blink" : ""
                  }`}
                >
                  {main.text}
                </div>
                <div className="pp-scanlines" />
                <div className="pp-lcd-glare" />
                <div className="pp-lcd-scratches" />
                <div className="pp-dead-pixels" />
              </div>

              {/* Eingabefeld */}
              <input
                ref={inputRef}
                className="pp-input w-full px-3 py-2.5 text-center text-lg mb-4"
                value={input}
                onChange={onInput}
                placeholder="NUMMER EINGEBEN"
                inputMode="numeric"
                maxLength={10}
                disabled={mode === "calling" || mode === "connected" || mode === "incoming"}
                onKeyUp={(e) => {
                  if (e.key === "Enter") startCall();
                }}
              />

              {/* Hoerer-Tasten */}
              <div className="flex items-center justify-center gap-6 mb-5">
                <button
                  className="pp-btn pp-btn-green"
                  disabled={!greenEnabled}
                  onClick={startCall}
                  title={mode === "incoming" ? "Abheben" : "Anrufen"}
                >
                  <FaPhoneAlt />
                </button>
                <button
                  className="pp-btn pp-btn-red"
                  disabled={!redEnabled}
                  onClick={hangup}
                  title="Auflegen"
                >
                  <FaPhoneAlt style={{ transform: "rotate(135deg)" }} />
                </button>
                <button
                  className={`pp-btn pp-btn-gray ${speaker ? "pp-btn-active" : ""}`}
                  disabled={mode !== "connected"}
                  onClick={toggleSpeaker}
                  title="Lautsprecher"
                >
                  <FaVolumeUp />
                </button>
              </div>

              {/* Muenzeinwurf */}
              <div className="flex items-center gap-3">
                <div className="pp-slot shrink-0">
                  <div className="pp-slot-hole" />
                </div>
                <div className="pp-engraved text-[10px] leading-tight shrink-0">
                  MÜNZ-
                  <br />
                  EINWURF
                </div>
                <div className="flex gap-2 flex-1 justify-end">
                  {(data.insertAmounts || []).map((a) => (
                    <button key={a} className="pp-coin-btn px-3 py-1.5 text-sm" onClick={() => insert(a)}>
                      {data.currency}
                      {a}
                    </button>
                  ))}
                </div>
              </div>

              {/* Fussleiste: eigene Rufnummer + Sticker */}
              <div className="flex items-end justify-between mt-5">
                <div className="pp-engraved text-[11px]">
                  RUFNR: {data.number} &nbsp;&middot;&nbsp; {data.currency}
                  {data.costPerMinute}/MIN
                </div>
                {!data.refund && (
                  <div className="pp-sticker px-2 py-0.5 text-[10px]">KEIN RÜCKGELD!</div>
                )}
              </div>

              <div className="pp-grime" />
              <div className="pp-frame-scratches" />
            </motion.div>
          </motion.div>
        )}
      </AnimatePresence>
    </>
  );
};

export default Payphone;
