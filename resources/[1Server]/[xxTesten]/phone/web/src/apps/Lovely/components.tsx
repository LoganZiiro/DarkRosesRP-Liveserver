import { FC, useEffect, useState } from "react";
import { FaCamera, FaImage, FaLink, FaPlus, FaStar, FaTimes } from "react-icons/fa";
import { Modal } from "../../components/AppTemplate";
import { post } from "../../lib/post";
import { GRADIENT, GRADIENT_TEXT, INTERESTS, MAX_INTERESTS, MAX_PHOTOS } from "./lib";

// Lovely Schriftzug
export const Wordmark: FC<{ className?: string }> = ({ className }) => (
  <p
    className={`select-none ${GRADIENT_TEXT} ${className}`}
    style={{ fontFamily: "Pacifico, cursive" }}
  >
    lovely
  </p>
);

// Foto-Grid zum Bearbeiten (Kamera / Galerie / URL, max. 6 Fotos)
interface IPhotoGrid {
  photos: string[];
  setPhotos: (photos: string[]) => void;
  onTakePic: () => void;
}

export const PhotoGrid: FC<IPhotoGrid> = ({ photos, setPhotos, onTakePic }) => {
  const [galleryOpen, setGalleryOpen] = useState(false);
  const [urlOpen, setUrlOpen] = useState(false);

  const addPhoto = (img: string) => {
    if (photos.length < MAX_PHOTOS && img) {
      setPhotos([...photos, img]);
    }
    setGalleryOpen(false);
    setUrlOpen(false);
  };

  const removePhoto = (index: number) => {
    setPhotos(photos.filter((_, i) => i !== index));
  };

  const slots = [];
  for (let i = 0; i < MAX_PHOTOS; i++) {
    slots.push(photos[i] || null);
  }

  return (
    <div>
      <div className="grid grid-cols-3 gap-1.5">
        {slots.map((photo, index) =>
          photo ? (
            <div
              key={index}
              className="relative w-full aspect-[3/4] h-[100px] rounded-lg bg-cover bg-center"
              style={{ backgroundImage: `url(${photo})` }}
            >
              {index === 0 && (
                <div className="absolute bottom-1 left-1 text-[0.55rem] px-1.5 py-0.5 rounded-full bg-black bg-opacity-60 text-white flex items-center gap-1">
                  <FaStar className="text-yellow-400 text-[0.5rem]" /> Haupt
                </div>
              )}
              <button
                onClick={() => removePhoto(index)}
                className="absolute top-1 right-1 w-5 h-5 flex items-center justify-center bg-black bg-opacity-70 text-white rounded-full text-[0.6rem]"
              >
                <FaTimes />
              </button>
            </div>
          ) : (
            <div
              key={index}
              className="w-full h-[100px] rounded-lg border-2 border-dashed border-black dark:border-white !border-opacity-15 flex items-center justify-center opacity-40"
            >
              <FaPlus className="text-sm" />
            </div>
          )
        )}
      </div>

      <div className="flex gap-1 mt-2 text-rose-500">
        <button
          onClick={onTakePic}
          disabled={photos.length >= MAX_PHOTOS}
          className="p-2 rounded-full hover:bg-rose-500 hover:!bg-opacity-10 transition-colors disabled:opacity-30"
        >
          <FaCamera />
        </button>
        <button
          onClick={() => setGalleryOpen(true)}
          disabled={photos.length >= MAX_PHOTOS}
          className="p-2 rounded-full hover:bg-rose-500 hover:!bg-opacity-10 transition-colors disabled:opacity-30"
        >
          <FaImage />
        </button>
        <button
          onClick={() => setUrlOpen(true)}
          disabled={photos.length >= MAX_PHOTOS}
          className="p-2 rounded-full hover:bg-rose-500 hover:!bg-opacity-10 transition-colors disabled:opacity-30"
        >
          <FaLink />
        </button>
        <p className="text-xs opacity-40 font-normal self-center ml-auto text-zinc-900 dark:text-white">
          {photos.length}/{MAX_PHOTOS} Fotos
        </p>
      </div>

      <Modal isOpen={galleryOpen} close={() => setGalleryOpen(false)}>
        <GalleryPicker onSelect={addPhoto} />
      </Modal>

      <Modal isOpen={urlOpen} close={() => setUrlOpen(false)}>
        <UrlPicker onSelect={addPhoto} />
      </Modal>
    </div>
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

// Interessen-Chips zum Auswaehlen
interface IInterestPicker {
  selected: string[];
  setSelected: (interests: string[]) => void;
}

export const InterestPicker: FC<IInterestPicker> = ({
  selected,
  setSelected,
}) => {
  const toggle = (interest: string) => {
    if (selected.includes(interest)) {
      setSelected(selected.filter((i) => i !== interest));
    } else if (selected.length < MAX_INTERESTS) {
      setSelected([...selected, interest]);
    }
  };

  return (
    <div>
      <div className="flex flex-wrap gap-1.5">
        {INTERESTS.map((interest) => {
          const active = selected.includes(interest);
          return (
            <button
              key={interest}
              onClick={() => toggle(interest)}
              className={`px-2.5 py-1 rounded-full text-xs transition-colors border ${
                active
                  ? `${GRADIENT} text-white border-transparent`
                  : "border-black dark:border-white !border-opacity-20 opacity-70 hover:opacity-100"
              }`}
            >
              {interest}
            </button>
          );
        })}
      </div>
      <p className="text-xs opacity-40 font-normal mt-1.5">
        {selected.length}/{MAX_INTERESTS} ausgewählt
      </p>
    </div>
  );
};

// Anzeige-Chips (nur lesen)
export const InterestChips: FC<{ interests: string[]; light?: boolean }> = ({
  interests,
  light,
}) => (
  <div className="flex flex-wrap gap-1">
    {interests.map((interest) => (
      <span
        key={interest}
        className={`px-2 py-0.5 rounded-full text-[0.65rem] ${
          light
            ? "bg-white bg-opacity-20 text-white"
            : "bg-rose-500 bg-opacity-10 text-rose-500"
        }`}
      >
        {interest}
      </span>
    ))}
  </div>
);
