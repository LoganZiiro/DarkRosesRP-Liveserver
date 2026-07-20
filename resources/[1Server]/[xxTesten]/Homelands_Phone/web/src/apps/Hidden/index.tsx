import { motion } from "framer-motion";
import { FC } from "react";
import { useNavigate } from "react-router-dom";
import AppTemplate from "../../components/AppTemplate";
import { useCore } from "../../providers/CoreProvider";

// Geheime Seite - erreichbar nur ueber #06# im Waehlfeld.
// Hier landen alle "mysterioesen" Apps. Neue Apps einfach unten eintragen.
// Exportiert, damit der HomeBtn weiss, welche Routen zur verborgenen Seite gehoeren.
export const SECRET_APPS: { id: string; name: string; path: string }[] = [
  { id: "null", name: "Null", path: "/null" },
  { id: "wallet", name: "Wallet", path: "/wallet" },
  { id: "blackmarket", name: "Markt", path: "/blackmarket" },
  { id: "plug", name: "Plug", path: "/plug" },
];

const Hidden = () => {
  const { animations } = useCore();
  const navigate = useNavigate();

  return (
    <AppTemplate className="!bg-[#030504] !text-white overflow-hidden">
      {/* Dezenter gruener Schimmer im Hintergrund */}
      <div
        className="absolute inset-0 pointer-events-none"
        style={{
          background:
            "radial-gradient(circle at 50% 12%, rgba(0,230,138,0.10) 0%, rgba(0,230,138,0.03) 35%, transparent 65%)",
        }}
      />
      <div
        className="absolute inset-0 pointer-events-none opacity-[0.04]"
        style={{
          backgroundImage:
            "repeating-linear-gradient(0deg, transparent, transparent 3px, #00E68A 3px, #00E68A 4px)",
        }}
      />

      {/* Zurueck zum normalen Homescreen */}
      <motion.div
        initial={{ opacity: 0 }}
        animate={{ opacity: 1 }}
        transition={{ duration: animations ? 0.4 : 0 }}
        onClick={() => navigate("/")}
        className="absolute top-[34px] left-3 z-10 px-2 py-1 cursor-pointer select-none font-mono text-[10px] tracking-[0.25em] text-[#00E68A] opacity-60 hover:opacity-100"
      >
        &lsaquo; ZUR&Uuml;CK
      </motion.div>

      <div className="relative h-full flex flex-col items-center pt-[55px] px-4">
        <motion.div
          initial={{ opacity: 0, scale: 0.8 }}
          animate={{ opacity: 1, scale: 1 }}
          transition={{ duration: animations ? 0.4 : 0 }}
          className="flex flex-col items-center gap-1 mb-8 select-none"
        >
          <div
            className="text-4xl font-mono text-[#00E68A]"
            style={{ textShadow: "0 0 14px rgba(0,230,138,0.7)" }}
          >
            &empty;
          </div>
          <p className="font-mono text-[10px] tracking-[0.35em] text-[#00E68A] opacity-60 uppercase">
            Verborgen
          </p>
        </motion.div>

        <div className="grid grid-cols-4 gap-x-2 gap-y-4 content-start w-full justify-items-center">
          {SECRET_APPS.map((app, index) => (
            <SecretApp key={app.id} app={app} index={index} />
          ))}
        </div>

        <p className="absolute bottom-14 font-mono text-[9px] tracking-widest text-white opacity-20 select-none">
          KEIN PROTOKOLL &middot; KEINE SPUREN
        </p>
      </div>
    </AppTemplate>
  );
};

interface ISecretApp {
  app: { id: string; name: string; path: string };
  index: number;
}

const SecretApp: FC<ISecretApp> = ({ app, index }) => {
  const navigate = useNavigate();
  const { animations } = useCore();

  return (
    <motion.div
      initial={{ opacity: 0, y: 10 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: animations ? 0.25 : 0, delay: animations ? 0.1 + index * 0.05 : 0 }}
      onClick={() => navigate(app.path)}
      className="flex flex-col items-center gap-1 cursor-pointer select-none"
    >
      <div
        className="w-[60px] h-[60px] bg-cover rounded-lg"
        style={{
          backgroundImage: `url(./apps/${app.id}.svg)`,
          boxShadow: "0 0 12px rgba(0,230,138,0.25)",
        }}
      />
      <p className="font-mono text-[10px] text-white opacity-60">{app.name}</p>
    </motion.div>
  );
};

export default Hidden;
