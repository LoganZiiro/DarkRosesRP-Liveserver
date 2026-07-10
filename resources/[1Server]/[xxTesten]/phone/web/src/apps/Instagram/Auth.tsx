import { FC, useState } from "react";
import { FaArrowLeft, FaInstagram } from "react-icons/fa";
import AppTemplate from "../../components/AppTemplate";
import { post } from "../../lib/post";
import { useInstagram } from "./index";
import { STORY_GRADIENT } from "./lib";

const Auth = () => {
  const [mode, setMode] = useState<"landing" | "login" | "register">("landing");

  return (
    <AppTemplate className="flex flex-col pt-16 px-6">
      {mode === "landing" && <Landing setMode={setMode} />}
      {mode === "login" && <Login setMode={setMode} />}
      {mode === "register" && <Register setMode={setMode} />}
    </AppTemplate>
  );
};

interface IAuthPage {
  setMode: (mode: "landing" | "login" | "register") => void;
}

const Landing: FC<IAuthPage> = ({ setMode }) => {
  return (
    <div className="flex flex-col items-center justify-between h-full pb-20 pt-6">
      <div className="flex flex-col items-center gap-6 mt-16">
        <div
          className={`w-24 h-24 rounded-3xl ${STORY_GRADIENT} flex items-center justify-center shadow-lg`}
        >
          <FaInstagram className="text-white text-6xl" />
        </div>
        <p className="font-['Pacifico'] text-4xl">Instagram</p>
        <p className="text-sm opacity-60 text-center font-normal px-4">
          Melde dich an, um Fotos und Stories von deinen Freunden zu sehen.
        </p>
      </div>

      <div className="w-full grid gap-2">
        <button
          onClick={() => setMode("login")}
          className="btn-2 bg-[#0095F6] text-white !p-3"
        >
          Anmelden
        </button>
        <button onClick={() => setMode("register")} className="btn !p-3">
          Neuen Account erstellen
        </button>
      </div>
    </div>
  );
};

const Login: FC<IAuthPage> = ({ setMode }) => {
  const { setAccount, setPage } = useInstagram();
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e: any) => {
    e.preventDefault();
    setLoading(true);
    setError("");

    const result: any = await post("instagram:login", {
      username: e.target.username.value,
      password: e.target.password.value,
    });

    setLoading(false);

    if (result?.account) {
      setAccount(result.account);
      setPage({ page: "main" });
    } else {
      setError(result?.error || "Anmeldung fehlgeschlagen");
    }
  };

  return (
    <div className="flex flex-col h-full">
      <button onClick={() => setMode("landing")} className="back-btn mb-6">
        <FaArrowLeft />
      </button>

      <p className="font-['Pacifico'] text-3xl text-center mb-8">Instagram</p>

      <form onSubmit={handleSubmit} className="grid gap-2">
        <input
          className="input !p-2"
          name="username"
          placeholder="Benutzername"
          required
          maxLength={50}
        />
        <input
          className="input !p-2"
          name="password"
          type="password"
          placeholder="Passwort"
          required
        />

        {error && (
          <p className="text-red-500 text-sm text-center font-normal">{error}</p>
        )}

        <button
          type="submit"
          disabled={loading}
          className="btn-2 bg-[#0095F6] text-white !p-3 mt-2 disabled:opacity-50"
        >
          {loading ? "Anmelden..." : "Anmelden"}
        </button>
      </form>

      <p
        onClick={() => setMode("register")}
        className="text-center text-sm mt-6 font-normal cursor-pointer"
      >
        Du hast noch keinen Account?{" "}
        <span className="text-[#0095F6] font-medium">Registrieren</span>
      </p>
    </div>
  );
};

const Register: FC<IAuthPage> = ({ setMode }) => {
  const { setAccount, setPage } = useInstagram();
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e: any) => {
    e.preventDefault();

    if (e.target.password.value !== e.target.password2.value) {
      setError("Passwörter stimmen nicht überein");
      return;
    }
    if (/\s/.test(e.target.username.value)) {
      setError("Keine Leerzeichen im Benutzernamen");
      return;
    }

    setLoading(true);
    setError("");

    const result: any = await post("instagram:create", {
      username: e.target.username.value,
      password: e.target.password.value,
      displayName: e.target.displayName.value,
      avatar: e.target.avatar.value,
    });

    setLoading(false);

    if (result?.account) {
      setAccount(result.account);
      setPage({ page: "main" });
    } else {
      setError(result?.error || "Registrierung fehlgeschlagen");
    }
  };

  return (
    <div className="flex flex-col h-full">
      <button onClick={() => setMode("landing")} className="back-btn mb-6">
        <FaArrowLeft />
      </button>

      <p className="font-['Pacifico'] text-3xl text-center mb-8">Instagram</p>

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
          name="displayName"
          placeholder="Name (optional)"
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
        <input
          className="input !p-2"
          name="password2"
          type="password"
          placeholder="Passwort wiederholen"
          required
          minLength={4}
        />
        <input
          className="input !p-2"
          name="avatar"
          type="url"
          placeholder="Profilbild URL (optional)"
        />

        {error && (
          <p className="text-red-500 text-sm text-center font-normal">{error}</p>
        )}

        <button
          type="submit"
          disabled={loading}
          className="btn-2 bg-[#0095F6] text-white !p-3 mt-2 disabled:opacity-50"
        >
          {loading ? "Erstellen..." : "Registrieren"}
        </button>
      </form>
    </div>
  );
};

export default Auth;
