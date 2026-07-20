import React, { FC, useCallback, useEffect, useState } from "react";
import {
  FiArrowLeft,
  FiChevronRight,
  FiClock,
  FiEdit3,
  FiHeadphones,
  FiMail,
  FiMapPin,
  FiPhone,
  FiPlus,
  FiTrash2,
  FiUsers,
} from "react-icons/fi";
import AppTemplate from "../../components/AppTemplate";
import { IPageElement } from "../../components/Pages";
import { BusinessAvatar, DutyDot, OpenBadge, Stars } from "./components";
import {
  DAY_NAMES,
  IBusinessDetail,
  IEmployee,
  IPost,
  accentOf,
  apiCall,
  apiDeletePost,
  apiGetBusiness,
  apiToggleDuty,
  clamp,
  isOpenNow,
  sinceTime,
  timeAgo,
} from "./lib";

const Detail: FC<IPageElement> = ({ setPage, args }) => {
  const id: string | undefined = args?.id;
  const [business, setBusiness] = useState<IBusinessDetail | null>(null);
  const [tab, setTab] = useState<string>(args?.tab || "info");
  const [dutyBusy, setDutyBusy] = useState(false);

  const load = useCallback(() => {
    if (!id) return;
    apiGetBusiness(id).then(setBusiness);
  }, [id]);

  useEffect(() => {
    load();
  }, [load]);

  // Live-Sync: Aenderungen an dieser Firma -> neu laden
  useEffect(() => {
    const listener = (e: MessageEvent) => {
      if (e.data?.type === "businessRefresh" && (!e.data?.business || e.data?.business === id)) {
        load();
      }
    };
    window.addEventListener("message", listener);
    return () => window.removeEventListener("message", listener);
  }, [load, id]);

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
  const dutyActive = business.duty.length > 0;

  const toggleDuty = async () => {
    if (dutyBusy) return;
    setDutyBusy(true);
    const res = await apiToggleDuty(business.id);
    setDutyBusy(false);
    if (res.ok) load();
  };

  return (
    <AppTemplate className="flex flex-col">
      <div className="flex items-center gap-2 px-4 pt-10 pb-3 shrink-0">
        <button onClick={() => setPage("main")} className="back-btn shrink-0">
          <FiArrowLeft />
        </button>
        <div className="flex-1" />
      </div>

      <div className="flex-1 overflow-auto px-4 pb-6">
        {/* Kopf */}
        <div className="flex items-center gap-3 mb-3">
          <BusinessAvatar business={business} size="h-16 w-16" textSize="text-2xl" />
          <div className="flex-1 min-w-0">
            <h1 className="text-xl font-bold leading-tight" style={clamp(2)}>
              {business.label}
            </h1>
            <div className="flex items-center gap-1.5 mt-1 flex-wrap">
              <OpenBadge hours={business.hours} />
              {business.isEmployee && (
                <span className="text-[10px] font-semibold px-2 py-0.5 rounded-full bg-black/5 dark:bg-white/10 text-zinc-500 dark:text-zinc-300">
                  Mein Unternehmen
                </span>
              )}
            </div>
          </div>
        </div>

        {business.description && (
          <p className="text-xs text-zinc-500 dark:text-zinc-400 leading-snug mb-3">
            {business.description}
          </p>
        )}

        {/* Bewertungen (oeffnet die Bewertungs-Seite) */}
        {business.reviewsEnabled && (
          <button
            onClick={() => setPage("reviews", { business })}
            className="w-full flex items-center gap-2 rounded-2xl p-3 mb-2 bg-white dark:bg-zinc-800 shadow-sm ring-1 ring-black/5 dark:ring-white/10 hover:ring-black/10 dark:hover:ring-white/20 transition-all"
          >
            <Stars rating={business.rating?.average || 0} size={14} />
            <span className="text-xs font-semibold">
              {business.rating && business.rating.count > 0
                ? business.rating.average.toFixed(1)
                : "–"}
            </span>
            <span className="text-xs text-zinc-400">
              {business.rating?.count || 0} Bewertungen
            </span>
            <div className="flex-1" />
            <FiChevronRight size={14} className="text-zinc-400" />
          </button>
        )}

        {/* Leitstellen-Status */}
        <div
          className={`rounded-2xl p-3.5 mb-2 ring-1 transition-all ${
            dutyActive
              ? "bg-emerald-500/10 ring-emerald-500/30"
              : "bg-white dark:bg-zinc-800 ring-black/5 dark:ring-white/10 shadow-sm"
          }`}
        >
          <div className="flex items-center gap-2">
            <FiHeadphones
              size={16}
              className={dutyActive ? "text-emerald-500" : "text-zinc-400"}
            />
            <span className="text-sm font-bold flex-1">{business.dispatchLabel}</span>
            <span
              className={`inline-flex items-center gap-1.5 text-[10px] font-semibold ${
                dutyActive ? "text-emerald-500" : "text-zinc-400"
              }`}
            >
              <DutyDot active={dutyActive} />
              {dutyActive ? "Besetzt" : "Nicht besetzt"}
            </span>
          </div>

          {dutyActive && (
            <div className="mt-2 space-y-1">
              {business.duty.map((d) => (
                <div
                  key={d.identifier}
                  className="flex items-center gap-2 text-xs text-zinc-600 dark:text-zinc-300"
                >
                  <span className="font-semibold">{d.name}</span>
                  <span className="text-zinc-400 text-[10px]">seit {sinceTime(d.since)} Uhr</span>
                </div>
              ))}
            </div>
          )}

          {business.canDuty && (
            <button
              onClick={toggleDuty}
              disabled={dutyBusy}
              className={`mt-2.5 w-full py-2 rounded-xl text-xs font-bold text-white transition-all active:scale-[0.98] disabled:opacity-60 ${
                business.onDuty
                  ? "bg-zinc-500 hover:bg-zinc-600"
                  : "bg-emerald-500 hover:bg-emerald-600 shadow-lg shadow-emerald-500/30"
              }`}
            >
              {business.onDuty
                ? `${business.dispatchLabel} verlassen`
                : `${business.dispatchLabel} besetzen`}
            </button>
          )}
        </div>

        {/* Anrufen */}
        {business.number && (
          <button
            onClick={() => apiCall(business.number as string)}
            className={`w-full flex items-center justify-center gap-2 py-2.5 rounded-2xl text-sm font-bold text-white mb-3 shadow-lg transition-all active:scale-[0.98] ${accent.btn}`}
          >
            <FiPhone size={14} />
            Anrufen
          </button>
        )}

        {/* Tabs: Info / News */}
        <div className="flex gap-1 p-1 rounded-xl bg-black/5 dark:bg-white/5 mb-3 text-xs font-semibold">
          {[
            { id: "info", label: "Info" },
            { id: "news", label: `News${business.posts.length > 0 ? ` (${business.posts.length})` : ""}` },
          ].map((t) => (
            <button
              key={t.id}
              onClick={() => setTab(t.id)}
              className={`flex-1 px-3 py-1.5 rounded-lg transition-all ${
                tab === t.id
                  ? "bg-white dark:bg-zinc-700 shadow-sm text-zinc-900 dark:text-white"
                  : "text-zinc-500 hover:text-zinc-700 dark:hover:text-zinc-300"
              }`}
            >
              {t.label}
            </button>
          ))}
        </div>

        {tab === "info" ? (
          <InfoTab business={business} setPage={setPage} />
        ) : (
          <NewsTab business={business} setPage={setPage} reload={load} />
        )}
      </div>
    </AppTemplate>
  );
};

/* ------------------------------- Info-Tab -------------------------------- */

const InfoTab: FC<{
  business: IBusinessDetail;
  setPage: (page: any, args?: any) => void;
}> = ({ business, setPage }) => {
  const today = (new Date().getDay() + 6) % 7;
  const open = isOpenNow(business.hours);

  return (
    <div className="space-y-2.5">
      {/* Oeffnungszeiten */}
      <div className="rounded-2xl p-3.5 bg-white dark:bg-zinc-800 shadow-sm ring-1 ring-black/5 dark:ring-white/10">
        <div className="flex items-center gap-2 mb-2">
          <FiClock size={14} className="text-zinc-400" />
          <span className="text-xs font-bold flex-1">Öffnungszeiten</span>
          {business.canManage && (
            <button
              onClick={() => setPage("hours", { business })}
              className="h-7 w-7 rounded-full bg-black/5 dark:bg-white/10 flex items-center justify-center transition-all active:scale-95"
              title="Öffnungszeiten anpassen"
            >
              <FiEdit3 size={12} />
            </button>
          )}
        </div>

        {!business.hours ? (
          <p className="text-xs text-zinc-400">Keine Öffnungszeiten hinterlegt</p>
        ) : business.hours.always ? (
          <p className="text-xs font-semibold text-emerald-500">Rund um die Uhr geöffnet (24/7)</p>
        ) : (
          <div className="space-y-1">
            {business.hours.days.map((d, i) => (
              <div
                key={i}
                className={`flex items-center justify-between text-xs ${
                  i === today
                    ? "font-bold text-zinc-900 dark:text-white"
                    : "text-zinc-500 dark:text-zinc-400"
                }`}
              >
                <span>{DAY_NAMES[i]}</span>
                <span className={d.closed ? "text-red-400" : ""}>
                  {d.closed ? "Geschlossen" : `${d.open} – ${d.close} Uhr`}
                </span>
              </div>
            ))}
          </div>
        )}

        {open !== null && (
          <p
            className={`text-[10px] font-semibold mt-2 ${
              open ? "text-emerald-500" : "text-red-400"
            }`}
          >
            {open ? "● Jetzt geöffnet" : "● Aktuell geschlossen"}
          </p>
        )}
      </div>

      {/* Kontakt */}
      <div className="rounded-2xl p-3.5 bg-white dark:bg-zinc-800 shadow-sm ring-1 ring-black/5 dark:ring-white/10 space-y-2">
        <span className="text-xs font-bold block">Kontakt</span>
        {business.number && (
          <button
            onClick={() => apiCall(business.number as string)}
            className="flex items-center gap-2 text-xs text-zinc-600 dark:text-zinc-300 hover:text-zinc-900 dark:hover:text-white transition-colors"
          >
            <FiPhone size={12} className="text-zinc-400 shrink-0" />
            {business.number}
          </button>
        )}
        {business.email && (
          <div className="flex items-center gap-2 text-xs text-zinc-600 dark:text-zinc-300">
            <FiMail size={12} className="text-zinc-400 shrink-0" />
            {business.email}
          </div>
        )}
        {business.address && (
          <div className="flex items-center gap-2 text-xs text-zinc-600 dark:text-zinc-300">
            <FiMapPin size={12} className="text-zinc-400 shrink-0" />
            {business.address}
          </div>
        )}
        {!business.number && !business.email && !business.address && (
          <p className="text-xs text-zinc-400">Keine Kontaktdaten hinterlegt</p>
        )}
      </div>

      {/* Mitarbeiter (automatische Liste, config: listEmployees) */}
      {business.employees && business.employees.length > 0 && (
        <div className="rounded-2xl p-3.5 bg-white dark:bg-zinc-800 shadow-sm ring-1 ring-black/5 dark:ring-white/10">
          <div className="flex items-center gap-2 mb-2">
            <FiUsers size={14} className="text-zinc-400" />
            <span className="text-xs font-bold">
              Mitarbeiter ({business.employees.length})
            </span>
          </div>
          <div className="space-y-2.5">
            {business.employees.map((e) => (
              <EmployeeRow key={e.identifier} employee={e} />
            ))}
          </div>
        </div>
      )}
    </div>
  );
};

const EmployeeRow: FC<{ employee: IEmployee }> = ({ employee }) => (
  <div className="flex items-start gap-2.5">
    <div className="h-8 w-8 rounded-full bg-black/5 dark:bg-white/10 flex items-center justify-center shrink-0 mt-0.5">
      <span className="text-[11px] font-bold text-zinc-500 dark:text-zinc-300 select-none">
        {employee.name
          .split(" ")
          .map((p) => p.slice(0, 1))
          .slice(0, 2)
          .join("")
          .toUpperCase()}
      </span>
    </div>
    <div className="flex-1 min-w-0">
      <div className="flex items-center gap-1.5">
        <span className="text-xs font-semibold" style={clamp(1)}>
          {employee.name}
        </span>
        {employee.gradeLabel && (
          <span className="text-[9px] font-semibold px-1.5 py-px rounded-full bg-black/5 dark:bg-white/10 text-zinc-400 shrink-0">
            {employee.gradeLabel}
          </span>
        )}
      </div>
      {employee.number ? (
        <button
          onClick={() => apiCall(employee.number as string)}
          className="flex items-center gap-1 text-[10px] text-zinc-500 dark:text-zinc-400 hover:text-zinc-900 dark:hover:text-white transition-colors mt-0.5"
        >
          <FiPhone size={9} />
          {employee.number}
        </button>
      ) : (
        <p className="text-[10px] text-zinc-400 mt-0.5">Keine Nummer hinterlegt</p>
      )}
      {employee.email && (
        <div className="flex items-center gap-1 text-[10px] text-zinc-500 dark:text-zinc-400 mt-0.5">
          <FiMail size={9} />
          <span style={clamp(1)}>{employee.email}</span>
        </div>
      )}
    </div>
  </div>
);

/* ------------------------------- News-Tab -------------------------------- */

const NewsTab: FC<{
  business: IBusinessDetail;
  setPage: (page: any, args?: any) => void;
  reload: () => void;
}> = ({ business, setPage, reload }) => {
  const accent = accentOf(business.color);

  const removePost = async (post: IPost) => {
    await apiDeletePost(business.id, post.id);
    reload();
  };

  return (
    <div className="space-y-2.5">
      {business.canManage && (
        <button
          onClick={() => setPage("editor", { business })}
          className={`w-full flex items-center justify-center gap-2 py-2 rounded-2xl text-xs font-bold text-white shadow-lg transition-all active:scale-[0.98] ${accent.btn}`}
        >
          <FiPlus size={14} />
          Neuen Beitrag verfassen
        </button>
      )}

      {business.posts.length === 0 ? (
        <div className="flex flex-col items-center justify-center text-center text-zinc-400 gap-2 py-10">
          <p className="text-sm">Noch keine Beiträge</p>
        </div>
      ) : (
        business.posts.map((post) => (
          <div
            key={post.id}
            className="rounded-2xl bg-white dark:bg-zinc-800 shadow-sm ring-1 ring-black/5 dark:ring-white/10 overflow-hidden"
          >
            {post.image && (
              <img src={post.image} className="w-full h-32 object-cover" />
            )}
            <div className="p-3.5">
              <div className="flex items-start gap-2">
                <h3 className="font-bold text-sm leading-tight flex-1">{post.title}</h3>
                {business.canManage && (
                  <div className="flex gap-1 shrink-0">
                    <button
                      onClick={() => setPage("editor", { business, post })}
                      className="h-6 w-6 rounded-full bg-black/5 dark:bg-white/10 flex items-center justify-center transition-all active:scale-95"
                      title="Bearbeiten"
                    >
                      <FiEdit3 size={10} />
                    </button>
                    <button
                      onClick={() => removePost(post)}
                      className="h-6 w-6 rounded-full bg-black/5 dark:bg-white/10 flex items-center justify-center text-red-500 transition-all active:scale-95"
                      title="Löschen"
                    >
                      <FiTrash2 size={10} />
                    </button>
                  </div>
                )}
              </div>
              {post.content && (
                <p className="text-xs text-zinc-500 dark:text-zinc-400 leading-snug mt-1 whitespace-pre-wrap">
                  {post.content}
                </p>
              )}
              <div className="flex items-center gap-2 text-[10px] text-zinc-400 mt-2">
                {post.authorName && <span>{post.authorName}</span>}
                {post.authorName && <span>·</span>}
                <span>{timeAgo(post.createdAt)}</span>
                {post.updatedAt > post.createdAt && <span>(bearbeitet)</span>}
              </div>
            </div>
          </div>
        ))
      )}
    </div>
  );
};

export default Detail;
