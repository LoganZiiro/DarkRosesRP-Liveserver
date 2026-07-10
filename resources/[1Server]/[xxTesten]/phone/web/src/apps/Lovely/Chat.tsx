import { motion } from "framer-motion";
import { FC, useEffect, useRef, useState } from "react";
import {
  FaArrowLeft,
  FaEllipsisV,
  FaHeart,
  FaPaperPlane,
} from "react-icons/fa";
import AppTemplate, { Modal } from "../../components/AppTemplate";
import { post } from "../../lib/post";
import { GRADIENT, ICEBREAKERS, LMessage, LProfile, messageTime } from "./lib";
import { useLovely } from "./index";

interface IChat {
  matchId: number;
  profile?: LProfile;
}

const Chat: FC<IChat> = ({ matchId, profile: initialProfile }) => {
  const { setPage } = useLovely();
  const [partner, setPartner] = useState<LProfile | null>(
    initialProfile || null
  );
  const [messages, setMessages] = useState<LMessage[] | null>(null);
  const [content, setContent] = useState("");
  const [sending, setSending] = useState(false);
  const [menuOpen, setMenuOpen] = useState(false);
  const [confirmUnmatch, setConfirmUnmatch] = useState(false);
  const bottomRef = useRef<HTMLDivElement>(null);

  const load = () => {
    post("lovely:getMessages", { matchId })
      .then((result: any) => {
        if (result) {
          setPartner(result.profile);
          setMessages(result.messages || []);
        } else {
          // Match existiert nicht mehr (z.B. Unmatch der Gegenseite)
          setPage({ page: "main", tab: "matches" });
        }
      })
      .catch(() => setMessages([]));
  };

  useEffect(() => {
    load();

    const listener = (e: any) => {
      if (e.data.type === "lovelyRefresh" && e.data.what === "chat") {
        load();
      }
    };

    window.addEventListener("message", listener);
    return () => {
      window.removeEventListener("message", listener);
    };
  }, []);

  useEffect(() => {
    bottomRef.current?.scrollIntoView({ behavior: "auto" });
  }, [messages]);

  const send = async (text?: string) => {
    const message = (text ?? content).trim();
    if (message.length < 1 || sending) return;

    setSending(true);
    setContent("");

    const result: any = await post("lovely:sendMessage", {
      matchId,
      content: message,
    }).catch(() => null);

    if (result) {
      setMessages((m) => [...(m || []), result]);
    }
    setSending(false);
  };

  const unmatch = async () => {
    await post("lovely:unmatch", { matchId }).catch(() => {});
    setPage({ page: "main", tab: "matches" });
  };

  return (
    <AppTemplate className="flex flex-col pt-10">
      {/* Kopfzeile */}
      <header className="flex items-center gap-2.5 px-3 pb-2 border-b border-black dark:border-white !border-opacity-10">
        <button
          onClick={() => setPage({ page: "main", tab: "matches" })}
          className="back-btn flex-none"
        >
          <FaArrowLeft />
        </button>

        <div
          className="flex items-center gap-2.5 flex-1 min-w-0 cursor-pointer"
          onClick={() =>
            partner &&
            setPage({
              page: "view",
              profile: partner,
              back: { page: "chat", matchId, profile: partner },
            })
          }
        >
          <div className="relative flex-none">
            <div
              className={`w-9 h-9 rounded-full bg-cover bg-center ${
                !partner?.photos?.[0] ? GRADIENT : "bg-zinc-700"
              } flex items-center justify-center`}
              style={{
                backgroundImage: partner?.photos?.[0]
                  ? `url(${partner.photos[0]})`
                  : undefined,
              }}
            >
              {!partner?.photos?.[0] && (
                <p className="text-white text-sm font-bold">
                  {partner?.name?.[0]?.toUpperCase()}
                </p>
              )}
            </div>
            {partner?.online && (
              <div className="absolute bottom-0 right-0 w-2.5 h-2.5 rounded-full bg-emerald-400 border-2 border-gray-200 dark:border-zinc-900" />
            )}
          </div>
          <div className="min-w-0">
            <p className="truncate leading-tight">{partner?.name}</p>
            <p className="text-[0.65rem] opacity-50 font-normal leading-tight">
              {partner?.online ? "Online" : "Offline"} · Profil ansehen
            </p>
          </div>
        </div>

        <button
          onClick={() => setMenuOpen(true)}
          className="back-btn flex-none"
        >
          <FaEllipsisV />
        </button>
      </header>

      {/* Nachrichten */}
      <div className="flex-1 overflow-y-auto scrollbar-hide px-3 py-3">
        {messages === null ? (
          <div className="w-full h-full flex items-center justify-center">
            <motion.div
              animate={{ scale: [1, 1.2, 1] }}
              transition={{ repeat: Infinity, duration: 1 }}
              className="text-rose-500 text-3xl"
            >
              <FaHeart />
            </motion.div>
          </div>
        ) : messages.length < 1 ? (
          <div className="flex flex-col items-center gap-3 pt-6">
            <div
              className={`w-20 h-20 rounded-full bg-cover bg-center ${
                !partner?.photos?.[0] ? GRADIENT : "bg-zinc-700"
              } flex items-center justify-center`}
              style={{
                backgroundImage: partner?.photos?.[0]
                  ? `url(${partner.photos[0]})`
                  : undefined,
              }}
            >
              {!partner?.photos?.[0] && (
                <p className="text-white text-2xl font-bold">
                  {partner?.name?.[0]?.toUpperCase()}
                </p>
              )}
            </div>
            <p className="text-sm opacity-60 font-normal text-center px-6">
              Ihr habt euch gematcht! Schreib{" "}
              <span className="font-medium">{partner?.name}</span> die erste
              Nachricht 💕
            </p>

            <p className="text-xs opacity-40 mt-3">EISBRECHER</p>
            <div className="grid gap-1.5 w-full px-2">
              {ICEBREAKERS.slice(0, 3).map((icebreaker) => (
                <button
                  key={icebreaker}
                  onClick={() => send(icebreaker)}
                  className="text-xs font-normal text-left px-3 py-2 rounded-xl border border-rose-500 !border-opacity-40 text-rose-500 hover:bg-rose-500 hover:!bg-opacity-10 transition-colors"
                >
                  {icebreaker}
                </button>
              ))}
            </div>
          </div>
        ) : (
          <div className="grid gap-1">
            {messages.map((message, index) => {
              const prev = messages[index - 1];
              const showTime =
                !prev || message.date - prev.date > 600 || prev.mine !== message.mine;

              return (
                <div
                  key={message.id}
                  className={`flex flex-col ${
                    message.mine ? "items-end" : "items-start"
                  }`}
                >
                  <div
                    className={`max-w-[80%] px-3 py-1.5 text-sm font-normal break-words whitespace-pre-wrap ${
                      message.mine
                        ? `${GRADIENT} text-white rounded-2xl rounded-br-md`
                        : "bg-black dark:bg-white !bg-opacity-10 rounded-2xl rounded-bl-md"
                    }`}
                  >
                    {message.content}
                  </div>
                  {showTime && (
                    <p className="text-[0.6rem] opacity-40 font-normal mt-0.5 px-1">
                      {messageTime(message.date)}
                    </p>
                  )}
                </div>
              );
            })}
            <div ref={bottomRef} />
          </div>
        )}
      </div>

      {/* Eingabe */}
      <form
        onSubmit={(e) => {
          e.preventDefault();
          send();
        }}
        className="flex items-center gap-2 px-3 py-2 border-t border-black dark:border-white !border-opacity-10"
      >
        <input
          className="input flex-1 !rounded-full !px-3 !py-2"
          placeholder="Nachricht schreiben..."
          value={content}
          maxLength={500}
          onChange={(e) => setContent(e.target.value)}
        />
        <button
          type="submit"
          disabled={content.trim().length < 1 || sending}
          className={`flex-none w-9 h-9 rounded-full ${GRADIENT} text-white flex items-center justify-center disabled:opacity-40 transition-opacity`}
        >
          <FaPaperPlane className="text-sm" />
        </button>
      </form>

      {/* Menue */}
      <Modal isOpen={menuOpen} close={() => setMenuOpen(false)}>
        {!confirmUnmatch ? (
          <div className="grid gap-2">
            <button
              onClick={() => {
                setMenuOpen(false);
                partner &&
                  setPage({
                    page: "view",
                    profile: partner,
                    back: { page: "chat", matchId, profile: partner },
                  });
              }}
              className="btn"
            >
              Profil ansehen
            </button>
            <button
              onClick={() => setConfirmUnmatch(true)}
              className="btn !text-red-500"
            >
              Match auflösen
            </button>
          </div>
        ) : (
          <div className="grid gap-2">
            <p className="text-sm font-normal text-center">
              Match mit <span className="font-medium">{partner?.name}</span>{" "}
              wirklich auflösen? Der Chat wird gelöscht.
            </p>
            <button onClick={unmatch} className="btn-2 bg-red-500 text-white">
              Ja, Match auflösen
            </button>
            <button
              onClick={() => {
                setConfirmUnmatch(false);
                setMenuOpen(false);
              }}
              className="btn"
            >
              Abbrechen
            </button>
          </div>
        )}
      </Modal>
    </AppTemplate>
  );
};

export default Chat;
