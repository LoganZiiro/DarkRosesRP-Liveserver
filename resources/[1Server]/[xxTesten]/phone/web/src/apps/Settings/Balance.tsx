import { FC, useEffect, useState } from "react";
import { FaAngleLeft, FaCoins, FaDollarSign, FaPhone, FaSms } from "react-icons/fa";
import AppTemplate, { AppHeader } from "../../components/AppTemplate";
import { IPageElement } from "../../components/Pages";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";

const Balance: FC<IPageElement> = ({ setPage }) => {
  const { locales } = useCore();
  const [profile, setProfile] = useState<any>(null);

  useEffect(() => {
    post("getProfile").then((profile: any) => setProfile(profile));
  }, []);

  const formatCurrency = (amount: number) => {
    return new Intl.NumberFormat('de-DE', {
      style: 'currency',
      currency: 'EUR'
    }).format(amount);
  };

  return (
    <AppTemplate className="pt-10 px-5 absolute w-full">
      <AppHeader className="flex gap-5">
        <button
          onClick={() => setPage("main")}
          className="flex items-center -m-1 p-1"
        >
          <FaAngleLeft className="text-2xl" />
        </button>
        <span>{locales?.balance || "Guthaben"}</span>
      </AppHeader>

      <div className="mt-6 space-y-4">
        {/* Current Balance */}
        <div className="bg-black dark:bg-white !bg-opacity-5 rounded-lg p-6">
          <div className="flex items-center justify-between">
            <div className="flex items-center gap-3">
              <div className="p-3 rounded-full bg-green-500">
                <FaCoins className="text-white text-xl" />
              </div>
              <div>
                <p className="text-sm opacity-60">Aktuelles Guthaben</p>
                <p className="text-2xl font-bold">
                  {formatCurrency(profile?.balance || 0)}
                </p>
              </div>
            </div>
          </div>
        </div>

        {/* Tariff Information */}
        {profile?.balanceConfig?.enabled && (
          <div className="space-y-3">
            <h3 className="text-lg font-semibold opacity-80">Tarife</h3>
            
            {/* Call Cost */}
            <div className="bg-black dark:bg-white !bg-opacity-5 rounded-md p-4">
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-3">
                  <div className="p-2 rounded-md bg-blue-500">
                    <FaPhone className="text-white text-sm" />
                  </div>
                  <div>
                    <p className="font-medium">{locales?.callCost || "Anrufe"}</p>
                    <p className="text-sm opacity-60">Pro Minute</p>
                  </div>
                </div>
                <p className="font-medium">
                  {formatCurrency(profile?.balanceConfig?.callCostPerMinute || 0)}
                </p>
              </div>
            </div>

            {/* SMS Cost */}
            <div className="bg-black dark:bg-white !bg-opacity-5 rounded-md p-4">
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-3">
                  <div className="p-2 rounded-md bg-purple-500">
                    <FaSms className="text-white text-sm" />
                  </div>
                  <div>
                    <p className="font-medium">{locales?.smsCost || "SMS"}</p>
                    <p className="text-sm opacity-60">Pro Nachricht</p>
                  </div>
                </div>
                <p className="font-medium">
                  {formatCurrency(profile?.balanceConfig?.smsCost || 0)}
                </p>
              </div>
            </div>
          </div>
        )}

        {/* Info Box */}
        <div className="bg-yellow-500 !bg-opacity-10 rounded-lg p-4 mt-6">
          <div className="flex gap-3">
            <FaDollarSign className="text-yellow-600 flex-shrink-0 mt-1" />
            <div>
              <p className="text-sm">
                <span className="font-semibold">Hinweis:</span> Dein Guthaben wird automatisch bei Anrufen und SMS abgebucht. 
                Notrufe und spezielle Nummern sind kostenfrei.
              </p>
            </div>
          </div>
        </div>
      </div>
    </AppTemplate>
  );
};

export default Balance;