import { FC, useEffect, useState } from "react";
import { FaPowerOff } from "react-icons/fa";
import { post } from "../lib/post";
import { useCore } from "../providers/CoreProvider";

interface Props {
  show: boolean;
}

// Schwarzer "Handy ist aus"-Screen. Erscheint, wenn das ausgeschaltete Handy
// mit der Oeffnen-Taste herausgefahren wird (OpenPhone -> { poweredOff:true }).
// Der Einschalt-Button startet die Boot-Animation (NUI-Callback power:on in
// apps/power/cl_power.lua -> danach PowerBoot.tsx).
const PowerScreen: FC<Props> = ({ show }) => {
  const { locales } = useCore();
  const [starting, setStarting] = useState(false);

  // Zustand zuruecksetzen, sobald der Screen ausgeblendet wird
  useEffect(() => {
    if (!show) setStarting(false);
  }, [show]);

  if (!show) return null;

  const turnOn = () => {
    if (starting) return;
    setStarting(true);
    post("power:on");
  };

  return (
    <div className="absolute inset-0 z-[65] bg-black flex flex-col items-center justify-center gap-6 text-white select-none">
      {starting ? (
        <div className="w-10 h-10 border-2 border-white/25 border-t-white rounded-full animate-spin" />
      ) : (
        <button
          onClick={turnOn}
          className="flex flex-col items-center gap-4 group focus:outline-none"
        >
          <span className="w-20 h-20 rounded-full border-2 border-white/25 flex items-center justify-center transition group-hover:border-white group-active:scale-95">
            <FaPowerOff className="text-3xl text-white/80 group-hover:text-white" />
          </span>
          <span className="text-sm text-white/50">
            {locales?.powerTurnOn || "Einschalten"}
          </span>
        </button>
      )}
    </div>
  );
};

export default PowerScreen;
