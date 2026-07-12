import { differenceInDays, format } from "date-fns";
import {
  FC,
  useCallback,
  useEffect,
  useMemo,
  useRef,
  useState,
} from "react";
import { FaCheckDouble, FaPause, FaPhone, FaPlay, FaTrash } from "react-icons/fa";
import { FiMoreHorizontal, FiVoicemail } from "react-icons/fi";
import AppTemplate, { AppHeader, Modal } from "../../components/AppTemplate";
import Avatar from "../../components/Avatar";
import { IPageElement } from "../../components/Pages";
import { useNuiEvent } from "../../lib/hooks/useNuiEvent";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";

interface IVoicemail {
  id: number | string;
  from: string;
  duration: number;
  timestamp: number;
  audioUrl?: string;
  audioData?: any;
  listened?: boolean;
}

interface IContact {
  name: string;
  number: string;
  avatar?: string | null;
}

const VoicemailPage: FC<IPageElement> = () => {
  const { locales } = useCore();
  const [voicemails, setVoicemails] = useState<IVoicemail[]>([]);
  const [contacts, setContacts] = useState<Record<string, IContact>>({});
  const [playingId, setPlayingId] = useState<string | number | null>(null);
  const [progress, setProgress] = useState(0);
  const [delTarget, setDelTarget] = useState<IVoicemail | null>(null);
  const [menuTarget, setMenuTarget] = useState<IVoicemail | null>(null);

  const audioRef = useRef<HTMLAudioElement | null>(null);

  useEffect(() => {
    post("getVoicemails").then((data: IVoicemail[]) => {
      setVoicemails(Array.isArray(data) ? data : []);
    });
    post("getContacts").then((list: IContact[]) => {
      const map: Record<string, IContact> = {};
      (list || []).forEach((c) => {
        if (c?.number) map[c.number] = c;
      });
      setContacts(map);
    });
  }, []);

  const handleVoicemailAdded = useCallback((voicemail: IVoicemail) => {
    setVoicemails((prev) => [voicemail, ...prev.filter((v) => v.id !== voicemail.id)]);
  }, []);

  useNuiEvent("voicemailAdded", handleVoicemailAdded);

  // Neueste zuerst
  const sorted = useMemo(
    () => [...voicemails].sort((a, b) => (b.timestamp || 0) - (a.timestamp || 0)),
    [voicemails]
  );
  const newCount = useMemo(
    () => voicemails.filter((v) => !v.listened).length,
    [voicemails]
  );

  const stopAudio = useCallback(() => {
    const audio = audioRef.current;
    if (audio) {
      audio.pause();
      audio.currentTime = 0;
    }
    setPlayingId(null);
    setProgress(0);
  }, []);

  const markListened = useCallback((id: string | number) => {
    setVoicemails((prev) =>
      prev.map((v) => (v.id === id ? { ...v, listened: true } : v))
    );
    post("markVoicemailListened", { voicemailId: id });
  }, []);

  const handlePlay = useCallback(
    (voicemail: IVoicemail) => {
      const audio = audioRef.current;
      if (!audio) return;

      // Bereits laufende Voicemail -> pausieren/stoppen
      if (playingId === voicemail.id) {
        stopAudio();
        return;
      }

      const src = voicemail.audioUrl
        ? voicemail.audioUrl
        : voicemail.audioData
        ? URL.createObjectURL(
            new Blob([voicemail.audioData], { type: "audio/wav" })
          )
        : null;

      if (src) {
        audio.src = src;
        audio.currentTime = 0;
        audio.play().catch(() => setPlayingId(null));
        setPlayingId(voicemail.id);
        setProgress(0);
      }

      // Sofort lokal als gehört markieren (verhindert das Zurückspringen auf "Neu")
      if (!voicemail.listened) markListened(voicemail.id);
    },
    [playingId, stopAudio, markListened]
  );

  const handleMarkAll = () => {
    voicemails.forEach((v) => {
      if (!v.listened) post("markVoicemailListened", { voicemailId: v.id });
    });
    setVoicemails((prev) => prev.map((v) => ({ ...v, listened: true })));
  };

  const handleDelete = () => {
    if (!delTarget) return;
    if (playingId === delTarget.id) stopAudio();
    post("deleteVoicemail", { voicemailId: delTarget.id }).then(() => {
      setVoicemails((prev) => prev.filter((v) => v.id !== delTarget.id));
      setDelTarget(null);
    });
  };

  const handleCallBack = (number: string) => {
    post("call", { number });
  };

  return (
    <AppTemplate className="px-4 pt-10 pb-6 flex flex-col">
      <audio
        ref={audioRef}
        className="hidden"
        onTimeUpdate={(e) => {
          const el = e.currentTarget;
          if (el.duration) setProgress(el.currentTime / el.duration);
        }}
        onEnded={stopAudio}
      />

      <AppHeader className="flex justify-between items-start !mb-4">
        <div>
          <h1 className="text-3xl font-bold leading-none">{locales?.voicemail}</h1>
          <p className="text-xs text-zinc-400 font-normal mt-1">
            {newCount > 0
              ? `${newCount} ${locales?.voicemailNew}`
              : `${voicemails.length} ${locales?.voicemailMessages}`}
          </p>
        </div>
        {newCount > 0 && (
          <button
            onClick={handleMarkAll}
            title={locales?.voicemailMarkAllRead}
            className="h-10 w-10 rounded-full bg-black/5 dark:bg-white/5 hover:bg-black/10 dark:hover:bg-white/10 text-blue-500 flex items-center justify-center transition-all active:scale-95"
          >
            <FaCheckDouble size={15} />
          </button>
        )}
      </AppHeader>

      <div className="flex-1 overflow-auto -mx-1 px-1 flex flex-col gap-1">
        {sorted.length === 0 ? (
          <EmptyState locales={locales} />
        ) : (
          sorted.map((voicemail) => (
            <VoicemailItem
              key={voicemail.id}
              voicemail={voicemail}
              contact={contacts[voicemail.from]}
              isPlaying={playingId === voicemail.id}
              progress={playingId === voicemail.id ? progress : 0}
              locales={locales}
              onPlay={() => handlePlay(voicemail)}
              onMenu={() => setMenuTarget(voicemail)}
            />
          ))
        )}
      </div>

      {/* Kontextmenü */}
      <Modal isOpen={!!menuTarget} close={() => setMenuTarget(null)}>
        <h2 className="text-lg font-semibold mb-3">
          {menuTarget
            ? contacts[menuTarget.from]?.name || menuTarget.from
            : ""}
        </h2>
        <div className="grid gap-1.5">
          <button
            className="btn flex items-center justify-center gap-2"
            onClick={() => {
              if (menuTarget) handleCallBack(menuTarget.from);
              setMenuTarget(null);
            }}
          >
            <FaPhone className="text-green-500" /> {locales?.voicemailCallBack}
          </button>
          <button
            className="btn-2 bg-red-500 text-white flex items-center justify-center gap-2"
            onClick={() => {
              setDelTarget(menuTarget);
              setMenuTarget(null);
            }}
          >
            <FaTrash /> {locales?.voicemailDelete}
          </button>
        </div>
      </Modal>

      {/* Löschen bestätigen */}
      <Modal isOpen={!!delTarget} close={() => setDelTarget(null)}>
        <h1 className="text-lg font-semibold mb-1">{locales?.voicemailDelete}</h1>
        <p className="text-sm opacity-60 mb-3">{locales?.voicemailDeleteConfirm}</p>
        <div className="flex gap-1.5 mt-3">
          <button className="btn" onClick={() => setDelTarget(null)}>
            {locales?.cancel}
          </button>
          <button
            className="btn-2 bg-red-500 text-white"
            onClick={handleDelete}
          >
            {locales?.delete}
          </button>
        </div>
      </Modal>
    </AppTemplate>
  );
};

interface IVoicemailItem {
  voicemail: IVoicemail;
  contact?: IContact;
  isPlaying: boolean;
  progress: number;
  locales: any;
  onPlay: () => void;
  onMenu: () => void;
}

const formatDuration = (seconds: number) => {
  const s = Math.max(0, Math.floor(seconds || 0));
  const mins = Math.floor(s / 60);
  const secs = s % 60;
  return `${mins}:${secs.toString().padStart(2, "0")}`;
};

const VoicemailItem: FC<IVoicemailItem> = ({
  voicemail,
  contact,
  isPlaying,
  progress,
  locales,
  onPlay,
  onMenu,
}) => {
  const unread = !voicemail.listened;
  const displayName = contact?.name || voicemail.from || locales?.voicemailUnknown;

  const time = voicemail.timestamp
    ? format(
        new Date(voicemail.timestamp * 1000),
        differenceInDays(new Date(), new Date(voicemail.timestamp * 1000)) < 1
          ? "HH:mm"
          : "dd.MM.yyyy"
      )
    : "";

  return (
    <div
      onClick={onPlay}
      onContextMenu={(e) => {
        e.preventDefault();
        e.stopPropagation();
        onMenu();
      }}
      className="group relative select-none flex items-center gap-3 rounded-2xl p-2.5 cursor-pointer hover:bg-black/5 dark:hover:bg-white/5 transition-colors"
    >
      {/* Play / Pause */}
      <div className="relative flex-none">
        <div
          className={`h-11 w-11 rounded-full flex items-center justify-center text-white transition-all ${
            isPlaying
              ? "bg-emerald-500"
              : unread
              ? "bg-blue-500"
              : "bg-zinc-400 dark:bg-zinc-600"
          }`}
        >
          {isPlaying ? (
            <FaPause size={14} />
          ) : (
            <FaPlay size={14} className="ml-0.5" />
          )}
        </div>
        {isPlaying && (
          <span className="absolute inset-0 rounded-full border-2 border-emerald-500/40 animate-ping" />
        )}
      </div>

      {/* Info */}
      <div className="flex-1 min-w-0">
        <div className="flex items-center gap-2">
          <p
            className={`truncate text-[15px] ${
              unread ? "font-semibold" : "font-medium"
            }`}
          >
            {displayName}
          </p>
          {unread && (
            <span className="flex-none text-[10px] font-bold uppercase tracking-wide text-emerald-500 bg-emerald-500/10 px-1.5 py-0.5 rounded-full">
              {locales?.voicemailNew}
            </span>
          )}
        </div>

        {isPlaying ? (
          <div className="mt-1.5 h-1 w-full rounded-full bg-black/10 dark:bg-white/10 overflow-hidden">
            <div
              className="h-full bg-emerald-500 transition-[width] duration-150"
              style={{ width: `${Math.min(100, progress * 100)}%` }}
            />
          </div>
        ) : (
          <p className="text-[13px] text-zinc-500 dark:text-zinc-400 truncate">
            {formatDuration(voicemail.duration)}
            {time && ` • ${time}`}
          </p>
        )}
      </div>

      {/* Mehr */}
      <button
        onClick={(e) => {
          e.stopPropagation();
          onMenu();
        }}
        className="flex-none h-8 w-8 rounded-full flex items-center justify-center text-zinc-400 opacity-60 hover:opacity-100 hover:bg-black/5 dark:hover:bg-white/10 transition-all"
        title={locales?.voicemailCallBack}
      >
        <FiMoreHorizontal size={18} />
      </button>
    </div>
  );
};

const EmptyState: FC<{ locales: any }> = ({ locales }) => (
  <div className="h-full flex flex-col items-center justify-center text-center text-zinc-400 gap-3 py-16">
    <div className="h-16 w-16 rounded-2xl bg-black/5 dark:bg-white/5 flex items-center justify-center">
      <FiVoicemail className="opacity-40" size={26} />
    </div>
    <div>
      <p className="text-sm font-medium">{locales?.voicemailNoMessages}</p>
      <p className="text-xs opacity-70 mt-1">{locales?.voicemailNoMessagesDesc}</p>
    </div>
  </div>
);

export default VoicemailPage;
