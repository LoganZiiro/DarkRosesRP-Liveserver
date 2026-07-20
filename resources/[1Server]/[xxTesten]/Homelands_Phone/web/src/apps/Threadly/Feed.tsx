import { FC, useEffect, useState } from "react";
import { FaAt, FaFeatherAlt } from "react-icons/fa";
import { post } from "../../lib/post";
import PostCard from "./PostCard";
import { useThreadly } from "./index";
import { TPost } from "./lib";

interface IFeed {
  mentionsOnly?: boolean;
}

const Feed: FC<IFeed> = ({ mentionsOnly }) => {
  const { account } = useThreadly();
  const [feedTab, setFeedTab] = useState<"all" | "following">("all");
  const [posts, setPosts] = useState<TPost[]>([]);
  const [loading, setLoading] = useState(true);

  const endpoint = mentionsOnly
    ? "threadly:getMentions"
    : feedTab === "following"
    ? "threadly:getFollowingFeed"
    : "threadly:getFeed";

  const loadFeed = () => {
    post(endpoint, { offset: 0 })
      .then((data: any) => {
        setPosts(Array.isArray(data) ? data : []);
        setLoading(false);
      })
      .catch(() => setLoading(false));
  };

  useEffect(() => {
    setLoading(true);
    loadFeed();

    const listener = (e: any) => {
      if (e.data.type === "threadlyRefresh") {
        loadFeed();
      }
    };

    window.addEventListener("message", listener);
    return () => {
      window.removeEventListener("message", listener);
    };
  }, [account?.id, feedTab, mentionsOnly]);

  return (
    <div className="w-full h-full flex flex-col">
      {/* Feed-Tabs */}
      {!mentionsOnly && (
        <div className="flex flex-none border-b border-black dark:border-white !border-opacity-10">
          <FeedTab
            active={feedTab === "all"}
            onClick={() => setFeedTab("all")}
            label="Für dich"
          />
          <FeedTab
            active={feedTab === "following"}
            onClick={() => setFeedTab("following")}
            label="Folge ich"
          />
        </div>
      )}

      <div className="flex-1 overflow-y-auto overflow-x-hidden scrollbar-hide pb-4">
        {posts.length > 0 ? (
          posts.map((p) => (
            <PostCard key={p.feedId} post={p} onChanged={loadFeed} />
          ))
        ) : (
          <div className="text-center mt-16 px-8 opacity-60 font-normal">
            {loading ? (
              "Lade Posts..."
            ) : mentionsOnly ? (
              <>
                <FaAt className="text-4xl mx-auto mb-3 opacity-50" />
                Noch keine Markierungen.
                <br />
                Hier siehst du Posts, in denen du mit @{account?.username}{" "}
                markiert wurdest.
              </>
            ) : feedTab === "following" ? (
              <>
                Folge Nutzern, um ihre Posts hier zu sehen.
              </>
            ) : (
              <>
                <FaFeatherAlt className="text-4xl mx-auto mb-3 opacity-50" />
                Noch keine Posts vorhanden. Teile den ersten Gedanken!
              </>
            )}
          </div>
        )}
      </div>
    </div>
  );
};

interface IFeedTab {
  active: boolean;
  onClick: () => void;
  label: string;
}

const FeedTab: FC<IFeedTab> = ({ active, onClick, label }) => (
  <button
    onClick={onClick}
    className={`flex-1 pb-2 text-sm transition-colors relative ${
      active ? "" : "opacity-50 hover:opacity-80"
    }`}
  >
    {label}
    {active && (
      <div className="absolute bottom-0 left-1/2 -translate-x-1/2 w-14 h-[3px] rounded-full bg-violet-500" />
    )}
  </button>
);

export default Feed;
