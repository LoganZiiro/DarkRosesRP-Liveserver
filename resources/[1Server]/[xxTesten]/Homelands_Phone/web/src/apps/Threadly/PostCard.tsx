import { FC, useEffect, useState } from "react";
import {
  FaBan,
  FaCheckCircle,
  FaHeart,
  FaRegComment,
  FaRegHeart,
  FaRetweet,
  FaTrashAlt,
  FaUser,
} from "react-icons/fa";
import { Modal } from "../../components/AppTemplate";
import Avatar from "../../components/Avatar";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";
import { useThreadly } from "./index";
import { TPost, timeAgo } from "./lib";

// Text mit hervorgehobenen @Markierungen
interface IRichText {
  text: string;
  onMention?: (username: string) => void;
  className?: string;
}

export const RichText: FC<IRichText> = ({ text, onMention, className }) => {
  const parts = text.split(/(@\w+)/g);

  return (
    <p className={`font-normal break-words whitespace-pre-wrap ${className}`}>
      {parts.map((part, i) =>
        part.startsWith("@") ? (
          <span
            key={i}
            className="text-violet-500 cursor-pointer hover:underline"
            onClick={(e) => {
              e.stopPropagation();
              if (onMention) onMention(part.slice(1));
            }}
          >
            {part}
          </span>
        ) : (
          <span key={i}>{part}</span>
        )
      )}
    </p>
  );
};

// Bild-Raster fuer Posts
interface IImageGrid {
  images: string[];
  small?: boolean;
}

export const ImageGrid: FC<IImageGrid> = ({ images, small }) => {
  const { setBigView } = useCore();

  if (images.length < 1) return null;

  return (
    <div
      className={`grid ${
        images.length < 2 ? "grid-cols-1" : "grid-cols-2"
      } gap-1 mt-2 rounded-xl overflow-hidden`}
    >
      {images.map((img, i) => (
        <div
          key={i}
          onClick={(e) => {
            e.stopPropagation();
            setBigView(img);
          }}
          className={`w-full ${
            images.length < 2
              ? small
                ? "h-[110px]"
                : "h-[150px]"
              : small
              ? "h-[70px]"
              : "h-[90px]"
          } bg-cover bg-center cursor-pointer`}
          style={{ backgroundImage: `url(${img})` }}
        />
      ))}
    </div>
  );
};

interface IPostCard {
  post: TPost;
  origin?: any;
  onChanged?: () => void;
  hideComments?: boolean;
}

const PostCard: FC<IPostCard> = ({ post: p, origin, onChanged, hideComments }) => {
  const { account, setPage } = useThreadly();
  const [liked, setLiked] = useState(p.isLiked);
  const [likes, setLikes] = useState(p.likes);
  const [reposted, setReposted] = useState(p.isReposted);
  const [reposts, setReposts] = useState(p.reposts);
  const [menuOpen, setMenuOpen] = useState(false);

  useEffect(() => {
    setLiked(p.isLiked);
    setLikes(p.likes);
    setReposted(p.isReposted);
    setReposts(p.reposts);
  }, [p.feedId, p.isLiked, p.likes, p.isReposted, p.reposts]);

  const isOwnPost = account?.username === p.user.username;
  const isOwnRepost = p.repostedBy?.username === account?.username;
  const backTo = origin || { page: "main" };

  const toggleLike = async () => {
    const result: any = await post("threadly:likePost", { postId: p.id }).catch(
      () => null
    );
    if (result) {
      setLiked(result.liked);
      setLikes(result.likes);
    }
  };

  const toggleRepost = async () => {
    const result: any = await post("threadly:repost", { postId: p.id }).catch(
      () => null
    );
    if (result) {
      setReposted(result.reposted);
      setReposts(result.reposts);
    }
  };

  const deletePost = async () => {
    setMenuOpen(false);
    await post("threadly:deletePost", { postId: p.id });
    if (onChanged) onChanged();
  };

  const blockUser = async () => {
    setMenuOpen(false);
    await post("threadly:block", { username: p.user.username });
    if (onChanged) onChanged();
  };

  const openProfile = (username?: string) => {
    setPage({
      page: "profile",
      username: username || p.user.username,
      back: backTo,
    });
  };

  const openComments = () => {
    setPage({
      page: "comments",
      post: { ...p, likes, isLiked: liked, reposts, isReposted: reposted },
      back: backTo,
    });
  };

  return (
    <div className="w-full px-4 py-3 border-b border-black dark:border-white !border-opacity-10">
      {/* Repost-Hinweis */}
      {p.repostedBy && (
        <p
          onClick={() => openProfile(p.repostedBy!.username)}
          className="flex items-center gap-2 text-xs opacity-50 font-normal mb-1.5 ml-8 cursor-pointer"
        >
          <FaRetweet />
          {isOwnRepost
            ? "Du hast repostet"
            : `${
                p.repostedBy.display_name || p.repostedBy.username
              } hat repostet`}
        </p>
      )}

      <div className="flex gap-2.5">
        <div
          className="flex-none cursor-pointer h-fit"
          onClick={() => openProfile()}
        >
          <Avatar
            className="!w-10 !h-10 !text-sm"
            name={p.user.username}
            avatar={p.user.avatar}
          />
        </div>

        <div className="flex-1 min-w-0">
          {/* Kopfzeile */}
          <div className="flex items-center justify-between gap-1">
            <div
              className="flex items-center gap-1 min-w-0 cursor-pointer"
              onClick={() => openProfile()}
            >
              <p className="text-sm truncate">
                {p.user.display_name || p.user.username}
              </p>
              {p.user.verified && (
                <FaCheckCircle className="text-violet-500 text-xs flex-none" />
              )}
              <p className="text-xs opacity-50 font-normal truncate">
                @{p.user.username}
              </p>
            </div>
            <div className="flex items-center gap-2 flex-none">
              <p className="text-xs opacity-40 font-normal">{timeAgo(p.date)}</p>
              <button
                onClick={() => setMenuOpen(true)}
                className="opacity-40 hover:opacity-100 text-xs px-1"
              >
                •••
              </button>
            </div>
          </div>

          {/* Inhalt */}
          {p.content.length > 0 && (
            <RichText
              text={p.content}
              className="text-sm mt-0.5"
              onMention={(username) => openProfile(username)}
            />
          )}

          <ImageGrid images={p.images} />

          {/* Aktionen */}
          <div className="flex items-center gap-8 mt-2 text-sm opacity-80">
            {!hideComments && (
              <button
                onClick={openComments}
                className="flex items-center gap-1.5 opacity-70 hover:opacity-100 hover:text-violet-500 transition-colors"
              >
                <FaRegComment />
                <span className="text-xs font-normal">{p.replies}</span>
              </button>
            )}
            <button
              onClick={toggleRepost}
              className={`flex items-center gap-1.5 transition-colors ${
                reposted
                  ? "text-[#00BA7C]"
                  : "opacity-70 hover:opacity-100 hover:text-[#00BA7C]"
              }`}
            >
              <FaRetweet />
              <span className="text-xs font-normal">{reposts}</span>
            </button>
            <button
              onClick={toggleLike}
              className={`flex items-center gap-1.5 transition-all active:scale-110 ${
                liked
                  ? "text-red-500"
                  : "opacity-70 hover:opacity-100 hover:text-red-500"
              }`}
            >
              {liked ? <FaHeart /> : <FaRegHeart />}
              <span className="text-xs font-normal">{likes}</span>
            </button>
          </div>
        </div>
      </div>

      {/* Optionen-Menue */}
      <Modal isOpen={menuOpen} close={() => setMenuOpen(false)}>
        <div className="grid gap-1">
          <button
            onClick={() => {
              setMenuOpen(false);
              openProfile();
            }}
            className="btn flex items-center justify-center gap-2"
          >
            <FaUser /> Profil ansehen
          </button>

          {isOwnRepost && (
            <button
              onClick={() => {
                setMenuOpen(false);
                toggleRepost();
              }}
              className="btn flex items-center justify-center gap-2"
            >
              <FaRetweet /> Repost entfernen
            </button>
          )}

          {isOwnPost ? (
            <button
              onClick={deletePost}
              className="btn flex items-center justify-center gap-2 !text-red-500"
            >
              <FaTrashAlt /> Post löschen
            </button>
          ) : (
            <button
              onClick={blockUser}
              className="btn flex items-center justify-center gap-2 !text-red-500"
            >
              <FaBan /> @{p.user.username} blockieren
            </button>
          )}
        </div>
      </Modal>
    </div>
  );
};

export default PostCard;
