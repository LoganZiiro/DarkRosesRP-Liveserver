import { motion } from "framer-motion";
import { FC, useEffect, useState } from "react";
import { FaHeart, FaRegCommentDots } from "react-icons/fa";
import { post } from "../../lib/post";
import { GRADIENT, LMatch, timeAgo } from "./lib";
import { useLovely } from "./index";

const Matches = () => {
  const { setPage } = useLovely();
  const [matches, setMatches] = useState<LMatch[] | null>(null);

  const load = () => {
    post("lovely:getMatches")
      .then((data: any) => setMatches(Array.isArray(data) ? data : []))
      .catch(() => setMatches([]));
  };

  useEffect(() => {
    load();

    const listener = (e: any) => {
      if (
        e.data.type === "lovelyRefresh" &&
        (e.data.what === "matches" || e.data.what === "chat")
      ) {
        load();
      }
    };

    window.addEventListener("message", listener);
    return () => {
      window.removeEventListener("message", listener);
    };
  }, []);

  const openChat = (match: LMatch) => {
    setPage({ page: "chat", matchId: match.matchId, profile: match.profile });
  };

  if (matches === null) {
    return (
      <div className="w-full h-full flex items-center justify-center">
        <motion.div
          animate={{ scale: [1, 1.2, 1] }}
          transition={{ repeat: Infinity, duration: 1 }}
          className="text-rose-500 text-3xl"
        >
          <FaHeart />
        </motion.div>
      </div>
    );
  }

  if (matches.length < 1) {
    return (
      <div className="w-full h-full flex flex-col items-center justify-center gap-3 px-8">
        <FaRegCommentDots className="text-4xl opacity-30" />
        <p className="text-sm opacity-60 font-normal text-center">
          Noch keine Matches. Ab ins Swipe-Deck – dein nächstes Match wartet
          schon! 🔥
        </p>
      </div>
    );
  }

  const newMatches = matches.filter((m) => !m.lastMessage);
  const conversations = matches.filter((m) => m.lastMessage);

  return (
    <div className="w-full h-full overflow-y-auto scrollbar-hide">
      {/* Neue Matches */}
      {newMatches.length > 0 && (
        <div className="pt-1 pb-2">
          <p className="px-4 text-xs opacity-50 mb-2">NEUE MATCHES</p>
          <div className="flex gap-2.5 px-4 overflow-x-auto scrollbar-hide">
            {newMatches.map((match) => (
              <div
                key={match.matchId}
                onClick={() => openChat(match)}
                className="flex-none w-16 cursor-pointer"
              >
                <div className="relative">
                  <div
                    className={`w-16 h-16 rounded-full bg-cover bg-center ring-2 ring-rose-500 ring-offset-2 ring-offset-gray-200 dark:ring-offset-zinc-900 ${
                      !match.profile.photos?.[0] ? GRADIENT : "bg-zinc-700"
                    } flex items-center justify-center`}
                    style={{
                      backgroundImage: match.profile.photos?.[0]
                        ? `url(${match.profile.photos[0]})`
                        : undefined,
                    }}
                  >
                    {!match.profile.photos?.[0] && (
                      <p className="text-white text-xl font-bold">
                        {match.profile.name?.[0]?.toUpperCase()}
                      </p>
                    )}
                  </div>
                  <div className="absolute -bottom-0.5 -right-0.5 w-5 h-5 rounded-full bg-rose-500 flex items-center justify-center text-white text-[0.55rem]">
                    <FaHeart />
                  </div>
                </div>
                <p className="text-xs text-center truncate mt-1.5">
                  {match.profile.name}
                </p>
              </div>
            ))}
          </div>
        </div>
      )}

      {/* Chats */}
      {conversations.length > 0 && (
        <div className="pb-3">
          <p className="px-4 text-xs opacity-50 mb-1 mt-1">NACHRICHTEN</p>
          {conversations.map((match) => (
            <ChatRow key={match.matchId} match={match} onClick={() => openChat(match)} />
          ))}
        </div>
      )}
    </div>
  );
};

const ChatRow: FC<{ match: LMatch; onClick: () => void }> = ({
  match,
  onClick,
}) => (
  <div
    onClick={onClick}
    className="flex items-center gap-3 px-4 py-2.5 cursor-pointer hover:bg-black dark:hover:bg-white hover:!bg-opacity-5 transition-colors"
  >
    <div className="relative flex-none">
      <div
        className={`w-12 h-12 rounded-full bg-cover bg-center ${
          !match.profile.photos?.[0] ? GRADIENT : "bg-zinc-700"
        } flex items-center justify-center`}
        style={{
          backgroundImage: match.profile.photos?.[0]
            ? `url(${match.profile.photos[0]})`
            : undefined,
        }}
      >
        {!match.profile.photos?.[0] && (
          <p className="text-white font-bold">
            {match.profile.name?.[0]?.toUpperCase()}
          </p>
        )}
      </div>
      {match.profile.online && (
        <div className="absolute bottom-0 right-0 w-3 h-3 rounded-full bg-emerald-400 border-2 border-gray-200 dark:border-zinc-900" />
      )}
    </div>

    <div className="flex-1 min-w-0">
      <div className="flex items-center justify-between">
        <p className="truncate">{match.profile.name}</p>
        {match.lastDate && (
          <p className="text-[0.65rem] opacity-40 font-normal flex-none ml-2">
            {timeAgo(match.lastDate)}
          </p>
        )}
      </div>
      <p
        className={`text-xs truncate font-normal ${
          match.unread > 0 ? "opacity-100 font-medium" : "opacity-50"
        }`}
      >
        {match.lastMine ? "Du: " : ""}
        {match.lastMessage}
      </p>
    </div>

    {match.unread > 0 && (
      <div className="flex-none w-5 h-5 rounded-full bg-rose-500 text-white text-[0.6rem] flex items-center justify-center">
        {match.unread}
      </div>
    )}
  </div>
);

export default Matches;
