import { FC, useState } from "react";
import { FiArrowLeft, FiImage, FiSend } from "react-icons/fi";
import TextareaAutosize from "react-textarea-autosize";
import AppTemplate from "../../components/AppTemplate";
import { IPageElement } from "../../components/Pages";
import { IBusinessDetail, IPost, accentOf, apiSavePost } from "./lib";

// Beitrag verfassen/bearbeiten (News/Blog der Firma)
const Editor: FC<IPageElement> = ({ setPage, args }) => {
  const business: IBusinessDetail | undefined = args?.business;
  const post: IPost | undefined = args?.post;

  const [title, setTitle] = useState(post?.title || "");
  const [content, setContent] = useState(post?.content || "");
  const [image, setImage] = useState(post?.image || "");
  const [saving, setSaving] = useState(false);

  if (!business) {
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

  const accent = accentOf(business.color);
  const canSave = title.trim() !== "" && !saving;

  const save = async () => {
    if (!canSave) return;
    setSaving(true);
    const res = await apiSavePost({
      business: business.id,
      id: post?.id,
      title: title.trim(),
      content: content.trim(),
      image: image.trim() !== "" ? image.trim() : null,
    });
    setSaving(false);
    if (res.ok) {
      setPage("detail", { id: business.id, tab: "news" });
    }
  };

  return (
    <AppTemplate className="flex flex-col">
      <div className="flex items-center gap-2 px-4 pt-10 pb-3 shrink-0">
        <button
          onClick={() => setPage("detail", { id: business.id, tab: "news" })}
          className="back-btn shrink-0"
        >
          <FiArrowLeft />
        </button>
        <span className="text-sm font-bold flex-1" >
          {post ? "Beitrag bearbeiten" : "Neuer Beitrag"}
        </span>
        <button
          onClick={save}
          disabled={!canSave}
          className={`h-9 px-3.5 rounded-full text-white text-xs font-bold flex items-center gap-1.5 shadow-lg transition-all active:scale-95 disabled:opacity-40 ${accent.btn}`}
        >
          <FiSend size={12} />
          {post ? "Speichern" : "Veröffentlichen"}
        </button>
      </div>

      <div className="flex-1 overflow-auto px-4 pb-6 space-y-3">
        <div className="rounded-2xl p-3.5 bg-white dark:bg-zinc-800 shadow-sm ring-1 ring-black/5 dark:ring-white/10">
          <input
            value={title}
            onChange={(e) => setTitle(e.target.value)}
            maxLength={255}
            placeholder="Titel des Beitrags"
            className="w-full bg-transparent outline-none text-sm font-bold placeholder-zinc-400"
          />
        </div>

        <div className="rounded-2xl p-3.5 bg-white dark:bg-zinc-800 shadow-sm ring-1 ring-black/5 dark:ring-white/10">
          <TextareaAutosize
            value={content}
            onChange={(e) => setContent(e.target.value)}
            maxLength={5000}
            minRows={6}
            placeholder="Was gibt es Neues? (Öffnungszeiten geändert, Aktionen, Neuigkeiten...)"
            className="w-full bg-transparent outline-none text-xs resize-none placeholder-zinc-400 leading-snug"
          />
        </div>

        <div className="rounded-2xl p-3.5 bg-white dark:bg-zinc-800 shadow-sm ring-1 ring-black/5 dark:ring-white/10">
          <div className="flex items-center gap-2">
            <FiImage size={14} className="text-zinc-400 shrink-0" />
            <input
              value={image}
              onChange={(e) => setImage(e.target.value)}
              maxLength={512}
              placeholder="Bild-URL (optional)"
              className="w-full bg-transparent outline-none text-xs placeholder-zinc-400"
            />
          </div>
          {image.trim() !== "" && (
            <img
              src={image}
              className="w-full h-32 object-cover rounded-xl mt-2 ring-1 ring-black/5 dark:ring-white/10"
              onError={(e) => ((e.target as HTMLImageElement).style.display = "none")}
              onLoad={(e) => ((e.target as HTMLImageElement).style.display = "block")}
            />
          )}
        </div>
      </div>
    </AppTemplate>
  );
};

export default Editor;
