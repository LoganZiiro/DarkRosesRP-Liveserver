import { FC, useEffect, useState } from "react";
import { FaCheckCircle, FaHeart, FaRegHeart, FaTrashAlt } from "react-icons/fa";
import { format, differenceInDays } from "date-fns";
import { v4 } from "uuid";
import AppTemplate, { AppHeader, Modal } from "../../components/AppTemplate";
import Avatar from "../../components/Avatar";
import { post } from "../../lib/post";
import { useTwitter } from "./index";

interface IUserProfile {
  username: string;
  onBack: () => void;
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

const UserProfile: FC<IUserProfile> = ({ username, onBack }) => {
  const { account } = useTwitter();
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
      <AppTemplate>
        <AppHeader className="flex items-center gap-3">
          <button onClick={onBack} className="text-blue-500">← Zurück</button>
          <p>Profil wird geladen...</p>
        </AppHeader>
      </AppTemplate>
    );
  }

  if (!profile) {
    return (
      <AppTemplate>
        <AppHeader className="flex items-center gap-3">
          <button onClick={onBack} className="text-blue-500">← Zurück</button>
          <p>Profil nicht gefunden</p>
        </AppHeader>
      </AppTemplate>
    );
  }

  return (
    <AppTemplate>
      <AppHeader className="flex items-center gap-3">
        <button onClick={onBack} className="text-blue-500">← Zurück</button>
        <p>@{profile.username}</p>
      </AppHeader>

      <div className="px-5 py-4">
        {/* Profile Header */}
        <div className="flex gap-4 mb-6">
          <Avatar
            className="w-20 h-20 !text-lg"
            name={profile.username}
            avatar={profile.avatar}
          />
          <div className="flex-1">
            <div className="flex items-center gap-2 mb-2">
              <h2 className="text-xl font-bold">@{profile.username}</h2>
              {profile.verified && (
                <FaCheckCircle className="text-blue-500" />
              )}
            </div>
            <p className="text-gray-600 dark:text-gray-400 mb-4">
              Mitglied seit {format(new Date(profile.created_at), "MMMM yyyy")}
            </p>
            
            {/* Stats */}
            <div className="flex gap-6 mb-4">
              <div>
                <span className="font-bold">{profile.following}</span>
                <span className="text-gray-600 dark:text-gray-400 ml-1">Folgt</span>
              </div>
              <div>
                <span className="font-bold">{profile.followers}</span>
                <span className="text-gray-600 dark:text-gray-400 ml-1">Follower</span>
              </div>
              <div>
                <span className="font-bold">{profile.tweets}</span>
                <span className="text-gray-600 dark:text-gray-400 ml-1">Tweets</span>
              </div>
            </div>

            {/* Action Buttons */}
            {account && account.username !== profile.username && (
              <div className="flex gap-2">
                <button
                  onClick={handleFollow}
                  disabled={followLoading}
                  className={`px-4 py-2 rounded-full font-medium ${
                    profile.isFollowing
                      ? "bg-gray-200 dark:bg-gray-700 text-gray-800 dark:text-gray-200"
                      : "bg-blue-500 text-white"
                  }`}
                >
                  {followLoading ? "..." : profile.isFollowing ? "Entfolgen" : "Folgen"}
                </button>
                <button
                  onClick={handleBlock}
                  className="px-4 py-2 rounded-full font-medium bg-red-500 text-white"
                >
                  Blockieren
                </button>
              </div>
            )}
          </div>
        </div>

        {/* Tweets */}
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
    <div className="border-b border-gray-200 dark:border-gray-700 pb-4">
      <div className="flex gap-3">
        <Avatar
          className="w-10 h-10 !text-sm"
          name={tweet.user.name}
          avatar={tweet.user.avatar}
        />
        <div className="flex-1">
          <div className="flex items-center mb-1 justify-between w-full">
            <div className="flex gap-1 items-center">
              <p className="font-medium">@{tweet.user.name}</p>
              {tweet.user.verified && (
                <FaCheckCircle className="text-blue-500 text-sm" />
              )}
            </div>
            <p className="text-xs text-gray-500">
              {format(
                new Date(tweet.date * 1000),
                differenceInDays(new Date(), new Date(tweet.date * 1000)) < 1
                  ? "HH:mm"
                  : "dd/LL/yyyy"
              )}
            </p>
          </div>
          
          <p className="mb-2">{tweet.msg}</p>
          
          {tweet.images.length > 0 && (
            <div className={`grid ${
              tweet.images.length < 2 ? "grid-cols-1" : "grid-cols-2"
            } gap-1 mb-2`}>
              {tweet.images.map((img: string) => (
                <div
                  key={v4()}
                  className={`w-full ${
                    tweet.images.length < 2 ? "h-[120px]" : "h-[50px]"
                  } rounded-md bg-cover bg-center`}
                  style={{ backgroundImage: `url(${img})` }}
                />
              ))}
            </div>
          )}
          
          <div className="flex gap-4">
            <button
              onClick={() => onLike(tweet.id)}
              className="flex items-center gap-1 text-gray-500 hover:text-red-500"
            >
              {liked ? <FaHeart className="text-red-500" /> : <FaRegHeart />}
              <span>{tweet.likes}</span>
            </button>
            
            {currentUser && currentUser.username === tweet.user.name && (
              <button
                onClick={() => onDelete(tweet.id)}
                className="text-gray-500 hover:text-red-500"
              >
                <FaTrashAlt />
              </button>
            )}
          </div>
        </div>
      </div>
    </div>
  );
};

export default UserProfile;
