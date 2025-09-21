import { Tooltip } from "@mui/material";
import { FC, MouseEvent, useEffect, useRef, useState } from "react";
import { FaArrowLeft, FaBell, FaCheckCircle, FaUsers, FaEdit, FaImage } from "react-icons/fa";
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
      const data = await post("getUserProfile", { username: account.username }) as IProfileData;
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
        await post("changeTwitterAvatar", url);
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
        await post("changeTwitterBanner", url);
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
        await post("changeTwitterBio", bio);
        setAccount({ ...account, bio: bio });
        setBioModal(false);
        loadProfileData(); // Reload profile data
      } catch (error) {
        console.error("Error updating bio:", error);
      }
    }
  };

  const deleteAcc = async () => {
    post("delete");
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
      <AppTemplate className="px-5 pt-10">
        <AppHeader className="flex gap-2 mb-3">
          <button onClick={() => setPage("main")} className="back-btn">
            <FaArrowLeft />
          </button>
        </AppHeader>
        <div className="flex justify-center items-center h-64">
          <p>Lade Profil...</p>
        </div>
      </AppTemplate>
    );
  }

  return (
    <AppTemplate className="pt-10">
      <AppHeader className="flex gap-2 mb-3 px-5">
        <button onClick={() => setPage("main")} className="back-btn">
          <FaArrowLeft />
        </button>
      </AppHeader>

      {/* Banner */}
      <div className="relative w-full h-48 bg-gray-800">
        {profileData?.banner ? (
          <img 
            src={profileData.banner} 
            alt="Banner" 
            className="w-full h-full object-cover"
          />
        ) : (
          <div className="w-full h-full bg-gradient-to-r from-blue-500 to-purple-600 flex items-center justify-center">
            <FaImage className="text-white text-4xl opacity-50" />
          </div>
        )}
        <button
          onClick={() => setBannerModal(true)}
          className="absolute top-2 right-2 bg-black bg-opacity-50 text-white p-2 rounded-full hover:bg-opacity-75 transition-all"
        >
          <FaEdit className="text-sm" />
        </button>
      </div>

      {/* Profile Info */}
      <div className="px-5 -mt-16 relative">
        <div className="flex justify-between items-end">
          <div className="flex flex-col items-center w-full">
            <Tooltip
              title={locales?.changeProfileImage}
              enterDelay={300}
              leaveDelay={0}
            >
              <div
                onClick={() => setProfileModal(true)}
                className="hover:brightness-75 cursor-pointer relative"
              >
                <Avatar 
                  name={account?.username} 
                  avatar={account?.avatar} 
                  className="w-24 h-24 !text-2xl border-4 border-black dark:border-white"
                />
                <div className="absolute bottom-0 right-0 bg-blue-500 text-white p-1 rounded-full">
                  <FaEdit className="text-xs" />
                </div>
              </div>
            </Tooltip>
            
            <div className="flex items-center gap-2 mt-2">
              <p className="text-2xl font-normal">@{account?.username}</p>
              {profileData?.verified && (
                <FaCheckCircle className="text-blue-500 text-xl" />
              )}
            </div>

            {profileData?.bio && (
              <p className="text-center text-gray-300 mt-2 max-w-md">
                {profileData.bio}
              </p>
            )}

            <button
              onClick={() => setBioModal(true)}
              className="mt-2 text-blue-500 hover:text-blue-400 transition-colors"
            >
              {profileData?.bio ? "Bio bearbeiten" : "Bio hinzufügen"}
            </button>
          </div>
        </div>

        {/* Stats */}
        <div className="flex justify-center gap-6 mt-4">
          <div className="text-center">
            <p className="text-xl font-bold">{profileData?.tweets || 0}</p>
            <p className="text-sm text-gray-400">Tweets</p>
          </div>
          <div className="text-center">
            <p className="text-xl font-bold">{profileData?.following || 0}</p>
            <p className="text-sm text-gray-400">Folgt</p>
          </div>
          <div className="text-center">
            <p className="text-xl font-bold">{profileData?.followers || 0}</p>
            <p className="text-sm text-gray-400">Follower</p>
          </div>
        </div>
      </div>

      <Splitter className="mt-6" />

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
