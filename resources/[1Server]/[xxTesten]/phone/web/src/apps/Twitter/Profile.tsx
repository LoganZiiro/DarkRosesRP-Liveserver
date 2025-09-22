import { Tooltip } from "@mui/material";
import { FC, MouseEvent, useEffect, useRef, useState } from "react";
import { FaArrowLeft, FaBell, FaCheckCircle } from "react-icons/fa";
import { useTwitter } from ".";
import AppTemplate, {
  AppHeader,
  Modal,
  Splitter,
} from "../../components/AppTemplate";
import Avatar from "../../components/Avatar";
import { IPageElement } from "../../components/Pages";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";
import { MenuSwitch } from "../Settings";

interface IProfileData {
  id: number;
  username: string;
  avatar: string;
  banner: string;
  bio: string;
  verified: boolean;
  created_at: string;
  followers: number;
  following: number;
  tweets: number;
  isFollowing: boolean;
}

const ProfilePage: FC<IPageElement> = ({ setPage }) => {
  const { account, logout, setAccount } = useTwitter();
  const [profileModal, setProfileModal] = useState(false);
  const [bannerModal, setBannerModal] = useState(false);
  const [bioModal, setBioModal] = useState(false);
  const [delModal, setDelModal] = useState(false);
  const [mentions, setMentions] = useState(false);
  const [profileData, setProfileData] = useState<IProfileData | null>(null);
  const [loading, setLoading] = useState(true);
  const profileInput = useRef<HTMLInputElement>(null);
  const bannerInput = useRef<HTMLInputElement>(null);
  const bioInput = useRef<HTMLTextAreaElement>(null);
  const { locales } = useCore();

  const loadProfileData = async () => {
    if (!account?.username) return;
    
    try {
      const data = await post("twitter:getUserProfile", { username: account.username }) as IProfileData;
      setProfileData(data);
    } catch (error) {
      console.error("Error loading profile data:", error);
    } finally {
      setLoading(false);
    }
  };


  const handleProfileImage = async () => {
    var url = profileInput?.current?.value;

    if (url) {
      try {
        await post("twitter:changeTwitterAvatar", url);
        setAccount({ ...account, avatar: url });
        setProfileModal(false);
        loadProfileData(); // Reload profile data
      } catch (error) {
        console.error("Error updating avatar:", error);
      }
    }
  };

  const handleBannerChange = async () => {
    var url = bannerInput?.current?.value;

    if (url) {
      try {
        console.log("Sending banner update:", url);
        const result = await post("twitter:changeTwitterBanner", url);
        console.log("Banner update result:", result);
        setAccount({ ...account, banner: url });
        setBannerModal(false);
        loadProfileData(); // Reload profile data
      } catch (error) {
        console.error("Error updating banner:", error);
      }
    }
  };

  const handleBioChange = async () => {
    var bio = bioInput?.current?.value;

    if (bio !== undefined) {
      try {
        console.log("Sending bio update:", bio);
        const result = await post("twitter:changeTwitterBio", bio);
        console.log("Bio update result:", result);
        setAccount({ ...account, bio: bio });
        setBioModal(false);
        loadProfileData(); // Reload profile data
      } catch (error) {
        console.error("Error updating bio:", error);
      }
    }
  };

  const deleteAcc = async () => {
    post("twitter:delete");
    setPage("landing");
    setTimeout(() => {
      setAccount(null);
    }, 500);
  };

  useEffect(() => {
    loadProfileData();
    post("getTwitterSettings").then((data: any) => {
      setMentions(data.toggle);
    });
  }, [account?.username]);

  const toggleMention = (e: MouseEvent) => {
    const checkbox = e.target as HTMLInputElement;
    setMentions(checkbox.checked);
    post("setSetting", { key: "twitterMentions", value: checkbox.checked });
  };

  if (loading) {
    return (
      <AppTemplate className="pt-10">
        <div className="flex justify-center items-center h-64">
          <p>Lade Profil...</p>
        </div>
      </AppTemplate>
    );
  }

  return (
    <AppTemplate className="px-5 pt-10">
      <AppHeader className="flex gap-2 mb-3">
        <button onClick={() => setPage("main")} className="back-btn">
          <FaArrowLeft />
        </button>
      </AppHeader>

      <div className="flex flex-col gap-2 items-center w-full">
        <Tooltip
          title={locales?.changeProfileImage}
          enterDelay={300}
          leaveDelay={0}
        >
          <div
            onClick={() => setProfileModal(true)}
            className="hover:brightness-75 cursor-pointer"
          >
            <Avatar name={account?.username} avatar={account?.avatar} />
          </div>
        </Tooltip>
        <div className="flex items-center gap-2">
          <p className="text-2xl font-normal">@{account?.username}</p>
          {account?.verified && (
            <FaCheckCircle className="text-blue-500 text-xl" />
          )}
        </div>
      </div>

      <Splitter className="mt-4" />

      <div className="grid gap-1">
        <button className="btn" onClick={() => setBannerModal(true)}>
          Banner ändern
        </button>
        <button className="btn" onClick={() => setBioModal(true)}>
          {profileData?.bio ? "Bio bearbeiten" : "Bio hinzufügen"}
        </button>
      </div>

      <Splitter className="mt-4" />

      <MenuSwitch
        icon={<FaBell />}
        color="bg-blue-500"
        label={locales?.onlyMentions}
        checked={mentions}
        onChange={toggleMention}
      />

      <Splitter />

      <div className="grid gap-1">
        <button className="btn" onClick={() => setPage("accountSettings")}>
          Account-Einstellungen
        </button>
        <button className="btn" onClick={() => setPage("main")}>
          Zurück zum Feed
        </button>
        <button className="btn" onClick={logout}>
          {locales?.logout}
        </button>
        <button className="btn text-red-500" onClick={() => setDelModal(true)}>
          {locales?.deleteAccount}
        </button>
      </div>


      <Modal isOpen={profileModal} close={() => setProfileModal(false)}>
        <label>{locales?.profileImage}</label>
        <input
          className="w-full mt-1 rounded-sm !bg-opacity-5 bg-black dark:bg-white p-1 text-zinc-900 dark:text-white px-2 dark:placeholder:text-white placeholder:!text-opacity-30 focus:ring-2 focus:bg-opacity-10 hover:bg-opacity-10 transition-all ring-blue-400 outline-none font-medium"
          placeholder=".(png|jpeg|gif)"
          ref={profileInput}
        />
        <div className="grid gap-1 mt-3">
          <button className="btn" onClick={handleProfileImage}>
            {locales?.set}
          </button>
        </div>
      </Modal>

      <Modal isOpen={bannerModal} close={() => setBannerModal(false)}>
        <label>Banner-URL</label>
        <input
          className="w-full mt-1 rounded-sm !bg-opacity-5 bg-black dark:bg-white p-1 text-zinc-900 dark:text-white px-2 dark:placeholder:text-white placeholder:!text-opacity-30 focus:ring-2 focus:bg-opacity-10 hover:bg-opacity-10 transition-all ring-blue-400 outline-none font-medium"
          placeholder="https://example.com/banner.jpg"
          ref={bannerInput}
        />
        <div className="grid gap-1 mt-3">
          <button className="btn" onClick={handleBannerChange}>
            Banner setzen
          </button>
        </div>
      </Modal>

      <Modal isOpen={bioModal} close={() => setBioModal(false)}>
        <label>Bio</label>
        <textarea
          className="w-full mt-1 rounded-sm !bg-opacity-5 bg-black dark:bg-white p-1 text-zinc-900 dark:text-white px-2 dark:placeholder:text-white placeholder:!text-opacity-30 focus:ring-2 focus:bg-opacity-10 hover:bg-opacity-10 transition-all ring-blue-400 outline-none font-medium resize-none"
          placeholder="Erzähle etwas über dich..."
          rows={3}
          maxLength={160}
          ref={bioInput}
          defaultValue={profileData?.bio || ""}
        />
        <div className="grid gap-1 mt-3">
          <button className="btn" onClick={handleBioChange}>
            Bio speichern
          </button>
        </div>
      </Modal>

      <Modal isOpen={delModal} close={() => setDelModal(false)}>
        <p className="text-md text-center">{locales?.deleteAccountConf}</p>
        <div className="flex gap-2 mt-3">
          <button onClick={() => setDelModal(false)} className="btn">
            {locales?.cancel}
          </button>
          <button className="btn text-red-500" onClick={deleteAcc}>
            {locales?.delete}
          </button>
        </div>
      </Modal>
    </AppTemplate>
  );
};


export default ProfilePage;
