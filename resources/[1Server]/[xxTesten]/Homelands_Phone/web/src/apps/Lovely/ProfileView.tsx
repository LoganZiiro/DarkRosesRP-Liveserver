import { FC } from "react";
import { FaArrowLeft } from "react-icons/fa";
import AppTemplate from "../../components/AppTemplate";
import { StaticCard } from "./Swipe";
import { LProfile } from "./lib";
import { useLovely } from "./index";

interface IProfileView {
  profile: LProfile;
  back?: any;
}

// Vollansicht eines fremden Profils (aus Chat oder Likes-Tab)
const ProfileView: FC<IProfileView> = ({ profile, back }) => {
  const { setPage } = useLovely();

  return (
    <AppTemplate className="flex flex-col pt-10">
      <header className="flex items-center gap-2.5 px-3 pb-2">
        <button
          onClick={() => setPage(back || { page: "main" })}
          className="back-btn flex-none"
        >
          <FaArrowLeft />
        </button>
        <p className="text-lg truncate">
          {profile?.name}, {profile?.age}
        </p>
      </header>

      <div className="flex-1 px-3 pb-3">
        {profile && (
          <ViewCard profile={profile} />
        )}
      </div>
    </AppTemplate>
  );
};

// Karte mit dauerhaft eingeblendeten Details
const ViewCard: FC<{ profile: LProfile }> = ({ profile }) => (
  <div className="w-full h-full relative">
    <StaticCard profile={profile} interactive details={false} setDetails={undefined} />
    <DetailsOverlay profile={profile} />
  </div>
);

const DetailsOverlay: FC<{ profile: LProfile }> = ({ profile }) => {
  if (!profile.bio && !profile.interests?.length && !profile.job) return null;

  return (
    <div className="absolute inset-x-0 bottom-0 max-h-[45%] bg-white dark:bg-zinc-900 text-zinc-900 dark:text-white rounded-t-2xl p-4 overflow-y-auto scrollbar-hide shadow-lg">
      {profile.bio && (
        <>
          <p className="text-sm opacity-50 mb-1">Über mich</p>
          <p className="text-sm font-normal whitespace-pre-wrap mb-3">
            {profile.bio}
          </p>
        </>
      )}
      {profile.interests?.length > 0 && (
        <>
          <p className="text-sm opacity-50 mb-1.5">Interessen</p>
          <div className="flex flex-wrap gap-1">
            {profile.interests.map((interest) => (
              <span
                key={interest}
                className="px-2 py-0.5 rounded-full text-[0.65rem] bg-rose-500 bg-opacity-10 text-rose-500"
              >
                {interest}
              </span>
            ))}
          </div>
        </>
      )}
    </div>
  );
};

export default ProfileView;
