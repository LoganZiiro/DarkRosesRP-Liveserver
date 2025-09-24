import { AnimatePresence, motion } from "framer-motion";
import { FC, useState, useEffect } from "react";
import { FaRocket } from "react-icons/fa";
import AppTemplate, { Splitter } from "../../components/AppTemplate";
import { IPageElement } from "../../components/Pages";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";

const LoginPage: FC<IPageElement> = ({ setPage }) => {
  const { locales } = useCore();
  const [error, setError] = useState<string | null>(null);
  const [playerData, setPlayerData] = useState<{name: string, email: string} | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    // Load player data when component mounts
    post("setup:getPlayerData").then((data: any) => {
      setPlayerData(data);
      setLoading(false);
    });
  }, []);

  const login = (e: any) => {
    e.preventDefault();

    if (!playerData) {
      setError("Spielerdaten konnten nicht geladen werden");
      return;
    }

    post("setup:login", {
      email: playerData.email,
      password: e.target.password.value,
    }).then((data: any) => {
      if (!data.status) {
        setError(locales?.loginIncorrect);
        return;
      }

      setPage("colormode");
    });
  };

  return (
    <AppTemplate className="px-8 pt-10 pb-5 flex items-center flex-col justify-between">
      <div className="w-full h-full flex items-center flex-col justify-center">
        <div className="flex justify-center mb-3 items-center flex-col gap-2">
          <FaRocket className="text-5xl mb-2" />
          <h1 className="text-2xl px-6 font-normal text-center">
            {locales?.login}
          </h1>
        </div>

        {loading ? (
          <div className="flex justify-center items-center h-32">
            <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-blue-500"></div>
          </div>
        ) : (
          <form id="createAccount" onSubmit={login} className="mb-2 w-full">
            <div className="grid w-full gap-1">
              <label>{locales?.email}</label>
              <input
                className="input bg-gray-100 dark:bg-gray-700 cursor-not-allowed"
                name="email"
                value={playerData?.email || ""}
                readOnly
                disabled
              />

              <label>{locales?.password}</label>
              <input
                className="input"
                name="password"
                type={"password"}
                required
                placeholder="Passwort eingeben..."
              />
            </div>
          </form>
        )}

        <div className="p-3 text-red-500">{error}</div>
      </div>

      <div className="grid w-full gap-3">
        <button
          type="submit"
          form="createAccount"
          disabled={loading || !playerData}
          className="btn-2 bg-blue-500 text-lg !rounded-xl flex items-center justify-center brightness-100 disabled:brightness-75 disabled:cursor-default"
        >
          {loading ? "Lädt..." : locales?.login}
        </button>
        <button
          onClick={() => setPage("account")}
          className="dark:text-gray-400 text-black font-medium"
        >
          {locales?.goBack}
        </button>
      </div>
    </AppTemplate>
  );
};

export default LoginPage;
