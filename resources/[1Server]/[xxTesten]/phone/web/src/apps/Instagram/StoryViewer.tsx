import { FC, useEffect, useRef, useState } from "react";
import {
  FaCheckCircle,
  FaEye,
  FaTimes,
  FaTrashAlt,
} from "react-icons/fa";
import Avatar from "../../components/Avatar";
import { post } from "../../lib/post";
import { IGStoryGroup, IGUser, timeAgo } from "./lib";

const STORY_DURATION_MS = 5000;
const TICK_MS = 50;

interface IStoryViewer {
  groups: IGStoryGroup[];
  startIndex: number;
  close: () => void;
}

const StoryViewer: FC<IStoryViewer> = ({ groups, startIndex, close }) => {
  const [gi, setGi] = useState(startIndex);
  const [si, setSi] = useState(0);
  const [progress, setProgress] = useState(0);
  const [viewersOpen, setViewersOpen] = useState(false);
  const [viewers, setViewers] = useState<IGUser[]>([]);
  const paused = useRef(false);

  const group = groups[gi];
  const story = group?.stories[si];

  const next = () => {
    setProgress(0);
    if (si < group.stories.length - 1) {
      setSi(si + 1);
    } else if (gi < groups.length - 1) {
      setGi(gi + 1);
      setSi(0);
    } else {
      close();
    }
  };

  const prev = () => {
    setProgress(0);
    if (si > 0) {
      setSi(si - 1);
    } else if (gi > 0) {
      const prevGroup = groups[gi - 1];
      setGi(gi - 1);
      setSi(prevGroup.stories.length - 1);
    }
  };

  // Als gesehen markieren
  useEffect(() => {
    if (story && !group.isOwn) {
      post("instagram:viewStory", { storyId: story.id });
    }
  }, [story?.id]);

  // Fortschritt
  useEffect(() => {
    if (!story) return;

    const interval = setInterval(() => {
      if (paused.current) return;
      setProgress((prev) => {
        if (prev >= 100) return prev;
        return prev + (TICK_MS / STORY_DURATION_MS) * 100;
      });
    }, TICK_MS);

    return () => clearInterval(interval);
  }, [gi, si]);

  useEffect(() => {
    if (progress >= 100) {
      next();
    }
  }, [progress]);

  useEffect(() => {
    paused.current = viewersOpen;
  }, [viewersOpen]);

  const openViewers = async () => {
    const result: any = await post("instagram:getStoryViewers", {
      storyId: story.id,
    });
    setViewers(Array.isArray(result) ? result : []);
    setViewersOpen(true);
  };

  const deleteStory = async () => {
    await post("instagram:deleteStory", { storyId: story.id });
    close();
  };

  // Sicherheitsnetz: schliessen, wenn keine gueltige Story mehr vorhanden ist
  useEffect(() => {
    if (!group || !story) close();
  }, [group, story]);

  if (!group || !story) return null;

  return (
    <div className="absolute inset-0 z-50 bg-black flex flex-col">
      {/* Bild */}
      <div
        className="absolute inset-0 bg-center bg-contain bg-no-repeat"
        style={{ backgroundImage: `url(${story.image})` }}
      />
      <div className="absolute inset-x-0 top-0 h-24 bg-gradient-to-b from-black/70 to-transparent pointer-events-none" />
      <div className="absolute inset-x-0 bottom-0 h-24 bg-gradient-to-t from-black/70 to-transparent pointer-events-none" />

      {/* Tap-Zonen */}
      <div className="absolute inset-0 flex">
        <div className="w-1/3 h-full" onClick={prev} />
        <div className="w-2/3 h-full" onClick={next} />
      </div>

      {/* Fortschrittsbalken */}
      <div className="relative z-10 flex gap-1 px-3 pt-9">
        {group.stories.map((s, i) => (
          <div
            key={s.id}
            className="flex-1 h-[3px] rounded-full bg-white bg-opacity-30 overflow-hidden"
          >
            <div
              className="h-full bg-white transition-none"
              style={{
                width:
                  i < si ? "100%" : i === si ? `${progress}%` : "0%",
              }}
            />
          </div>
        ))}
      </div>

      {/* Kopfzeile */}
      <div className="relative z-10 flex items-center justify-between px-3 pt-2">
        <div className="flex items-center gap-2">
          <Avatar
            className="!w-8 !h-8 !text-xs"
            name={group.user.username}
            avatar={group.user.avatar}
          />
          <p className="text-sm text-white flex items-center gap-1">
            {group.isOwn ? "Deine Story" : group.user.username}
            {group.user.verified && (
              <FaCheckCircle className="text-[#0095F6] text-xs" />
            )}
          </p>
          <p className="text-xs text-white text-opacity-60 font-normal">
            {timeAgo(story.date)}
          </p>
        </div>
        <button onClick={close} className="text-white text-xl p-1">
          <FaTimes />
        </button>
      </div>

      {/* Bildunterschrift */}
      {story.caption && story.caption.length > 0 && (
        <div className="absolute z-10 bottom-16 inset-x-0 px-6 pointer-events-none">
          <p className="text-white text-center text-sm font-normal bg-black bg-opacity-40 rounded-xl px-3 py-2">
            {story.caption}
          </p>
        </div>
      )}

      {/* Eigene Story: Aufrufe + Loeschen */}
      {group.isOwn && (
        <div className="absolute z-10 bottom-5 inset-x-0 flex items-center justify-between px-5">
          <button
            onClick={openViewers}
            className="flex items-center gap-2 text-white text-sm"
          >
            <FaEye /> {story.views}
          </button>
          <button onClick={deleteStory} className="text-white text-sm p-1">
            <FaTrashAlt />
          </button>
        </div>
      )}

      {/* Gesehen-Liste */}
      {viewersOpen && (
        <div className="absolute inset-0 z-20 bg-black bg-opacity-60 flex items-end">
          <div className="w-full max-h-[60%] bg-white dark:bg-zinc-800 text-zinc-900 dark:text-white rounded-t-2xl p-4 overflow-y-auto scrollbar-hide">
            <div className="flex items-center justify-between mb-3">
              <p className="text-sm">Gesehen von {viewers.length}</p>
              <button onClick={() => setViewersOpen(false)} className="p-1">
                <FaTimes />
              </button>
            </div>
            {viewers.length > 0 ? (
              <div className="grid gap-2">
                {viewers.map((v) => (
                  <div key={v.id} className="flex items-center gap-2">
                    <Avatar
                      className="!w-8 !h-8 !text-xs"
                      name={v.username}
                      avatar={v.avatar}
                    />
                    <p className="text-sm">{v.username}</p>
                    {v.verified && (
                      <FaCheckCircle className="text-[#0095F6] text-xs" />
                    )}
                  </div>
                ))}
              </div>
            ) : (
              <p className="text-sm opacity-60 font-normal text-center py-4">
                Noch niemand hat deine Story gesehen
              </p>
            )}
          </div>
        </div>
      )}
    </div>
  );
};

export default StoryViewer;
