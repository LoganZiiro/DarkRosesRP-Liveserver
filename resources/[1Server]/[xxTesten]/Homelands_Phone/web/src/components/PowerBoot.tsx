import { FC, useEffect, useState } from "react";
import { FaPowerOff } from "react-icons/fa";
import { useCore } from "../providers/CoreProvider";

interface Props {
  show: boolean;
}

// Boot-Animation beim Einschalten des Handys (nach Klick auf den Einschalt-
// Button des Power-Screens). Wird per NUI-Nachricht { type: "powerBoot" } von
// apps/power/cl_power.lua ein-/ausgeblendet.
const PowerBoot: FC<Props> = ({ show }) => {
  const { locales } = useCore();
  const [progress, setProgress] = useState(0);

  useEffect(() => {
    if (!show) {
      setProgress(0);
      return;
    }
    // Ladebalken sanft fuellen, solange die Boot-Animation laeuft
    setProgress(5);
    const id = setInterval(() => {
      setProgress((p) => (p >= 100 ? 100 : p + 4));
    }, 80);
    return () => clearInterval(id);
  }, [show]);

  if (!show) return null;

  return (
    <div className="absolute inset-0 z-[70] bg-black flex flex-col items-center justify-center gap-8 text-white">
      <div className="flex flex-col items-center gap-4">
        <FaPowerOff className="text-4xl text-white/90 animate-pulse" />
        <div className="text-4xl font-bold tracking-[0.3em]">
          {locales?.operatingSystem || "QuantumOS"}
        </div>
      </div>

      {/* Boot-Fortschrittsbalken */}
      <div className="w-32 h-1 rounded-full bg-white/15 overflow-hidden">
        <div
          className="h-full bg-white rounded-full transition-[width] duration-100 ease-linear"
          style={{ width: `${progress}%` }}
        />
      </div>
    </div>
  );
};

export default PowerBoot;
