import { FC, useEffect, useState } from "react";
import { FaCamera, FaImage, FaLink, FaTimes } from "react-icons/fa";
import { useNavigate } from "react-router-dom";
import { v4 } from "uuid";
import AppTemplate, { Modal } from "../../components/AppTemplate";
import Avatar from "../../components/Avatar";
import { post } from "../../lib/post";
import MentionTextarea from "./MentionTextarea";
import { useThreadly } from "./index";

const MAX_IMAGES = 4;
const MAX_LENGTH = 280;

interface INewPost {
  initialImages?: string[];
  initialContent?: string;
}

const NewPost: FC<INewPost> = ({ initialImages, initialContent }) => {
  const { account, setPage } = useThreadly();
  const navigate = useNavigate();
  const [content, setContent] = useState(initialContent || "");
  const [images, setImages] = useState<string[]>(initialImages || []);
  const [galleryOpen, setGalleryOpen] = useState(false);
  const [urlOpen, setUrlOpen] = useState(false);
  const [sending, setSending] = useState(false);

  const takePic = () => {
    navigate("/camera", {
      state: {
        images,
        app: "threadly",
        data: { content },
      },
    });
  };

  const addImage = (img: string) => {
    setImages((prev) => (prev.length < MAX_IMAGES ? [...prev, img] : prev));
    setGalleryOpen(false);
    setUrlOpen(false);
  };

  const removeImage = (index: number) => {
    setImages((prev) => prev.filter((_, i) => i !== index));
  };

  const share = async () => {
    if ((content.trim().length < 1 && images.length < 1) || sending) return;
    setSending(true);

    await post("threadly:createPost", {
      id: v4(),
      content: content.trim(),
      images,
    }).catch(() => {});

    setSending(false);
    setPage({ page: "main" });
  };

  return (
    <AppTemplate className="flex flex-col pt-10">
      <header className="flex items-center justify-between px-4 pb-2 border-b border-black dark:border-white !border-opacity-10">
        <button
          onClick={() => setPage({ page: "main" })}
          className="text-xl p-1 opacity-70 hover:opacity-100"
        >
          <FaTimes />
        </button>
        <p className="text-lg">Neuer Post</p>
        <button
          onClick={share}
          disabled={(content.trim().length < 1 && images.length < 1) || sending}
          className="btn-2 !w-fit !py-1 !px-4 bg-violet-600 text-white text-sm disabled:opacity-40"
        >
          {sending ? "..." : "Posten"}
        </button>
      </header>

      <div className="flex-1 overflow-y-auto scrollbar-hide px-4 py-3">
        <div className="flex gap-2.5">
          <Avatar
            className="!w-10 !h-10 !text-sm flex-none"
            name={account?.username}
            avatar={account?.avatar}
          />
          <div className="flex-1 min-w-0">
            <MentionTextarea
              className="input !resize-none !bg-transparent !p-0 !rounded-none focus:!ring-0"
              rows={5}
              placeholder="Was gibt's Neues?"
              value={content}
              onChange={setContent}
              maxLength={MAX_LENGTH}
              autoFocus
            />
          </div>
        </div>

        {/* Bild-Vorschau */}
        {images.length > 0 && (
          <div className="grid grid-cols-2 gap-1 mt-2">
            {images.map((img, index) => (
              <div
                key={index}
                className="w-full h-[90px] relative rounded-xl bg-cover bg-center"
                style={{ backgroundImage: `url(${img})` }}
              >
                <button
                  onClick={() => removeImage(index)}
                  className="absolute top-1 right-1 w-5 h-5 flex items-center justify-center bg-black bg-opacity-70 text-white rounded-full text-[0.6rem]"
                >
                  <FaTimes />
                </button>
              </div>
            ))}
          </div>
        )}

        {/* Bildquellen + Zeichenzaehler */}
        <div className="flex items-center justify-between mt-3 pt-2 border-t border-black dark:border-white !border-opacity-10">
          <div className="flex gap-1 text-violet-500">
            <button
              onClick={takePic}
              disabled={images.length >= MAX_IMAGES}
              className="p-2 rounded-full hover:bg-violet-500 hover:!bg-opacity-10 transition-colors disabled:opacity-30"
            >
              <FaCamera />
            </button>
            <button
              onClick={() => setGalleryOpen(true)}
              disabled={images.length >= MAX_IMAGES}
              className="p-2 rounded-full hover:bg-violet-500 hover:!bg-opacity-10 transition-colors disabled:opacity-30"
            >
              <FaImage />
            </button>
            <button
              onClick={() => setUrlOpen(true)}
              disabled={images.length >= MAX_IMAGES}
              className="p-2 rounded-full hover:bg-violet-500 hover:!bg-opacity-10 transition-colors disabled:opacity-30"
            >
              <FaLink />
            </button>
          </div>
          <p
            className={`text-xs font-normal ${
              content.length >= MAX_LENGTH
                ? "text-red-500"
                : content.length > MAX_LENGTH - 30
                ? "text-yellow-500"
                : "opacity-40"
            }`}
          >
            {content.length}/{MAX_LENGTH}
          </p>
        </div>

        <p className="text-xs opacity-40 font-normal mt-1">
          {images.length}/{MAX_IMAGES} Bilder · Markiere andere mit @name
        </p>
      </div>

      <Modal isOpen={galleryOpen} close={() => setGalleryOpen(false)}>
        <GalleryPicker onSelect={addImage} />
      </Modal>

      <Modal isOpen={urlOpen} close={() => setUrlOpen(false)}>
        <UrlPicker onSelect={addImage} />
      </Modal>
    </AppTemplate>
  );
};

interface IPicker {
  onSelect: (img: string) => void;
}

const GalleryPicker: FC<IPicker> = ({ onSelect }) => {
  const [gallery, setGallery] = useState<any[]>([]);

  useEffect(() => {
    post("getGallery")
      .then((data: any) => setGallery(Array.isArray(data) ? data : []))
      .catch(() => {});
  }, []);

  return (
    <div>
      <p className="mb-2">Galerie</p>
      {gallery.length > 0 ? (
        <div className="grid grid-cols-3 gap-1 max-h-[220px] overflow-y-auto scrollbar-hide">
          {gallery.map((img: any, index: number) => (
            <div
              key={index}
              onClick={() => onSelect(img.img)}
              className="w-full h-[60px] rounded-md bg-cover bg-center cursor-pointer hover:opacity-80"
              style={{ backgroundImage: `url(${img.img})` }}
            />
          ))}
        </div>
      ) : (
        <p className="text-sm opacity-60 font-normal text-center py-4">
          Keine Fotos gefunden
        </p>
      )}
    </div>
  );
};

const UrlPicker: FC<IPicker> = ({ onSelect }) => {
  const handleSubmit = (e: any) => {
    e.preventDefault();
    onSelect(e.target.img.value);
  };

  return (
    <form onSubmit={handleSubmit}>
      <p className="mb-2">Bild-URL</p>
      <div className="flex gap-1">
        <input
          name="img"
          className="input"
          placeholder="https://... (.png|.jpeg|.gif)"
          type="url"
          required
        />
        <button className="btn !w-fit" type="submit">
          Ok
        </button>
      </div>
    </form>
  );
};

export default NewPost;
