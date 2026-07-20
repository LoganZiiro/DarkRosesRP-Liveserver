import { FC, useEffect, useRef, useState } from "react";
import { FaCarSide, FaGavel, FaTag } from "react-icons/fa";
import {
  FiBox,
  FiChevronLeft,
  FiFileText,
  FiImage,
  FiMapPin,
  FiMinus,
  FiPlus,
  FiX,
} from "react-icons/fi";
import { Modal } from "../../components/AppTemplate";
import { post } from "../../lib/post";
import { Spinner } from "./components";
import { PointStatus, asArray, money } from "./lib";
import { useNeedIt } from "./index";

interface InventoryItem {
  name: string;
  label: string;
  amount: number;
}

const TYPES = [
  {
    id: "ad",
    icon: <FiFileText />,
    title: "Anzeige",
    text: "Nur inserieren – Übergabe und Bezahlung regelt ihr selbst per Chat.",
  },
  {
    id: "direct",
    icon: <FaTag />,
    title: "Sofortkauf",
    text: "Ware wird am Handelspunkt eingezogen. Käufer zahlen sofort oder machen Preisvorschläge.",
  },
  {
    id: "auction",
    icon: <FaGavel />,
    title: "Auktion",
    text: "Ware wird am Handelspunkt eingezogen. Das höchste Gebot nach Ablauf gewinnt.",
  },
];

const Create = () => {
  const { setPage, config, showToast } = useNeedIt();

  const [type, setType] = useState<string | null>(null);
  const [sellMode, setSellMode] = useState<"items" | "vehicle">("items");
  const [status, setStatus] = useState<PointStatus>({ nearPoint: false });
  const statusPoll = useRef<any>(null);

  const [inventory, setInventory] = useState<InventoryItem[]>([]);
  const [inventoryLoading, setInventoryLoading] = useState(false);
  const [selected, setSelected] = useState<{ [name: string]: number }>({});

  const [title, setTitle] = useState("");
  const [description, setDescription] = useState("");
  const [category, setCategory] = useState("sonstiges");
  const [price, setPrice] = useState("");
  const [duration, setDuration] = useState<number>(config.auctionDurations[0] || 30);
  const [image, setImage] = useState<string | null>(null);
  const [galleryOpen, setGalleryOpen] = useState(false);
  const [busy, setBusy] = useState(false);

  const needsPoint = type === "direct" || type === "auction";

  // Am Punkt? (nur relevant fuer Direktverkauf/Auktion)
  useEffect(() => {
    if (!needsPoint) {
      if (statusPoll.current) clearInterval(statusPoll.current);
      return;
    }

    const check = () =>
      post("needit:getStatus")
        .then((data: any) => data && setStatus(data))
        .catch(() => {});

    check();
    statusPoll.current = setInterval(check, 3000);
    return () => clearInterval(statusPoll.current);
  }, [needsPoint]);

  // Inventar laden, sobald Items verkauft werden sollen
  useEffect(() => {
    if (!needsPoint || sellMode !== "items") return;
    setInventoryLoading(true);
    post("needit:getInventory")
      .then((data: any) => setInventory(asArray<InventoryItem>(data)))
      .catch(() => {})
      .finally(() => setInventoryLoading(false));
  }, [needsPoint, sellMode]);

  const selectedCount = Object.keys(selected).filter((k) => selected[k] > 0).length;

  const changeAmount = (item: InventoryItem, delta: number) => {
    setSelected((prev) => {
      const current = prev[item.name] || 0;
      const next = Math.max(0, Math.min(item.amount, current + delta));
      if (next === 0 && current === 0 && delta > 0) return prev;
      if (
        next > 0 &&
        current === 0 &&
        selectedCount >= config.maxItemsPerListing
      ) {
        showToast(`Maximal ${config.maxItemsPerListing} verschiedene Items.`, true);
        return prev;
      }
      return { ...prev, [item.name]: next };
    });
  };

  const submit = () => {
    if (busy) return;

    const data: any = {
      type,
      title: title.trim(),
      description: description.trim(),
      category: sellMode === "vehicle" && needsPoint ? "fahrzeuge" : category,
      image,
      price: Number(price) || 0,
      duration,
    };

    if (needsPoint) {
      if (sellMode === "vehicle") {
        data.sellVehicle = true;
      } else {
        data.items = Object.keys(selected)
          .filter((name) => selected[name] > 0)
          .map((name) => ({ name, amount: selected[name] }));
        if (data.items.length === 0) {
          showToast("Wähle mindestens ein Item aus.", true);
          return;
        }
      }
    }

    setBusy(true);
    post("needit:createListing", data)
      .then((result: any) => {
        if (result?.error) {
          showToast(result.error, true);
          return;
        }
        showToast("Anzeige veröffentlicht!");
        setPage({ page: "my" });
      })
      .catch(() => showToast("Etwas ist schiefgelaufen.", true))
      .finally(() => setBusy(false));
  };

  // Schritt 1: Typ waehlen
  if (!type) {
    return (
      <div className="absolute inset-0 flex flex-col">
        <div className="shrink-0 flex items-center gap-2 px-3 pt-8 pb-2">
          <button onClick={() => setPage({ page: "feed" })} className="back-btn">
            <FiChevronLeft />
          </button>
          <p className="text-sm font-bold">Was möchtest du einstellen?</p>
        </div>

        <div className="flex-1 overflow-y-auto scrollbar-hide px-3 pb-3 space-y-2">
          {TYPES.map((entry) => (
            <button
              key={entry.id}
              onClick={() => setType(entry.id)}
              className="w-full text-left rounded-xl p-3 bg-black/5 dark:bg-white/5 hover:bg-black/10 dark:hover:bg-white/10 transition-colors"
            >
              <div className="flex items-center gap-2">
                <div className="w-9 h-9 rounded-lg bg-emerald-500/15 text-emerald-500 flex items-center justify-center text-lg">
                  {entry.icon}
                </div>
                <p className="font-bold text-sm">{entry.title}</p>
              </div>
              <p className="text-[0.65rem] opacity-60 mt-1.5">{entry.text}</p>
            </button>
          ))}

          <p className="text-[0.6rem] opacity-40 text-center px-4 pt-1">
            Sofortkauf und Auktion funktionieren nur direkt an einem Need it ?
            Handelspunkt (grüner Blip auf der Karte).
          </p>
        </div>
      </div>
    );
  }

  // Schritt 2: Formular
  return (
    <div className="absolute inset-0 flex flex-col">
      <div className="shrink-0 flex items-center gap-2 px-3 pt-8 pb-2">
        <button onClick={() => setType(null)} className="back-btn">
          <FiChevronLeft />
        </button>
        <p className="text-sm font-bold">
          {TYPES.find((entry) => entry.id === type)?.title} erstellen
        </p>
      </div>

      <div className="flex-1 overflow-y-auto scrollbar-hide px-3 pb-3 space-y-2.5">
        {/* Punkt-Hinweis */}
        {needsPoint && (
          <div
            className={`rounded-xl p-2 flex items-center gap-2 text-xs font-semibold ${
              status.nearPoint
                ? "bg-emerald-500/10 text-emerald-600 dark:text-emerald-400"
                : "bg-red-500/10 text-red-500"
            }`}
          >
            <FiMapPin className="shrink-0" />
            {status.nearPoint
              ? status.pointLabel || "Du bist am Handelspunkt."
              : "Du musst an einem Need it ? Handelspunkt stehen!"}
          </div>
        )}

        {/* Was wird verkauft? */}
        {needsPoint && (
          <div className="flex gap-1.5">
            <button
              onClick={() => setSellMode("items")}
              className={`flex-1 rounded-xl p-2 text-xs font-semibold flex items-center justify-center gap-1.5 transition-colors ${
                sellMode === "items"
                  ? "bg-emerald-500 text-white"
                  : "bg-black/5 dark:bg-white/10 opacity-70"
              }`}
            >
              <FiBox /> Items
            </button>
            <button
              onClick={() => setSellMode("vehicle")}
              className={`flex-1 rounded-xl p-2 text-xs font-semibold flex items-center justify-center gap-1.5 transition-colors ${
                sellMode === "vehicle"
                  ? "bg-emerald-500 text-white"
                  : "bg-black/5 dark:bg-white/10 opacity-70"
              }`}
            >
              <FaCarSide /> Fahrzeug
            </button>
          </div>
        )}

        {/* Item-Auswahl */}
        {needsPoint && sellMode === "items" && (
          <div className="rounded-xl p-2.5 bg-black/5 dark:bg-white/5">
            <p className="text-[0.65rem] font-bold opacity-50 uppercase tracking-wider mb-1">
              Items aus deinem Inventar ({selectedCount}/{config.maxItemsPerListing})
            </p>

            {inventoryLoading ? (
              <Spinner className="!py-3" />
            ) : inventory.length === 0 ? (
              <p className="text-xs opacity-50 py-2">Dein Inventar ist leer.</p>
            ) : (
              <div className="max-h-44 overflow-y-auto scrollbar-hide space-y-1">
                {inventory.map((item) => {
                  const amount = selected[item.name] || 0;
                  return (
                    <div
                      key={item.name}
                      className={`flex items-center gap-1.5 rounded-lg px-2 py-1 ${
                        amount > 0 ? "bg-emerald-500/10" : ""
                      }`}
                    >
                      <div className="flex-1 min-w-0">
                        <p className="text-xs font-medium truncate">{item.label}</p>
                        <p className="text-[0.55rem] opacity-50">{item.amount}x vorhanden</p>
                      </div>
                      <button
                        onClick={() => changeAmount(item, -1)}
                        className="w-6 h-6 rounded-full bg-black/10 dark:bg-white/10 flex items-center justify-center text-xs"
                      >
                        <FiMinus />
                      </button>
                      <span className="w-6 text-center text-xs font-bold">{amount}</span>
                      <button
                        onClick={() => changeAmount(item, 1)}
                        className="w-6 h-6 rounded-full bg-emerald-500/20 text-emerald-500 flex items-center justify-center text-xs"
                      >
                        <FiPlus />
                      </button>
                    </div>
                  );
                })}
              </div>
            )}
          </div>
        )}

        {/* Fahrzeug */}
        {needsPoint && sellMode === "vehicle" && (
          <div className="rounded-xl p-2.5 bg-black/5 dark:bg-white/5">
            <p className="text-[0.65rem] font-bold opacity-50 uppercase tracking-wider mb-1">
              Dein Fahrzeug
            </p>
            {status.vehicle ? (
              <div className="flex items-center gap-2 py-1">
                <FaCarSide className="text-emerald-500 text-lg shrink-0" />
                <div className="min-w-0 flex-1">
                  <p className="text-xs font-semibold truncate">{status.vehicle.label}</p>
                  <p className="text-[0.6rem] font-mono opacity-60">
                    {status.vehicle.plate}
                  </p>
                </div>
              </div>
            ) : (
              <p className="text-xs opacity-50 py-1">
                Stelle dein Fahrzeug neben den Handelspunkt oder setz dich hinein.
              </p>
            )}
            <p className="text-[0.6rem] opacity-40 mt-1">
              Das Fahrzeug muss auf dich zugelassen sein und wird beim Einstellen
              eingezogen.
            </p>
          </div>
        )}

        {/* Titel */}
        <input
          value={title}
          onChange={(e) => setTitle(e.target.value.slice(0, 100))}
          placeholder="Titel (z.B. Sultan RS, kaum gefahren)"
          className="input !rounded-lg text-sm !py-2"
        />

        {/* Beschreibung */}
        <textarea
          value={description}
          onChange={(e) => setDescription(e.target.value.slice(0, 500))}
          placeholder="Beschreibung (optional)"
          rows={3}
          className="input !rounded-lg text-sm resize-none"
        />

        {/* Kategorie */}
        {!(needsPoint && sellMode === "vehicle") && (
          <div>
            <p className="text-[0.65rem] font-bold opacity-50 uppercase tracking-wider mb-1">
              Kategorie
            </p>
            <div className="flex gap-1.5 flex-wrap">
              {config.categories.map((cat) => (
                <button
                  key={cat.id}
                  onClick={() => setCategory(cat.id)}
                  className={`text-[0.6rem] font-semibold rounded-full px-2 py-1 transition-colors ${
                    category === cat.id
                      ? "bg-emerald-500 text-white"
                      : "bg-black/5 dark:bg-white/10 opacity-70"
                  }`}
                >
                  {cat.label}
                </button>
              ))}
            </div>
          </div>
        )}

        {/* Preis */}
        <div>
          <p className="text-[0.65rem] font-bold opacity-50 uppercase tracking-wider mb-1">
            {type === "auction"
              ? "Startpreis"
              : type === "ad"
              ? "Preis (leer = VB)"
              : "Festpreis"}
          </p>
          <input
            type="number"
            value={price}
            onChange={(e) => setPrice(e.target.value)}
            placeholder="Betrag in $"
            className="input !rounded-lg text-sm !py-2"
          />
        </div>

        {/* Auktionslaufzeit */}
        {type === "auction" && (
          <div>
            <p className="text-[0.65rem] font-bold opacity-50 uppercase tracking-wider mb-1">
              Laufzeit
            </p>
            <div className="flex gap-1.5 flex-wrap">
              {config.auctionDurations.map((minutes) => (
                <button
                  key={minutes}
                  onClick={() => setDuration(minutes)}
                  className={`text-[0.6rem] font-semibold rounded-full px-2 py-1 transition-colors ${
                    duration === minutes
                      ? "bg-amber-500 text-white"
                      : "bg-black/5 dark:bg-white/10 opacity-70"
                  }`}
                >
                  {minutes >= 60
                    ? `${Math.floor(minutes / 60)} Std.${minutes % 60 ? ` ${minutes % 60} Min.` : ""}`
                    : `${minutes} Min.`}
                </button>
              ))}
            </div>
            <p className="text-[0.6rem] opacity-40 mt-1">
              Gebote in der letzten Minute verlängern die Auktion wieder auf 1 Minute.
            </p>
          </div>
        )}

        {/* Bild */}
        <div>
          <p className="text-[0.65rem] font-bold opacity-50 uppercase tracking-wider mb-1">
            Foto (optional)
          </p>
          {image ? (
            <div className="relative">
              <img src={image} className="w-full h-28 object-cover rounded-xl" />
              <button
                onClick={() => setImage(null)}
                className="absolute top-1.5 right-1.5 w-6 h-6 rounded-full bg-black/60 text-white flex items-center justify-center text-xs"
              >
                <FiX />
              </button>
            </div>
          ) : (
            <button
              onClick={() => setGalleryOpen(true)}
              className="btn !py-2 text-sm flex items-center justify-center gap-2"
            >
              <FiImage /> Aus Galerie wählen
            </button>
          )}
        </div>

        {/* Gebuehren-Hinweis + Absenden */}
        {type !== "ad" && config.saleFeePercent > 0 && (
          <p className="text-[0.6rem] opacity-40 text-center">
            Bei Verkauf fällt eine Provision von {config.saleFeePercent}% an.
            {Number(price) > 0 &&
              ` Du erhältst ca. ${money(Math.floor(Number(price) * (1 - config.saleFeePercent / 100)))}.`}
          </p>
        )}

        <button
          disabled={busy || title.trim().length < 3 || (needsPoint && !status.nearPoint)}
          onClick={submit}
          className="btn-2 !py-2.5 text-sm font-bold bg-emerald-500 hover:bg-emerald-400 text-white disabled:opacity-40 disabled:cursor-not-allowed"
        >
          {busy ? "Wird veröffentlicht..." : "Veröffentlichen"}
        </button>
      </div>

      {/* Galerie-Auswahl */}
      <Modal isOpen={galleryOpen} close={() => setGalleryOpen(false)}>
        <GalleryPicker
          onSelect={(img) => {
            setImage(img);
            setGalleryOpen(false);
          }}
        />
      </Modal>
    </div>
  );
};

const GalleryPicker: FC<{ onSelect: (img: string) => void }> = ({ onSelect }) => {
  const [gallery, setGallery] = useState<any[]>([]);

  useEffect(() => {
    post("getGallery")
      .then((data: any) => setGallery(Array.isArray(data) ? data : []))
      .catch(() => {});
  }, []);

  return (
    <div>
      <p className="mb-2 text-sm font-bold">Galerie</p>
      {gallery.length > 0 ? (
        <div className="grid grid-cols-3 gap-1 max-h-[220px] overflow-y-auto scrollbar-hide">
          {gallery.map((img: any, index: number) => (
            <div
              key={index}
              onClick={() => onSelect(img.img)}
              className="w-full h-[60px] rounded-md bg-cover bg-center cursor-pointer hover:opacity-80"
              style={{ backgroundImage: `url(${img.img})` }}
            />
          ))}
        </div>
      ) : (
        <p className="text-xs opacity-50">Keine Fotos in der Galerie.</p>
      )}
    </div>
  );
};

export default Create;
