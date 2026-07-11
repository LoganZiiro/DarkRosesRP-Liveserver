import { FC, useEffect, useRef, useState } from "react";
import {
  FaArrowLeft,
  FaLock,
  FaPaperPlane,
  FaSignOutAlt,
  FaTrash,
  FaUsers,
} from "react-icons/fa";
import { post } from "../../lib/post";
import { NGroup, NMessage, msgTime } from "./lib";
import { NullButton, NullError, NullModal } from "./Groups";
import { useNull } from "./index";

const Chat: FC<{ group: NGroup }> = ({ group }) => {
  const { setPage } = useNull();
  const [messages, setMessages] = useState<NMessage[]>([]);
  const [text, setText] = useState("");
  const [confirm, setConfirm] = useState<"leave" | "delete" | null>(null);
  const [error, setError] = useState("");
  const chatRef = useRef<HTMLDivElement>(null);

  const scrollDown = () => {
    setTimeout(() => {
      if (chatRef.current) {
        chatRef.current.scrollTop = chatRef.current.scrollHeight;
      }
    });
  };

  const loadMessages = () => {
    post("nullchat:getMessages", { groupId: group.id })
      .then((res: any) => {
        if (Array.isArray(res)) {
          setMessages(res);
          scrollDown();
        }
      })
      .catch(() => {});
  };

  useEffect(() => {
    loadMessages();

    const listener = ({ data }: any) => {
      if (data.type === "nullRefresh" && data.groupId === group.id) {
        loadMessages();
      }
    };
    window.addEventListener("message", listener);
    return () => {
      window.removeEventListener("message", listener);
      post("nullchat:markRead", { groupId: group.id }).catch(() => {});
    };
  }, []);

  const send = () => {
    const content = text.trim();
    if (content.length < 1) return;
    setText("");
    post("nullchat:sendMessage", { groupId: group.id, content })
      .then(() => loadMessages())
      .catch(() => {});
  };

  const leave = () => {
    post("nullchat:leaveGroup", { groupId: group.id })
      .then(() => setPage({ page: "main" }))
      .catch(() => setError("Verbindung fehlgeschlagen"));
  };

  const destroy = () => {
    post("nullchat:deleteGroup", { groupId: group.id })
      .then(() => setPage({ page: "main" }))
      .catch(() => setError("Verbindung fehlgeschlagen"));
  };

  return (
    <div className="w-full h-full flex flex-col pt-[45px] bg-[#050807]">
      {/* Kopfzeile */}
      <div className="flex items-center gap-3 px-4 py-2 border-b border-[#00E68A] border-opacity-10 select-none">
        <FaArrowLeft
          onClick={() => setPage({ page: "main" })}
          className="cursor-pointer text-zinc-400 hover:text-white shrink-0"
        />
        <div className="flex-1 min-w-0">
          <div className="flex items-center gap-1.5">
            <span className="font-mono text-[#00E68A]">#</span>
            <span className="font-mono text-sm text-white truncate">
              {group.name}
            </span>
            {group.hasPassword && (
              <FaLock className="text-[9px] text-zinc-500 shrink-0" />
            )}
          </div>
          <span className="flex items-center gap-1 text-[9px] text-zinc-500 font-mono">
            <FaUsers /> {group.members} Mitglieder
          </span>
        </div>
        {group.isOwner ? (
          <FaTrash
            onClick={() => setConfirm("delete")}
            className="cursor-pointer text-zinc-500 hover:text-red-400 shrink-0"
          />
        ) : (
          <FaSignOutAlt
            onClick={() => setConfirm("leave")}
            className="cursor-pointer text-zinc-500 hover:text-red-400 shrink-0"
          />
        )}
      </div>

      {/* Nachrichten */}
      <div ref={chatRef} className="flex-1 overflow-y-auto px-3 py-3">
        {messages.length < 1 && (
          <div className="flex flex-col items-center gap-2 pt-16 select-none opacity-40">
            <span className="font-mono text-3xl text-[#00E68A]">&empty;</span>
            <p className="font-mono text-[10px] text-zinc-400">
              Noch keine Nachrichten. Verschluesselt. Anonym.
            </p>
          </div>
        )}

        {messages.map((msg, index) => {
          const prev = messages[index - 1];
          const showAlias =
            !msg.mine && (!prev || prev.alias !== msg.alias || prev.mine);
          return (
            <div
              key={msg.id}
              className={`flex flex-col mb-1.5 ${
                msg.mine ? "items-end" : "items-start"
              }`}
            >
              <div
                className={`max-w-[80%] rounded-md px-2.5 py-1.5 ${
                  msg.mine
                    ? "bg-[#0B2E20] border border-[#00E68A] border-opacity-20"
                    : "bg-[#101815] border border-white border-opacity-5"
                }`}
              >
                {showAlias && (
                  <p className="font-mono text-[10px] text-[#00E68A] mb-0.5">
                    {msg.alias}
                  </p>
                )}
                <p className="text-[13px] text-zinc-100 break-words whitespace-pre-wrap">
                  {msg.content}
                </p>
                <p
                  className={`text-[8px] font-mono mt-0.5 ${
                    msg.mine ? "text-[#00E68A] opacity-50" : "text-zinc-600"
                  } text-right`}
                >
                  {msgTime(msg.timestamp)}
                </p>
              </div>
            </div>
          );
        })}
      </div>

      {/* Eingabe */}
      <div className="flex items-center gap-2 px-3 pb-12 pt-2 border-t border-[#00E68A] border-opacity-10">
        <input
          value={text}
          onChange={(e) => setText(e.target.value)}
          onKeyUp={(e) => e.key === "Enter" && send()}
          placeholder="> Nachricht..."
          maxLength={500}
          className="flex-1 bg-black bg-opacity-40 border border-[#00E68A] border-opacity-20 focus:border-opacity-60 rounded-md px-3 py-2 font-mono text-sm text-white placeholder-zinc-600 outline-none"
        />
        <div
          onClick={send}
          className="w-9 h-9 shrink-0 flex items-center justify-center rounded-md cursor-pointer bg-[#00E68A] text-black hover:bg-opacity-80"
        >
          <FaPaperPlane className="text-sm" />
        </div>
      </div>

      {/* Verlassen / Loeschen bestaetigen */}
      <NullModal
        isOpen={confirm !== null}
        close={() => setConfirm(null)}
        title={confirm === "delete" ? "Gruppe vernichten" : "Gruppe verlassen"}
      >
        <p className="font-mono text-[11px] text-zinc-400 mb-3 leading-relaxed">
          {confirm === "delete"
            ? "Die Gruppe und alle Nachrichten werden fuer ALLE Mitglieder unwiderruflich geloescht."
            : "Du verlaesst die Gruppe. Um zurueckzukommen, brauchst du wieder den exakten Namen (und das Passwort)."}
        </p>
        <NullError error={error} />
        <NullButton
          label={confirm === "delete" ? "Vernichten" : "Verlassen"}
          onClick={confirm === "delete" ? destroy : leave}
        />
        <div
          onClick={() => setConfirm(null)}
          className="w-full py-2 mt-2 rounded-md text-center font-mono text-sm select-none cursor-pointer text-zinc-400 border border-zinc-700 hover:text-white"
        >
          Abbrechen
        </div>
      </NullModal>
    </div>
  );
};

export default Chat;
