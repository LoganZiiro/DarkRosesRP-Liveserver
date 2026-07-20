import { FC, useCallback, useEffect, useRef, useState } from "react";
import { FaPowerOff } from "react-icons/fa";
import { post } from "../lib/post";
import { useCore } from "../providers/CoreProvider";

interface Props {
  show: boolean;
  onClose: () => void;
}

// iOS-Stil "Slide-to-Power-Off". Wird aus Einstellungen -> System geoeffnet.
// Zieht der Nutzer den Knopf ganz nach rechts, wird das Handy ausgeschaltet
// (NUI-Callback power:off in apps/power/cl_power.lua).
const KNOB = 56; // px

const PowerOff: FC<Props> = ({ show, onClose }) => {
  const { locales } = useCore();
  const trackRef = useRef<HTMLDivElement>(null);
  const startRef = useRef(0);
  const [dragX, setDragX] = useState(0);
  const [dragging, setDragging] = useState(false);
  const [maxX, setMaxX] = useState(0);
  const [poweringOff, setPoweringOff] = useState(false);

  // Zustand zuruecksetzen, sobald das Overlay ein-/ausgeblendet wird
  useEffect(() => {
    if (!show) {
      setDragX(0);
      setDragging(false);
      setPoweringOff(false);
    } else if (trackRef.current) {
      setMaxX(trackRef.current.clientWidth - KNOB - 8);
    }
  }, [show]);

  const complete = useCallback(() => {
    setPoweringOff(true);
    post("power:off");
  }, []);

  const onDown = (e: React.MouseEvent) => {
    if (poweringOff) return;
    e.preventDefault();
    setDragging(true);
    startRef.current = e.clientX - dragX;
  };

  useEffect(() => {
    if (!dragging) return;

    const move = (e: MouseEvent) => {
      const x = Math.max(0, Math.min(maxX, e.clientX - startRef.current));
      setDragX(x);
      if (x >= maxX - 2) {
        setDragging(false);
        complete();
      }
    };
    const up = () => {
      setDragging(false);
      setDragX((cur) => (cur >= maxX - 2 ? cur : 0));
    };

    document.addEventListener("mousemove", move);
    document.addEventListener("mouseup", up);
    return () => {
      document.removeEventListener("mousemove", move);
      document.removeEventListener("mouseup", up);
    };
  }, [dragging, maxX, complete]);

  if (!show) return null;

  return (
    <div className="absolute inset-0 z-[60] bg-black/95 backdrop-blur-sm flex flex-col items-center justify-between py-14 text-white select-none">
      {poweringOff ? (
        <div className="flex-1 flex flex-col items-center justify-center gap-4">
          <FaPowerOff className="text-4xl text-white/80" />
          <div className="w-8 h-8 border-2 border-white/25 border-t-white rounded-full animate-spin" />
        </div>
      ) : (
        <>
          <div className="flex flex-col items-center gap-2 mt-8">
            <FaPowerOff className="text-3xl text-red-400" />
            <p className="text-lg font-semibold">
              {locales?.powerOffTitle || "Handy ausschalten?"}
            </p>
          </div>

          <div className="w-full px-6 flex flex-col gap-5">
            <div
              ref={trackRef}
              className="relative w-full h-16 rounded-full bg-white/10 border border-white/15 overflow-hidden"
            >
              <span className="absolute inset-0 flex items-center justify-center text-sm text-white/50 pointer-events-none">
                {locales?.powerOffSlide || "Zum Ausschalten schieben"}
              </span>
              <div
                onMouseDown={onDown}
                style={{ transform: `translateX(${dragX}px)` }}
                className="absolute top-1 left-1 h-14 w-14 rounded-full bg-red-500 flex items-center justify-center cursor-grab active:cursor-grabbing shadow-lg"
              >
                <FaPowerOff className="text-xl" />
              </div>
            </div>

            <button onClick={onClose} className="btn-2 bg-white/10">
              {locales?.simCancel || "Abbrechen"}
            </button>
          </div>
        </>
      )}
    </div>
  );
};

export default PowerOff;
