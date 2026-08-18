import { FC, useState } from "react";
import { FaPen, FaStar } from "react-icons/fa";
import { Modal, Splitter } from "../../components/AppTemplate";
import { post } from "../../lib/post";
import { GRADIENT, LProfile, interestedInLabel } from "./lib";
import { useLovely } from "./index";

const Profile = () => {
  const { profile, setProfile, setPage } = useLovely();
  const [confirmDelete, setConfirmDelete] = useState(false);
  const [confirmReset, setConfirmReset] = useState(false);
  const [saving, setSaving] = useState(false);
  const [resetting, setResetting] = useState(false);
  const [toast, setToast] = useState("");

  if (!profile) return null;

  const updateSettings = async (changes: Partial<LProfile>) => {
    if (saving) return;
    setSaving(true);

    const result: any = await post("lovely:updateProfile", {
      ...profile,
      ...changes,
    }).catch(() => null);

    if (result?.id) setProfile(result);
    setSaving(false);
  };

  const deleteProfile = async () => {
    await post("lovely:deleteProfile").catch(() => {});
    setProfile(null);
    setPage({ page: "onboarding" });
  };

  const resetSwipes = async () => {
    if (resetting) return;
    setResetting(true);

    const result = await post("lovely:resetSwipes").catch(() => false);

    setResetting(false);
    setConfirmReset(false);
    if (result) {
      setToast("Swipes zurückgesetzt ✅");
      setTimeout(() => setToast(""), 2500);
    }
  };

  return (
    <div className="w-full h-full overflow-y-auto scrollbar-hide px-4 pb-4">
      {/* Profil-Vorschau */}
      <div className="relative h-[200px] rounded-2xl overflow-hidden shadow-md mt-1">
        {profile.photos?.[0] ? (
          <div
            className="absolute inset-0 bg-cover bg-center"
            style={{ backgroundImage: `url(${profile.photos[0]})` }}
          />
        ) : (
          <div
            className={`absolute inset-0 ${GRADIENT} flex items-center justify-center`}
          >
            <p className="text-white text-5xl font-bold opacity-80">
              {profile.name?.[0]?.toUpperCase()}
            </p>
          </div>
        )}
        <div className="absolute bottom-0 left-0 right-0 bg-gradient-to-t from-black to-transparent pt-10 pb-3 px-4 text-white">
          <p className="text-xl font-bold">
            {profile.name}, {profile.age}
          </p>
          {profile.job && (
            <p className="text-xs opacity-80 font-normal">{profile.job}</p>
          )}
        </div>
        <button
          onClick={() => setPage({ page: "edit" })}
          className="absolute top-2.5 right-2.5 w-9 h-9 rounded-full bg-black bg-opacity-50 text-white flex items-center justify-center text-sm hover:bg-opacity-70 transition-colors"
        >
          <FaPen />
        </button>
      </div>

      {/* Super-Likes */}
      <div className="flex items-center gap-2 mt-3 px-3 py-2.5 rounded-xl bg-sky-500 !bg-opacity-10">
        <FaStar className="text-sky-500" />
        <p className="text-sm font-normal">
          <span className="font-medium">{profile.superlikesLeft ?? 0}</span>{" "}
          Super-Likes übrig für heute
        </p>
      </div>

      {/* Sucheinstellungen */}
      <p className="text-sm opacity-50 mt-4 mb-2">SUCHEINSTELLUNGEN</p>

      <div className="grid gap-2">
        <div className="flex items-center justify-between px-3 py-2 rounded-xl bg-black dark:bg-white !bg-opacity-5">
          <p className="text-sm">Ich suche</p>
          <select
            className="input !w-fit !p-1 !px-2 text-sm cursor-pointer"
            value={profile.interested_in}
            onChange={(e) => updateSettings({ interested_in: e.target.value })}
          >
            <option value="male">Männer</option>
            <option value="female">Frauen</option>
            <option value="everyone">Alle</option>
          </select>
        </div>

        <div className="flex items-center justify-between px-3 py-2 rounded-xl bg-black dark:bg-white !bg-opacity-5">
          <p className="text-sm">Altersspanne</p>
          <div className="flex items-center gap-1.5">
            <input
              className="input !w-14 !p-1 text-sm text-center"
              type="number"
              min={18}
              max={99}
              defaultValue={profile.min_age}
              onBlur={(e) =>
                updateSettings({ min_age: parseInt(e.target.value) || 18 })
              }
            />
            <span className="opacity-50 text-sm">–</span>
            <input
              className="input !w-14 !p-1 text-sm text-center"
              type="number"
              min={18}
              max={99}
              defaultValue={profile.max_age}
              onBlur={(e) =>
                updateSettings({ max_age: parseInt(e.target.value) || 99 })
              }
            />
          </div>
        </div>

        <div className="flex items-center justify-between px-3 py-2 rounded-xl bg-black dark:bg-white !bg-opacity-5">
          <div>
            <p className="text-sm">Pause-Modus</p>
            <p className="text-[0.65rem] opacity-50 font-normal">
              Dein Profil wird niemandem mehr angezeigt
            </p>
          </div>
          <Toggle
            active={!!profile.paused}
            onToggle={() => updateSettings({ paused: !profile.paused })}
          />
        </div>
      </div>

      <p className="text-xs opacity-40 font-normal mt-2 px-1">
        Aktuell sichtbar für: {interestedInLabel(profile.interested_in)},{" "}
        {profile.min_age}–{profile.max_age} Jahre
      </p>

      <Splitter className="!my-4" />

      <button onClick={() => setConfirmReset(true)} className="btn">
        Swipes zurücksetzen
      </button>
      <p className="text-[0.65rem] opacity-40 font-normal mt-1.5 px-1 text-center">
        Bereits gelikte oder abgelehnte Profile erscheinen wieder in deinem
        Stapel. Matches & Chats bleiben erhalten.
      </p>

      <button
        onClick={() => setConfirmDelete(true)}
        className="btn !text-red-500 mt-3"
      >
        Profil löschen
      </button>

      <Modal isOpen={confirmReset} close={() => setConfirmReset(false)}>
        <div className="grid gap-2">
          <p className="text-sm font-normal text-center">
            Alle deine bisherigen Likes & Ablehnungen (außer bei bestehenden
            Matches) werden gelöscht. Die Profile erscheinen danach wieder in
            deinem Stapel. Fortfahren?
          </p>
          <button
            onClick={resetSwipes}
            disabled={resetting}
            className={`btn-2 ${GRADIENT} text-white disabled:opacity-50`}
          >
            Ja, zurücksetzen
          </button>
          <button onClick={() => setConfirmReset(false)} className="btn">
            Abbrechen
          </button>
        </div>
      </Modal>

      <Modal isOpen={confirmDelete} close={() => setConfirmDelete(false)}>
        <div className="grid gap-2">
          <p className="text-sm font-normal text-center">
            Dein Profil, alle Matches und Chats werden unwiderruflich gelöscht.
            Bist du sicher?
          </p>
          <button
            onClick={deleteProfile}
            className="btn-2 bg-red-500 text-white"
          >
            Ja, alles löschen
          </button>
          <button onClick={() => setConfirmDelete(false)} className="btn">
            Abbrechen
          </button>
        </div>
      </Modal>

      {toast && (
        <div className="fixed top-3 left-1/2 -translate-x-1/2 z-50 px-3 py-1.5 rounded-full bg-black bg-opacity-80 text-white text-xs whitespace-nowrap">
          {toast}
        </div>
      )}
    </div>
  );
};

const Toggle: FC<{ active: boolean; onToggle: () => void }> = ({
  active,
  onToggle,
}) => (
  <div
    onClick={onToggle}
    className={`w-11 h-6 rounded-full cursor-pointer transition-colors flex items-center px-0.5 ${
      active ? "bg-rose-500" : "bg-black dark:bg-white !bg-opacity-20"
    }`}
  >
    <div
      className={`w-5 h-5 rounded-full bg-white shadow transition-transform ${
        active ? "translate-x-5" : ""
      }`}
    />
  </div>
);

export default Profile;
