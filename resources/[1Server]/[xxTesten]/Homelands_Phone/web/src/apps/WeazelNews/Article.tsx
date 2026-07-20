import { FC, useCallback, useEffect, useState } from "react";
import { FiArrowLeft, FiEdit3, FiEye, FiSend, FiTrash2 } from "react-icons/fi";
import AppTemplate from "../../components/AppTemplate";
import { IPageElement } from "../../components/Pages";
import {
  IArticleDetail,
  IBlock,
  IComment,
  apiAddComment,
  apiDeleteArticle,
  apiDeleteComment,
  apiGetArticle,
  apiGetComments,
  fullDate,
  timeAgo,
} from "./lib";

const Article: FC<IPageElement> = ({ setPage, args }) => {
  const id: string | undefined = args?.id;
  const [article, setArticle] = useState<IArticleDetail | null>(null);
  const [comments, setComments] = useState<IComment[]>([]);
  const [commentText, setCommentText] = useState("");
  const [sending, setSending] = useState(false);

  const loadArticle = useCallback(() => {
    if (!id) return;
    apiGetArticle(id).then(setArticle);
  }, [id]);

  const loadComments = useCallback(() => {
    if (!id) return;
    apiGetComments(id).then(setComments);
  }, [id]);

  useEffect(() => {
    loadArticle();
    loadComments();
  }, [loadArticle, loadComments]);

  // Live-Sync: neuer/geloeschter Kommentar auf diesem Artikel -> neu laden
  useEffect(() => {
    const listener = (e: MessageEvent) => {
      if (e.data?.type === "weazelnewsRefresh" && e.data?.what === "comments" && e.data?.articleId === id) {
        loadComments();
      }
    };
    window.addEventListener("message", listener);
    return () => window.removeEventListener("message", listener);
  }, [loadComments, id]);

  if (!article) {
    return (
      <AppTemplate className="flex flex-col">
        <div className="flex items-center gap-2 px-4 pt-10 pb-3 shrink-0">
          <button onClick={() => setPage("main")} className="back-btn shrink-0">
            <FiArrowLeft />
          </button>
        </div>
      </AppTemplate>
    );
  }

  const remove = async () => {
    await apiDeleteArticle(article.id);
    setPage("main");
  };

  const sendComment = async () => {
    const content = commentText.trim();
    if (!content || sending) return;
    setSending(true);
    const res = await apiAddComment(article.id, content);
    setSending(false);
    if (res.ok) {
      setCommentText("");
      if (res.comment) setComments((c) => [...c, res.comment as IComment]);
      else loadComments();
    }
  };

  const removeComment = async (commentId: string) => {
    setComments((c) => c.filter((x) => x.id !== commentId));
    await apiDeleteComment(commentId);
  };

  return (
    <AppTemplate className="flex flex-col">
      <div className="flex items-center gap-2 px-4 pt-10 pb-3 shrink-0">
        <button onClick={() => setPage("main")} className="back-btn shrink-0">
          <FiArrowLeft />
        </button>
        <div className="flex-1" />
        {article.canEdit && (
          <>
            <button
              onClick={() => setPage("editor", { id: article.id })}
              className="back-btn shrink-0"
              title="Bearbeiten"
            >
              <FiEdit3 />
            </button>
            <button onClick={remove} className="back-btn shrink-0 !text-red-500" title="Löschen">
              <FiTrash2 />
            </button>
          </>
        )}
      </div>

      <div className="flex-1 overflow-auto px-4 pb-6">
        {article.status === "draft" && (
          <span className="inline-block text-[10px] font-bold px-2 py-0.5 rounded-full bg-amber-500 text-white mb-2">
            ENTWURF
          </span>
        )}

        <h1 className="text-2xl font-bold leading-tight mb-2">{article.title}</h1>

        <div className="flex items-center gap-2 text-xs text-zinc-400 mb-4 flex-wrap">
          <span className="font-semibold text-zinc-600 dark:text-zinc-300">
            {article.authorName || article.authorLabel}
          </span>
          <span>·</span>
          <span>{fullDate(article.publishedAt || article.createdAt)}</span>
          <span>·</span>
          <span className="inline-flex items-center gap-1">
            <FiEye size={12} />
            {article.views} Aufrufe
          </span>
        </div>

        {article.coverImage && (
          <img
            src={article.coverImage}
            className="w-full rounded-2xl mb-4 ring-1 ring-black/5 dark:ring-white/10 object-cover"
          />
        )}

        <div className="space-y-3">
          {article.blocks.map((b) => (
            <Block key={b.id} block={b} />
          ))}
        </div>

        {/* Kommentare */}
        <div className="mt-6 pt-4 border-t border-black/10 dark:border-white/10">
          <h2 className="font-bold text-sm mb-3">Kommentare ({comments.length})</h2>

          <div className="space-y-2.5 mb-3">
            {comments.map((c) => (
              <div key={c.id} className="rounded-xl bg-black/5 dark:bg-white/5 p-2.5">
                <div className="flex items-center justify-between mb-0.5">
                  <span className="text-xs font-semibold">{c.authorName}</span>
                  <div className="flex items-center gap-2">
                    <span className="text-[10px] text-zinc-400">{timeAgo(c.createdAt)}</span>
                    {(c.isOwn || article.canEdit) && (
                      <button onClick={() => removeComment(c.id)} className="text-zinc-400 hover:text-red-500">
                        <FiTrash2 size={11} />
                      </button>
                    )}
                  </div>
                </div>
                <p className="text-xs text-zinc-600 dark:text-zinc-300 whitespace-pre-wrap">{c.content}</p>
              </div>
            ))}
            {comments.length === 0 && (
              <p className="text-xs text-zinc-400 text-center py-4">Noch keine Kommentare</p>
            )}
          </div>

          <div className="flex gap-2">
            <input
              value={commentText}
              onChange={(e) => setCommentText(e.target.value)}
              onKeyDown={(e) => e.key === "Enter" && sendComment()}
              placeholder="Kommentar schreiben..."
              maxLength={500}
              className="input !rounded-full !p-2 flex-1"
            />
            <button
              onClick={sendComment}
              disabled={!commentText.trim() || sending}
              className="back-btn shrink-0 disabled:opacity-40"
            >
              <FiSend size={15} />
            </button>
          </div>
        </div>
      </div>
    </AppTemplate>
  );
};

const Block: FC<{ block: IBlock }> = ({ block }) => {
  switch (block.type) {
    case "heading":
      return <h2 className="text-xl font-bold mt-2">{block.content}</h2>;
    case "text":
      return (
        <p className="text-[15px] leading-relaxed whitespace-pre-wrap text-zinc-700 dark:text-zinc-200">
          {block.content}
        </p>
      );
    case "image":
      return block.url ? (
        <figure>
          <img
            src={block.url}
            className="w-full rounded-2xl ring-1 ring-black/5 dark:ring-white/10 object-cover"
          />
          {block.caption && (
            <figcaption className="text-xs text-zinc-400 mt-1.5 text-center">{block.caption}</figcaption>
          )}
        </figure>
      ) : null;
    case "video":
      return block.url ? (
        <figure>
          <video src={block.url} controls className="w-full rounded-2xl ring-1 ring-black/5 dark:ring-white/10" />
          {block.caption && (
            <figcaption className="text-xs text-zinc-400 mt-1.5 text-center">{block.caption}</figcaption>
          )}
        </figure>
      ) : null;
    default:
      return null;
  }
};

export default Article;
