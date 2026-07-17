import { Slider, Switch } from "@mui/material";
import { FC, ReactElement, useEffect, useState } from "react";
import {
  FaAngleRight,
  FaArrowsAlt,
  FaBell,
  FaCog,
  FaCoins,
  FaEyeSlash,
  FaImage,
  FaMobileAlt,
  FaMoon,
  FaPlane,
  FaSimCard,
  FaSpinner,
  FaSun,
} from "react-icons/fa";
import AppTemplate, { AppHeader, Modal, Splitter } from "../../components/AppTemplate";
import { apiGetDeviceName, apiSetDeviceName } from "../Contacts/lib";
import Avatar from "../../components/Avatar";
import { IPageElement, Pages } from "../../components/Pages";
import { post } from "../../lib/post";
import { playSound } from "../../lib/sound";
import { useCore } from "../../providers/CoreProvider";
import Background from "./Backgrounds";
import Balance from "./Balance";
import Notifications from "./Notifications";
import Position from "./Position";
import Profile from "./Profile";
import SimCards from "./SimCards";
import System from "./System";

const Settings = () => {
  const [page, setPage] = useState({ page: "main" });

  const pages = [
    { name: "main", Element: MainPage },
    { name: "profile", Element: Profile },
    { name: "background", Element: Background },
    { name: "balance", Element: Balance },
    { name: "sims", Element: SimCards },
    { name: "notifications", Element: Notifications },
    { name: "position", Element: Position },
    { name: "system", Element: System },
  ];

  return (
    <AppTemplate>
      <Pages page={page} setPage={setPage} pages={pages} />
    </AppTemplate>
  );
};

const MainPage: FC<IPageElement> = ({ setPage }) => {
  const {
    animations,
    setAnimations,
    darkMode,
    setDarkMode,
    brightness,
    setBrightness,
    hideNumber,
    setHideNumber,
    flightMode,
    setFlightmode,
    locales,
    device,
  } = useCore();
  // SIM-Karten, Handy-Name (Kontakt-Freigabe) und Flugmodus/Nummer
  // unterdruecken sind SIM-gebunden -> gibt es auf dem Tablet nicht
  const isTablet = device === "tablet";

  const [profile, setProfile] = useState<any>(null);

  // Handy-Name (Kontakt-Freigabe): Anzeige + Bearbeiten im Modal
  const [deviceNameModal, setDeviceNameModal] = useState(false);
  const [deviceName, setDeviceName] = useState("");
  const [deviceNameFallback, setDeviceNameFallback] = useState("");

  const openDeviceName = () => {
    apiGetDeviceName().then((res) => {
      setDeviceName(res?.name || "");
      setDeviceNameFallback(res?.fallback || "");
    });
    setDeviceNameModal(true);
  };

  const saveDeviceName = () => {
    apiSetDeviceName(deviceName.trim());
    setDeviceNameModal(false);
  };

  const handleFlightChange = (e: any) => {
    post("setSetting", { key: "flightMode", value: e.target.checked });
    setFlightmode(e.target.checked);
  };

  const handleHideNumChange = (e: any) => {
    post("setSetting", { key: "hideNumber", value: e.target.checked });
    setHideNumber(e.target.checked);
  };

  const handleAnimationChange = (e: any) => {
    post("setSetting", { key: "animations", value: e.target.checked });
    setAnimations(e.target.checked);
  };

  const handleColorChange = (e: any) => {
    post("setSetting", { key: "darkMode", value: e.target.checked });
    setDarkMode(e.target.checked);
  };

  const handleBrightnessChange = (e: any, value: number) => {
    post("setSetting", { key: "brightness", value: value });
    setBrightness(value);
  };

  useEffect(() => {
    post("getProfile").then((profile: any) => setProfile(profile));
  }, []);

  return (
    <AppTemplate className="pt-10 pb-10 flex flex-col px-5 absolute w-full">
      <AppHeader>{locales?.settingsTitle}</AppHeader>

      <div className="flex gap-1 flex-col overflow-y-auto overflow-x-hidden">
        <div
          onClick={() => setPage("profile")}
          className="flex items-center cursor-pointer select-none hover:!bg-opacity-10 relative gap-3 p-2 w-full bg-black dark:bg-white !bg-opacity-5 rounded-md "
        >
          <Avatar
            name={profile?.name}
            avatar={profile?.avatar}
            className="w-10 h-10 !text-sm flex-none"
          />

          <div>
            <h1>{profile?.name}</h1>
            <p className="opacity-60 text-sm font-normal">
              {locales?.profileSubheader}
            </p>
          </div>

          <div className="absolute right-0 m-2 opacity-70">
            <FaAngleRight />
          </div>
        </div>

        <Splitter />

        <div className="flex gap-1 flex-col">
          {!isTablet && (
            <MenuSwitch
              icon={<FaPlane />}
              color={"bg-orange-400"}
              label={locales?.airplaneMode}
              onChange={handleFlightChange}
              checked={flightMode}
            />
          )}
          {!isTablet && (
            <MenuSwitch
              icon={<FaEyeSlash />}
              color={"bg-blue-500"}
              label={locales?.noCallerId}
              checked={hideNumber}
              onChange={handleHideNumChange}
            />
          )}
          <MenuSwitch
            icon={<FaMoon />}
            color={"bg-indigo-500"}
            label={locales?.darkMode}
            checked={darkMode}
            onChange={handleColorChange}
          />
          <MenuSwitch
            icon={<FaSpinner />}
            color="bg-green-500"
            label={locales?.animations}
            checked={animations}
            onChange={handleAnimationChange}
          />
          <MenuSlider
            icon={<FaSun />}
            color="bg-blue-500"
            label={locales?.brightness}
            min={20}
            max={100}
            progress={brightness}
            onChange={handleBrightnessChange}
          />
        </div>

        <Splitter />

        <div className="flex gap-1 flex-col">
          {profile?.balanceConfig?.enabled && (
            <MenuButton
              icon={<FaCoins />}
              onClick={() => setPage("balance")}
              color={"bg-green-500"}
              isMenu={true}
            >
              {locales?.balance || "Guthaben"}
            </MenuButton>
          )}
          {!isTablet && (
            <MenuButton
              icon={<FaSimCard />}
              onClick={() => setPage("sims")}
              color={"bg-emerald-500"}
              isMenu={true}
            >
              {locales?.simCards || "SIM-Karten"}
            </MenuButton>
          )}
          {!isTablet && (
            <MenuButton
              icon={<FaMobileAlt />}
              onClick={openDeviceName}
              color={"bg-sky-500"}
              isMenu={true}
            >
              {locales?.deviceName || "Handy-Name"}
            </MenuButton>
          )}
          <MenuButton
            icon={<FaBell />}
            onClick={() => setPage("notifications")}
            color={"bg-fuchsia-400"}
            isMenu={true}
          >
            {locales?.notifications}
          </MenuButton>
          <MenuButton
            onClick={() => setPage("background")}
            icon={<FaImage />}
            color="bg-yellow-500"
            isMenu={true}
          >
            {locales?.background}
          </MenuButton>
          <MenuButton
            onClick={() => setPage("position")}
            icon={<FaArrowsAlt />}
            color="bg-indigo-500"
            isMenu={true}
          >
            {isTablet
              ? locales?.tabletPosition || "Tablet Position"
              : locales?.phonePosition || "Handy Position"}
          </MenuButton>
        </div>

        <Splitter />

        <div className="flex gap-1 flex-col">
          <MenuButton
            onClick={() => setPage("system")}
            icon={<FaCog />}
            color="bg-gray-500"
            isMenu={true}
          >
            {locales?.system}
          </MenuButton>
        </div>
      </div>

      {/* Handy-Name bearbeiten (Kontakt-Freigabe) */}
      <Modal isOpen={deviceNameModal} close={() => setDeviceNameModal(false)}>
        <h1 className="text-lg font-semibold mb-1">
          {locales?.deviceName || "Handy-Name"}
        </h1>
        <p className="text-sm opacity-60 mb-3">
          {locales?.deviceNameDesc ||
            "So sehen dich andere beim Kontakt teilen"}
        </p>
        <input
          className="w-full rounded-xl bg-black/5 dark:bg-white/5 p-2 px-3 text-sm text-zinc-900 dark:text-white placeholder:text-zinc-400 focus:ring-2 hover:bg-black/10 dark:hover:bg-white/10 transition-all ring-blue-400 outline-none font-medium"
          placeholder={
            deviceNameFallback ||
            locales?.deviceNamePlaceholder ||
            "z.B. Max' Handy"
          }
          maxLength={50}
          value={deviceName}
          onChange={(e) => setDeviceName(e.target.value)}
        />
        <div className="grid gap-1 mt-3">
          <button className="btn" onClick={saveDeviceName}>
            {locales?.save || "Speichern"}
          </button>
        </div>
      </Modal>
    </AppTemplate>
  );
};

interface IMenuSwitch {
  icon?: ReactElement;
  color?: string;
  label: string;
  checked: boolean;
  onChange?: (e?: any) => void;
}

export const MenuSwitch: FC<IMenuSwitch> = ({
  icon,
  color,
  label,
  checked,
  onChange,
}) => {
  return (
    <div className="flex items-center select-none relative gap-2 px-2 w-full bg-black dark:bg-white !bg-opacity-5 rounded-md py-2 ">
      {icon && <div className={`p-[.3rem] rounded-md ${color}`}>{icon}</div>}
      <h1>{label}</h1>
      <div className="absolute right-1">
        <Switch checked={checked} onChange={onChange} size="small" />
      </div>
    </div>
  );
};

interface IMenuButton {
  icon: ReactElement;
  color: string;
  isMenu?: boolean;
  onClick?: (e?: any) => void;
}

export const MenuButton: FC<IMenuButton> = ({
  icon,
  color,
  onClick,
  isMenu,
  children,
}) => {
  return (
    <button
      onClick={onClick}
      className="flex justify-between font-medium select-none outline-none items-center relative gap-2 px-2 w-full bg-black dark:bg-white hover:!bg-opacity-10 cursor-pointer !bg-opacity-5 rounded-md py-2 "
    >
      <div className="flex items-center gap-2">
        <div className={`p-[.3rem] rounded-md ${color}`}>{icon}</div>
        <h1>{children}</h1>
      </div>
      {isMenu && <FaAngleRight />}
    </button>
  );
};

interface IMenuSlider {
  icon?: ReactElement;
  color?: string;
  label: string;
  progress: number;
  max: number;
  min: number;
  onChange?: (e?: any, brightness?: any) => void;
}

export const MenuSlider: FC<IMenuSlider> = ({
  icon,
  color,
  label,
  progress,
  max,
  min,
  onChange,
}) => {
  return (
    <div className="flex items-center select-none relative gap-2 px-2 w-full bg-black dark:bg-white !bg-opacity-5 rounded-md py-2 ">
      {icon && <div className={`p-[.3rem] rounded-md ${color}`}>{icon}</div>}
      <h1>{label}</h1>
      <div className="flex w-[80px] items-center absolute right-4">
        <Slider
          min={min}
          max={max}
          defaultValue={progress}
          onChange={onChange}
        />
      </div>
    </div>
  );
};

export default Settings;
