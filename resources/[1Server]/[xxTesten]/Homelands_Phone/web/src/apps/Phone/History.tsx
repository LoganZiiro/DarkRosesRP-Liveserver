import { format, isToday, isYesterday } from "date-fns";
import { FC, useEffect, useMemo, useState } from "react";
import { FaPhone, FaTrash, FaUserPlus } from "react-icons/fa";
import {
  FiMoreHorizontal,
  FiPhone,
  FiPhoneIncoming,
  FiPhoneMissed,
  FiPhoneOutgoing,
} from "react-icons/fi";
import { useNavigate } from "react-router-dom";
import AppTemplate, { AppHeader, Modal } from "../../components/AppTemplate";
import Avatar from "../../components/Avatar";
import { IPageElement } from "../../components/Pages";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";

interface ICall {
  id: number | string;
  contact: {
    id?: string;
    name: string;
    number: string;
    avatar?: string | null;
    exists?: boolean;
  };
  date: number;
  missed: boolean;
  hidden: boolean;
  duration: number;
  cost: number;
  outgoing: boolean;
}

/* Dev-Preview: Beispieldaten, wenn kein FiveM-Backend antwortet */
const DEV_CALLS: ICall[] = [
  { id: 1, contact: { name: "Mia Weber", number: "555123456" }, date: Math.floor(Date.now() / 1000) - 1800, missed: false, hidden: false, duration: 245, cost: 20, outgoing: true },
  { id: 2, contact: { name: "555987321", number: "555987321" }, date: Math.floor(Date.now() / 1000) - 7200, missed: true, hidden: false, duration: 0, cost: 0, outgoing: false },
  { id: 3, contact: { name: "Leon Fischer", number: "555444555" }, date: Math.floor(Date.now() / 1000) - 90000, missed: false, hidden: false, duration: 61, cost: 10, outgoing: false },
  { id: 4, contact: { name: "Unbekannte Nummer", number: "hidden" }, date: Math.floor(Date.now() / 1000) - 176400, missed: true, hidden: true, duration: 0, cost: 0, outgoing: false },
  { id: 5, contact: { name: "Mia Weber", number: "555123456" }, date: Math.floor(Date.now() / 1000) - 260000, missed: false, hidden: false, duration: 0, cost: 0, outgoing: true },
];

const formatDuration = (seconds: number) => {
  const s = Math.max(0, Math.floor(seconds || 0));
  const hours = Math.floor(s / 3600);
  const mins = Math.floor((s % 3600) / 60);
  const secs = s % 60;
  if (hours > 0) {
    return `${hours}:${mins.toString().padStart(2, "0")}:${secs
      .toString()
      .padStart(2, "0")}`;
  }
  return `${mins}:${secs.toString().padStart(2, "0")}`;
};

const formatCost = (cost: number) =>
  `$${cost % 1 === 0 ? cost.toFixed(0) : cost.toFixed(2)}`;

const HistoryPage: FC<IPageElement> = () => {
  const [calls, setCalls] = useState<ICall[]>([]);
  const [menuTarget, setMenuTarget] = useState<ICall | null>(null);
  const [delTarget, setDelTarget] = useState<ICall | null>(null);
  const { locales } = useCore();
  const navigate = useNavigate();

  const fetchCalls = () => {
    post("getCallHistory")
      .then((callHistory: any) => {
        setCalls(Array.isArray(callHistory) ? callHistory : []);
      })
      .catch(() => {
        if (process.env.NODE_ENV === "development") setCalls(DEV_CALLS);
      });
  };

  useEffect(() => {
    fetchCalls();
  }, []);

  const missedCount = useMemo(
    () => calls.filter((c) => c.missed).length,
    [calls]
  );

  const handleCall = (call: ICall) => {
    if (call.hidden) return;
    post("call", { number: call.contact.number });
  };

  const handleSaveContact = (call: ICall) => {
    navigate("/contacts", {
      state: { adding: true, number: call.contact.number },
    });
  };

  const handleDelete = () => {
    if (!delTarget) return;
    post("deleteCallLog", { id: delTarget.id }).then(() => {
      setDelTarget(null);
      fetchCalls();
    });
  };

  return (
    <AppTemplate className="px-4 pt-10 pb-[7rem] flex flex-col">
      <AppHeader className="!mb-4">
        <h1 className="text-3xl font-bold leading-none">
          {locales?.callHistory}
        </h1>
        <p className="text-xs text-zinc-400 font-normal mt-1">
          {calls.length} {locales?.callsCount || "Anrufe"}
          {missedCount > 0 &&
            ` • ${missedCount} ${locales?.callsMissedCount || "verpasst"}`}
        </p>
      </AppHeader>

      <div className="flex-1 overflow-auto -mx-1 px-1 flex flex-col gap-1">
        {calls.length === 0 ? (
          <EmptyState locales={locales} />
        ) : (
          calls.map((call, index) => (
            <CallItem
              key={`${call.id}-${index}`}
              call={call}
              locales={locales}
              onClick={() => handleCall(call)}
              onMenu={() => setMenuTarget(call)}
            />
          ))
        )}
      </div>

      {/* Kontextmenü */}
      <Modal isOpen={!!menuTarget} close={() => setMenuTarget(null)}>
        <h2 className="text-lg font-semibold mb-0.5">
          {menuTarget?.contact.name}
        </h2>
        {menuTarget && !menuTarget.hidden && (
          <p className="text-xs opacity-50 mb-3">{menuTarget.contact.number}</p>
        )}
        <div className="grid gap-1.5">
          {menuTarget && !menuTarget.hidden && (
            <button
              className="btn flex items-center justify-center gap-2"
              onClick={() => {
                handleCall(menuTarget);
                setMenuTarget(null);
              }}
            >
              <FaPhone className="text-green-500" />
              {locales?.callBack || "Anrufen"}
            </button>
          )}
          {menuTarget && !menuTarget.hidden && !menuTarget.contact.exists && (
            <button
              className="btn flex items-center justify-center gap-2"
              onClick={() => {
                handleSaveContact(menuTarget);
                setMenuTarget(null);
              }}
            >
              <FaUserPlus className="text-blue-500" />
              {locales?.addToContacts || "Zu Kontakten hinzufügen"}
            </button>
          )}
          <button
            className="btn-2 bg-red-500 text-white flex items-center justify-center gap-2"
            onClick={() => {
              setDelTarget(menuTarget);
              setMenuTarget(null);
            }}
          >
            <FaTrash /> {locales?.deleteCall}
          </button>
        </div>
      </Modal>

      {/* Löschen bestätigen */}
      <Modal isOpen={!!delTarget} close={() => setDelTarget(null)}>
        <h1 className="text-lg font-semibold mb-1">{locales?.deleteCall}</h1>
        <p className="text-sm opacity-60 mb-3">
          {locales?.deleteCallConfirm ||
            "Möchtest du diesen Eintrag wirklich löschen?"}
        </p>
        <div className="flex gap-1.5 mt-3">
          <button className="btn" onClick={() => setDelTarget(null)}>
            {locales?.cancel}
          </button>
          <button className="btn-2 bg-red-500 text-white" onClick={handleDelete}>
            {locales?.delete}
          </button>
        </div>
      </Modal>
    </AppTemplate>
  );
};

interface ICallItem {
  call: ICall;
  locales: any;
  onClick: () => void;
  onMenu: () => void;
}

const CallItem: FC<ICallItem> = ({ call, locales, onClick, onMenu }) => {
  const date = new Date(call.date * 1000);
  const time = isToday(date)
    ? `${locales?.callToday || "Heute"}, ${format(date, "HH:mm")}`
    : isYesterday(date)
    ? `${locales?.callYesterday || "Gestern"}, ${format(date, "HH:mm")}`
    : format(date, "dd.MM.yy, HH:mm");

  const DirectionIcon = call.missed
    ? FiPhoneMissed
    : call.outgoing
    ? FiPhoneOutgoing
    : FiPhoneIncoming;

  const directionLabel = call.missed
    ? locales?.callMissed || "Verpasst"
    : call.outgoing
    ? locales?.callOutgoing || "Ausgehend"
    : locales?.callIncoming || "Eingehend";

  // Detailzeile: Richtung • Dauer (bzw. "Keine Antwort") • Kosten
  const details = [directionLabel];
  if (call.duration > 0) {
    details.push(formatDuration(call.duration));
  } else if (!call.missed) {
    details.push(locales?.callNoAnswer || "Keine Antwort");
  }
  if (call.cost > 0) details.push(formatCost(call.cost));

  return (
    <div
      onClick={onClick}
      onContextMenu={(e) => {
        e.preventDefault();
        e.stopPropagation();
        onMenu();
      }}
      className="group relative select-none flex items-center gap-3 rounded-2xl p-2.5 cursor-pointer hover:bg-black/5 dark:hover:bg-white/5 transition-colors"
    >
      {/* Avatar mit Richtungs-Badge */}
      <div className="relative flex-none">
        <Avatar
          name={call.hidden ? undefined : call.contact.name}
          avatar={call.contact.avatar}
          className="!w-11 !h-11 !text-sm"
        />
        <span
          className={`absolute -bottom-0.5 -right-0.5 h-5 w-5 rounded-full flex items-center justify-center border-2 border-gray-200 dark:border-zinc-900 ${
            call.missed
              ? "bg-red-500 text-white"
              : "bg-zinc-100 dark:bg-zinc-700 text-zinc-500 dark:text-zinc-300"
          }`}
        >
          <DirectionIcon size={9} />
        </span>
      </div>

      {/* Info */}
      <div className="flex-1 min-w-0">
        <p
          className={`truncate text-[15px] font-medium ${
            call.missed ? "text-red-500" : ""
          }`}
        >
          {call.contact.name}
        </p>
        <p className="text-[13px] text-zinc-500 dark:text-zinc-400 truncate">
          {details.join(" • ")}
        </p>
      </div>

      {/* Zeit + Menü */}
      <div className="flex-none flex items-center gap-1">
        <p className="text-[12px] text-zinc-500 dark:text-zinc-400 whitespace-nowrap">
          {time}
        </p>
        <button
          onClick={(e) => {
            e.stopPropagation();
            onMenu();
          }}
          className="h-8 w-8 rounded-full flex items-center justify-center text-zinc-400 opacity-60 hover:opacity-100 hover:bg-black/5 dark:hover:bg-white/10 transition-all"
        >
          <FiMoreHorizontal size={18} />
        </button>
      </div>
    </div>
  );
};

const EmptyState: FC<{ locales: any }> = ({ locales }) => (
  <div className="h-full flex flex-col items-center justify-center text-center text-zinc-400 gap-3 py-16">
    <div className="h-16 w-16 rounded-2xl bg-black/5 dark:bg-white/5 flex items-center justify-center">
      <FiPhone className="opacity-40" size={26} />
    </div>
    <div>
      <p className="text-sm font-medium">{locales?.noCallsFound}</p>
      <p className="text-xs opacity-70 mt-1">
        {locales?.noCallsFoundDesc ||
          "Getätigte und verpasste Anrufe erscheinen hier."}
      </p>
    </div>
  </div>
);

export default HistoryPage;
