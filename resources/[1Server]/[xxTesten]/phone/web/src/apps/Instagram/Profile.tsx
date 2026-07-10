import { FC, useEffect, useState } from "react";
import {
  FaArrowLeft,
  FaBan,
  FaCheckCircle,
  FaClone,
  FaCog,
  FaEllipsisH,
  FaLock,
} from "react-icons/fa";
import AppTemplate, { Modal } from "../../components/AppTemplate";
import Avatar from "../../components/Avatar";
import { post } from "../../lib/post";
import { useInstagram } from "./index";
import { IGPost, IGProfile } from "./lib";

// Eigenstaendige Seite fuer fremde Profile (mit Zurueck-Button)
interface IProfilePage {
  username: string;
  back?: any;
}

export const ProfilePage: FC<IProfilePage> = ({ username, back }) => {
  const { setPage } = useInstagram();

  return (
    <AppTemplate className="flex flex-col pt-10">
      <header className="flex items-center gap-3 px-4 pb-2 border-b border-black dark:border-white !border-opacity-10">
        <button
          onClick={() => setPage(back || { page: "main" })}
          className="back-btn"
        >
          <FaArrowLeft />
        </button>
        <p className="text-lg">{username}</p>
      </header>
      <div className="relative flex-1 overflow-hidden">
        <ProfileView username={username} />
      </div>
    </AppTemplate>
  );
};

// Profil-Inhalt (wird als Tab fuer das eigene Profil und in ProfilePage genutzt)
interface IProfileView {
  username?: string;
  isTab?: boolean;
}

export const ProfileView: FC<IProfileView> = ({ username, isTab }) => {
  const { account, setPage } = useInstagram();
  const [profile, setProfile] = useState<IGProfile | null>(null);
  const [posts, setPosts] = useState<IGPost[]>([]);
  const [loading, setLoading] = useState(true);
  const [menuOpen, setMenuOpen] = useState(false);

  const load = () => {
    if (!username) return;

    post("instagram:getProfile", { username }).then((data: any) => {
      setProfile(data || null);
      setLoading(false);
    });
    post("instagram:getUserPosts", { username }).then((data: any) => {
      setPosts(Array.isArray(data) ? data : []);
    });
  };

  useEffect(() => {
    load();

    const listener = (e: any) => {
      if (e.data.type === "instagramRefresh") {
        load();
      }
    };

    window.addEventListener("message", listener);
    return () => {
      window.removeEventListener("message", listener);
    };
  }, [username]);

  const toggleFollow = async () => {
    if (!profile) return;
    const result: any = await post("instagram:follow", { username });
    if (result) {
      setProfile({
        ...profile,
        isFollowing: result.isFollowing,
        followers: profile.followers + (result.isFollowing ? 1 : -1),
      });
    }
  };

  const toggleBlock = async () => {
    setMenuOpen(false);
    const result: any = await post("instagram:block", { username });
    if (result) {
      load();
    }
  };

  if (loading) {
    return (
      <div className="text-center mt-16 opacity-60 font-normal">
        Profil wird geladen...
      </div>
    );
  }

  if (!profile || profile.blockedMe) {
    return (
      <div className="flex flex-col items-center mt-16 gap-3 opacity-60 px-8 text-center">
        <FaLock className="text-3xl" />
        <p className="font-normal">
          Dieses Profil ist nicht verfügbar.
        </p>
      </div>
    );
  }

  return (
    <div className="w-full h-full overflow-y-auto scrollbar-hide">
      {/* Kopf: Avatar + Statistiken */}
      <div className="flex items-center gap-4 px-4 pt-3">
        <Avatar
          className="!w-[4.5rem] !h-[4.5rem] !text-xl flex-none"
          name={profile.username}
          avatar={profile.avatar}
        />
        <div className="flex-1 flex justify-around text-center">
          <Stat value={profile.posts} label="Beiträge" />
          <Stat value={profile.followers} label="Follower" />
          <Stat value={profile.following} label="Gefolgt" />
        </div>
        {isTab && (
          <button
            onClick={() => setPage({ page: "settings" })}
            className="text-xl opacity-70 hover:opacity-100 self-start"
          >
            <FaCog />
          </button>
        )}
      </div>

      {/* Name + Bio */}
      <div className="px-4 pt-2">
        <p className="text-sm flex items-center gap-1">
          {profile.display_name || profile.username}
          {profile.verified && (
            <FaCheckCircle className="text-[#0095F6] text-xs" />
          )}
        </p>
        <p className="text-xs opacity-50 font-normal">@{profile.username}</p>
        {profile.bio && (
          <p className="text-sm font-normal mt-1 break-words whitespace-pre-wrap">
            {profile.bio}
          </p>
        )}
      </div>

      {/* Aktionen */}
      <div className="flex gap-2 px-4 pt-3">
        {profile.isOwn ? (
          <button
            onClick={() => setPage({ page: "settings" })}
            className="btn !py-1.5 text-sm"
          >
            Profil bearbeiten
          </button>
        ) : profile.isBlocked ? (
          <button
            onClick={toggleBlock}
            className="btn-2 bg-red-500 text-white !py-1.5 text-sm"
          >
            Blockierung aufheben
          </button>
        ) : (
          <>
            <button
              onClick={toggleFollow}
              className={`!py-1.5 text-sm ${
                profile.isFollowing
                  ? "btn"
                  : "btn-2 bg-[#0095F6] text-white"
              }`}
            >
              {profile.isFollowing ? "Gefolgt" : "Folgen"}
            </button>
            <button
              onClick={() => setMenuOpen(true)}
              className="btn !w-12 flex items-center justify-center"
            >
              <FaEllipsisH />
            </button>
          </>
        )}
      </div>

      {/* Beitrags-Raster */}
      <div className="mt-3 border-t border-black dark:border-white !border-opacity-10">
        {profile.isBlocked ? (
          <div className="text-center mt-10 opacity-60 font-normal px-6 text-sm">
            Du hast diesen Nutzer blockiert.
          </div>
        ) : posts.length > 0 ? (
          <div className="grid grid-cols-3 gap-[2px] pb-16">
            {posts.map((p) => (
              <div
                key={p.id}
                onClick={() =>
                  setPage({
                    page: "postDetail",
                    post: p,
                    back: profile.isOwn && isTab
                      ? { page: "main", tab: "profile" }
                      : { page: "profile", username: profile.username },
                  })
                }
                className="w-full aspect-square bg-cover bg-center cursor-pointer relative"
                style={{ backgroundImage: `url(${p.images[0]})` }}
              >
                {p.images.length > 1 && (
                  <FaClone className="absolute top-1 right-1 text-white text-xs drop-shadow" />
                )}
              </div>
            ))}
          </div>
        ) : (
          <div className="text-center mt-10 opacity-60 font-normal text-sm pb-16">
            Noch keine Beiträge
          </div>
        )}
      </div>

      {/* Optionen fuer fremde Profile */}
      <Modal isOpen={menuOpen} close={() => setMenuOpen(false)}>
        <div className="grid gap-1">
          <button
            onClick={toggleBlock}
            className="btn flex items-center justify-center gap-2 !text-red-500"
          >
            <FaBan /> @{profile.username} blockieren
          </button>
        </div>
      </Modal>
    </div>
  );
};

const Stat: FC<{ value: number; label: string }> = ({ value, label }) => (
  <div>
    <p className="text-base leading-5">{value}</p>
    <p className="text-xs opacity-50 font-normal">{label}</p>
  </div>
);
