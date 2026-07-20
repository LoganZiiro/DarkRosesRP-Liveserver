import { FC, useEffect, useState } from "react";
import {
  FiAlignLeft,
  FiArrowDown,
  FiArrowLeft,
  FiArrowUp,
  FiImage,
  FiSave,
  FiSend,
  FiTrash2,
  FiType,
  FiVideo,
} from "react-icons/fi";
import AppTemplate, { Modal } from "../../components/AppTemplate";
import { IPageElement } from "../../components/Pages";
import { post } from "../../lib/post";
import {
  BlockType,
  EMPTY_FEED_STATE,
  IArticleDetail,
  IBlock,
  IFeedState,
  accentOf,
  apiGetArticle,
  apiSaveArticle,
  newId,
} from "./lib";

const BLOCK_META: Record<BlockType, { icon: JSX.Element; label: string }> = {
  heading: { icon: <FiType size={16} />, label: "Überschrift" },
  text: { icon: <FiAlignLeft size={16} />, label: "Text" },
  image: { icon: <FiImage size={16} />, label: "Bild" },
  video: { icon: <FiVideo size={16} />, label: "Video" },
};

const Editor: FC<IPageElement> = ({ setPage, args }) => {
  const state: IFeedState = args?.state || EMPTY_FEED_STATE;
  const existingId: string | undefined = args?.id;
  const isNew = !existingId;

  const [id] = useState(existingId || newId());
  const [loading, setLoading] = useState(!isNew);
  const [busy, setBusy] = useState(false);

  const [category, setCategory] = useState<string>(state.config.categories[0]?.id || "");
  const [title, setTitle] = useState("");
  const [excerpt, setExcerpt] = useState("");
  const [coverImage, setCoverImage] = useState("");
  const [featured, setFeatured] = useState(false);
  const [blocks, setBlocks] = useState<IBlock[]>([]);

  const accent = accentOf(state.editorColor);
  const canSubmit = title.trim().length > 0 && !busy;

  useEffect(() => {
    if (!existingId) return;
    apiGetArticle(existingId).then((a: IArticleDetail | null) => {
      if (a) {
        setCategory(a.category || state.config.categories[0]?.id || "");
        setTitle(a.title || "");
        setExcerpt(a.excerpt || "");
        setCoverImage(a.coverImage || "");
        setFeatured(!!a.featured);
        setBlocks(a.blocks || []);
      }
      setLoading(false);
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [existingId]);

  const addBlock = (type: BlockType) =>
    setBlocks((b) => [...b, { id: newId(), type, content: "", url: "", caption: "" }]);

  const updateBlock = (blockId: string, patch: Partial<IBlock>) =>
    setBlocks((b) => b.map((x) => (x.id === blockId ? { ...x, ...patch } : x)));

  const removeBlock = (blockId: string) => setBlocks((b) => b.filter((x) => x.id !== blockId));

  const moveBlock = (blockId: string, dir: -1 | 1) =>
    setBlocks((prev) => {
      const idx = prev.findIndex((x) => x.id === blockId);
      const target = idx + dir;
      if (idx < 0 || target < 0 || target >= prev.length) return prev;
      const copy = [...prev];
      [copy[idx], copy[target]] = [copy[target], copy[idx]];
      return copy;
    });

  const save = async (publish: boolean) => {
    if (!canSubmit) return;
    setBusy(true);
    const res = await apiSaveArticle({
      id,
      new: isNew,
      status: publish ? "published" : "draft",
      category: category || null,
      title: title.trim(),
      excerpt: excerpt.trim(),
      coverImage: coverImage.trim() || null,
      featured,
      blocks,
    });
    setBusy(false);
    if (res.ok) {
      if (publish) setPage("article", { id: res.id || id });
      else setPage("drafts", { state });
    }
  };

  if (loading) {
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

  return (
    <AppTemplate className="flex flex-col">
      <div className="flex items-center gap-2 px-4 pt-10 pb-3 shrink-0 border-b border-black/5 dark:border-white/10">
        <button onClick={() => setPage("main")} className="back-btn shrink-0">
          <FiArrowLeft />
        </button>
        <h2 className="font-bold text-base flex-1 truncate">{isNew ? "Neuer Artikel" : "Bearbeiten"}</h2>
        <button
          onClick={() => save(false)}
          disabled={!canSubmit}
          title="Als Entwurf speichern"
          className="h-9 w-9 rounded-full bg-black/5 dark:bg-white/10 flex items-center justify-center shrink-0 transition-all active:scale-95 disabled:opacity-40 disabled:cursor-not-allowed"
        >
          <FiSave size={15} />
        </button>
        <button
          onClick={() => save(true)}
          disabled={!canSubmit}
          title="Veröffentlichen"
          className={`h-9 w-9 rounded-full text-white flex items-center justify-center shrink-0 shadow-lg transition-all active:scale-95 disabled:opacity-40 disabled:cursor-not-allowed ${accent.btn}`}
        >
          <FiSend size={15} />
        </button>
      </div>

      <div className="flex-1 overflow-auto px-4 py-4 space-y-4">
        {/* Kategorie */}
        <div>
          <Label>Kategorie</Label>
          <div className="flex flex-wrap gap-2">
            {state.config.categories.map((c) => (
              <Chip key={c.id} active={category === c.id} onClick={() => setCategory(c.id)}>
                {c.label}
              </Chip>
            ))}
          </div>
        </div>

        {/* Titel */}
        <div>
          <Label>Titel</Label>
          <input
            value={title}
            onChange={(e) => setTitle(e.target.value)}
            placeholder="Schlagzeile eingeben..."
            maxLength={255}
            className="input !rounded-xl font-semibold"
          />
        </div>

        {/* Teaser */}
        <div>
          <Label>Teaser (kurze Vorschau)</Label>
          <textarea
            value={excerpt}
            onChange={(e) => setExcerpt(e.target.value)}
            placeholder="Kurzer Anrisstext für die Übersicht..."
            rows={2}
            maxLength={280}
            className="input !rounded-xl resize-none leading-relaxed"
          />
        </div>

        {/* Titelbild */}
        <div>
          <Label>Titelbild (optional)</Label>
          <ImagePicker value={coverImage} onChange={setCoverImage} />
        </div>

        {/* Als Aufmacher markieren */}
        <button
          onClick={() => setFeatured((f) => !f)}
          className="w-full flex items-center justify-between rounded-xl bg-black/5 dark:bg-white/5 px-4 py-3"
        >
          <span className="text-sm font-medium">🔴 Als Breaking News markieren</span>
          <span
            className={`w-10 h-6 rounded-full p-0.5 transition-colors shrink-0 ${
              featured ? "bg-red-500" : "bg-black/20 dark:bg-white/20"
            }`}
          >
            <span
              className={`block h-5 w-5 rounded-full bg-white shadow transition-transform ${
                featured ? "translate-x-4" : ""
              }`}
            />
          </span>
        </button>

        {/* Baukasten */}
        <div>
          <Label>Inhalt (Baukasten)</Label>
          <div className="grid grid-cols-4 gap-2 mb-3">
            {(Object.keys(BLOCK_META) as BlockType[]).map((t) => (
              <button
                key={t}
                onClick={() => addBlock(t)}
                className="flex flex-col items-center gap-1 py-2.5 rounded-xl bg-black/5 dark:bg-white/5 hover:bg-black/10 dark:hover:bg-white/10 transition-all text-[11px] font-semibold"
              >
                {BLOCK_META[t].icon}
                {BLOCK_META[t].label}
              </button>
            ))}
          </div>

          <div className="space-y-2.5">
            {blocks.map((b, i) => (
              <BlockCard
                key={b.id}
                block={b}
                index={i}
                total={blocks.length}
                onChange={(patch) => updateBlock(b.id, patch)}
                onMove={(dir) => moveBlock(b.id, dir)}
                onRemove={() => removeBlock(b.id)}
              />
            ))}
            {blocks.length === 0 && (
              <p className="text-xs text-zinc-400 text-center py-6">
                Noch keine Bausteine – füge oben einen hinzu.
              </p>
            )}
          </div>
        </div>
      </div>
    </AppTemplate>
  );
};

const BlockCard: FC<{
  block: IBlock;
  index: number;
  total: number;
  onChange: (patch: Partial<IBlock>) => void;
  onMove: (dir: -1 | 1) => void;
  onRemove: () => void;
}> = ({ block, index, total, onChange, onMove, onRemove }) => {
  const meta = BLOCK_META[block.type];

  return (
    <div className="rounded-2xl bg-white dark:bg-zinc-800 shadow-sm ring-1 ring-black/5 dark:ring-white/10 p-3 space-y-2">
      <div className="flex items-center justify-between">
        <span className="text-[11px] font-semibold uppercase tracking-wider text-zinc-400 inline-flex items-center gap-1.5">
          {meta.icon} {meta.label}
        </span>
        <div className="flex items-center gap-1">
          <button
            onClick={() => onMove(-1)}
            disabled={index === 0}
            className="back-btn2 !h-7 !w-7 disabled:opacity-30 disabled:cursor-not-allowed"
          >
            <FiArrowUp size={13} />
          </button>
          <button
            onClick={() => onMove(1)}
            disabled={index === total - 1}
            className="back-btn2 !h-7 !w-7 disabled:opacity-30 disabled:cursor-not-allowed"
          >
            <FiArrowDown size={13} />
          </button>
          <button onClick={onRemove} className="back-btn2 !h-7 !w-7 !text-red-500">
            <FiTrash2 size={13} />
          </button>
        </div>
      </div>

      {block.type === "heading" && (
        <input
          value={block.content || ""}
          onChange={(e) => onChange({ content: e.target.value })}
          placeholder="Überschrift..."
          maxLength={120}
          className="input !rounded-lg font-bold"
        />
      )}

      {block.type === "text" && (
        <textarea
          value={block.content || ""}
          onChange={(e) => onChange({ content: e.target.value })}
          placeholder="Text..."
          rows={4}
          maxLength={4000}
          className="input !rounded-lg resize-none leading-relaxed"
        />
      )}

      {block.type === "image" && (
        <>
          <ImagePicker value={block.url || ""} onChange={(v) => onChange({ url: v })} />
          <input
            value={block.caption || ""}
            onChange={(e) => onChange({ caption: e.target.value })}
            placeholder="Bildunterschrift (optional)"
            maxLength={200}
            className="input !rounded-lg text-xs"
          />
        </>
      )}

      {block.type === "video" && (
        <>
          <div className="relative">
            <FiVideo className="absolute left-3 top-1/2 -translate-y-1/2 text-zinc-400" />
            <input
              value={block.url || ""}
              onChange={(e) => onChange({ url: e.target.value })}
              placeholder="https://... (Video-URL)"
              className="input !rounded-lg !pl-9"
            />
          </div>
          <input
            value={block.caption || ""}
            onChange={(e) => onChange({ caption: e.target.value })}
            placeholder="Bildunterschrift (optional)"
            maxLength={200}
            className="input !rounded-lg text-xs"
          />
        </>
      )}
    </div>
  );
};

const ImagePicker: FC<{ value: string; onChange: (v: string) => void }> = ({ value, onChange }) => {
  const [galleryOpen, setGalleryOpen] = useState(false);

  return (
    <div>
      <div className="flex gap-2">
        <div className="relative flex-1">
          <FiImage className="absolute left-3 top-1/2 -translate-y-1/2 text-zinc-400" />
          <input
            value={value}
            onChange={(e) => onChange(e.target.value)}
            placeholder="https://..."
            className="input !rounded-xl !pl-9"
          />
        </div>
        <button
          onClick={() => setGalleryOpen(true)}
          className="back-btn shrink-0"
          title="Aus Galerie wählen"
          type="button"
        >
          <FiImage />
        </button>
      </div>
      {value.trim() && (
        <img
          src={value}
          className="w-full h-28 object-cover rounded-xl mt-2 ring-1 ring-black/5 dark:ring-white/10"
          onError={(e) => ((e.target as HTMLImageElement).style.display = "none")}
          onLoad={(e) => ((e.target as HTMLImageElement).style.display = "block")}
        />
      )}
      <Modal isOpen={galleryOpen} close={() => setGalleryOpen(false)}>
        <GalleryPicker
          onSelect={(url) => {
            onChange(url);
            setGalleryOpen(false);
          }}
        />
      </Modal>
    </div>
  );
};

const GalleryPicker: FC<{ onSelect: (url: string) => void }> = ({ onSelect }) => {
  const [gallery, setGallery] = useState<any[]>([]);

  useEffect(() => {
    post("getGallery")
      .then((data: any) => setGallery(Array.isArray(data) ? data : []))
      .catch(() => {});
  }, []);

  return (
    <div>
      <p className="mb-2 font-semibold text-sm">Galerie</p>
      {gallery.length > 0 ? (
        <div className="grid grid-cols-3 gap-1.5 max-h-[240px] overflow-y-auto scrollbar-hide">
          {gallery.map((img: any, i: number) => (
            <div
              key={i}
              onClick={() => onSelect(img.img)}
              className="w-full h-[64px] rounded-lg bg-cover bg-center cursor-pointer hover:opacity-80"
              style={{ backgroundImage: `url(${img.img})` }}
            />
          ))}
        </div>
      ) : (
        <p className="text-sm opacity-60 text-center py-4">Keine Fotos gefunden</p>
      )}
    </div>
  );
};

const Label: FC<{ children: React.ReactNode }> = ({ children }) => (
  <p className="text-[11px] font-semibold uppercase tracking-wider text-zinc-400 mb-1.5">{children}</p>
);

const Chip: FC<{ active: boolean; onClick: () => void; children: React.ReactNode }> = ({
  active,
  onClick,
  children,
}) => (
  <button
    onClick={onClick}
    className={`text-xs font-semibold px-3 py-1.5 rounded-full transition-all ${
      active
        ? "bg-red-500 text-white shadow-sm shadow-red-500/30"
        : "bg-black/5 dark:bg-white/10 text-zinc-500 hover:text-zinc-700 dark:hover:text-zinc-300"
    }`}
  >
    {children}
  </button>
);

export default Editor;
