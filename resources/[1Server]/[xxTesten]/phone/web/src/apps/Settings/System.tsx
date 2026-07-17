import { FC } from "react";
import { FaArrowLeft, FaPowerOff } from "react-icons/fa";
import { MenuButton } from ".";
import AppTemplate, {
  AppHeader,
  Splitter,
} from "../../components/AppTemplate";
import { IPageElement } from "../../components/Pages";
import { useCore } from "../../providers/CoreProvider";

const System: FC<IPageElement> = ({ setPage }) => {
  const { locales, device } = useCore();

  const powerOff = () => {
    // Slide-to-Power-Off-Overlay in App.tsx anzeigen
    window.dispatchEvent(new CustomEvent("phoneShowPowerOff"));
  };

  return (
    <AppTemplate className="pt-10 px-5 absolute">
      <AppHeader className="flex gap-2">
        <button onClick={() => setPage("main")} className="back-btn">
          <FaArrowLeft />
        </button>
        <p>{locales?.system}</p>
      </AppHeader>

      <div>
        <div className="flex justify-between">
          <p>{locales?.versionHeader}</p>
          <p>{locales?.version}</p>
        </div>
        <Splitter />
        <div className="flex justify-between">
          <p>{locales?.osHeader}</p>
          <p>{locales?.operatingSystem}</p>
        </div>
        <Splitter />
        {/* Ausschalten gilt dem Handy (Power-System) — auf dem Tablet ausblenden */}
        {device !== "tablet" && (
          <div className="grid gap-1">
            <MenuButton
              onClick={powerOff}
              icon={<FaPowerOff />}
              color="bg-gray-600"
            >
              {locales?.powerOff}
            </MenuButton>
          </div>
        )}
      </div>
    </AppTemplate>
  );
};

export default System;
