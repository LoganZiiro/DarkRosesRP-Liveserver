import { useEffect, useState } from "react";
import { FiMessageCircle } from "react-icons/fi";
import { post } from "../../lib/post";
import { Spinner } from "./components";
import { Conversation, asArray, timeAgo } from "./lib";
import { useNeedIt } from "./index";

const Messages = () => {
  const { setPage, refreshTick } = useNeedIt();

  const [conversations, setConversations] = useState<Conversation[]>([]);
  const [loading, setLoading] = useState(true);

  const load = (silent?: boolean) => {
    if (!silent) setLoading(true);
    post("needit:getConversations")
      .then((data: any) => setConversations(asArray<Conversation>(data)))
      .catch(() => {})
      .finally(() => setLoading(false));
  };

  useEffect(() => load(), []);
  useEffect(() => load(true), [refreshTick]);

  return (
    <div className="absolute inset-0 flex flex-col">
      <div className="shrink-0 px-3 pt-8 pb-2">
        <h1 className="text-lg font-extrabold">Nachrichten</h1>
      </div>

      <div className="flex-1 overflow-y-auto scrollbar-hide px-3 pb-3 space-y-1.5">
        {loading ? (
          <Spinner />
        ) : conversations.length === 0 ? (
          <div className="text-center text-xs opacity-50 pt-14 px-6">
            <FiMessageCircle className="text-2xl mx-auto mb-2 opacity-50" />
            Noch keine Unterhaltungen.
            <br />
            Schreib jemandem zu einer Anzeige!
          </div>
        ) : (
          conversations.map((conversation) => (
            <button
              key={conversation.id}
              onClick={() => setPage({ page: "chat", id: conversation.id })}
              className="w-full flex items-center gap-2.5 text-left rounded-xl p-2 bg-black/5 dark:bg-white/5 hover:bg-black/10 dark:hover:bg-white/10 transition-colors"
            >
              {/* Vorschaubild */}
              {conversation.image ? (
                <div
                  className="w-11 h-11 shrink-0 rounded-lg bg-cover bg-center"
                  style={{ backgroundImage: `url(${conversation.image})` }}
                />
              ) : (
                <div className="w-11 h-11 shrink-0 rounded-lg bg-emerald-500/10 text-emerald-500 flex items-center justify-center">
                  <FiMessageCircle />
                </div>
              )}

              <div className="flex-1 min-w-0">
                <div className="flex items-center gap-1">
                  <p className="text-xs font-bold truncate flex-1">
                    {conversation.title}
                  </p>
                  <span className="text-[0.55rem] opacity-40 shrink-0">
                    {timeAgo(conversation.updatedAt)}
                  </span>
                </div>
                <p className="text-[0.6rem] opacity-50 truncate">
                  {conversation.role === "buyer" ? "Verkäufer" : "Interessent"}:{" "}
                  {conversation.partnerName}
                </p>
                <p className="text-[0.65rem] opacity-70 truncate mt-0.5">
                  {conversation.lastMessage || "Neue Unterhaltung"}
                </p>
              </div>

              {conversation.unread > 0 && (
                <span className="shrink-0 min-w-[18px] h-[18px] px-1 rounded-full bg-emerald-500 text-white text-[0.6rem] font-bold flex items-center justify-center">
                  {conversation.unread}
                </span>
              )}
            </button>
          ))
        )}
      </div>
    </div>
  );
};

export default Messages;
