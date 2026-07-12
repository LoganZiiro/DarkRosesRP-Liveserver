import { FC, useEffect, useState } from "react";
import {
  FaArrowLeft,
  FaBook,
  FaCrown,
  FaImage,
  FaPen,
  FaSignOutAlt,
  FaUserPlus,
} from "react-icons/fa";
import { v4 } from "uuid";
import AppTemplate, { Modal, Splitter } from "../../components/AppTemplate";
import Avatar from "../../components/Avatar";
import ContactPicker from "../../components/ContactPicker";
import { IPageElement } from "../../components/Pages";
import { post } from "../../lib/post";
import { GroupAvatar, WallpaperModal } from "./components";

const GroupInfoPage: FC<IPageElement> = ({ setPage, args }) => {
  const [group, setGroup] = useState<any>(null);
  const [wallpaper, setWallpaper] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const [editModal, setEditModal] = useState(false);
  const [addModal, setAddModal] = useState(false);
  const [contactPickerOpen, setContactPickerOpen] = useState(false);
  const [wallpaperModal, setWallpaperModal] = useState(false);
  const [leaveModal, setLeaveModal] = useState(false);
  const [memberActions, setMemberActions] = useState<any>(null);

  const load = () => {
    post("getGroup", { group: args.group }).then((data: any) => {
      if (!data || data.error) {
        setPage("main");
        return;
      }
      setGroup(data.group);
      setWallpaper(data.group?.wallpaper || null);
    });
  };

  useEffect(() => {
    load();

    const listener = (evt: any) => {
      if (evt.data.type === `refreshChat:group:${args.group}`) {
        load();
      }
    };

    window.addEventListener("message", listener);
    return () => window.removeEventListener("message", listener);
  }, [args]);

  const call = (endpoint: string, data: any, cb?: () => void) => {
    setError(null);
    post(endpoint, { group: args.group, ...data }).then((res: any) => {
      if (res?.error) {
        setError(res.error);
      } else if (cb) {
        cb();
      }
      load();
    });
  };

  const isAdmin = group?.myRole === "owner" || group?.myRole === "admin";

  const toggleWriteMode = () => {
    call("setGroupSettings", {
      writeMode: group.settings.writeMode === "admins" ? "all" : "admins",
    });
  };

  const toggleAddMode = () => {
    call("setGroupSettings", {
      addMode: group.settings.addMode === "admins" ? "all" : "admins",
    });
  };

  const addMember = (number: string) => {
    call("addGroupMember", { number }, () => setAddModal(false));
  };

  const changeWallpaper = (value: string | null) => {
    setWallpaper(value);
    post("setGroupWallpaper", { group: args.group, wallpaper: value || "" });
  };

  const leaveGroup = () => {
    post("leaveGroup", { group: args.group }).then(() => {
      setPage("main");
    });
  };

  if (!group) {
    return <AppTemplate className="pt-10 px-5" />;
  }

  return (
    <AppTemplate className="pt-10 pb-10 flex flex-col px-4 overflow-auto scrollbar-hide">
      <div className="flex items-center gap-2 mb-3">
        <button
          onClick={() => setPage("chat", { group: args.group })}
          className="back-btn flex-none"
        >
          <FaArrowLeft />
        </button>
        <h1 className="text-xl font-bold">Gruppeninfo</h1>
      </div>

      <div className="flex flex-col items-center gap-1 mb-2">
        <GroupAvatar avatar={group.avatar} className="w-20 h-20 text-3xl" />
        <div className="flex items-center gap-2 mt-1">
          <h2 className="text-lg font-semibold text-center">{group.name}</h2>
          {isAdmin && (
            <button onClick={() => setEditModal(true)} className="opacity-60 hover:opacity-100">
              <FaPen className="text-xs" />
            </button>
          )}
        </div>
        <p className="text-xs opacity-50">
          Gruppe · {group.memberCount} Mitglieder
        </p>
      </div>

      {error && (
        <div className="mb-2 text-center text-[13px] text-red-500 bg-red-500 bg-opacity-10 rounded-md p-2">
          {error}
        </div>
      )}

      <button
        className="btn flex items-center gap-2 justify-center mb-1"
        onClick={() => setWallpaperModal(true)}
      >
        <FaImage /> Chat-Hintergrund
      </button>

      {isAdmin && (
        <>
          <Splitter />
          <p className="text-xs opacity-60 mb-1 font-medium uppercase">
            Gruppen-Einstellungen
          </p>
          <SettingRow
            label="Nur Admins dürfen schreiben"
            checked={group.settings.writeMode === "admins"}
            onChange={toggleWriteMode}
          />
          <SettingRow
            label="Nur Admins dürfen Mitglieder hinzufügen"
            checked={group.settings.addMode === "admins"}
            onChange={toggleAddMode}
          />
        </>
      )}

      <Splitter />

      <div className="flex items-center justify-between mb-1">
        <p className="text-xs opacity-60 font-medium uppercase">
          {group.memberCount} Mitglieder
        </p>
        {group.canAddMembers && (
          <button
            onClick={() => setAddModal(true)}
            className="text-emerald-500 text-xs font-semibold flex items-center gap-1"
          >
            <FaUserPlus /> Hinzufügen
          </button>
        )}
      </div>

      <div className="flex flex-col gap-0.5">
        {group.members.map((member: any) => (
          <MemberRow
            key={member.number}
            member={member}
            group={group}
            onClick={() => {
              if (
                member.number !== group.myNumber &&
                member.role !== "owner" &&
                isAdmin
              ) {
                setMemberActions(member);
              }
            }}
          />
        ))}
      </div>

      <Splitter />

      <button
        onClick={() => setLeaveModal(true)}
        className="btn-2 bg-red-500 !bg-opacity-10 text-red-500 flex items-center gap-2 justify-center mb-4"
      >
        <FaSignOutAlt /> Gruppe verlassen
      </button>

      {/* Name/Avatar bearbeiten */}
      <Modal isOpen={editModal} close={() => setEditModal(false)}>
        <EditGroupModal
          group={group}
          save={(name: string, avatar: string) => {
            call("updateGroupInfo", { name, avatar }, () => setEditModal(false));
          }}
        />
      </Modal>

      {/* Mitglied hinzufügen */}
      <Modal isOpen={addModal} close={() => setAddModal(false)}>
        <form
          onSubmit={(e: any) => {
            e.preventDefault();
            addMember(e.target.number.value);
          }}
          className="grid gap-2"
        >
          <h1 className="text-lg font-semibold">Mitglied hinzufügen</h1>
          <div className="flex gap-1">
            <input name="number" className="input" placeholder="Telefonnummer" required />
            <button
              type="button"
              onClick={() => {
                setAddModal(false);
                setContactPickerOpen(true);
              }}
              className="btn !w-fit !rounded-sm"
            >
              <FaBook />
            </button>
          </div>
          <button type="submit" className="btn">
            Hinzufügen
          </button>
        </form>
      </Modal>

      {/* Mitglieder-Aktionen */}
      <Modal isOpen={!!memberActions} close={() => setMemberActions(null)}>
        {memberActions && (
          <div className="grid gap-1">
            <h2 className="text-lg mb-1 font-semibold">
              {memberActions.name}
            </h2>
            {memberActions.role === "member" && (
              <button
                className="btn"
                onClick={() =>
                  call(
                    "setGroupRole",
                    { number: memberActions.number, role: "admin" },
                    () => setMemberActions(null)
                  )
                }
              >
                Zum Admin machen
              </button>
            )}
            {memberActions.role === "admin" && group.myRole === "owner" && (
              <button
                className="btn"
                onClick={() =>
                  call(
                    "setGroupRole",
                    { number: memberActions.number, role: "member" },
                    () => setMemberActions(null)
                  )
                }
              >
                Admin entfernen
              </button>
            )}
            {(memberActions.role === "member" || group.myRole === "owner") && (
              <button
                className="btn-2 bg-red-500 text-white"
                onClick={() =>
                  call(
                    "kickGroupMember",
                    { number: memberActions.number },
                    () => setMemberActions(null)
                  )
                }
              >
                Aus Gruppe entfernen
              </button>
            )}
          </div>
        )}
      </Modal>

      {/* Gruppe verlassen */}
      <Modal isOpen={leaveModal} close={() => setLeaveModal(false)}>
        <h1 className="text-lg mb-1">Gruppe verlassen?</h1>
        {group.myRole === "owner" && (
          <p className="text-sm opacity-60 mb-2">
            Du bist der Gründer — die Gruppe wird an das älteste
            Admin-/Mitglied übergeben.
          </p>
        )}
        <div className="flex gap-1 mt-2">
          <button className="btn" onClick={() => setLeaveModal(false)}>
            Abbrechen
          </button>
          <button onClick={leaveGroup} className="btn-2 bg-red-500 text-white">
            Verlassen
          </button>
        </div>
      </Modal>

      <WallpaperModal
        isOpen={wallpaperModal}
        close={() => setWallpaperModal(false)}
        current={wallpaper}
        onSelect={changeWallpaper}
      />

      <ContactPicker
        isOpen={contactPickerOpen}
        onClose={() => setContactPickerOpen(false)}
        onContactSelect={(contact: any) => addMember(contact.number)}
        excludeDefaults
      />
    </AppTemplate>
  );
};

const SettingRow = ({ label, checked, onChange }: any) => (
  <div className="flex items-center justify-between py-1.5">
    <p className="text-[13px] font-medium pr-2">{label}</p>
    <button
      onClick={onChange}
      className={`w-10 h-6 flex-none rounded-full transition-colors relative ${
        checked
          ? "bg-emerald-500"
          : "bg-black bg-opacity-20 dark:bg-white dark:bg-opacity-20"
      }`}
    >
      <span
        className={`absolute top-0.5 transition-all w-5 h-5 rounded-full bg-white shadow ${
          checked ? "left-[18px]" : "left-0.5"
        }`}
      />
    </button>
  </div>
);

const MemberRow = ({ member, group, onClick }: any) => {
  const isMe = member.number === group.myNumber;
  const clickable =
    !isMe &&
    member.role !== "owner" &&
    (group.myRole === "owner" || group.myRole === "admin");

  return (
    <div
      onClick={onClick}
      className={`flex items-center gap-2 p-1.5 rounded-lg ${
        clickable
          ? "cursor-pointer hover:bg-black hover:bg-opacity-5 dark:hover:bg-white dark:hover:bg-opacity-5"
          : ""
      }`}
    >
      <Avatar
        className="flex-none !w-9 !h-9 !text-xs"
        name={!parseInt(member.name) ? member.name : undefined}
        avatar={member.avatar}
      />
      <div className="flex-1 overflow-hidden">
        <p className="text-[14px] font-medium text-ellipsis overflow-hidden whitespace-nowrap">
          {member.name}
        </p>
        <p className="text-[11px] opacity-50">{member.number}</p>
      </div>
      {member.role === "owner" && (
        <span className="flex-none flex items-center gap-1 text-[10px] font-bold uppercase px-2 py-0.5 rounded-full bg-amber-500 bg-opacity-20 text-amber-500">
          <FaCrown /> Gründer
        </span>
      )}
      {member.role === "admin" && (
        <span className="flex-none text-[10px] font-bold uppercase px-2 py-0.5 rounded-full bg-emerald-500 bg-opacity-20 text-emerald-500">
          Admin
        </span>
      )}
    </div>
  );
};

const EditGroupModal = ({ group, save }: any) => {
  const [gallery, setGallery] = useState<any[]>([]);
  const [name, setName] = useState(group.name);
  const [avatar, setAvatar] = useState(group.avatar || "");

  useEffect(() => {
    post("getGallery").then((gallery: any) => setGallery(gallery || []));
  }, []);

  return (
    <div className="grid gap-2">
      <h1 className="text-lg font-semibold">Gruppe bearbeiten</h1>
      <input
        className="input"
        value={name}
        maxLength={40}
        onChange={(e) => setName(e.target.value)}
        placeholder="Gruppenname"
      />
      <input
        className="input"
        value={avatar}
        onChange={(e) => setAvatar(e.target.value)}
        placeholder="Gruppenbild-URL (optional)"
      />
      {gallery.length > 0 && (
        <div className="grid grid-cols-4 gap-1 max-h-[100px] overflow-auto">
          {gallery.map((img: any) => (
            <div
              key={v4()}
              onClick={() => setAvatar(img.img)}
              className={`h-12 rounded-md cursor-pointer bg-cover bg-center ${
                avatar === img.img ? "ring-2 ring-emerald-400" : ""
              }`}
              style={{ backgroundImage: `url(${img.img})` }}
            />
          ))}
        </div>
      )}
      <button className="btn" onClick={() => save(name, avatar)}>
        Speichern
      </button>
    </div>
  );
};

export default GroupInfoPage;
