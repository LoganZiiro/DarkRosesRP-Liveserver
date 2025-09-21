import { FC, useEffect, useState } from "react";
import { FaArrowLeft, FaCheckCircle, FaPlus, FaSignOutAlt, FaUser } from "react-icons/fa";
import AppTemplate, { AppHeader, Modal } from "../../components/AppTemplate";
import Avatar from "../../components/Avatar";
import { IPageElement } from "../../components/Pages";
import { post } from "../../lib/post";
import { useTwitter } from "./index";

interface IAccountSettings extends IPageElement {}

interface IAccount {
  id: number;
  username: string;
  avatar: string;
  verified: boolean;
  is_active: boolean;
}

const AccountSettings: FC<IAccountSettings> = ({ setPage }) => {
  const { account, setAccount, logout } = useTwitter();
  const [accounts, setAccounts] = useState<IAccount[]>([]);
  const [loading, setLoading] = useState(true);
  const [showCreateModal, setShowCreateModal] = useState(false);
  const [showLoginModal, setShowLoginModal] = useState(false);

  useEffect(() => {
    loadAccounts();
  }, []);

  const loadAccounts = async () => {
    try {
      const accountsData = await post("getUserAccounts") as IAccount[];
      setAccounts(accountsData);
    } catch (error) {
      console.error("Error loading accounts:", error);
    } finally {
      setLoading(false);
    }
  };

  const switchAccount = async (accountId: number) => {
    try {
      const newAccount = await post("switchAccount", { accountId });
      if (newAccount) {
        setAccount(newAccount);
        // Update accounts list to reflect active account
        setAccounts(prev => 
          prev.map(acc => ({
            ...acc,
            is_active: acc.id === accountId
          }))
        );
      }
    } catch (error) {
      console.error("Error switching account:", error);
    }
  };

  const handleLogout = async () => {
    await logout();
    setPage("profile");
  };

  const handleCreateAccount = async (username: string, password: string, avatar: string) => {
    try {
      const newAccount = await post("create", { username, password, avatar });
      if (newAccount) {
        setAccount(newAccount);
        await loadAccounts(); // Refresh accounts list
        setShowCreateModal(false);
      }
    } catch (error) {
      console.error("Error creating account:", error);
    }
  };

  const handleLoginAccount = async (username: string, password: string) => {
    try {
      const result = await post("login", { username, password }) as { status: any };
      if (result.status) {
        setAccount(result.status);
        await loadAccounts(); // Refresh accounts list
        setShowLoginModal(false);
      } else {
        alert("Falsche Anmeldedaten!");
      }
    } catch (error) {
      console.error("Error logging in:", error);
      alert("Fehler beim Anmelden!");
    }
  };

  if (loading) {
    return (
      <AppTemplate>
        <AppHeader className="flex items-center gap-3">
          <button onClick={() => setPage("profile")} className="text-blue-500">← Zurück</button>
          <p>Accounts werden geladen...</p>
        </AppHeader>
      </AppTemplate>
    );
  }

  return (
    <AppTemplate className="px-5 pt-10">
      <AppHeader className="flex gap-2 mb-3">
        <button onClick={() => setPage("profile")} className="back-btn">
          <FaArrowLeft />
        </button>
      </AppHeader>
      
      <div className="flex flex-col gap-2 items-center w-full mb-6">
        <p className="text-2xl font-normal">Account-Einstellungen</p>
      </div>

      <div className="px-5 py-4">
        <div className="mb-6">
          <h2 className="text-lg font-bold mb-4">Meine Accounts</h2>
          
          {accounts.map((acc) => (
            <div
              key={acc.id}
              className={`flex items-center justify-between p-3 mb-2 rounded-lg border ${
                acc.is_active
                  ? "border-blue-500 bg-blue-50 dark:bg-blue-900"
                  : "border-gray-200 dark:border-gray-700"
              }`}
            >
              <div className="flex items-center gap-3">
                <Avatar
                  className="w-12 h-12 !text-sm"
                  name={acc.username}
                  avatar={acc.avatar}
                />
                <div>
                  <div className="flex items-center gap-2">
                    <p className="font-medium">@{acc.username}</p>
                    {acc.verified && (
                      <FaCheckCircle className="text-blue-500 text-sm" />
                    )}
                  </div>
                  <p className="text-sm text-gray-600 dark:text-gray-400">
                    {acc.is_active ? "Aktiver Account" : "Inaktiver Account"}
                  </p>
                </div>
              </div>
              
              {!acc.is_active && (
                <button
                  onClick={() => switchAccount(acc.id)}
                  className="px-4 py-2 bg-blue-500 text-white rounded-full text-sm font-medium"
                >
                  Aktivieren
                </button>
              )}
              
              {acc.is_active && (
                <div className="flex items-center gap-2">
                  <span className="text-green-600 dark:text-green-400 text-sm font-medium">
                    Aktiv
                  </span>
                </div>
              )}
            </div>
          ))}
          
          {accounts.length < 4 && (
            <div className="grid grid-cols-2 gap-2">
              <button
                onClick={() => setShowCreateModal(true)}
                className="p-4 border-2 border-dashed border-gray-300 dark:border-gray-600 rounded-lg text-gray-600 dark:text-gray-400 hover:border-blue-500 hover:text-blue-500 transition-colors"
              >
                <div className="flex flex-col items-center gap-2">
                  <FaPlus className="text-xl" />
                  <span className="text-sm">Neuen Account erstellen</span>
                </div>
              </button>
              
              <button
                onClick={() => setShowLoginModal(true)}
                className="p-4 border-2 border-dashed border-gray-300 dark:border-gray-600 rounded-lg text-gray-600 dark:text-gray-400 hover:border-green-500 hover:text-green-500 transition-colors"
              >
                <div className="flex flex-col items-center gap-2">
                  <FaUser className="text-xl" />
                  <span className="text-sm">Bestehenden Account einloggen</span>
                </div>
              </button>
            </div>
          )}
        </div>

        <div className="border-t border-gray-200 dark:border-gray-700 pt-4">
          <button
            onClick={handleLogout}
            className="w-full flex items-center justify-center gap-2 py-3 px-4 bg-red-500 text-white rounded-lg font-medium hover:bg-red-600 transition-colors"
          >
            <FaSignOutAlt />
            Alle Accounts abmelden
          </button>
        </div>
      </div>

      {showCreateModal && (
        <CreateAccountModal
          onClose={() => setShowCreateModal(false)}
          onCreate={handleCreateAccount}
        />
      )}
      
      {showLoginModal && (
        <LoginAccountModal
          onClose={() => setShowLoginModal(false)}
          onLogin={handleLoginAccount}
        />
      )}
    </AppTemplate>
  );
};

interface ICreateAccountModal {
  onClose: () => void;
  onCreate: (username: string, password: string, avatar: string) => void;
}

const CreateAccountModal: FC<ICreateAccountModal> = ({ onClose, onCreate }) => {
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [avatar, setAvatar] = useState("");
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e: any) => {
    e.preventDefault();
    if (!username.trim() || !password.trim()) return;
    
    setLoading(true);
    try {
      await onCreate(username, password, avatar);
    } catch (error) {
      console.error("Error creating account:", error);
    } finally {
      setLoading(false);
    }
  };

  return (
    <Modal isOpen={true} close={onClose}>
      <div className="w-full max-w-md">
        <h3 className="text-lg font-bold mb-4">Neuen Account erstellen</h3>
        
        <form onSubmit={handleSubmit}>
          <div className="mb-4">
            <label className="block text-sm font-medium mb-2">
              Benutzername
            </label>
            <input
              type="text"
              value={username}
              onChange={(e) => setUsername(e.target.value)}
              className="input w-full"
              placeholder="@username"
              required
              maxLength={50}
            />
          </div>
          
          <div className="mb-4">
            <label className="block text-sm font-medium mb-2">
              Passwort
            </label>
            <input
              type="password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              className="input w-full"
              placeholder="Passwort"
              required
              minLength={4}
            />
          </div>
          
          <div className="mb-6">
            <label className="block text-sm font-medium mb-2">
              Avatar URL (optional)
            </label>
            <input
              type="url"
              value={avatar}
              onChange={(e) => setAvatar(e.target.value)}
              className="input w-full"
              placeholder="https://example.com/avatar.jpg"
            />
          </div>
          
          <div className="flex gap-3">
            <button
              type="button"
              onClick={onClose}
              className="btn flex-1"
              disabled={loading}
            >
              Abbrechen
            </button>
            <button
              type="submit"
              className="btn-2 bg-blue-500 flex-1"
              disabled={loading || !username.trim() || !password.trim()}
            >
              {loading ? "Erstelle..." : "Erstellen"}
            </button>
          </div>
        </form>
      </div>
    </Modal>
  );
};

// Login Account Modal
interface ILoginAccountModal {
  onClose: () => void;
  onLogin: (username: string, password: string) => void;
}

const LoginAccountModal: FC<ILoginAccountModal> = ({ onClose, onLogin }) => {
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e: any) => {
    e.preventDefault();
    if (!username.trim() || !password.trim()) return;
    
    setLoading(true);
    try {
      await onLogin(username, password);
    } catch (error) {
      console.error("Error logging in:", error);
    } finally {
      setLoading(false);
    }
  };

  return (
    <Modal isOpen={true} close={onClose}>
      <div className="w-full max-w-md">
        <h3 className="text-lg font-bold mb-4">In bestehenden Account einloggen</h3>
        
        <form onSubmit={handleSubmit}>
          <div className="mb-4">
            <label className="block text-sm font-medium mb-2">
              Benutzername
            </label>
            <input
              type="text"
              value={username}
              onChange={(e) => setUsername(e.target.value)}
              className="input w-full"
              placeholder="@username"
              required
              maxLength={50}
            />
          </div>
          
          <div className="mb-6">
            <label className="block text-sm font-medium mb-2">
              Passwort
            </label>
            <input
              type="password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              className="input w-full"
              placeholder="Passwort"
              required
              minLength={4}
            />
          </div>
          
          <div className="flex gap-3">
            <button
              type="button"
              onClick={onClose}
              className="btn flex-1"
              disabled={loading}
            >
              Abbrechen
            </button>
            <button
              type="submit"
              className="btn-2 bg-green-500 flex-1"
              disabled={loading || !username.trim() || !password.trim()}
            >
              {loading ? "Logge ein..." : "Einloggen"}
            </button>
          </div>
        </form>
      </div>
    </Modal>
  );
};

export default AccountSettings;
