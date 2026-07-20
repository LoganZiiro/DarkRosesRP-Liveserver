import { createContext, FC, useContext, useEffect, useRef, useState } from "react";
import { v4 } from "uuid";
import { post } from "../lib/post";

interface ICoreContext {
  open: boolean;
  half: boolean;
  locales: any;
  locked: boolean;
  weather: string;
  animations: boolean;
  darkMode: boolean;
  notifications: boolean;
  background: string;
  backgrounds: Array<any>;
  ringtone: any;
  brightness: number;
  hideNumber: boolean;
  flightMode: boolean;
  bigView: boolean | string | undefined;
  ringtones: Array<any>;
  volume: number;
  scale: number;
  playerId: string | null;
  downloads: any;
  battery: { level: number; charging: boolean; canCharge: boolean } | null;
  batteryConfig: any;
  uiPosition: {
    x: number;
    y: number;
  };
  uiScale: number;
  // Aktives Geraet: das Tablet nutzt dieselbe UI, aber eigenen Rahmen,
  // eigene Position/Groesse und ein eigenes Homescreen-Layout
  device: "phone" | "tablet";
  tabletUiPosition: {
    x: number;
    y: number;
  };
  tabletUiScale: number;
  setOpen: React.Dispatch<React.SetStateAction<boolean>>;
  startDownload: (dl: any) => void;
  setDarkMode: (toggle: boolean) => void;
  setAnimations: (toggle: boolean) => void;
  setNotifications: (toggle: boolean) => void;
  setWeather: (weather: string) => void;
  setBrightness: (brightness: number) => void;
  changeBackground: (bg: string) => void;
  setLocales: (locales: any) => void;
  setBigView: (view: any) => void;
  setRingtones: (tones: Array<any>) => void;
  setBackgrounds: (bgs: Array<any>) => void;
  setRingtone: (rt: any) => void;
  setHalf: (toggle: boolean) => void;
  setLocked: (toggle: boolean) => void;
  setHideNumber: (toggle: boolean) => void;
  setFlightmode: (toggle: boolean) => void;
  setVolume: (volume: number) => void;
  setScale: (scale: number) => void;
  setPlayerId: (id: string) => void;
  setSettings: (settings: any, ringtones: any) => void;
  setDownloads: (downloads: any) => void;
  setUIPosition: (position: { x: number; y: number }) => void;
  setUIScale: (scale: number) => void;
  setDevice: (device: "phone" | "tablet") => void;
  setTabletUiPosition: (position: { x: number; y: number }) => void;
  setTabletUiScale: (scale: number) => void;
  setBattery: (battery: any) => void;
  setBatteryConfig: (config: any) => void;
}

const CoreContext = createContext<ICoreContext | null>(null);

export const useCore = () => useContext(CoreContext) as ICoreContext;

const CoreProvider: FC = ({ children }) => {
  const setupAckRef = useRef(false);
  const [open, setOpen] = useState(false);
  const [half, setHalf] = useState(false);
  const [locked, setLocked] = useState(true);
  const [bigView, setBigView] = useState<any>(false);
  const [hideNumber, setHideNumber] = useState(false);
  const [flightMode, setFlightmode] = useState(false);
  const [brightness, setBrightness] = useState(100);
  const [scale, setScale] = useState(1);
  const [volume, setVolume] = useState(15);
  const [animations, setAnimations] = useState(true);
  const [darkMode, setDarkMode] = useState(true);
  const [notifications, setNotifications] = useState(true);
  const [playerId, setPlayerId] = useState<string | null>(null);

  const [background, setBackground] = useState("./backgrounds/default.jpg");
  const [ringtones, setRingtones] = useState<any>([]);
  const [backgrounds, setBackgrounds] = useState<any>([]);
  const [ringtone, setRingtone] = useState(ringtones[0]);
  const [weather, setWeather] = useState("");
  const [locales, setLocales] = useState<any>(null);
  const [downloads, setDownloads] = useState<any>([]);
  const [uiPosition, setUIPosition] = useState({ x: 0, y: 0 });
  const [uiScale, setUIScale] = useState(1);
  const [device, setDevice] = useState<"phone" | "tablet">("phone");
  const [tabletUiPosition, setTabletUiPosition] = useState({ x: 0, y: 0 });
  const [tabletUiScale, setTabletUiScale] = useState(1.2);
  const [battery, setBattery] = useState<any>(null);
  const [batteryConfig, setBatteryConfig] = useState<any>(null);

  function changeBackground(background: string, save: boolean = true) {
    if (!background) return;
    if (save) {
      post("setSetting", { key: "background", value: background });
    }
    setBackground(background);
  }

  function setSettings(settings: any, ringtones: any) {
    console.log("🔧 setSettings called with:", settings);
    console.log("🎵 Available ringtones:", ringtones);
    
    // Force set background
    if (settings.background) {
      console.log("🖼️ Setting background to:", settings.background);
      changeBackground(settings.background, false);
    } else {
      setBackground("./backgrounds/default.jpg");
    }
    
    // Force set all settings with explicit logging
    console.log("🌙 Setting darkMode to:", settings.darkMode);
    setDarkMode(settings.darkMode === true || settings.darkMode === 1);
    
    console.log("✨ Setting animations to:", settings.animations);
    setAnimations(settings.animations === true || settings.animations === 1);
    
    console.log("💡 Setting brightness to:", settings.brightness);
    setBrightness(typeof settings.brightness === 'number' ? settings.brightness : 100);
    
    console.log("✈️ Setting flightMode to:", settings.flightMode);
    setFlightmode(settings.flightMode === true || settings.flightMode === 1);
    
    console.log("🔇 Setting hideNumber to:", settings.hideNumber);
    setHideNumber(settings.hideNumber === true || settings.hideNumber === 1);
    
    console.log("🔔 Setting notifications to:", settings.notifications);
    setNotifications(settings.notifications === true || settings.notifications === 1);
    
    console.log("🔊 Setting volume to:", settings.volume);
    setVolume(typeof settings.volume === 'number' ? settings.volume : 15);
    
    setUIPosition(settings.uiPosition || { x: 0, y: 0 });

    const parsedScale = Number(settings.uiScale);
    setUIScale(parsedScale > 0 ? parsedScale : 1);

    if (settings.ringtone && ringtones && ringtones.length > 0) {
      const matchingRingtone = ringtones.find((rt: any) => rt.id === settings.ringtone);
      if (matchingRingtone) {
        setRingtone(matchingRingtone);
        console.log("📱 Set ringtone to:", matchingRingtone);
      } else {
        console.warn("⚠️ Ringtone not found:", settings.ringtone);
        setRingtone(ringtones[0]);
      }
    }

    if (!setupAckRef.current) {
      post("setupFinished");
      setupAckRef.current = true;
    }
    
    console.log("✅ All settings applied!");
  }

  useEffect(() => {
    if (!open) {
      setupAckRef.current = false;
    }
  }, [open]);

  const startDownload = (dl: any) => {
    const id = v4();
    const timeout = Math.floor(Math.random() * 7000) + 2000;
    post("installApp", { app: dl.app, timeout });

    setDownloads((dls: any) => [
      ...dls,
      {
        id,
        ...dl,
        timeout: setTimeout(() => {
          finishDownload({ id, app: dl.app });
        }, timeout),
      },
    ]);
  };

  const finishDownload = (app: any) => {
    setDownloads((curr: any) => {
      var filerted = curr.filter((n: any) => n.id !== app.id);
      return filerted;
    });
    setTimeout(() => {
      window.dispatchEvent(
        new CustomEvent("downloadFinished", { detail: { app: app.app } })
      );
    });
  };

  return (
    <CoreContext.Provider
      value={{
        open,
        setOpen,
        half,
        setHalf,
        locked,
        setLocked,
        animations,
        setAnimations,
        darkMode,
        setDarkMode,
        notifications,
        setNotifications,
        background,
        changeBackground,
        ringtone,
        setRingtone,
        ringtones,
        setRingtones,
        brightness,
        setBrightness,
        bigView,
        setBigView,
        flightMode,
        setFlightmode,
        hideNumber,
        setHideNumber,
        volume,
        setVolume,
        setSettings,
        backgrounds,
        setBackgrounds,
        playerId,
        setPlayerId,
        scale,
        setScale,
        weather,
        setWeather,
        locales,
        setLocales,
        downloads,
        setDownloads,
        startDownload,
        uiPosition,
        setUIPosition,
        uiScale,
        setUIScale,
        device,
        setDevice,
        tabletUiPosition,
        setTabletUiPosition,
        tabletUiScale,
        setTabletUiScale,
        battery,
        setBattery,
        batteryConfig,
        setBatteryConfig,
      }}
    >
      {children}
    </CoreContext.Provider>
  );
};

export default CoreProvider;
