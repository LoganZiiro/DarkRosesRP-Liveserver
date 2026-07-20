import { AnimatePresence, motion } from "framer-motion";
import { FC, useState } from "react";
import {
  FaBan,
  FaCheckCircle,
  FaChevronLeft,
  FaChevronRight,
  FaEllipsisH,
  FaHeart,
  FaRegComment,
  FaRegHeart,
  FaTrashAlt,
  FaUser,
} from "react-icons/fa";
import { Modal } from "../../components/AppTemplate";
import Avatar from "../../components/Avatar";
import { post } from "../../lib/post";
import { useSpotlight } from "./index";
import { IGPost, timeAgo } from "./lib";

interface IPostProps {
  post: IGPost;
  origin?: any;
  onDeleted?: () => void;
}

const Post: FC<IPostProps> = ({ post: p, origin, onDeleted }) => {
  const { account, setPage } = useSpotlight();
  const [liked, setLiked] = useState(p.isLiked);
  const [likes, setLikes] = useState(p.likes);
  const [imgIndex, setImgIndex] = useState(0);
  const [menuOpen, setMenuOpen] = useState(false);
  const [bigHeart, setBigHeart] = useState(false);

  const isOwn = account?.username === p.user.username;
  const backTo = origin || { page: "main" };

  const toggleLike = async () => {
    const result: any = await post("spotlight:likePost", { postId: p.id });
    if (result) {
      setLiked(result.liked);
      setLikes(result.likes);
    }
  };

  const doubleTapLike = async () => {
    setBigHeart(true);
    setTimeout(() => setBigHeart(false), 800);
    if (!liked) {
      await toggleLike();
    }
  };

  const deletePost = async () => {
    setMenuOpen(false);
    await post("spotlight:deletePost", { postId: p.id });
    if (onDeleted) onDeleted();
  };

  const blockUser = async () => {
    setMenuOpen(false);
    await post("spotlight:block", { username: p.user.username });
    setPage({ page: "main" });
  };

  const openProfile = () => {
    setPage({ page: "profile", username: p.user.username, back: backTo });
  };

  const openComments = () => {
    setPage({ page: "comments", post: { ...p, likes, isLiked: liked }, back: backTo });
  };

  return (
    <div className="w-full">
      {/* Kopfzeile */}
      <div className="flex items-center justify-between px-3 py-2">
        <div
          className="flex items-center gap-2 cursor-pointer"
          onClick={openProfile}
        >
          <Avatar
            className="!w-8 !h-8 !text-xs"
            name={p.user.username}
            avatar={p.user.avatar}
          />
          <p className="text-sm flex items-center gap-1">
            {p.user.username}
            {p.user.verified && (
              <FaCheckCircle className="text-[#0095F6] text-xs" />
            )}
          </p>
        </div>
        <button
          onClick={() => setMenuOpen(true)}
          className="opacity-60 hover:opacity-100 p-1"
        >
          <FaEllipsisH />
        </button>
      </div>

      {/* Bild(er) */}
      <div
        className="relative w-full h-[280px] bg-black select-none"
        onDoubleClick={doubleTapLike}
      >
        <div
          className="w-full h-full bg-center bg-cover"
          style={{ backgroundImage: `url(${p.images[imgIndex]})` }}
        />

        <AnimatePresence>
          {bigHeart && (
            <motion.div
              initial={{ scale: 0, opacity: 0 }}
              animate={{ scale: 1.2, opacity: 1 }}
              exit={{ scale: 0.8, opacity: 0 }}
              transition={{ type: "spring", stiffness: 300, damping: 15 }}
              className="absolute inset-0 flex items-center justify-center pointer-events-none"
            >
              <FaHeart className="text-white text-7xl drop-shadow-lg" />
            </motion.div>
          )}
        </AnimatePresence>

        {p.images.length > 1 && (
          <>
            {imgIndex > 0 && (
              <button
                onClick={() => setImgIndex(imgIndex - 1)}
                className="absolute left-1 top-1/2 -translate-y-1/2 w-6 h-6 rounded-full bg-black bg-opacity-50 text-white flex items-center justify-center text-xs"
              >
                <FaChevronLeft />
              </button>
            )}
            {imgIndex < p.images.length - 1 && (
              <button
                onClick={() => setImgIndex(imgIndex + 1)}
                className="absolute right-1 top-1/2 -translate-y-1/2 w-6 h-6 rounded-full bg-black bg-opacity-50 text-white flex items-center justify-center text-xs"
              >
                <FaChevronRight />
              </button>
            )}
            <div className="absolute bottom-2 left-0 right-0 flex justify-center gap-1">
              {p.images.map((_, i) => (
                <div
                  key={i}
                  className={`w-1.5 h-1.5 rounded-full ${
                    i === imgIndex ? "bg-[#0095F6]" : "bg-white bg-opacity-50"
                  }`}
                />
              ))}
            </div>
          </>
        )}
      </div>

      {/* Aktionen */}
      <div className="flex items-center gap-4 px-3 pt-2 text-2xl">
        <button
          onClick={toggleLike}
          className={`transition-transform active:scale-125 ${
            liked ? "text-red-500" : ""
          }`}
        >
          {liked ? <FaHeart /> : <FaRegHeart />}
        </button>
        <button onClick={openComments}>
          <FaRegComment />
        </button>
      </div>

      {/* Likes, Bildunterschrift, Kommentare */}
      <div className="px-3 pt-1 grid gap-0.5">
        {likes > 0 && (
          <p className="text-sm">
            Gefällt {likes} Mal
          </p>
        )}
        {p.caption && p.caption.length > 0 && (
          <p className="text-sm font-normal break-words">
            <span
              className="font-medium cursor-pointer"
              onClick={openProfile}
            >
              {p.user.username}
            </span>{" "}
            {p.caption}
          </p>
        )}
        {p.comments > 0 && (
          <p
            onClick={openComments}
            className="text-sm opacity-50 font-normal cursor-pointer"
          >
            Alle {p.comments} Kommentare ansehen
          </p>
        )}
        <p className="text-xs opacity-40 font-normal">{timeAgo(p.date)}</p>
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

          {isOwn ? (
            <button
              onClick={deletePost}
              className="btn flex items-center justify-center gap-2 !text-red-500"
            >
              <FaTrashAlt /> Beitrag löschen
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

export default Post;
