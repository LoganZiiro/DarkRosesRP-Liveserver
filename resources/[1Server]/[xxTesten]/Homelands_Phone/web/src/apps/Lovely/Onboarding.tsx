import { FC, useState } from "react";
import { FaArrowLeft, FaHeart } from "react-icons/fa";
import { useNavigate } from "react-router-dom";
import AppTemplate from "../../components/AppTemplate";
import { post } from "../../lib/post";
import { InterestPicker, PhotoGrid, Wordmark } from "./components";
import { GRADIENT, MAX_BIO } from "./lib";
import { useLovely } from "./index";

interface IOnboarding {
  initialImages?: string[];
  initialDraft?: any;
}

const TOTAL_STEPS = 4;

const Onboarding: FC<IOnboarding> = ({ initialImages, initialDraft }) => {
  const { setProfile, setPage } = useLovely();
  const navigate = useNavigate();

  const [step, setStep] = useState<number>(initialDraft?.step || 0);
  const [photos, setPhotos] = useState<string[]>(initialImages || []);
  const [draft, setDraft] = useState<any>({
    name: initialDraft?.name || "",
    age: initialDraft?.age || "",
    gender: initialDraft?.gender || "",
    interested_in: initialDraft?.interested_in || "",
    bio: initialDraft?.bio || "",
    job: initialDraft?.job || "",
    interests: initialDraft?.interests || [],
  });
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);

  const set = (key: string, value: any) =>
    setDraft((d: any) => ({ ...d, [key]: value }));

  const takePic = () => {
    navigate("/camera", {
      state: {
        images: photos,
        app: "lovely",
        data: { page: "onboarding", draft: { ...draft, step } },
      },
    });
  };

  const next = () => {
    setError("");

    if (step === 1) {
      if (draft.name.trim().length < 2)
        return setError("Gib deinen Namen ein (min. 2 Zeichen)");
      const age = parseInt(draft.age);
      if (!age || age < 18 || age > 99)
        return setError("Alter muss zwischen 18 und 99 liegen");
    }
    if (step === 2) {
      if (!draft.gender) return setError("Wähle dein Geschlecht");
      if (!draft.interested_in) return setError("Wähle, wen du suchst");
    }
    if (step === 3 && photos.length < 1)
      return setError("Füge mindestens ein Foto hinzu");

    setStep((s) => s + 1);
  };

  const finish = async () => {
    setError("");
    setLoading(true);

    const result: any = await post("lovely:createProfile", {
      name: draft.name.trim(),
      age: parseInt(draft.age),
      gender: draft.gender,
      interested_in: draft.interested_in,
      bio: draft.bio.trim(),
      job: draft.job.trim(),
      photos,
      interests: draft.interests,
    }).catch(() => null);

    setLoading(false);

    if (result?.profile) {
      setProfile(result.profile);
      setPage({ page: "main" });
    } else {
      setError(result?.error || "Profil konnte nicht erstellt werden");
    }
  };

  // Start-Screen
  if (step === 0) {
    return (
      <AppTemplate className="flex flex-col items-center justify-between pt-16 pb-20 px-6">
        <div className="flex flex-col items-center gap-6 mt-16">
          <div
            className={`w-24 h-24 rounded-3xl ${GRADIENT} flex items-center justify-center shadow-lg`}
          >
            <FaHeart className="text-white text-5xl" />
          </div>
          <Wordmark className="text-5xl" />
          <p className="text-sm opacity-60 text-center font-normal px-4">
            Swipe. Match. Verliebe dich. Finde deine bessere Hälfte in Los
            Santos.
          </p>
        </div>

        <button
          onClick={() => setStep(1)}
          className={`btn-2 ${GRADIENT} text-white !p-3 w-full`}
        >
          Profil erstellen
        </button>
      </AppTemplate>
    );
  }

  return (
    <AppTemplate className="flex flex-col pt-12 px-5 pb-6">
      {/* Fortschritt */}
      <div className="flex items-center gap-3 mb-6">
        <button
          onClick={() => setStep((s) => Math.max(0, s - 1))}
          className="back-btn flex-none"
        >
          <FaArrowLeft />
        </button>
        <div className="flex-1 h-1.5 rounded-full bg-black dark:bg-white !bg-opacity-10 overflow-hidden">
          <div
            className={`h-full ${GRADIENT} rounded-full transition-all`}
            style={{ width: `${(step / TOTAL_STEPS) * 100}%` }}
          />
        </div>
        <p className="text-xs opacity-50 font-normal flex-none">
          {step}/{TOTAL_STEPS}
        </p>
      </div>

      <div className="flex-1 overflow-y-auto scrollbar-hide">
        {step === 1 && (
          <div className="grid gap-3">
            <p className="text-2xl">Wie heißt du?</p>
            <input
              className="input !p-2"
              placeholder="Dein Name"
              value={draft.name}
              maxLength={40}
              onChange={(e) => set("name", e.target.value)}
            />
            <p className="text-2xl mt-4">Wie alt bist du?</p>
            <input
              className="input !p-2"
              placeholder="Alter"
              type="number"
              min={18}
              max={99}
              value={draft.age}
              onChange={(e) => set("age", e.target.value)}
            />
          </div>
        )}

        {step === 2 && (
          <div className="grid gap-3">
            <p className="text-2xl">Ich bin ...</p>
            <div className="grid grid-cols-3 gap-2">
              {[
                ["male", "Mann"],
                ["female", "Frau"],
                ["other", "Divers"],
              ].map(([value, label]) => (
                <SelectCard
                  key={value}
                  active={draft.gender === value}
                  onClick={() => set("gender", value)}
                >
                  {label}
                </SelectCard>
              ))}
            </div>

            <p className="text-2xl mt-4">Ich suche ...</p>
            <div className="grid grid-cols-3 gap-2">
              {[
                ["male", "Männer"],
                ["female", "Frauen"],
                ["everyone", "Alle"],
              ].map(([value, label]) => (
                <SelectCard
                  key={value}
                  active={draft.interested_in === value}
                  onClick={() => set("interested_in", value)}
                >
                  {label}
                </SelectCard>
              ))}
            </div>
          </div>
        )}

        {step === 3 && (
          <div className="grid gap-3">
            <p className="text-2xl">Zeig dich!</p>
            <p className="text-sm opacity-60 font-normal -mt-2">
              Füge bis zu 6 Fotos hinzu. Das erste ist dein Hauptfoto.
            </p>
            <PhotoGrid photos={photos} setPhotos={setPhotos} onTakePic={takePic} />
          </div>
        )}

        {step === 4 && (
          <div className="grid gap-3">
            <p className="text-2xl">Über dich</p>
            <textarea
              className="input !p-2 resize-none font-normal"
              rows={3}
              placeholder="Erzähl was über dich ... (optional)"
              maxLength={MAX_BIO}
              value={draft.bio}
              onChange={(e) => set("bio", e.target.value)}
            />
            <input
              className="input !p-2"
              placeholder="Job (optional)"
              maxLength={60}
              value={draft.job}
              onChange={(e) => set("job", e.target.value)}
            />
            <p className="text-lg mt-2">Deine Interessen</p>
            <InterestPicker
              selected={draft.interests}
              setSelected={(interests) => set("interests", interests)}
            />
          </div>
        )}
      </div>

      {error && (
        <p className="text-red-500 text-sm text-center font-normal mb-2">
          {error}
        </p>
      )}

      <button
        onClick={step === TOTAL_STEPS ? finish : next}
        disabled={loading}
        className={`btn-2 ${GRADIENT} text-white !p-3 disabled:opacity-50`}
      >
        {step === TOTAL_STEPS
          ? loading
            ? "Erstellen..."
            : "Los geht's! 💕"
          : "Weiter"}
      </button>
    </AppTemplate>
  );
};

const SelectCard: FC<{ active: boolean; onClick: () => void }> = ({
  active,
  onClick,
  children,
}) => (
  <button
    onClick={onClick}
    className={`p-3 rounded-xl text-sm transition-all border ${
      active
        ? `${GRADIENT} text-white border-transparent shadow-md`
        : "border-black dark:border-white !border-opacity-20 opacity-70 hover:opacity-100"
    }`}
  >
    {children}
  </button>
);

export default Onboarding;
