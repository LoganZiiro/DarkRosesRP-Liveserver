import { FC, useEffect, useState } from "react";
import { FaCamera, FaPlus } from "react-icons/fa";
import Avatar from "../../components/Avatar";
import { post } from "../../lib/post";
import Post from "./Post";
import { useSpotlight } from "./index";
import { IGPost, IGStoryGroup, STORY_GRADIENT } from "./lib";

const Feed = () => {
  const { account } = useSpotlight();
  const [posts, setPosts] = useState<IGPost[]>([]);
  const [stories, setStories] = useState<IGStoryGroup[]>([]);
  const [loading, setLoading] = useState(true);

  const loadFeed = () => {
    post("spotlight:getFeed", { offset: 0 }).then((data: any) => {
      setPosts(Array.isArray(data) ? data : []);
      setLoading(false);
    });
  };

  const loadStories = () => {
    post("spotlight:getStories").then((data: any) => {
      setStories(Array.isArray(data) ? data : []);
    });
  };

  useEffect(() => {
    loadFeed();
    loadStories();

    const listener = (e: any) => {
      if (e.data.type === "spotlightRefresh") {
        if (e.data.what === "stories") {
          loadStories();
        } else {
          loadFeed();
        }
      }
    };

    window.addEventListener("message", listener);
    return () => {
      window.removeEventListener("message", listener);
    };
  }, [account?.id]);

  return (
    <div className="w-full h-full overflow-y-auto overflow-x-hidden scrollbar-hide">
      <StoryBar stories={stories} />

      <div className="grid gap-3 pb-4">
        {posts.length > 0 ? (
          posts.map((p) => <Post key={p.id} post={p} />)
        ) : (
          <div className="text-center mt-16 px-8 opacity-60 font-normal">
            {loading ? (
              "Lade Beiträge..."
            ) : (
              <>
                <FaCamera className="text-4xl mx-auto mb-3 opacity-50" />
                Noch keine Beiträge vorhanden. Teile den ersten Moment!
              </>
            )}
          </div>
        )}
      </div>
    </div>
  );
};

interface IStoryBar {
  stories: IGStoryGroup[];
}

const StoryBar: FC<IStoryBar> = ({ stories }) => {
  const { account, setPage, openStories } = useSpotlight();

  const ownGroup = stories.find((g) => g.isOwn);
  const otherGroups = stories.filter((g) => !g.isOwn);

  // Reihenfolge fuer den Viewer: eigene zuerst, danach die anderen
  const viewerGroups = ownGroup ? [ownGroup, ...otherGroups] : otherGroups;

  const openGroup = (group: IGStoryGroup) => {
    const index = viewerGroups.indexOf(group);
    if (index >= 0) openStories(viewerGroups, index);
  };

  return (
    <div className="flex gap-3 px-4 py-2 overflow-x-auto overflow-y-hidden scrollbar-hide border-b border-black dark:border-white !border-opacity-10">
      {/* Eigene Story */}
      <div className="flex flex-col items-center gap-1 flex-none">
        <div className="relative">
          <StoryRing
            group={ownGroup}
            onClick={() =>
              ownGroup
                ? openGroup(ownGroup)
                : setPage({ page: "new", mode: "story" })
            }
            name={account?.username}
            avatar={account?.avatar}
          />
          <button
            onClick={(e) => {
              e.stopPropagation();
              setPage({ page: "new", mode: "story" });
            }}
            className="absolute -bottom-0.5 -right-0.5 w-5 h-5 rounded-full bg-[#0095F6] border-2 border-gray-200 dark:border-zinc-900 flex items-center justify-center text-white text-[0.55rem]"
          >
            <FaPlus />
          </button>
        </div>
        <p className="text-xs w-16 truncate text-center font-normal opacity-80">
          Deine Story
        </p>
      </div>

      {otherGroups.map((g) => (
        <div
          key={g.user.id}
          className="flex flex-col items-center gap-1 flex-none"
        >
          <StoryRing
            group={g}
            onClick={() => openGroup(g)}
            name={g.user.username}
            avatar={g.user.avatar}
          />
          <p className="text-xs w-16 truncate text-center font-normal opacity-80">
            {g.user.username}
          </p>
        </div>
      ))}
    </div>
  );
};

interface IStoryRing {
  group?: IGStoryGroup;
  onClick: () => void;
  name?: string;
  avatar?: string;
}

const StoryRing: FC<IStoryRing> = ({ group, onClick, name, avatar }) => (
  <div
    onClick={onClick}
    className={`p-[2.5px] rounded-full cursor-pointer ${
      group
        ? group.allSeen
          ? "bg-gray-400 dark:bg-zinc-600"
          : STORY_GRADIENT
        : "bg-transparent"
    }`}
  >
    <div className="p-[2px] bg-gray-200 dark:bg-zinc-900 rounded-full">
      <Avatar className="!w-14 !h-14 !text-base" name={name} avatar={avatar} />
    </div>
  </div>
);

export default Feed;
