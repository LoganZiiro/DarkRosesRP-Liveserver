import { FC, useEffect, useState } from "react";
import {
  FaArrowLeft,
  FaBan,
  FaCheckCircle,
  FaCog,
  FaEllipsisH,
  FaLock,
} from "react-icons/fa";
import AppTemplate, { Modal } from "../../components/AppTemplate";
import Avatar from "../../components/Avatar";
import { post } from "../../lib/post";
import PostCard from "./PostCard";
import { useThreadly } from "./index";
import { BANNER_GRADIENT, TPost, TProfile } from "./lib";

// Eigenstaendige Seite fuer fremde Profile (mit Zurueck-Button)
interface IProfilePage {
  username: string;
  back?: any;
}

export const ProfilePage: FC<IProfilePage> = ({ username, back }) => {
  const { setPage } = useThreadly();

  return (
    <AppTemplate className="flex flex-col pt-10">
      <header className="flex items-center gap-3 px-4 pb-2 border-b border-black dark:border-white !border-opacity-10">
        <button
          onClick={() => setPage(back || { page: "main" })}
          className="back-btn"
        >
          <FaArrowLeft />
        </button>
        <p className="text-lg">@{username}</p>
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
  const { setPage } = useThreadly();
  const [profile, setProfile] = useState<TProfile | null>(null);
  const [posts, setPosts] = useState<TPost[]>([]);
  const [loading, setLoading] = useState(true);
  const [menuOpen, setMenuOpen] = useState(false);

  const backTo = isTab
    ? { page: "main", tab: "profile" }
    : { page: "profile", username };

  const load = () => {
    if (!username) return;

    post("threadly:getProfile", { username })
      .then((data: any) => {
        setProfile(data || null);
        setLoading(false);
      })
      .catch(() => setLoading(false));
    post("threadly:getUserPosts", { username })
      .then((data: any) => {
        setPosts(Array.isArray(data) ? data : []);
      })
      .catch(() => {});
  };

  useEffect(() => {
    load();

    const listener = (e: any) => {
      if (e.data.type === "threadlyRefresh") {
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
    const result: any = await post("threadly:follow", { username }).catch(
      () => null
    );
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
    const result: any = await post("threadly:block", { username }).catch(
      () => null
    );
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
        <p className="font-normal">Dieses Profil ist nicht verfügbar.</p>
      </div>
    );
  }

  return (
    <div className="w-full h-full overflow-y-auto scrollbar-hide">
      {/* Banner */}
      <div
        className={`w-full h-24 bg-cover bg-center ${
          !profile.banner ? BANNER_GRADIENT : ""
        }`}
        style={
          profile.banner
            ? { backgroundImage: `url(${profile.banner})` }
            : undefined
        }
      />

      {/* Avatar + Aktionen */}
      <div className="flex justify-between items-end px-4 -mt-9">
        <div className="rounded-full p-1 bg-gray-200 dark:bg-zinc-900">
          <Avatar
            className="!w-[4.2rem] !h-[4.2rem] !text-xl"
            name={profile.username}
            avatar={profile.avatar}
          />
        </div>

        <div className="flex gap-2 pb-1">
          {profile.isOwn ? (
            <>
              {isTab && (
                <button
                  onClick={() => setPage({ page: "settings" })}
                  className="btn !w-fit !py-1.5 !px-3 text-sm flex items-center gap-2"
                >
                  <FaCog /> Bearbeiten
                </button>
              )}
            </>
          ) : profile.isBlocked ? (
            <button
              onClick={toggleBlock}
              className="btn-2 !w-fit bg-red-500 text-white !py-1.5 !px-3 text-sm"
            >
              Blockierung aufheben
            </button>
          ) : (
            <>
              <button
                onClick={toggleFollow}
                className={`!w-fit !py-1.5 !px-4 text-sm ${
                  profile.isFollowing
                    ? "btn"
                    : "btn-2 bg-violet-600 text-white"
                }`}
              >
                {profile.isFollowing ? "Gefolgt" : "Folgen"}
              </button>
              <button
                onClick={() => setMenuOpen(true)}
                className="btn !w-9 !h-9 !p-0 !rounded-full flex items-center justify-center"
              >
                <FaEllipsisH className="text-sm" />
              </button>
            </>
          )}
        </div>
      </div>

      {/* Name + Bio */}
      <div className="px-4 pt-2">
        <p className="text-base flex items-center gap-1">
          {profile.display_name || profile.username}
          {profile.verified && (
            <FaCheckCircle className="text-violet-500 text-sm" />
          )}
        </p>
        <p className="text-xs opacity-50 font-normal">@{profile.username}</p>
        {profile.bio && (
          <p className="text-sm font-normal mt-1.5 break-words whitespace-pre-wrap">
            {profile.bio}
          </p>
        )}

        {/* Statistiken */}
        <div className="flex gap-4 mt-2 text-xs font-normal opacity-70">
          <p>
            <span className="font-medium opacity-100">{profile.posts}</span>{" "}
            Posts
          </p>
          <p>
            <span className="font-medium opacity-100">{profile.followers}</span>{" "}
            Follower
          </p>
          <p>
            <span className="font-medium opacity-100">{profile.following}</span>{" "}
            Folge ich
          </p>
        </div>
      </div>

      {/* Posts */}
      <div className="mt-3 border-t border-black dark:border-white !border-opacity-10 pb-16">
        {profile.isBlocked ? (
          <div className="text-center mt-10 opacity-60 font-normal px-6 text-sm">
            Du hast diesen Nutzer blockiert.
          </div>
        ) : posts.length > 0 ? (
          posts.map((p) => (
            <PostCard key={p.feedId} post={p} origin={backTo} onChanged={load} />
          ))
        ) : (
          <div className="text-center mt-10 opacity-60 font-normal text-sm">
            Noch keine Posts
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
