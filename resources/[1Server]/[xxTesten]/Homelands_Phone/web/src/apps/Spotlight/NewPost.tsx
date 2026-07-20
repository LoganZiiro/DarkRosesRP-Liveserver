import { FC, useEffect, useState } from "react";
import {
  FaCamera,
  FaImage,
  FaLink,
  FaTimes,
} from "react-icons/fa";
import { useNavigate } from "react-router-dom";
import { v4 } from "uuid";
import AppTemplate, { Modal } from "../../components/AppTemplate";
import { post } from "../../lib/post";
import { useSpotlight } from "./index";

const MAX_POST_IMAGES = 5;

interface INewPost {
  initialMode?: "post" | "story";
  initialImages?: string[];
  initialCaption?: string;
}

const NewPost: FC<INewPost> = ({ initialMode, initialImages, initialCaption }) => {
  const { setPage } = useSpotlight();
  const navigate = useNavigate();
  const [mode, setMode] = useState<"post" | "story">(initialMode || "post");
  const [images, setImages] = useState<string[]>(initialImages || []);
  const [caption, setCaption] = useState(initialCaption || "");
  const [galleryOpen, setGalleryOpen] = useState(false);
  const [urlOpen, setUrlOpen] = useState(false);
  const [sharing, setSharing] = useState(false);

  const maxImages = mode === "post" ? MAX_POST_IMAGES : 1;

  const takePic = () => {
    navigate("/camera", {
      state: {
        images,
        app: "spotlight",
        data: { mode, caption },
      },
    });
  };

  const addImage = (img: string) => {
    if (mode === "story") {
      setImages([img]);
    } else {
      setImages((prev) =>
        prev.length < maxImages ? [...prev, img] : prev
      );
    }
    setGalleryOpen(false);
    setUrlOpen(false);
  };

  const removeImage = (index: number) => {
    setImages((prev) => prev.filter((_, i) => i !== index));
  };

  const share = async () => {
    if (images.length < 1 || sharing) return;
    setSharing(true);

    if (mode === "post") {
      await post("spotlight:createPost", {
        id: v4(),
        caption: caption.trim(),
        images,
      });
    } else {
      await post("spotlight:createStory", {
        image: images[0],
        caption: caption.trim(),
      });
    }

    setSharing(false);
    setPage({ page: "main" });
  };

  // Beim Moduswechsel Story auf ein Bild begrenzen
  useEffect(() => {
    if (mode === "story" && images.length > 1) {
      setImages([images[0]]);
    }
  }, [mode]);

  return (
    <AppTemplate className="flex flex-col pt-10">
      <header className="flex items-center justify-between px-4 pb-2 border-b border-black dark:border-white !border-opacity-10">
        <button
          onClick={() => setPage({ page: "main" })}
          className="text-xl p-1 opacity-70 hover:opacity-100"
        >
          <FaTimes />
        </button>
        <p className="text-lg">
          {mode === "post" ? "Neuer Beitrag" : "Neue Story"}
        </p>
        <button
          onClick={share}
          disabled={images.length < 1 || sharing}
          className="text-[#0095F6] font-medium text-sm disabled:opacity-40"
        >
          {sharing ? "..." : "Teilen"}
        </button>
      </header>

      {/* Modus-Umschalter */}
      <div className="flex mx-4 mt-3 rounded-lg overflow-hidden bg-black dark:bg-white !bg-opacity-5 p-1">
        {(["post", "story"] as const).map((m) => (
          <button
            key={m}
            onClick={() => setMode(m)}
            className={`flex-1 py-1.5 rounded-md text-sm transition-all ${
              mode === m
                ? "bg-white dark:bg-zinc-700 shadow"
                : "opacity-50"
            }`}
          >
            {m === "post" ? "Beitrag" : "Story"}
          </button>
        ))}
      </div>

      <div className="flex-1 overflow-y-auto scrollbar-hide px-4 py-3">
        {/* Vorschau */}
        {images.length > 0 ? (
          mode === "story" ? (
            <div
              className="w-full h-[280px] rounded-xl bg-black bg-center bg-contain bg-no-repeat relative"
              style={{ backgroundImage: `url(${images[0]})` }}
            >
              <button
                onClick={() => removeImage(0)}
                className="absolute top-2 right-2 w-7 h-7 flex items-center justify-center bg-black bg-opacity-70 text-white rounded-full text-xs"
              >
                <FaTimes />
              </button>
            </div>
          ) : (
            <div className="grid grid-cols-3 gap-1">
              {images.map((img, index) => (
                <div
                  key={index}
                  className="w-full aspect-square relative rounded-md bg-cover bg-center"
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
          )
        ) : (
          <div className="w-full h-[180px] rounded-xl border-2 border-dashed border-black dark:border-white !border-opacity-20 flex flex-col items-center justify-center gap-2 opacity-50">
            <FaImage className="text-3xl" />
            <p className="text-sm font-normal">Füge ein Foto hinzu</p>
          </div>
        )}

        {/* Bildquellen */}
        {images.length < maxImages && (
          <div className="grid grid-cols-3 gap-2 mt-3">
            <button
              onClick={takePic}
              className="btn flex flex-col items-center gap-1 !py-3"
            >
              <FaCamera />
              <span className="text-xs">Kamera</span>
            </button>
            <button
              onClick={() => setGalleryOpen(true)}
              className="btn flex flex-col items-center gap-1 !py-3"
            >
              <FaImage />
              <span className="text-xs">Galerie</span>
            </button>
            <button
              onClick={() => setUrlOpen(true)}
              className="btn flex flex-col items-center gap-1 !py-3"
            >
              <FaLink />
              <span className="text-xs">URL</span>
            </button>
          </div>
        )}

        {/* Bildunterschrift */}
        <textarea
          className="input !resize-none mt-3"
          rows={mode === "post" ? 4 : 2}
          placeholder={
            mode === "post"
              ? "Bildunterschrift verfassen..."
              : "Text zur Story hinzufügen..."
          }
          value={caption}
          onChange={(e) => setCaption(e.target.value)}
          maxLength={500}
        />

        {mode === "post" && (
          <p className="text-xs opacity-40 font-normal mt-1">
            {images.length}/{MAX_POST_IMAGES} Bilder ausgewählt
          </p>
        )}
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
    post("getGallery").then((data: any) =>
      setGallery(Array.isArray(data) ? data : [])
    );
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
