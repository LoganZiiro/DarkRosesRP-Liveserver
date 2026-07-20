import { Tooltip } from "@mui/material";
import { format } from "date-fns";
import { useEffect, useState } from "react";
import {
  FaBatteryEmpty,
  FaBatteryFull,
  FaBatteryHalf,
  FaBatteryQuarter,
  FaBatteryThreeQuarters,
  FaBolt,
  FaEyeSlash,
  FaLock,
  FaLockOpen,
  FaPlane,
  FaSignal,
  FaWifi,
} from "react-icons/fa";
import { useLocation } from "react-router-dom";
import { useCore } from "../providers/CoreProvider";
import { post } from "../lib/post";

const Header = () => {
  const { pathname } = useLocation();
  const {
    locked,
    setLocked,
    flightMode,
    hideNumber,
    battery,
    batteryConfig,
    locales,
    device,
  } = useCore();
  // Tablet: kein SIM-Empfang und kein Handy-Akku in der Statusleiste
  const isTablet = device === "tablet";
  const [date, setDate] = useState<any>(new Date());
  const [intervalId, setIntervalId] = useState<any>(null);

  const lockPhone = () => {
    setLocked(true);
  };

  // Batterie: Icon je nach Fuellstand, Farbe orange/rot bei niedrigem Akku
  const batteryIcon = (level: number) => {
    if (level > 87) return <FaBatteryFull />;
    if (level > 62) return <FaBatteryThreeQuarters />;
    if (level > 37) return <FaBatteryHalf />;
    if (level > 10) return <FaBatteryQuarter />;
    return <FaBatteryEmpty />;
  };

  const batteryColor = (level: number) => {
    if (level <= (batteryConfig?.redAt ?? 10)) return "text-red-500";
    if (level <= (batteryConfig?.orangeAt ?? 25)) return "text-orange-400";
    return "";
  };

  // Ladesymbol angeklickt (nur im Fahrzeug sichtbar) -> Laden starten/stoppen
  const toggleCharging = () => {
    post("battery:toggleCharging").catch(() => {});
  };

  useEffect(() => {
    return () => {
      clearInterval(intervalId);
    };
  }, [intervalId]);

  useEffect(() => {
    let id = setInterval(() => {
      setDate(new Date());
    }, 5000);

    setIntervalId(id);
  }, []);

  return (
    <div
      className={`w-full drop-shadow-lg absolute top-0 flex z-[40] justify-between ${
        (pathname === "/" || pathname === "/lock") && "!text-white"
      } dark:text-white text-zinc-800 pt-1 px-5 text-md`}
    >
      <div className="flex items-center gap-2 select-none">
        {date && format(date, "HH:mm")}
      </div>
      <div className="flex gap-2 text-lg relative items-center justify-center">
        {hideNumber && !isTablet && <FaEyeSlash className="text-sm mt-[1px]" />}
        {isTablet ? <FaWifi /> : flightMode ? <FaPlane /> : <FaSignal />}
        {!isTablet && batteryConfig?.enabled && battery && (
          <div className="flex items-center gap-[5px]">
            {battery.canCharge && (
              <Tooltip
                title={
                  battery.charging
                    ? locales?.batteryChargeStop || "Laden beenden"
                    : locales?.batteryChargeStart || "Handy laden"
                }
              >
                <div>
                  <FaBolt
                    onClick={toggleCharging}
                    className={`cursor-pointer text-[14px] ${
                      battery.charging
                        ? "text-green-500 animate-pulse"
                        : "opacity-50 hover:opacity-100"
                    }`}
                  />
                </div>
              </Tooltip>
            )}
            <div
              className={`flex items-center gap-[3px] ${
                battery.charging
                  ? "text-green-500"
                  : batteryColor(battery.level)
              }`}
            >
              <span className="text-[11px] font-semibold leading-none">
                {battery.level}%
              </span>
              {batteryIcon(battery.level)}
            </div>
          </div>
        )}
        {pathname !== "/setup" &&
          (locked ? (
            <FaLock className="mb-[1px] text-red-500 text-[16px]" />
          ) : (
            <FaLockOpen
              onClick={lockPhone}
              className="mb-[1px] text-green-500 text-[16px] cursor-pointer"
            />
          ))}
      </div>
    </div>
  );
};

export default Header;
