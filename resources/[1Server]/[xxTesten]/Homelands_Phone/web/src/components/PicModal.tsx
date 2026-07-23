import { FC, useEffect, useState } from "react";
import { v4 } from "uuid";
import { post } from "../lib/post";
import { Splitter } from "./AppTemplate";

interface IPicModal {
  takePic: any;
  selectPic: any;
}

// Gemeinsame Bildauswahl (Foto machen / eigene URL / Galerie).
// Frueher Teil der Twitter-App, jetzt geteilt (Ads, Messages, ...).
export const PicModal: FC<IPicModal> = ({ takePic, selectPic }) => {
  const [gallery, setGallery] = useState([]);

  useEffect(() => {
    post("getGallery").then((gallery: any) => setGallery(gallery));
  }, []);

  const handleCustomImg = (e: any) => {
    e.preventDefault();
    selectPic(e.target.img.value);
  };

  return (
    <div>
      <button className="btn mb-2" onClick={takePic}>
        Foto aufnehmen
      </button>

      <form onSubmit={handleCustomImg} className="flex gap-1">
        <input
          name="img"
          className="w-full rounded-sm !bg-opacity-5 bg-black dark:bg-white p-1 text-zinc-900 dark:text-white px-2 dark:placeholder:text-white placeholder:!text-opacity-30 focus:ring-2 focus:bg-opacity-10 hover:bg-opacity-10 transition-all ring-blue-400 outline-none font-medium"
          placeholder="Eigenes Bild .(png|jpeg|gif)"
          type="url"
          required
        />
        <button className="btn !w-fit" type="submit">
          Verwenden
        </button>
      </form>

      <Splitter />

      {gallery.length > 0 ? (
        <>
          <div
            className={`grid grid-cols-3 gap-1 mt-2 h-fit min-h-fit max-h-[200px] overflow-auto`}
          >
            {gallery.map((img: any) => (
              <div
                key={v4()}
                onClick={() => selectPic(img.img)}
                className={`w-full h-[50px] relative rounded-md bg-cover bg-center`}
                style={{ backgroundImage: `url(${img.img})` }}
              />
            ))}
          </div>
        </>
      ) : (
        <div className="text-center mt-2">Keine Fotos gefunden</div>
      )}
    </div>
  );
};

export default PicModal;
