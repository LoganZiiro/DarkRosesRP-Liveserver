import { FC, useEffect, useState } from "react";
import {
  FaArrowLeft,
  FaHeart,
  FaRegComment,
  FaRegHeart,
  FaTrashAlt,
} from "react-icons/fa";
import AppTemplate from "../../components/AppTemplate";
import Avatar from "../../components/Avatar";
import { post } from "../../lib/post";
import PostCard, { ImageGrid, RichText } from "./PostCard";
import { useThreadly } from "./index";
import { TPost, timeAgo } from "./lib";

interface IComments {
  post: TPost;
  back?: any;
}

const Comments: FC<IComments> = ({ post: p, back }) => {
  const { account, setPage } = useThreadly();
  const [replies, setReplies] = useState<TPost[]>([]);
  const [text, setText] = useState("");
  const [sending, setSending] = useState(false);

  const loadReplies = () => {
    post("threadly:getReplies", { postId: p.id })
      .then((data: any) => {
        setReplies(Array.isArray(data) ? data : []);
      })
      .catch(() => {});
  };

  useEffect(() => {
    loadReplies();

    const listener = (e: any) => {
      if (e.data.type === "threadlyRefresh" && e.data.what === "comments") {
        loadReplies();
      }
    };

    window.addEventListener("message", listener);
    return () => {
      window.removeEventListener("message", listener);
    };
  }, [p.id]);

  const send = async (e: any) => {
    e.preventDefault();
    if (text.trim().length < 1 || sending) return;

    setSending(true);
    await post("threadly:reply", {
      postId: p.id,
      content: text.trim(),
      images: [],
    }).catch(() => {});
    setText("");
    setSending(false);
    loadReplies();
  };

  const goBack = () => setPage(back || { page: "main" });

  return (
    <AppTemplate className="flex flex-col pt-10">
      <header className="flex items-center gap-3 px-4 pb-2 border-b border-black dark:border-white !border-opacity-10">
        <button onClick={goBack} className="back-btn">
          <FaArrowLeft />
        </button>
        <p className="text-lg">Post</p>
      </header>

      <div className="flex-1 overflow-y-auto overflow-x-hidden scrollbar-hide">
        {/* Original-Post */}
        <PostCard
          post={p}
          origin={{ page: "comments", post: p, back }}
          onChanged={goBack}
          hideComments
        />

        {/* Antworten */}
        <p className="px-4 pt-3 pb-1 text-xs uppercase tracking-wide opacity-50">
          Antworten ({replies.length})
        </p>

        {replies.length > 0 ? (
          <div className="pb-4">
            {replies.map((reply) => (
              <Reply
                key={reply.id}
                reply={reply}
                canDelete={
                  account?.username === reply.user.username ||
                  account?.username === p.user.username
                }
                onDeleted={loadReplies}
                origin={{ page: "comments", post: p, back }}
              />
            ))}
          </div>
        ) : (
          <div className="text-center mt-8 mb-8 opacity-60 font-normal px-8">
            <FaRegComment className="text-3xl mx-auto mb-3 opacity-50" />
            Noch keine Antworten.
            <br />
            Schreib die erste!
          </div>
        )}
      </div>

      {/* Eingabe */}
      <form
        onSubmit={send}
        className="flex items-center gap-2 px-4 py-3 pb-14 border-t border-black dark:border-white !border-opacity-10"
      >
        <Avatar
          className="!w-8 !h-8 !text-xs flex-none"
          name={account?.username}
          avatar={account?.avatar}
        />
        <input
          className="input !p-2 !rounded-full"
          placeholder="Antworte..."
          value={text}
          onChange={(e) => setText(e.target.value)}
          maxLength={280}
        />
        <button
          type="submit"
          disabled={text.trim().length < 1 || sending}
          className="text-violet-500 font-medium text-sm disabled:opacity-40"
        >
          Senden
        </button>
      </form>
    </AppTemplate>
  );
};

interface IReply {
  reply: TPost;
  canDelete: boolean;
  onDeleted: () => void;
  origin: any;
}

const Reply: FC<IReply> = ({ reply, canDelete, onDeleted, origin }) => {
  const { setPage } = useThreadly();
  const [liked, setLiked] = useState(reply.isLiked);
  const [likes, setLikes] = useState(reply.likes);

  const toggleLike = async () => {
    const result: any = await post("threadly:likePost", {
      postId: reply.id,
    }).catch(() => null);
    if (result) {
      setLiked(result.liked);
      setLikes(result.likes);
    }
  };

  const remove = async () => {
    await post("threadly:deleteReply", { replyId: reply.id });
    onDeleted();
  };

  const openProfile = (username?: string) => {
    setPage({
      page: "profile",
      username: username || reply.user.username,
      back: origin,
    });
  };

  return (
    <div className="flex gap-2.5 px-4 py-2.5 border-b border-black dark:border-white !border-opacity-5">
      <div
        className="flex-none cursor-pointer h-fit"
        onClick={() => openProfile()}
      >
        <Avatar
          className="!w-8 !h-8 !text-xs"
          name={reply.user.username}
          avatar={reply.user.avatar}
        />
      </div>

      <div className="flex-1 min-w-0">
        <div className="flex items-center gap-1">
          <p
            className="text-sm truncate cursor-pointer"
            onClick={() => openProfile()}
          >
            {reply.user.display_name || reply.user.username}
          </p>
          <p className="text-xs opacity-50 font-normal truncate">
            @{reply.user.username} · {timeAgo(reply.date)}
          </p>
        </div>

        {reply.content.length > 0 && (
          <RichText
            text={reply.content}
            className="text-sm"
            onMention={(username) => openProfile(username)}
          />
        )}

        <ImageGrid images={reply.images} small />

        <div className="flex items-center gap-4 mt-1 text-xs opacity-60 font-normal">
          <button
            onClick={toggleLike}
            className={`flex items-center gap-1 ${
              liked ? "text-red-500 opacity-100" : "hover:text-red-500"
            }`}
          >
            {liked ? <FaHeart /> : <FaRegHeart />}
            {likes}
          </button>
          {canDelete && (
            <button onClick={remove} className="hover:text-red-500">
              <FaTrashAlt />
            </button>
          )}
        </div>
      </div>
    </div>
  );
};

export default Comments;
