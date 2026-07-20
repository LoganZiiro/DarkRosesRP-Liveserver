import { FC, useState } from "react";
import { FiArrowLeft, FiCheck } from "react-icons/fi";
import AppTemplate from "../../components/AppTemplate";
import { IPageElement } from "../../components/Pages";
import {
  DAY_NAMES,
  DEFAULT_HOURS,
  IBusinessDetail,
  IHours,
  accentOf,
  apiSaveHours,
} from "./lib";

// Oeffnungszeiten anpassen (nur Verwaltung)
const Hours: FC<IPageElement> = ({ setPage, args }) => {
  const business: IBusinessDetail | undefined = args?.business;

  const [hours, setHours] = useState<IHours>(() => {
    const base = business?.hours;
    if (base && Array.isArray(base.days) && base.days.length === 7) {
      return { always: !!base.always, days: base.days.map((d) => ({ ...d })) };
    }
    return { ...DEFAULT_HOURS, days: DEFAULT_HOURS.days.map((d) => ({ ...d })) };
  });
  const [saving, setSaving] = useState(false);

  if (!business) {
    return (
      <AppTemplate className="flex flex-col">
        <div className="flex items-center gap-2 px-4 pt-10 pb-3 shrink-0">
          <button onClick={() => setPage("main")} className="back-btn shrink-0">
            <FiArrowLeft />
          </button>
        </div>
      </AppTemplate>
    );
  }

  const accent = accentOf(business.color);

  const updateDay = (idx: number, patch: Partial<IHours["days"][0]>) => {
    setHours((h) => ({
      ...h,
      days: h.days.map((d, i) => (i === idx ? { ...d, ...patch } : d)),
    }));
  };

  const save = async () => {
    if (saving) return;
    setSaving(true);
    const res = await apiSaveHours(business.id, hours);
    setSaving(false);
    if (res.ok) {
      setPage("detail", { id: business.id });
    }
  };

  return (
    <AppTemplate className="flex flex-col">
      <div className="flex items-center gap-2 px-4 pt-10 pb-3 shrink-0">
        <button
          onClick={() => setPage("detail", { id: business.id })}
          className="back-btn shrink-0"
        >
          <FiArrowLeft />
        </button>
        <span className="text-sm font-bold flex-1">Öffnungszeiten</span>
        <button
          onClick={save}
          disabled={saving}
          className={`h-9 px-3.5 rounded-full text-white text-xs font-bold flex items-center gap-1.5 shadow-lg transition-all active:scale-95 disabled:opacity-60 ${accent.btn}`}
        >
          <FiCheck size={12} />
          Speichern
        </button>
      </div>

      <div className="flex-1 overflow-auto px-4 pb-6 space-y-2.5">
        {/* 24/7-Schalter */}
        <button
          onClick={() => setHours((h) => ({ ...h, always: !h.always }))}
          className="w-full flex items-center gap-2 rounded-2xl p-3.5 bg-white dark:bg-zinc-800 shadow-sm ring-1 ring-black/5 dark:ring-white/10 transition-all"
        >
          <div className="flex-1 text-left">
            <span className="text-xs font-bold block">Rund um die Uhr (24/7)</span>
            <span className="text-[10px] text-zinc-400">
              Immer geöffnet, keine festen Zeiten
            </span>
          </div>
          <div
            className={`w-10 h-6 rounded-full p-0.5 transition-colors ${
              hours.always ? "bg-emerald-500" : "bg-zinc-300 dark:bg-zinc-600"
            }`}
          >
            <div
              className={`h-5 w-5 rounded-full bg-white shadow transition-transform ${
                hours.always ? "translate-x-4" : ""
              }`}
            />
          </div>
        </button>

        {/* Wochentage */}
        {!hours.always &&
          hours.days.map((day, i) => (
            <div
              key={i}
              className="rounded-2xl p-3.5 bg-white dark:bg-zinc-800 shadow-sm ring-1 ring-black/5 dark:ring-white/10"
            >
              <div className="flex items-center gap-2">
                <span className="text-xs font-bold flex-1">{DAY_NAMES[i]}</span>
                <button
                  onClick={() => updateDay(i, { closed: !day.closed })}
                  className={`text-[10px] font-semibold px-2 py-1 rounded-full transition-all ${
                    day.closed
                      ? "bg-red-500/10 text-red-500"
                      : "bg-emerald-500/10 text-emerald-500"
                  }`}
                >
                  {day.closed ? "Geschlossen" : "Geöffnet"}
                </button>
              </div>

              {!day.closed && (
                <div className="flex items-center gap-2 mt-2">
                  <input
                    type="time"
                    value={day.open}
                    onChange={(e) => updateDay(i, { open: e.target.value })}
                    className="flex-1 bg-black/5 dark:bg-white/10 rounded-lg px-2 py-1.5 text-xs outline-none"
                  />
                  <span className="text-xs text-zinc-400">bis</span>
                  <input
                    type="time"
                    value={day.close}
                    onChange={(e) => updateDay(i, { close: e.target.value })}
                    className="flex-1 bg-black/5 dark:bg-white/10 rounded-lg px-2 py-1.5 text-xs outline-none"
                  />
                </div>
              )}
            </div>
          ))}
      </div>
    </AppTemplate>
  );
};

export default Hours;
