import { format, isToday, isYesterday } from "date-fns";
import { CSSProperties, FC, useEffect, useState } from "react";
import { BsCheck, BsCheckAll } from "react-icons/bs";
import { FaUsers } from "react-icons/fa";
import { v4 } from "uuid";
import { Modal, Splitter } from "../../components/AppTemplate";
import { post } from "../../lib/post";

// ---------------------------------------------------------------------------
// Haken (✓ gesendet, ✓✓ zugestellt, ✓✓ blau gelesen)
// ---------------------------------------------------------------------------

interface ITicks {
  delivered?: boolean;
  seen?: boolean;
  className?: string;
}

export const Ticks: FC<ITicks> = ({ delivered, seen, className }) => {
  if (seen) {
    return <BsCheckAll className={`text-[#53bdeb] text-base flex-none ${className}`} />;
  }
  if (delivered) {
    return <BsCheckAll className={`opacity-60 text-base flex-none ${className}`} />;
  }
  return <BsCheck className={`opacity-60 text-base flex-none ${className}`} />;
};

// ---------------------------------------------------------------------------
// Gruppen-Avatar (Bild oder Farbverlauf mit Icon)
// ---------------------------------------------------------------------------

interface IGroupAvatar {
  avatar?: string | null;
  className?: string;
}

export const GroupAvatar: FC<IGroupAvatar> = ({ avatar, className }) => (
  <div
    className={`select-none flex flex-none items-center justify-center rounded-full bg-center bg-cover text-white ${
      !avatar ? "bg-gradient-to-br from-emerald-400 to-teal-600" : ""
    } ${className}`}
    style={avatar ? { backgroundImage: `url(${avatar})` } : {}}
  >
    {!avatar && <FaUsers />}
  </div>
);

// ---------------------------------------------------------------------------
// Datum / Zeit Helfer
// ---------------------------------------------------------------------------

export const dayLabel = (ts: number) => {
  const d = new Date(ts * 1000);
  if (isToday(d)) return "Heute";
  if (isYesterday(d)) return "Gestern";
  return format(d, "dd.MM.yyyy");
};

export const listTime = (ts: number) => {
  const d = new Date(ts * 1000);
  if (isToday(d)) return format(d, "HH:mm");
  if (isYesterday(d)) return "Gestern";
  return format(d, "dd.MM.yy");
};

// ---------------------------------------------------------------------------
// Absender-Farben in Gruppen (stabil pro Nummer)
// ---------------------------------------------------------------------------

const SENDER_COLORS = [
  "#fb923c",
  "#4ade80",
  "#60a5fa",
  "#c084fc",
  "#f472b6",
  "#facc15",
  "#2dd4bf",
  "#f87171",
];

export const senderColor = (number: string) => {
  let hash = 0;
  const str = String(number);
  for (let i = 0; i < str.length; i++) {
    hash = (hash * 31 + str.charCodeAt(i)) | 0;
  }
  return SENDER_COLORS[Math.abs(hash) % SENDER_COLORS.length];
};

// ---------------------------------------------------------------------------
// Chat-Hintergründe
// ---------------------------------------------------------------------------

export const wallpaperStyle = (wallpaper?: string | null): CSSProperties => {
  if (!wallpaper) return {};
  if (wallpaper.startsWith("linear-gradient") || wallpaper.startsWith("#")) {
    return { background: wallpaper };
  }
  return {
    backgroundImage: `url(${wallpaper})`,
    backgroundSize: "cover",
    backgroundPosition: "center",
  };
};

const WALLPAPER_PRESETS = [
  "linear-gradient(160deg, #0f2027 0%, #203a43 50%, #2c5364 100%)",
  "linear-gradient(160deg, #1f4037 0%, #99f2c8 100%)",
  "linear-gradient(160deg, #41295a 0%, #2f0743 100%)",
  "linear-gradient(160deg, #56ccf2 0%, #2f80ed 100%)",
  "linear-gradient(160deg, #ff9966 0%, #ff5e62 100%)",
  "linear-gradient(160deg, #232526 0%, #414345 100%)",
  "linear-gradient(160deg, #fceabb 0%, #f8b500 100%)",
  "linear-gradient(160deg, #ec008c 0%, #fc6767 100%)",
];

const WALLPAPER_IMAGES = [
  "./backgrounds/default.jpg",
  "./backgrounds/landschaft.jpg",
  "./backgrounds/landschaft_2.jpg",
  "./backgrounds/city.gif",
  "./backgrounds/maple_leaves.gif",
  "./backgrounds/ride.gif",
];

interface IWallpaperModal {
  isOpen: boolean;
  close: () => void;
  current?: string | null;
  onSelect: (wallpaper: string | null) => void;
}

export const WallpaperModal: FC<IWallpaperModal> = ({ isOpen, close, current, onSelect }) => {
  const [gallery, setGallery] = useState<any[]>([]);

  useEffect(() => {
    if (isOpen) {
      post("getGallery").then((gallery: any) => setGallery(gallery || []));
    }
  }, [isOpen]);

  const pick = (wallpaper: string | null) => {
    onSelect(wallpaper);
    close();
  };

  const handleCustomUrl = (e: any) => {
    e.preventDefault();
    pick(e.target.img.value);
  };

  return (
    <Modal isOpen={isOpen} close={close}>
      <h1 className="text-lg mb-2 font-semibold">Chat-Hintergrund</h1>

      <button className="btn mb-2" onClick={() => pick(null)}>
        Standard verwenden
      </button>

      <p className="text-xs opacity-60 mb-1">Farben</p>
      <div className="grid grid-cols-4 gap-1">
        {WALLPAPER_PRESETS.map((preset) => (
          <div
            key={preset}
            onClick={() => pick(preset)}
            className={`h-12 rounded-md cursor-pointer hover:scale-95 transition-transform ${
              current === preset ? "ring-2 ring-emerald-400" : ""
            }`}
            style={{ background: preset }}
          />
        ))}
      </div>

      <p className="text-xs opacity-60 mb-1 mt-2">Hintergründe</p>
      <div className="grid grid-cols-3 gap-1">
        {WALLPAPER_IMAGES.map((img) => (
          <div
            key={img}
            onClick={() => pick(img)}
            className={`h-14 rounded-md cursor-pointer bg-cover bg-center hover:scale-95 transition-transform ${
              current === img ? "ring-2 ring-emerald-400" : ""
            }`}
            style={{ backgroundImage: `url(${img})` }}
          />
        ))}
      </div>

      {gallery.length > 0 && (
        <>
          <p className="text-xs opacity-60 mb-1 mt-2">Meine Fotos</p>
          <div className="grid grid-cols-4 gap-1 max-h-[120px] overflow-auto">
            {gallery.map((img: any) => (
              <div
                key={v4()}
                onClick={() => pick(img.img)}
                className={`h-12 rounded-md cursor-pointer bg-cover bg-center hover:scale-95 transition-transform ${
                  current === img.img ? "ring-2 ring-emerald-400" : ""
                }`}
                style={{ backgroundImage: `url(${img.img})` }}
              />
            ))}
          </div>
        </>
      )}

      <Splitter />

      <form onSubmit={handleCustomUrl} className="flex gap-1">
        <input name="img" className="input" placeholder="Eigene Bild-URL" type="url" required />
        <button className="btn !w-fit" type="submit">
          Ok
        </button>
      </form>
    </Modal>
  );
};
