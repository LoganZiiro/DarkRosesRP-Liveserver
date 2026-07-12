import { FC, useRef, useState } from "react";
import { FaArrowLeft } from "react-icons/fa";
import { v4 } from "uuid";
import AppTemplate, { AppHeader, Modal } from "../../components/AppTemplate";
import Avatar from "../../components/Avatar";
import { IPageElement } from "../../components/Pages";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";

const AddContactPage: FC<IPageElement> = ({ setPage, args }) => {
  const [profileModal, setProfileModal] = useState(false);
  const [profile, setProfile] = useState<string | null>(args?.profile || null);
  const profileInput = useRef<HTMLInputElement>(null);
  const { locales } = useCore();

  const handleProfileImage = () => {
    var url = profileInput?.current?.value;

    if (url) {
      setProfile(url);
      setProfileModal(false);
    }
  };

  const handleAdd = (e: any) => {
    e.preventDefault();
    var name = e.target.name.value;
    var number = e.target.number.value;
    post("addContact", { id: v4(), name, number, profile }).then(() =>
      setPage("main")
    );
  };

  return (
    <AppTemplate className="absolute px-4 pt-10 pb-6 flex flex-col">
      <AppHeader className="flex items-center gap-2 !mb-2">
        <button onClick={() => setPage("main")} className="back-btn">
          <FaArrowLeft />
        </button>
        <h1 className="text-xl font-bold">{locales?.add || "Hinzufügen"}</h1>
      </AppHeader>

      <div className="flex flex-col gap-2 items-center w-full">
        <div
          className="hover:brightness-75 cursor-pointer"
          onClick={() => setProfileModal(true)}
          title={locales?.setContactImage}
        >
          <Avatar avatar={profile} />
        </div>

        <form onSubmit={handleAdd} className="w-full grid gap-1.5 mt-3">
          <input
            className="w-full rounded-xl bg-black/5 dark:bg-white/5 p-2.5 px-3 text-sm text-zinc-900 dark:text-white placeholder:text-zinc-400 focus:ring-2 hover:bg-black/10 dark:hover:bg-white/10 transition-all ring-blue-400 outline-none font-medium"
            name="name"
            placeholder={locales?.name || "Name"}
            defaultValue={args?.name || ""}
            required
          />
          <input
            className="w-full rounded-xl bg-black/5 dark:bg-white/5 p-2.5 px-3 text-sm text-zinc-900 dark:text-white placeholder:text-zinc-400 focus:ring-2 hover:bg-black/10 dark:hover:bg-white/10 transition-all ring-blue-400 outline-none font-medium"
            name="number"
            placeholder={locales?.phoneNumber || "Telefonnummer"}
            type={"tel"}
            defaultValue={args?.number || ""}
            required
          />
          <button className="w-full py-2 mt-1 rounded-xl bg-blue-500 hover:bg-blue-400 text-white text-sm font-semibold transition-all active:scale-[0.98]">
            {locales?.add || "Hinzufügen"}
          </button>
        </form>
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
    </AppTemplate>
  );
};

export default AddContactPage;
