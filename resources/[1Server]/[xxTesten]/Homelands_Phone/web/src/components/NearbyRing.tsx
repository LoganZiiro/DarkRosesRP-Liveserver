import { useEffect, useRef } from "react";

/*
 * Klingelndes Handy in der Naehe (Config.RingSound)
 * Wird von apps/phone/cl_phone.lua per NUI-Message gesteuert und spielt den
 * Klingelton des angerufenen Spielers mit entfernungsabhaengiger Lautstaerke -
 * unabhaengig davon, ob das eigene Handy offen ist.
 */

const MAX_VOLUME = 0.6; // Klingeln von fremden Handys etwas leiser als das eigene

const NearbyRing = () => {
  const sounds = useRef<Record<string, HTMLAudioElement>>({});

  useEffect(() => {
    const listener = ({ data: msg }: MessageEvent) => {
      if (!msg || msg.type !== "phone:nearbyRing") return;

      const key = String(msg.id);
      const current = sounds.current[key];

      if (msg.state) {
        const volume = Math.max(0, Math.min(1, (msg.volume ?? 1) * MAX_VOLUME));

        // Laeuft bereits -> nur Lautstaerke an die Entfernung anpassen
        if (current) {
          current.volume = volume;
          return;
        }

        const audio = new Audio(`./sounds/${msg.file || "ringtones/rick.mp3"}`);
        audio.loop = true;
        audio.volume = volume;
        audio.play().catch(() => {});
        sounds.current[key] = audio;
      } else if (current) {
        current.pause();
        delete sounds.current[key];
      }
    };

    window.addEventListener("message", listener);
    return () => {
      window.removeEventListener("message", listener);
      Object.values(sounds.current).forEach((audio) => audio.pause());
      sounds.current = {};
    };
  }, []);

  return null;
};

export default NearbyRing;
