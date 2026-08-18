import { FC, useEffect, useState } from "react";
import {
  FaArrowLeft,
  FaBan,
  FaBell,
  FaCheck,
  FaCheckCircle,
  FaPlus,
  FaSignOutAlt,
  FaTimes,
  FaUserPlus,
} from "react-icons/fa";
import AppTemplate, { Modal, Splitter } from "../../components/AppTemplate";
import Avatar from "../../components/Avatar";
import { post } from "../../lib/post";
import { useThreadly } from "./index";
import { BANNER_GRADIENT, TUser } from "./lib";

interface ILinkedAccount extends TUser {
  is_active: boolean;
}

const SettingsPage = () => {
  const { account, setAccount, setPage, logout } = useThreadly();
  const [accounts, setAccounts] = useState<ILinkedAccount[]>([]);
  const [blocked, setBlocked] = useState<TUser[]>([]);
  const [addOpen, setAddOpen] = useState(false);
  const [saving, setSaving] = useState(false);
  const [saved, setSaved] = useState(false);
  const [notifyPosts, setNotifyPosts] = useState(
    account?.notify_new_posts !== false
  );

  // Profil-Formular
  const [displayName, setDisplayName] = useState(account?.display_name || "");
  const [bio, setBio] = useState(account?.bio || "");
  const [avatar, setAvatar] = useState(account?.avatar || "");
  const [banner, setBanner] = useState(account?.banner || "");

  const loadAccounts = () => {
    post("threadly:getUserAccounts")
      .then((data: any) => {
        setAccounts(Array.isArray(data) ? data : []);
      })
      .catch(() => {});
  };

  const loadBlocked = () => {
    post("threadly:getBlockedUsers")
      .then((data: any) => {
        setBlocked(Array.isArray(data) ? data : []);
      })
      .catch(() => {});
  };

  useEffect(() => {
    loadAccounts();
    loadBlocked();
  }, [account?.id]);

  const saveProfile = async (e: any) => {
    e.preventDefault();
    setSaving(true);

    const updated: any = await post("threadly:updateProfile", {
      display_name: displayName,
      bio,
      avatar,
      banner,
    }).catch(() => null);

    if (updated) {
      setAccount(updated);
      setSaved(true);
      setTimeout(() => setSaved(false), 2000);
    }
    setSaving(false);
  };

  const toggleNotifyPosts = async () => {
    const next = !notifyPosts;
    setNotifyPosts(next);

    const updated: any = await post("threadly:updateProfile", {
      ...account,
      notify_new_posts: next,
    }).catch(() => null);

    if (updated) setAccount(updated);
  };

  const switchAccount = async (accountId: number) => {
    const newAccount: any = await post("threadly:switchAccount", {
      accountId,
    }).catch(() => null);
    if (newAccount) {
      setAccount(newAccount);
      setDisplayName(newAccount.display_name || "");
      setBio(newAccount.bio || "");
      setAvatar(newAccount.avatar || "");
      setBanner(newAccount.banner || "");
      setNotifyPosts(newAccount.notify_new_posts !== false);
      loadAccounts();
      loadBlocked();
    }
  };

  const removeLinked = async (accountId: number) => {
    const result: any = await post("threadly:removeLinkedAccount", {
      accountId,
    }).catch(() => null);
    if (result === "logout") {
      setAccount(null);
      setPage({ page: "auth" });
    } else {
      loadAccounts();
    }
  };

  const unblock = async (username: string) => {
    await post("threadly:block", { username });
    loadBlocked();
  };

  return (
    <AppTemplate className="flex flex-col pt-10">
      <header className="flex items-center gap-3 px-4 pb-2 border-b border-black dark:border-white !border-opacity-10">
        <button
          onClick={() => setPage({ page: "main", tab: "profile" })}
          className="back-btn"
        >
          <FaArrowLeft />
        </button>
        <p className="text-lg">Einstellungen</p>
      </header>

      <div className="flex-1 overflow-y-auto scrollbar-hide pb-16">
        {/* Profil bearbeiten mit Live-Vorschau */}
        <div
          className={`w-full h-20 bg-cover bg-center ${
            !banner ? BANNER_GRADIENT : ""
          }`}
          style={banner ? { backgroundImage: `url(${banner})` } : undefined}
        />
        <div className="px-4 -mt-8">
          <div className="rounded-full p-1 bg-gray-200 dark:bg-zinc-900 w-fit">
            <Avatar
              className="!w-14 !h-14 !text-base"
              name={account?.username}
              avatar={avatar}
            />
          </div>
        </div>

        <div className="px-4 pt-2">
          <SectionTitle>Profil bearbeiten</SectionTitle>
          <form onSubmit={saveProfile} className="grid gap-2">
            <input
              className="input !p-2"
              placeholder="Name"
              value={displayName}
              onChange={(e) => setDisplayName(e.target.value)}
              maxLength={50}
            />
            <input
              className="input !p-2"
              placeholder="Profilbild URL"
              type="url"
              value={avatar}
              onChange={(e) => setAvatar(e.target.value)}
            />
            <input
              className="input !p-2"
              placeholder="Banner URL"
              type="url"
              value={banner}
              onChange={(e) => setBanner(e.target.value)}
            />
            <textarea
              className="input !resize-none"
              placeholder="Bio"
              rows={3}
              value={bio}
              onChange={(e) => setBio(e.target.value)}
              maxLength={150}
            />
            <button
              type="submit"
              disabled={saving}
              className="btn-2 bg-violet-600 text-white !py-2 text-sm disabled:opacity-50"
            >
              {saved ? "Gespeichert ✓" : saving ? "Speichern..." : "Speichern"}
            </button>
          </form>

          <Splitter className="!my-4" />

          {/* Multi-Account */}
          <SectionTitle>Accounts</SectionTitle>
          <p className="text-xs opacity-50 font-normal mb-2">
            Wechsle ohne Abmelden zwischen deinen Accounts.
          </p>
          <div className="grid gap-2">
            {accounts.map((acc) => (
              <div
                key={acc.id}
                className={`flex items-center gap-3 p-2 rounded-lg border transition-colors ${
                  acc.is_active
                    ? "border-violet-500 bg-violet-500 !bg-opacity-5"
                    : "border-black dark:border-white !border-opacity-10 cursor-pointer hover:bg-black dark:hover:bg-white hover:!bg-opacity-5"
                }`}
                onClick={() => !acc.is_active && switchAccount(acc.id!)}
              >
                <Avatar
                  className="!w-10 !h-10 !text-sm flex-none"
                  name={acc.username}
                  avatar={acc.avatar}
                />
                <div className="flex-1 min-w-0">
                  <p className="text-sm flex items-center gap-1 truncate">
                    {acc.display_name || acc.username}
                    {acc.verified && (
                      <FaCheckCircle className="text-violet-500 text-xs flex-none" />
                    )}
                  </p>
                  <p className="text-xs opacity-50 font-normal truncate">
                    @{acc.username} ·{" "}
                    {acc.is_active ? "Aktiv" : "Tippen zum Wechseln"}
                  </p>
                </div>
                {acc.is_active ? (
                  <FaCheck className="text-violet-500 flex-none" />
                ) : (
                  <button
                    onClick={(e) => {
                      e.stopPropagation();
                      removeLinked(acc.id!);
                    }}
                    className="flex-none opacity-40 hover:opacity-100 hover:text-red-500 p-1"
                  >
                    <FaTimes />
                  </button>
                )}
              </div>
            ))}

            {accounts.length < 5 && (
              <button
                onClick={() => setAddOpen(true)}
                className="flex items-center justify-center gap-2 p-2.5 rounded-lg border border-dashed border-black dark:border-white !border-opacity-20 text-sm opacity-60 hover:opacity-100 hover:!border-opacity-40 transition-all"
              >
                <FaPlus /> Account hinzufügen
              </button>
            )}
          </div>

          <Splitter className="!my-4" />

          {/* Benachrichtigungen */}
          <SectionTitle>Benachrichtigungen</SectionTitle>
          <div className="flex items-center justify-between px-1 py-1 mb-1">
            <div className="flex items-center gap-2 min-w-0">
              <FaBell className="opacity-50 flex-none" />
              <div className="min-w-0">
                <p className="text-sm">Neue Beiträge</p>
                <p className="text-xs opacity-50 font-normal">
                  Push-Benachrichtigung, wenn Accounts, denen du folgst, posten
                </p>
              </div>
            </div>
            <Toggle active={notifyPosts} onToggle={toggleNotifyPosts} />
          </div>

          <Splitter className="!my-4" />

          {/* Blockierliste */}
          <SectionTitle>Blockierte Konten</SectionTitle>
          {blocked.length > 0 ? (
            <div className="grid gap-2">
              {blocked.map((user) => (
                <div key={user.id} className="flex items-center gap-3 p-1">
                  <Avatar
                    className="!w-10 !h-10 !text-sm flex-none"
                    name={user.username}
                    avatar={user.avatar}
                  />
                  <div className="flex-1 min-w-0">
                    <p className="text-sm truncate">
                      {user.display_name || user.username}
                    </p>
                    <p className="text-xs opacity-50 font-normal truncate">
                      @{user.username}
                    </p>
                  </div>
                  <button
                    onClick={() => unblock(user.username)}
                    className="btn !w-fit !py-1 !px-3 text-xs flex-none"
                  >
                    Entblocken
                  </button>
                </div>
              ))}
            </div>
          ) : (
            <p className="text-sm opacity-50 font-normal flex items-center gap-2">
              <FaBan /> Keine blockierten Konten
            </p>
          )}

          <Splitter className="!my-4" />

          {/* Abmelden */}
          <button
            onClick={logout}
            className="btn-2 bg-red-500 text-white !py-2 text-sm w-full flex items-center justify-center gap-2"
          >
            <FaSignOutAlt /> Abmelden
          </button>
        </div>
      </div>

      <Modal isOpen={addOpen} close={() => setAddOpen(false)}>
        <AddAccountModal
          onDone={() => {
            setAddOpen(false);
            loadAccounts();
          }}
        />
      </Modal>
    </AppTemplate>
  );
};

const SectionTitle: FC = ({ children }) => (
  <p className="text-xs uppercase tracking-wide opacity-50 mb-2">{children}</p>
);

const Toggle: FC<{ active: boolean; onToggle: () => void }> = ({
  active,
  onToggle,
}) => (
  <div
    onClick={onToggle}
    className={`w-11 h-6 rounded-full cursor-pointer transition-colors flex items-center px-0.5 flex-none ${
      active ? "bg-violet-600" : "bg-black dark:bg-white !bg-opacity-20"
    }`}
  >
    <div
      className={`w-5 h-5 rounded-full bg-white shadow transition-transform ${
        active ? "translate-x-5" : ""
      }`}
    />
  </div>
);

interface IAddAccountModal {
  onDone: () => void;
}

const AddAccountModal: FC<IAddAccountModal> = ({ onDone }) => {
  const { setAccount } = useThreadly();
  const [tab, setTab] = useState<"login" | "create">("login");
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e: any) => {
    e.preventDefault();
    setLoading(true);
    setError("");

    let result: any;
    if (tab === "login") {
      result = await post("threadly:login", {
        username: e.target.username.value,
        password: e.target.password.value,
      }).catch(() => null);
    } else {
      result = await post("threadly:create", {
        username: e.target.username.value,
        password: e.target.password.value,
        displayName: e.target.username.value,
      }).catch(() => null);
    }

    setLoading(false);

    if (result?.account) {
      setAccount(result.account);
      onDone();
    } else {
      setError(result?.error || "Fehlgeschlagen");
    }
  };

  return (
    <div>
      <div className="flex mb-3 rounded-lg overflow-hidden bg-black dark:bg-white !bg-opacity-5 p-1">
        <button
          onClick={() => setTab("login")}
          className={`flex-1 py-1.5 rounded-md text-sm transition-all ${
            tab === "login" ? "bg-white dark:bg-zinc-700 shadow" : "opacity-50"
          }`}
        >
          Anmelden
        </button>
        <button
          onClick={() => setTab("create")}
          className={`flex-1 py-1.5 rounded-md text-sm transition-all ${
            tab === "create" ? "bg-white dark:bg-zinc-700 shadow" : "opacity-50"
          }`}
        >
          Neu erstellen
        </button>
      </div>

      <form onSubmit={handleSubmit} className="grid gap-2">
        <input
          className="input !p-2"
          name="username"
          placeholder="Benutzername"
          required
          minLength={3}
          maxLength={50}
        />
        <input
          className="input !p-2"
          name="password"
          type="password"
          placeholder="Passwort"
          required
          minLength={4}
        />

        {error && (
          <p className="text-red-500 text-sm text-center font-normal">
            {error}
          </p>
        )}

        <button
          type="submit"
          disabled={loading}
          className="btn-2 bg-violet-600 text-white !py-2 text-sm disabled:opacity-50 flex items-center justify-center gap-2"
        >
          <FaUserPlus />
          {loading
            ? "Bitte warten..."
            : tab === "login"
            ? "Account anmelden"
            : "Account erstellen"}
        </button>
      </form>
    </div>
  );
};

export default SettingsPage;
