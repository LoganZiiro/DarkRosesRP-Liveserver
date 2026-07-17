import { FC, useState } from "react";
import { FaArrowLeft, FaArrowsAlt, FaExpandAlt, FaMobile, FaUndo } from "react-icons/fa";
import AppTemplate, { AppHeader, Splitter } from "../../components/AppTemplate";
import { IPageElement } from "../../components/Pages";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";

const Position: FC<IPageElement> = ({ setPage }) => {
  const {
    locales,
    uiPosition,
    setUIPosition,
    uiScale,
    setUIScale,
    device,
    tabletUiPosition,
    setTabletUiPosition,
    tabletUiScale,
    setTabletUiScale,
  } = useCore();

  // Aktives Geraet: das Tablet hat eigene Position/Groesse (eigene KVP-Keys)
  const isTablet = device === "tablet";
  const actPosition = isTablet ? tabletUiPosition : uiPosition;
  const actScale = isTablet ? tabletUiScale : uiScale;
  const setActPosition = isTablet ? setTabletUiPosition : setUIPosition;
  const setActScale = isTablet ? setTabletUiScale : setUIScale;

  const [isDragMode, setIsDragMode] = useState(false);
  const [isResizeMode, setIsResizeMode] = useState(false);
  const [hasUnsavedChanges, setHasUnsavedChanges] = useState(false);

  const setDragMode = (enabled: boolean) => {
    setIsDragMode(enabled);
    window.dispatchEvent(new CustomEvent('phoneDragMode', {
      detail: { enabled }
    }));
  };

  const setResizeMode = (enabled: boolean) => {
    setIsResizeMode(enabled);
    window.dispatchEvent(new CustomEvent('phoneResizeMode', {
      detail: { enabled }
    }));
  };

  const toggleDragMode = () => {
    const newDragMode = !isDragMode;
    setDragMode(newDragMode);

    if (newDragMode) {
      setHasUnsavedChanges(true);
      // Skalierungs-Modus beenden, damit sich beide nicht überlagern
      if (isResizeMode) setResizeMode(false);
    }
  };

  const toggleResizeMode = () => {
    const newResizeMode = !isResizeMode;
    setResizeMode(newResizeMode);

    if (newResizeMode) {
      setHasUnsavedChanges(true);
      // Drag-Modus beenden, damit sich beide nicht überlagern
      if (isDragMode) setDragMode(false);
    }
  };

  const resetPosition = () => {
    setActPosition({ x: 0, y: 0 });
    setHasUnsavedChanges(true);

    if (isDragMode) setDragMode(false);
  };

  const resetScale = () => {
    setActScale(isTablet ? 1.2 : 1);
    setHasUnsavedChanges(true);

    if (isResizeMode) setResizeMode(false);
  };

  const saveLayout = () => {
    if (isTablet) {
      post("setSetting", { key: "tabletUiPosition", value: tabletUiPosition });
      post("setSetting", { key: "tabletUiScale", value: tabletUiScale });
    } else {
      post("setSetting", { key: "uiPosition", value: uiPosition });
      post("setSetting", { key: "uiScale", value: uiScale });
    }
    setHasUnsavedChanges(false);

    if (isDragMode) setDragMode(false);
    if (isResizeMode) setResizeMode(false);
  };

  return (
    <AppTemplate className="pt-10 px-5 w-full h-full overflow-y-auto">
      <AppHeader className="flex gap-2">
        <button onClick={() => setPage("main")} className="back-btn">
          <FaArrowLeft />
        </button>
        <p>
          {isTablet
            ? locales?.tabletPosition || "Tablet Position"
            : locales?.phonePosition || "Handy Position"}
        </p>
      </AppHeader>

      <div className="flex gap-1 flex-col mb-6">
        <div className="flex items-center gap-2 p-4 bg-black dark:bg-white !bg-opacity-5 rounded-md">
          <div className="p-[.4rem] rounded-md bg-blue-500">
            <FaMobile />
          </div>
          <div>
            <h1 className="text-lg font-semibold">
              {isTablet
                ? locales?.adjustTabletPosition || "Tablet Position anpassen"
                : locales?.adjustPhonePosition || "Handy Position anpassen"}
            </h1>
            <p className="opacity-60 text-sm font-normal">
              {isTablet
                ? locales?.adjustTabletPositionDesc ||
                  "Position und Größe des Tablet-UI auf dem Bildschirm individuell einstellen"
                : locales?.adjustPhonePositionDesc ||
                  "Position und Größe des Handy-UI auf dem Bildschirm individuell einstellen"}
            </p>
          </div>
        </div>
      </div>

      <Splitter />

      <div className="flex gap-1 flex-col mb-6">
        {isDragMode && (
          <div className="bg-blue-500 bg-opacity-20 border border-blue-500 rounded-md p-4 mb-4">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                <div className="w-3 h-3 bg-blue-500 rounded-full animate-pulse"></div>
                <p className="text-blue-200 text-sm font-medium">
                  {locales?.dragModeActive || "Drag-Modus aktiv - Ziehe das Handy mit der Maus"}
                </p>
              </div>
              <div className="text-blue-200 text-xs font-mono">
                X: {actPosition.x}px, Y: {actPosition.y}px
              </div>
            </div>
          </div>
        )}

        {isResizeMode && (
          <div className="bg-blue-500 bg-opacity-20 border border-blue-500 rounded-md p-4 mb-4">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                <div className="w-3 h-3 bg-blue-500 rounded-full animate-pulse"></div>
                <p className="text-blue-200 text-sm font-medium">
                  {locales?.resizeModeActive || "Skalierungs-Modus aktiv - Ziehe an einer Ecke des Handys"}
                </p>
              </div>
              <div className="text-blue-200 text-xs font-mono">
                {Math.round(actScale * 100)}%
              </div>
            </div>
          </div>
        )}

        {hasUnsavedChanges && !isDragMode && !isResizeMode && (
          <div className="bg-yellow-500 bg-opacity-20 border border-yellow-500 rounded-md p-4 mb-4">
            <p className="text-yellow-200 text-sm text-center">
              {locales?.unsavedChanges || "Ungespeicherte Änderungen vorhanden"}
            </p>
          </div>
        )}

        <div className="grid grid-cols-2 gap-3">
          <button
            onClick={toggleDragMode}
            className={`flex justify-center items-center gap-2 px-6 py-4 rounded-md font-medium transition-colors ${
              isDragMode
                ? 'bg-red-500 hover:bg-red-600 text-white'
                : 'bg-green-500 hover:bg-green-600 text-white'
            }`}
          >
            <FaArrowsAlt />
            {isDragMode
              ? (locales?.stopDragging || "Ziehen beenden")
              : (locales?.startDragging || "Position ändern")
            }
          </button>

          <button
            onClick={resetPosition}
            className="flex justify-center items-center gap-2 px-6 py-4 bg-gray-500 hover:bg-gray-600 text-white rounded-md font-medium transition-colors"
          >
            <FaUndo />
            {locales?.resetPosition || "Position zurücksetzen"}
          </button>

          <button
            onClick={toggleResizeMode}
            className={`flex justify-center items-center gap-2 px-6 py-4 rounded-md font-medium transition-colors ${
              isResizeMode
                ? 'bg-red-500 hover:bg-red-600 text-white'
                : 'bg-green-500 hover:bg-green-600 text-white'
            }`}
          >
            <FaExpandAlt />
            {isResizeMode
              ? (locales?.stopResizing || "Skalieren beenden")
              : (locales?.startResizing || "Größe ändern")
            }
          </button>

          <button
            onClick={resetScale}
            className="flex justify-center items-center gap-2 px-6 py-4 bg-gray-500 hover:bg-gray-600 text-white rounded-md font-medium transition-colors"
          >
            <FaUndo />
            {locales?.resetScale || "Größe zurücksetzen"}
          </button>
        </div>

        {hasUnsavedChanges && (
          <button
            onClick={saveLayout}
            className="flex justify-center items-center gap-2 px-6 py-4 w-full bg-blue-500 hover:bg-blue-600 text-white rounded-md font-medium transition-colors mt-3"
          >
            <FaMobile />
            {locales?.savePosition || "Speichern"}
          </button>
        )}
      </div>
    </AppTemplate>
  );
};


export default Position;
