import { FC, useEffect, useState } from "react";
import { FaCheckCircle, FaHeart, FaRegHeart, FaTrashAlt, FaArrowLeft, FaImage } from "react-icons/fa";
import { format, differenceInDays } from "date-fns";
import { v4 } from "uuid";
import AppTemplate, { AppHeader, Modal } from "../../components/AppTemplate";
import Avatar from "../../components/Avatar";
import { post } from "../../lib/post";
import { useTwitter } from "./index";

interface IUserProfile {
  username: string;
  onBack: () => void;
  setPage?: (page: any) => void;
}

interface IProfile {
  id: number;
  username: string;
  avatar: string;
  banner?: string;
  bio?: string;
  verified: boolean;
  created_at: string;
  followers: number;
  following: number;
  tweets: number;
  isFollowing: boolean;
}

interface ITweet {
  id: string;
  msg: string;
  user: any;
  date: number;
  likes: number;
  images: Array<string>;
  reply_count?: number;
}

const UserProfile: FC<IUserProfile> = ({ username, onBack, setPage }) => {
  const { account, setPage: contextSetPage } = useTwitter();
  const pageSetter = setPage || contextSetPage;
  const [profile, setProfile] = useState<IProfile | null>(null);
  const [tweets, setTweets] = useState<ITweet[]>([]);
  const [loading, setLoading] = useState(true);
  const [followLoading, setFollowLoading] = useState(false);
  const [tweetsLoading, setTweetsLoading] = useState(false);
  const [offset, setOffset] = useState(0);

  useEffect(() => {
    loadProfile();
    loadTweets();
  }, [username]);

  const loadProfile = async () => {
    try {
      const profileData = await post("getUserProfile", { username }) as IProfile;
      setProfile(profileData);
    } catch (error) {
      console.error("Error loading profile:", error);
    } finally {
      setLoading(false);
    }
  };

  const loadTweets = async (loadOffset = 0) => {
    try {
      setTweetsLoading(true);
      const tweetsData = await post("getUserTweets", { username, offset: loadOffset }) as ITweet[];
      
      if (loadOffset === 0) {
        setTweets(tweetsData);
        setOffset(20);
      } else {
        setTweets(prev => [...prev, ...tweetsData]);
        setOffset(prev => prev + 20);
      }
    } catch (error) {
      console.error("Error loading tweets:", error);
    } finally {
      setTweetsLoading(false);
    }
  };

  const handleFollow = async () => {
    if (!profile) return;
    
    setFollowLoading(true);
    try {
      const result = await post("followUser", { username: profile.username }) as boolean;
      setProfile(prev => prev ? { ...prev, isFollowing: result, followers: prev.followers + (result ? 1 : -1) } : null);
    } catch (error) {
      console.error("Error following/unfollowing:", error);
    } finally {
      setFollowLoading(false);
    }
  };

  const handleBlock = async () => {
    if (!profile) return;
    
    try {
      await post("blockUser", { username: profile.username });
      onBack(); // Go back after blocking
    } catch (error) {
      console.error("Error blocking user:", error);
    }
  };

  const likeTweet = (id: string) => {
    post("likeTweet", { id });
  };

  const delTweet = (id: string) => {
    post("delTweet", { id });
    setTweets(prev => prev.filter(tweet => tweet.id !== id));
  };

  if (loading) {
    return (
      <AppTemplate className="pt-10">
        <div className="flex items-center gap-3 px-5 mb-4">
          <button onClick={onBack} className="text-blue-500 p-2">
            <FaArrowLeft className="text-lg" />
          </button>
          <p>Profil wird geladen...</p>
        </div>
      </AppTemplate>
    );
  }

  if (!profile) {
    return (
      <AppTemplate className="pt-10">
        <div className="flex items-center gap-3 px-5 mb-4">
          <button onClick={onBack} className="text-blue-500 p-2">
            <FaArrowLeft className="text-lg" />
          </button>
          <p>Profil nicht gefunden</p>
        </div>
      </AppTemplate>
    );
  }

  return (
    <AppTemplate className="pt-10">
      {/* Header with Back Button */}
      <div className="flex items-center gap-3 px-5 mb-4">
        <button onClick={onBack} className="text-blue-500 p-2">
          <FaArrowLeft className="text-lg" />
        </button>
        <p className="font-bold">@{profile.username}</p>
      </div>

      {/* Banner */}
      <div className="relative w-full h-48 bg-gray-800">
        {profile.banner ? (
          <img 
            src={profile.banner} 
            alt="Banner" 
            className="w-full h-full object-cover"
          />
        ) : (
          <div className="w-full h-full bg-gradient-to-r from-blue-500 to-purple-600 flex items-center justify-center">
            <FaImage className="text-white text-4xl opacity-50" />
          </div>
        )}
      </div>

      {/* Profile Info */}
      <div className="px-5 -mt-16 relative">
        <div className="flex justify-between items-end">
          <div className="flex flex-col items-center w-full">
            <Avatar 
              name={profile.username} 
              avatar={profile.avatar} 
              className="w-24 h-24 !text-2xl border-4 border-black dark:border-white"
            />
            
            <div className="flex items-center gap-2 mt-2">
              <p className="text-2xl font-normal">@{profile.username}</p>
              {profile.verified && (
                <FaCheckCircle className="text-blue-500 text-xl" />
              )}
            </div>

            {profile.bio && (
              <p className="text-center text-gray-300 mt-2 max-w-md">
                {profile.bio}
              </p>
            )}

            <p className="text-center text-gray-400 mt-2 text-sm">
              Mitglied seit {format(new Date(profile.created_at), "MMMM yyyy")}
            </p>
          </div>
        </div>

        {/* Stats */}
        <div className="flex justify-center gap-6 mt-4">
          <div className="text-center">
            <p className="text-xl font-bold">{profile.tweets}</p>
            <p className="text-sm text-gray-400">Tweets</p>
          </div>
          <div className="text-center">
            <p className="text-xl font-bold">{profile.following}</p>
            <p className="text-sm text-gray-400">Folgt</p>
          </div>
          <div className="text-center">
            <p className="text-xl font-bold">{profile.followers}</p>
            <p className="text-sm text-gray-400">Follower</p>
          </div>
        </div>

        {/* Action Buttons */}
        {account && account.username !== profile.username ? (
          <div className="flex justify-center gap-3 mt-4">
            <button
              onClick={handleFollow}
              disabled={followLoading}
              className={`px-6 py-2 rounded-full font-medium ${
                profile.isFollowing
                  ? "bg-gray-200 dark:bg-gray-700 text-gray-800 dark:text-gray-200"
                  : "bg-blue-500 text-white"
              }`}
            >
              {followLoading ? "..." : profile.isFollowing ? "Entfolgen" : "Folgen"}
            </button>
            <button
              onClick={handleBlock}
              className="px-6 py-2 rounded-full font-medium bg-red-500 text-white"
            >
              Blockieren
            </button>
          </div>
        ) : (
          <div className="flex justify-center gap-3 mt-4">
            <button
              onClick={() => pageSetter("settings")}
              className="px-6 py-2 rounded-full font-medium bg-gray-200 dark:bg-gray-700 text-gray-800 dark:text-gray-200"
            >
              Einstellungen
            </button>
          </div>
        )}
      </div>

      {/* Tweets Section with Scrollbar */}
      <div className="mt-6 border-t border-gray-200 dark:border-gray-700">
        <div className="h-96 overflow-y-auto px-5 py-4">
          <div className="space-y-3">
            {tweets.map((tweet) => (
              <Tweet
                key={tweet.id}
                tweet={tweet}
                onLike={likeTweet}
                onDelete={delTweet}
                currentUser={account}
              />
            ))}
            
            {tweetsLoading && (
              <div className="text-center py-4">Tweets werden geladen...</div>
            )}
            
            {tweets.length > 0 && tweets.length % 20 === 0 && (
              <button
                onClick={() => loadTweets(offset)}
                disabled={tweetsLoading}
                className="w-full py-2 text-blue-500 hover:bg-blue-50 dark:hover:bg-blue-900 rounded"
              >
                Mehr laden
              </button>
            )}
            
            {tweets.length === 0 && (
              <div className="text-center py-8 text-gray-500">
                Noch keine Tweets
              </div>
            )}
          </div>
        </div>
      </div>
    </AppTemplate>
  );
};

interface ITweetProps {
  tweet: ITweet;
  onLike: (id: string) => void;
  onDelete: (id: string) => void;
  currentUser: any;
}

const Tweet: FC<ITweetProps> = ({ tweet, onLike, onDelete, currentUser }) => {
  const [liked, setLiked] = useState(false);

  return (
    <div className="w-full h-fit flex flex-col gap-2 p-2 bg-black dark:bg-white !bg-opacity-5 rounded-sm">
      <div className="flex gap-3">
        <Avatar
          className="flex-none w-10 h-10 !text-sm"
          name={tweet.user.name}
          avatar={tweet.user.avatar}
        />
        <div className="w-full">
          <div className="flex items-center mb-1 justify-between w-full">
            <div className="flex gap-1 items-center">
              <p className="cursor-pointer hover:text-blue-500 transition-colors">
                @{tweet.user.name}
              </p>
              {tweet.user.verified && (
                <FaCheckCircle className="text-blue-500 text-sm" />
              )}
            </div>
            <p className="text-xs opacity-60 font-normal mr-1 capitalize">
              {format(
                new Date(tweet.date * 1000),
                differenceInDays(new Date(), new Date(tweet.date * 1000)) < 1
                  ? "HH:mm"
                  : "dd/LL/yyyy"
              )}
            </p>
          </div>
          <div>
            <p className="break-all font-normal grid gap-1">{tweet.msg}</p>
            {tweet.images.length > 0 && (
              <div
                className={`grid ${
                  tweet.images.length < 2 ? "grid-cols-1" : "grid-cols-2"
                }  gap-1 mt-2`}
              >
                {tweet.images.map((img: string) => (
                  <div
                    key={v4()}
                    className={`w-full ${
                      tweet.images.length < 2 ? "h-[120px]" : "h-[50px]"
                    } relative rounded-md bg-cover bg-center`}
                    style={{ backgroundImage: `url(${img})` }}
                  />
                ))}
              </div>
            )}
          </div>
        </div>
      </div>

      <div className="w-full p-1 flex">
        <button
          onClick={() => onLike(tweet.id)}
          className="w-full flex justify-center items-center"
        >
          <p className="flex items-center gap-2">
            {tweet.likes} {liked ? <FaHeart /> : <FaRegHeart />}
          </p>
        </button>
        
        {currentUser && currentUser.username === tweet.user.name && (
          <button
            onClick={() => onDelete(tweet.id)}
            className="w-full flex justify-center items-center text-red-500"
          >
            <FaTrashAlt />
          </button>
        )}
      </div>
    </div>
  );
};

export default UserProfile;
