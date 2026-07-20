import { FC, useEffect, useState } from "react";
import {
  FaArrowLeft,
  FaCheckCircle,
  FaHeart,
  FaRegHeart,
  FaTrashAlt,
} from "react-icons/fa";
import AppTemplate from "../../components/AppTemplate";
import Avatar from "../../components/Avatar";
import { post } from "../../lib/post";
import { useSpotlight } from "./index";
import { IGComment, IGPost, timeAgo } from "./lib";

interface ICommentsProps {
  post: IGPost;
  back?: any;
}

const Comments: FC<ICommentsProps> = ({ post: p, back }) => {
  const { account, setPage } = useSpotlight();
  const [comments, setComments] = useState<IGComment[]>([]);
  const [text, setText] = useState("");
  const [sending, setSending] = useState(false);

  const loadComments = () => {
    post("spotlight:getComments", { postId: p.id }).then((data: any) => {
      setComments(Array.isArray(data) ? data : []);
    });
  };

  useEffect(() => {
    loadComments();

    const listener = (e: any) => {
      if (e.data.type === "spotlightRefresh" && e.data.what === "comments") {
        loadComments();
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
    await post("spotlight:addComment", { postId: p.id, content: text.trim() });
    setText("");
    setSending(false);
    loadComments();
  };

  return (
    <AppTemplate className="flex flex-col pt-10">
      <header className="flex items-center gap-3 px-4 pb-2 border-b border-black dark:border-white !border-opacity-10">
        <button
          onClick={() => setPage(back || { page: "main" })}
          className="back-btn"
        >
          <FaArrowLeft />
        </button>
        <p className="text-lg">Kommentare</p>
      </header>

      <div className="flex-1 overflow-y-auto overflow-x-hidden scrollbar-hide px-4 py-2">
        {/* Bildunterschrift des Beitrags */}
        {p.caption && p.caption.length > 0 && (
          <div className="flex gap-3 pb-3 mb-2 border-b border-black dark:border-white !border-opacity-10">
            <Avatar
              className="!w-8 !h-8 !text-xs flex-none"
              name={p.user.username}
              avatar={p.user.avatar}
            />
            <div>
              <p className="text-sm font-normal break-words">
                <span className="font-medium">{p.user.username}</span>{" "}
                {p.caption}
              </p>
              <p className="text-xs opacity-40 font-normal mt-0.5">
                {timeAgo(p.date)}
              </p>
            </div>
          </div>
        )}

        {comments.length > 0 ? (
          <div className="grid gap-3">
            {comments.map((c) => (
              <Comment
                key={c.id}
                comment={c}
                canDelete={
                  account?.username === c.user.username ||
                  account?.username === p.user.username
                }
                onDeleted={loadComments}
              />
            ))}
          </div>
        ) : (
          <div className="text-center mt-10 opacity-60 font-normal">
            Noch keine Kommentare.
            <br />
            Schreib den ersten!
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
          placeholder="Kommentieren..."
          value={text}
          onChange={(e) => setText(e.target.value)}
          maxLength={244}
        />
        <button
          type="submit"
          disabled={text.trim().length < 1 || sending}
          className="text-[#0095F6] font-medium text-sm disabled:opacity-40"
        >
          Posten
        </button>
      </form>
    </AppTemplate>
  );
};

interface ICommentProps {
  comment: IGComment;
  canDelete: boolean;
  onDeleted: () => void;
}

const Comment: FC<ICommentProps> = ({ comment: c, canDelete, onDeleted }) => {
  const { setPage } = useSpotlight();
  const [liked, setLiked] = useState(c.isLiked);
  const [likes, setLikes] = useState(c.likes);

  const toggleLike = async () => {
    const result: any = await post("spotlight:likeComment", {
      commentId: c.id,
    });
    if (result) {
      setLiked(result.liked);
      setLikes(result.likes);
    }
  };

  const remove = async () => {
    await post("spotlight:deleteComment", { commentId: c.id });
    onDeleted();
  };

  return (
    <div className="flex gap-3">
      <Avatar
        className="!w-8 !h-8 !text-xs flex-none cursor-pointer"
        name={c.user.username}
        avatar={c.user.avatar}
      />
      <div className="flex-1 min-w-0">
        <p className="text-sm font-normal break-words">
          <span
            className="font-medium cursor-pointer"
            onClick={() =>
              setPage({ page: "profile", username: c.user.username })
            }
          >
            {c.user.username}
            {c.user.verified && (
              <FaCheckCircle className="text-[#0095F6] text-xs inline ml-1" />
            )}
          </span>{" "}
          {c.content}
        </p>
        <div className="flex items-center gap-3 mt-0.5 text-xs opacity-50 font-normal">
          <span>{timeAgo(c.date)}</span>
          {likes > 0 && <span>{likes} „Gefällt mir“</span>}
          {canDelete && (
            <button onClick={remove} className="hover:text-red-500">
              <FaTrashAlt />
            </button>
          )}
        </div>
      </div>
      <button
        onClick={toggleLike}
        className={`flex-none text-sm mt-1 ${
          liked ? "text-red-500" : "opacity-50"
        }`}
      >
        {liked ? <FaHeart /> : <FaRegHeart />}
      </button>
    </div>
  );
};

export default Comments;
