import { AnimatePresence, motion } from "framer-motion";
import { FC, useEffect, useState } from "react";
import {
  FaLock,
  FaPlus,
  FaSignInAlt,
  FaUserSecret,
  FaUsers,
} from "react-icons/fa";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";
import { NGroup, timeAgo } from "./lib";
import { useNull } from "./index";

const Groups = () => {
  const { identity, setPage } = useNull();
  const [groups, setGroups] = useState<NGroup[]>([]);
  const [loaded, setLoaded] = useState(false);
  const [modal, setModal] = useState<"create" | "join" | "alias" | null>(null);

  const loadGroups = () => {
    post("nullchat:getGroups")
      .then((res: any) => {
        setGroups(Array.isArray(res) ? res : []);
        setLoaded(true);
      })
      .catch(() => setLoaded(true));
  };

  useEffect(() => {
    loadGroups();

    // Neue Nachricht irgendwo -> Liste still aktualisieren
    const listener = ({ data }: any) => {
      if (data.type === "nullRefresh") loadGroups();
    };
    window.addEventListener("message", listener);
    return () => window.removeEventListener("message", listener);
  }, []);

  return (
    <div className="w-full h-full flex flex-col pt-[50px] relative">
      {/* Kopfzeile */}
      <div className="flex items-center justify-between px-4 pb-3 select-none">
        <div className="flex items-center gap-2">
          <span
            className="font-mono text-2xl text-[#00E68A]"
            style={{ textShadow: "0 0 10px rgba(0,230,138,0.6)" }}
          >
            &empty;
          </span>
          <span className="font-mono text-lg tracking-[0.3em] text-white">
            NULL
          </span>
        </div>
        <div
          onClick={() => setModal("alias")}
          className="flex items-center gap-1.5 cursor-pointer rounded-full px-2.5 py-1 bg-[#0C1210] border border-[#00E68A] border-opacity-20 hover:border-opacity-50"
        >
          <FaUserSecret className="text-[#00E68A] text-xs" />
          <span className="font-mono text-[10px] text-zinc-300 max-w-[100px] truncate">
            {identity?.alias || "..."}
          </span>
        </div>
      </div>

      {/* Aktionen */}
      <div className="flex gap-2 px-4 pb-3">
        <ActionButton
          icon={<FaPlus />}
          label="Erstellen"
          onClick={() => setModal("create")}
        />
        <ActionButton
          icon={<FaSignInAlt />}
          label="Beitreten"
          onClick={() => setModal("join")}
        />
      </div>

      <div className="h-[1px] mx-4 bg-[#00E68A] opacity-10" />

      {/* Gruppenliste */}
      <div className="flex-1 overflow-y-auto px-4 pt-3 pb-16">
        {loaded && groups.length < 1 && (
          <div className="flex flex-col items-center gap-2 pt-16 select-none opacity-40">
            <span className="font-mono text-3xl text-[#00E68A]">&empty;</span>
            <p className="font-mono text-[10px] text-zinc-400 text-center leading-relaxed">
              Keine Gruppen.
              <br />
              Erstelle eine oder tritt einer bei.
            </p>
          </div>
        )}

        {groups.map((group) => (
          <GroupRow
            key={group.id}
            group={group}
            onClick={() => setPage({ page: "chat", group })}
          />
        ))}
      </div>

      <CreateModal
        isOpen={modal === "create"}
        close={() => setModal(null)}
        onDone={(group: NGroup) => {
          setModal(null);
          loadGroups();
          setPage({ page: "chat", group });
        }}
      />
      <JoinModal
        isOpen={modal === "join"}
        close={() => setModal(null)}
        onDone={(group: NGroup) => {
          setModal(null);
          loadGroups();
          setPage({ page: "chat", group });
        }}
      />
      <AliasModal isOpen={modal === "alias"} close={() => setModal(null)} />
    </div>
  );
};

const ActionButton: FC<{
  icon: any;
  label: string;
  onClick: () => void;
}> = ({ icon, label, onClick }) => (
  <div
    onClick={onClick}
    className="flex-1 flex items-center justify-center gap-2 py-2 rounded-md cursor-pointer select-none bg-[#0C1210] border border-[#00E68A] border-opacity-20 text-[#00E68A] hover:bg-[#101815] hover:border-opacity-50"
  >
    <span className="text-xs">{icon}</span>
    <span className="font-mono text-xs">{label}</span>
  </div>
);

const GroupRow: FC<{ group: NGroup; onClick: () => void }> = ({
  group,
  onClick,
}) => (
  <div
    onClick={onClick}
    className="flex items-center gap-3 p-3 mb-2 rounded-md cursor-pointer select-none bg-[#0C1210] border border-[#00E68A] border-opacity-10 hover:border-opacity-40"
  >
    <div className="flex-1 min-w-0">
      <div className="flex items-center gap-1.5">
        <span className="font-mono text-[#00E68A]">#</span>
        <span className="font-mono text-sm text-white truncate">
          {group.name}
        </span>
        {group.hasPassword && (
          <FaLock className="text-[9px] text-zinc-500 shrink-0" />
        )}
        <span className="flex items-center gap-1 text-[9px] text-zinc-500 shrink-0">
          <FaUsers /> {group.members}
        </span>
      </div>
      <p className="text-[11px] text-zinc-500 truncate mt-0.5">
        {group.lastMessage ? (
          <>
            <span className="text-zinc-400">{group.lastMessage.alias}:</span>{" "}
            {group.lastMessage.content}
          </>
        ) : (
          <span className="italic opacity-60">Noch keine Nachrichten</span>
        )}
      </p>
    </div>
    <div className="flex flex-col items-end gap-1 shrink-0">
      {group.lastMessage && (
        <span className="text-[9px] text-zinc-600 font-mono">
          {timeAgo(group.lastMessage.timestamp)}
        </span>
      )}
      {group.unread > 0 && (
        <span className="min-w-[18px] h-[18px] px-1 flex items-center justify-center rounded-full bg-[#00E68A] text-black text-[10px] font-bold">
          {group.unread > 99 ? "99+" : group.unread}
        </span>
      )}
    </div>
  </div>
);

// --- Modals im Null-Design ------------------------------------------------------

export const NullModal: FC<{
  isOpen: boolean;
  close: () => void;
  title: string;
}> = ({ isOpen, close, title, children }) => {
  const { animations } = useCore();

  return (
    <AnimatePresence>
      {isOpen && (
        <motion.div
          initial={{ opacity: 0 }}
          animate={{ opacity: 1 }}
          exit={{ opacity: 0 }}
          onClick={close}
          transition={{ type: "keyframes", duration: animations ? 0.15 : 0 }}
          className="absolute flex z-50 bg-black bg-opacity-70 items-center justify-center px-5 w-full h-full top-0 left-0"
        >
          <motion.div
            initial={{ y: -20, opacity: 0 }}
            animate={{ y: 0, opacity: 1 }}
            exit={{ y: 20, opacity: 0 }}
            transition={{ type: "keyframes", duration: animations ? 0.15 : 0 }}
            className="bg-[#0C1210] border border-[#00E68A] border-opacity-25 rounded-md p-4 w-full"
            style={{ boxShadow: "0 0 25px rgba(0,230,138,0.15)" }}
            onClick={(e) => e.stopPropagation()}
          >
            <p className="font-mono text-xs tracking-[0.25em] text-[#00E68A] uppercase mb-3 select-none">
              {title}
            </p>
            {children}
          </motion.div>
        </motion.div>
      )}
    </AnimatePresence>
  );
};

export const NullInput: FC<{
  value: string;
  onChange: (val: string) => void;
  placeholder: string;
  maxLength?: number;
  onEnter?: () => void;
}> = ({ value, onChange, placeholder, maxLength, onEnter }) => (
  <input
    value={value}
    onChange={(e) => onChange(e.target.value)}
    onKeyUp={(e) => e.key === "Enter" && onEnter && onEnter()}
    placeholder={placeholder}
    maxLength={maxLength}
    className="w-full bg-black bg-opacity-40 border border-[#00E68A] border-opacity-20 focus:border-opacity-60 rounded-md px-3 py-2 mb-2 font-mono text-sm text-white placeholder-zinc-600 outline-none"
  />
);

export const NullButton: FC<{
  label: string;
  onClick: () => void;
  disabled?: boolean;
}> = ({ label, onClick, disabled }) => (
  <div
    onClick={() => !disabled && onClick()}
    className={`w-full py-2 rounded-md text-center font-mono text-sm select-none ${
      disabled
        ? "bg-zinc-900 text-zinc-600 cursor-default"
        : "bg-[#00E68A] text-black cursor-pointer hover:bg-opacity-80"
    }`}
  >
    {label}
  </div>
);

export const NullError: FC<{ error: string }> = ({ error }) => (
  <>
    {error && (
      <p className="font-mono text-[11px] text-red-400 mb-2">! {error}</p>
    )}
  </>
);

const CreateModal: FC<{
  isOpen: boolean;
  close: () => void;
  onDone: (group: NGroup) => void;
}> = ({ isOpen, close, onDone }) => {
  const [name, setName] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  const create = () => {
    if (busy) return;
    setBusy(true);
    setError("");
    post("nullchat:createGroup", { name, password })
      .then((res: any) => {
        setBusy(false);
        if (res?.error) return setError(res.error);
        setName("");
        setPassword("");
        onDone(res.group);
      })
      .catch(() => {
        setBusy(false);
        setError("Verbindung fehlgeschlagen");
      });
  };

  return (
    <NullModal isOpen={isOpen} close={close} title="Gruppe erstellen">
      <NullInput
        value={name}
        onChange={setName}
        placeholder="Gruppenname"
        maxLength={24}
      />
      <NullInput
        value={password}
        onChange={setPassword}
        placeholder="Passwort (optional)"
        maxLength={30}
        onEnter={create}
      />
      <p className="font-mono text-[9px] text-zinc-500 mb-3 leading-relaxed">
        Gross-/Kleinschreibung zaehlt. Nur wer den exakten Namen kennt, kommt
        rein.
      </p>
      <NullError error={error} />
      <NullButton label={busy ? "..." : "Erstellen"} onClick={create} />
    </NullModal>
  );
};

const JoinModal: FC<{
  isOpen: boolean;
  close: () => void;
  onDone: (group: NGroup) => void;
}> = ({ isOpen, close, onDone }) => {
  const [name, setName] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  const join = () => {
    if (busy) return;
    setBusy(true);
    setError("");
    post("nullchat:joinGroup", { name, password })
      .then((res: any) => {
        setBusy(false);
        if (res?.error) return setError(res.error);
        setName("");
        setPassword("");
        onDone(res.group);
      })
      .catch(() => {
        setBusy(false);
        setError("Verbindung fehlgeschlagen");
      });
  };

  return (
    <NullModal isOpen={isOpen} close={close} title="Gruppe beitreten">
      <NullInput
        value={name}
        onChange={setName}
        placeholder="Exakter Gruppenname"
        maxLength={24}
      />
      <NullInput
        value={password}
        onChange={setPassword}
        placeholder="Passwort (falls gesetzt)"
        maxLength={30}
        onEnter={join}
      />
      <p className="font-mono text-[9px] text-zinc-500 mb-3 leading-relaxed">
        Achtung: Gross-/Kleinschreibung zaehlt.
      </p>
      <NullError error={error} />
      <NullButton label={busy ? "..." : "Beitreten"} onClick={join} />
    </NullModal>
  );
};

const AliasModal: FC<{ isOpen: boolean; close: () => void }> = ({
  isOpen,
  close,
}) => {
  const { identity, setIdentity } = useNull();
  const [alias, setAlias] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    if (isOpen) {
      setAlias(identity?.alias || "");
      setError("");
    }
  }, [isOpen]);

  const save = () => {
    if (busy) return;
    setBusy(true);
    setError("");
    post("nullchat:setAlias", { alias })
      .then((res: any) => {
        setBusy(false);
        if (res?.error) return setError(res.error);
        setIdentity({ ...identity, alias: res.alias });
        close();
      })
      .catch(() => {
        setBusy(false);
        setError("Verbindung fehlgeschlagen");
      });
  };

  return (
    <NullModal isOpen={isOpen} close={close} title="Alias aendern">
      <NullInput
        value={alias}
        onChange={setAlias}
        placeholder="Dein Alias"
        maxLength={20}
        onEnter={save}
      />
      <p className="font-mono text-[9px] text-zinc-500 mb-3 leading-relaxed">
        Dieser Name erscheint in allen Gruppen. Bleib anonym.
      </p>
      <NullError error={error} />
      <NullButton label={busy ? "..." : "Speichern"} onClick={save} />
    </NullModal>
  );
};

export default Groups;
