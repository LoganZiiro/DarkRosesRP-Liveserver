import { motion } from "framer-motion";
import { FC, useEffect, useState } from "react";
import { FaHeart, FaRegHeart, FaStar, FaTimes } from "react-icons/fa";
import { post } from "../../lib/post";
import MatchOverlay from "./MatchOverlay";
import { GRADIENT, LProfile } from "./lib";
import { useLovely } from "./index";

interface ILikes {
  onSeen: () => void;
}

const Likes: FC<ILikes> = ({ onSeen }) => {
  const { setPage } = useLovely();
  const [likes, setLikes] = useState<LProfile[] | null>(null);
  const [match, setMatch] = useState<any>(null);

  const load = () => {
    post("lovely:getLikes")
      .then((data: any) => setLikes(Array.isArray(data) ? data : []))
      .catch(() => setLikes([]));
  };

  useEffect(() => {
    load();
    // Badge zuruecksetzen, sobald der Tab geoeffnet wird
    post("lovely:markLikesSeen")
      .then(() => onSeen())
      .catch(() => {});

    const listener = (e: any) => {
      if (e.data.type === "lovelyRefresh" && e.data.what === "likes") {
        load();
      }
    };

    window.addEventListener("message", listener);
    return () => {
      window.removeEventListener("message", listener);
    };
  }, []);

  const swipe = (target: LProfile, action: string) => {
    setLikes((l) => (l || []).filter((p) => p.id !== target.id));

    post("lovely:swipe", { targetId: target.id, action })
      .then((result: any) => {
        if (result?.match) setMatch(result.match);
      })
      .catch(() => {});
  };

  if (likes === null) {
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

  return (
    <div className="w-full h-full flex flex-col">
      <p className="px-4 pt-1 pb-2 text-sm opacity-60 font-normal">
        {likes.length > 0
          ? `${likes.length} ${
              likes.length === 1 ? "Person mag" : "Personen mögen"
            } dich 😍`
          : ""}
      </p>

      {likes.length < 1 ? (
        <div className="flex-1 flex flex-col items-center justify-center gap-3 px-8">
          <FaRegHeart className="text-4xl opacity-30" />
          <p className="text-sm opacity-60 font-normal text-center">
            Noch keine Likes. Bleib dran – gleich verknallt sich bestimmt
            jemand in dich!
          </p>
        </div>
      ) : (
        <div className="flex-1 overflow-y-auto scrollbar-hide px-3 pb-3">
          <div className="grid grid-cols-2 gap-2">
            {likes.map((profile) => (
              <div
                key={profile.id}
                className="relative h-[180px] rounded-xl overflow-hidden shadow-md bg-zinc-800 cursor-pointer"
                onClick={() =>
                  setPage({
                    page: "view",
                    profile,
                    back: { page: "main", tab: "likes" },
                  })
                }
              >
                {profile.photos?.[0] ? (
                  <div
                    className="absolute inset-0 bg-cover bg-center"
                    style={{ backgroundImage: `url(${profile.photos[0]})` }}
                  />
                ) : (
                  <div
                    className={`absolute inset-0 ${GRADIENT} flex items-center justify-center`}
                  >
                    <p className="text-white text-4xl font-bold opacity-80">
                      {profile.name?.[0]?.toUpperCase()}
                    </p>
                  </div>
                )}

                {profile.action === "superlike" && (
                  <div className="absolute top-1.5 left-1.5 flex items-center gap-1 px-2 py-0.5 rounded-full bg-sky-500 text-white text-[0.6rem]">
                    <FaStar className="text-[0.5rem]" /> Super-Like
                  </div>
                )}

                <div className="absolute bottom-0 left-0 right-0 bg-gradient-to-t from-black to-transparent pt-8 pb-2 px-2.5 text-white">
                  <p className="text-sm font-bold truncate">
                    {profile.name}, {profile.age}
                    {profile.online && (
                      <span className="inline-block w-2 h-2 rounded-full bg-emerald-400 ml-1.5" />
                    )}
                  </p>

                  <div className="flex gap-2 mt-1.5">
                    <button
                      onClick={(e) => {
                        e.stopPropagation();
                        swipe(profile, "nope");
                      }}
                      className="flex-1 h-8 rounded-full bg-white bg-opacity-20 flex items-center justify-center text-red-400 text-sm hover:bg-opacity-30 transition-colors"
                    >
                      <FaTimes />
                    </button>
                    <button
                      onClick={(e) => {
                        e.stopPropagation();
                        swipe(profile, "like");
                      }}
                      className="flex-1 h-8 rounded-full bg-emerald-500 flex items-center justify-center text-white text-sm hover:bg-emerald-400 transition-colors"
                    >
                      <FaHeart />
                    </button>
                  </div>
                </div>
              </div>
            ))}
          </div>
        </div>
      )}

      <MatchOverlay match={match} onClose={() => setMatch(null)} />
    </div>
  );
};

export default Likes;
