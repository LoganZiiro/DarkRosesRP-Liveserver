import { FC, useState } from "react";
import { FaArrowLeft } from "react-icons/fa";
import { useNavigate } from "react-router-dom";
import AppTemplate from "../../components/AppTemplate";
import { post } from "../../lib/post";
import { InterestPicker, PhotoGrid } from "./components";
import { GRADIENT, MAX_BIO } from "./lib";
import { useLovely } from "./index";

interface IEditProfile {
  initialImages?: string[];
  initialDraft?: any;
}

const EditProfile: FC<IEditProfile> = ({ initialImages, initialDraft }) => {
  const { profile, setProfile, setPage } = useLovely();
  const navigate = useNavigate();

  const [photos, setPhotos] = useState<string[]>(
    initialImages || profile?.photos || []
  );
  const [draft, setDraft] = useState<any>({
    name: initialDraft?.name ?? profile?.name ?? "",
    age: initialDraft?.age ?? profile?.age ?? "",
    gender: initialDraft?.gender ?? profile?.gender ?? "other",
    bio: initialDraft?.bio ?? profile?.bio ?? "",
    job: initialDraft?.job ?? profile?.job ?? "",
    interests: initialDraft?.interests ?? profile?.interests ?? [],
  });
  const [error, setError] = useState("");
  const [saving, setSaving] = useState(false);

  const set = (key: string, value: any) =>
    setDraft((d: any) => ({ ...d, [key]: value }));

  const takePic = () => {
    navigate("/camera", {
      state: {
        images: photos,
        app: "lovely",
        data: { page: "edit", draft },
      },
    });
  };

  const save = async () => {
    setError("");

    if (draft.name.trim().length < 2)
      return setError("Name muss mindestens 2 Zeichen haben");
    const age = parseInt(draft.age);
    if (!age || age < 18 || age > 99)
      return setError("Alter muss zwischen 18 und 99 liegen");
    if (photos.length < 1) return setError("Füge mindestens ein Foto hinzu");

    setSaving(true);

    const result: any = await post("lovely:updateProfile", {
      ...profile,
      name: draft.name.trim(),
      age,
      gender: draft.gender,
      bio: draft.bio.trim(),
      job: draft.job.trim(),
      interests: draft.interests,
      photos,
    }).catch(() => null);

    setSaving(false);

    if (result?.id) {
      setProfile(result);
      setPage({ page: "main", tab: "profile" });
    } else {
      setError("Speichern fehlgeschlagen");
    }
  };

  return (
    <AppTemplate className="flex flex-col pt-10">
      <header className="flex items-center justify-between px-3 pb-2 border-b border-black dark:border-white !border-opacity-10">
        <button
          onClick={() => setPage({ page: "main", tab: "profile" })}
          className="back-btn"
        >
          <FaArrowLeft />
        </button>
        <p className="text-lg">Profil bearbeiten</p>
        <button
          onClick={save}
          disabled={saving}
          className={`btn-2 !w-fit !py-1 !px-4 ${GRADIENT} text-white text-sm disabled:opacity-40`}
        >
          {saving ? "..." : "Speichern"}
        </button>
      </header>

      <div className="flex-1 overflow-y-auto scrollbar-hide px-4 py-3">
        <p className="text-sm opacity-50 mb-2">FOTOS</p>
        <PhotoGrid photos={photos} setPhotos={setPhotos} onTakePic={takePic} />

        <p className="text-sm opacity-50 mt-4 mb-2">ÜBER DICH</p>
        <div className="grid gap-2">
          <input
            className="input !p-2"
            placeholder="Name"
            maxLength={40}
            value={draft.name}
            onChange={(e) => set("name", e.target.value)}
          />
          <input
            className="input !p-2"
            placeholder="Alter"
            type="number"
            min={18}
            max={99}
            value={draft.age}
            onChange={(e) => set("age", e.target.value)}
          />
          <select
            className="input !p-2 cursor-pointer"
            value={draft.gender}
            onChange={(e) => set("gender", e.target.value)}
          >
            <option value="male">Mann</option>
            <option value="female">Frau</option>
            <option value="other">Divers</option>
          </select>
          <input
            className="input !p-2"
            placeholder="Job (optional)"
            maxLength={60}
            value={draft.job}
            onChange={(e) => set("job", e.target.value)}
          />
          <textarea
            className="input !p-2 resize-none font-normal"
            rows={4}
            placeholder="Bio (optional)"
            maxLength={MAX_BIO}
            value={draft.bio}
            onChange={(e) => set("bio", e.target.value)}
          />
          <p className="text-xs opacity-40 font-normal text-right -mt-1">
            {draft.bio.length}/{MAX_BIO}
          </p>
        </div>

        <p className="text-sm opacity-50 mt-2 mb-2">INTERESSEN</p>
        <InterestPicker
          selected={draft.interests}
          setSelected={(interests) => set("interests", interests)}
        />

        {error && (
          <p className="text-red-500 text-sm text-center font-normal mt-3">
            {error}
          </p>
        )}
      </div>
    </AppTemplate>
  );
};

export default EditProfile;
