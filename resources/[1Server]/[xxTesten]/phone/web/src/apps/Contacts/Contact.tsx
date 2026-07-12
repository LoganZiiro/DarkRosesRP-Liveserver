import { FC, useRef, useState } from "react";
import { FaArrowLeft, FaPhone, FaStar, FaTrash } from "react-icons/fa";
import { FiMessageCircle } from "react-icons/fi";
import { useNavigate } from "react-router-dom";
import AppTemplate, { AppHeader, Modal } from "../../components/AppTemplate";
import Avatar from "../../components/Avatar";
import { IPageElement } from "../../components/Pages";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";

const ContactPage: FC<IPageElement> = ({ setPage, args }) => {
  const [profileModal, setProfileModal] = useState(false);
  const [deleteModal, setDeleteModal] = useState(false);
  const [editMode, setEditMode] = useState(false);
  const [profile, setProfile] = useState<string | null>(args.profile);
  const [isFavorite, setIsFavorite] = useState(args.favourite || false);
  const name = useRef<HTMLInputElement>(null);
  const number = useRef<HTMLInputElement>(null);
  const profileInput = useRef<HTMLInputElement>(null);
  const navigate = useNavigate();
  const { locales } = useCore();

  const handleProfileImage = () => {
    var url = profileInput?.current?.value;

    if (url) {
      setProfile(url);
      setProfileModal(false);
    }
  };

  const handleEditToggle = () => {
    var oldEdit = editMode;

    setEditMode((cur) => !cur);

    setTimeout(() => {
      if (!oldEdit) {
        name.current?.focus();
      } else {
        post("editContact", {
          id: args.id,
          name: name.current?.value,
          number: number.current?.value,
          profile,
        }).then(() => {
          args.name = name.current?.value;
          (args.number = number.current?.value), (args.profile = profile);
        });
      }
    });
  };

  const handleDelete = () => {
    post("removeContact", { id: args.id }).then(() => {
      setDeleteModal(false);
      setPage("main");
    });
  };

  const resetEdit = () => {
    name.current!.value = args.name;
    number.current!.value = args.number;
    setProfile(args.profile);
    setEditMode(false);
  };

  const call = () => {
    post("call", { number: args.number });
  };

  const msg = () => {
    navigate("/messages", { state: { data: { number: args.number } } });
  };

  const toggleFavorite = async () => {
    try {
      const result = await post("toggleFavorite", { id: args.id });
      setIsFavorite(result);
      args.favourite = result;
    } catch (error) {
      console.error("Error toggling favorite:", error);
    }
  };

  return (
    <AppTemplate className="absolute px-4 pt-10 pb-6 flex flex-col">
      <AppHeader className="flex items-center gap-2 !mb-2">
        <button onClick={() => setPage("main")} className="back-btn">
          <FaArrowLeft />
        </button>
      </AppHeader>

      <div className="flex flex-col gap-2 items-center w-full overflow-auto">
        <div
          onClick={() => editMode && setProfileModal(true)}
          className={`${editMode && "hover:brightness-75 cursor-pointer"}`}
          title={editMode ? locales?.changeContactImage : undefined}
        >
          <Avatar
            name={name.current?.value ? name.current.value : args.name}
            avatar={profile}
          />
        </div>

        <input
          defaultValue={args.name}
          spellCheck={false}
          disabled={!editMode}
          ref={name}
          readOnly={!editMode}
          placeholder={locales?.name}
          className={`bg-opacity-0 ${
            editMode && "!bg-opacity-5 outline-none"
          } bg-white rounded-xl p-1 text-zinc-900 dark:text-white focus:ring mt-1 whitespace-nowrap overflow-hidden text-ellipsis ring-blue-400 text-center text-2xl font-bold w-full`}
        />

        {/* Aktionen: Anrufen / Nachricht / Favorit */}
        {!editMode && (
          <div className="grid grid-cols-3 gap-1.5 w-full mt-1">
            <ActionTile
              icon={<FaPhone size={15} />}
              label={locales?.call || "Anrufen"}
              color="text-green-500"
              onClick={call}
            />
            <ActionTile
              icon={<FiMessageCircle size={17} />}
              label={locales?.message || "Nachricht"}
              color="text-blue-500"
              onClick={msg}
            />
            {!args.default && (
              <ActionTile
                icon={<FaStar size={15} />}
                label={isFavorite ? "Favorit" : "Favorit"}
                color={isFavorite ? "text-yellow-500" : "text-zinc-400"}
                active={isFavorite}
                onClick={toggleFavorite}
              />
            )}
          </div>
        )}

        {!args.default && (
          <>
            {/* Nummer */}
            <div className="w-full rounded-2xl bg-black/5 dark:bg-white/5 p-3 mt-2">
              <p className="text-[11px] uppercase tracking-wide text-zinc-400 font-semibold">
                {locales?.phoneNumber || "Telefonnummer"}
              </p>
              <input
                className={`w-full bg-transparent outline-none text-[15px] font-medium mt-0.5 ${
                  editMode
                    ? "text-blue-500 border-b border-blue-400/50 focus:border-blue-500"
                    : "text-zinc-900 dark:text-white"
                }`}
                defaultValue={args.number && args.number}
                placeholder={locales?.phoneNumber}
                disabled={!editMode}
                readOnly={!editMode}
                ref={number}
              />
            </div>

            <div className="grid gap-1.5 w-full mt-2">
              <button
                className="w-full py-2 rounded-xl bg-blue-500 hover:bg-blue-400 text-white text-sm font-semibold transition-all active:scale-[0.98]"
                onClick={handleEditToggle}
              >
                {!editMode ? locales?.edit || "Bearbeiten" : locales?.save || "Speichern"}
              </button>
              {editMode && (
                <button
                  className="w-full py-2 rounded-xl bg-black/5 dark:bg-white/5 hover:bg-black/10 dark:hover:bg-white/10 text-sm font-medium transition-all"
                  onClick={resetEdit}
                >
                  {locales?.cancel || "Abbrechen"}
                </button>
              )}
              {!editMode && (
                <button
                  className="w-full py-2 rounded-xl bg-red-500/10 hover:bg-red-500/20 text-red-500 text-sm font-semibold flex items-center justify-center gap-2 transition-all"
                  onClick={() => setDeleteModal(true)}
                >
                  <FaTrash size={12} />
                  {locales?.delete || "Löschen"}
                </button>
              )}
            </div>
          </>
        )}
      </div>

      <Modal isOpen={profileModal} close={() => setProfileModal(false)}>
        <label>{locales?.contactImage}</label>
        <input
          className="w-full mt-1 rounded-xl bg-black/5 dark:bg-white/5 p-2 px-3 text-sm text-zinc-900 dark:text-white placeholder:text-zinc-400 focus:ring-2 hover:bg-black/10 dark:hover:bg-white/10 transition-all ring-blue-400 outline-none font-medium"
          placeholder=".(png|jpeg|gif)"
          ref={profileInput}
        />
        <div className="grid gap-1 mt-3">
          <button className="btn" onClick={handleProfileImage}>
            {locales?.set || "Setzen"}
          </button>
        </div>
      </Modal>

      <Modal isOpen={deleteModal} close={() => setDeleteModal(false)}>
        <h1 className="text-lg font-semibold mb-1">
          {locales?.delete || "Löschen"}
        </h1>
        <p className="text-sm opacity-60 mb-3">{locales?.deleteContact}</p>
        <div className="flex gap-1.5 mt-3">
          <button onClick={() => setDeleteModal(false)} className="btn">
            {locales?.no || "Nein"}
          </button>
          <button
            className="btn-2 bg-red-500 text-white"
            onClick={handleDelete}
          >
            {locales?.delete || "Löschen"}
          </button>
        </div>
      </Modal>
    </AppTemplate>
  );
};

interface IActionTile {
  icon: any;
  label: string;
  color: string;
  active?: boolean;
  onClick: () => void;
}

const ActionTile: FC<IActionTile> = ({ icon, label, color, active, onClick }) => (
  <button
    onClick={onClick}
    className={`flex flex-col items-center gap-1 rounded-2xl py-2.5 transition-all active:scale-95 ${
      active
        ? "bg-yellow-500/10 hover:bg-yellow-500/20"
        : "bg-black/5 dark:bg-white/5 hover:bg-black/10 dark:hover:bg-white/10"
    }`}
  >
    <span className={color}>{icon}</span>
    <span className="text-[11px] font-medium text-zinc-500 dark:text-zinc-400">
      {label}
    </span>
  </button>
);

export default ContactPage;
