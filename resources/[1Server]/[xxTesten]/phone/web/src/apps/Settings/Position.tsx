import { FC, useState } from "react";
import { FaArrowLeft, FaArrowsAlt, FaMobile, FaUndo } from "react-icons/fa";
import AppTemplate, { AppHeader, Splitter } from "../../components/AppTemplate";
import { IPageElement } from "../../components/Pages";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";

const Position: FC<IPageElement> = ({ setPage }) => {
  const { locales, uiPosition, setUIPosition } = useCore();
  const [isDragMode, setIsDragMode] = useState(false);
  const [hasUnsavedChanges, setHasUnsavedChanges] = useState(false);

  const toggleDragMode = () => {
    const newDragMode = !isDragMode;
    setIsDragMode(newDragMode);
    
    // Dispatch event to enable/disable drag mode
    window.dispatchEvent(new CustomEvent('phoneDragMode', {
      detail: { enabled: newDragMode }
    }));
    
    if (newDragMode) {
      setHasUnsavedChanges(true);
    }
  };

  const resetPosition = () => {
    const defaultPosition = { x: 0, y: 0 };
    setUIPosition(defaultPosition);
    setHasUnsavedChanges(true);
    
    // Disable drag mode when resetting
    if (isDragMode) {
      setIsDragMode(false);
      window.dispatchEvent(new CustomEvent('phoneDragMode', {
        detail: { enabled: false }
      }));
    }
  };

  const savePosition = () => {
    post("setSetting", { key: "uiPosition", value: uiPosition });
    setHasUnsavedChanges(false);
    
    // Disable drag mode after saving
    if (isDragMode) {
      setIsDragMode(false);
      window.dispatchEvent(new CustomEvent('phoneDragMode', {
        detail: { enabled: false }
      }));
    }
  };

  return (
    <AppTemplate className="pt-10 px-5 w-full h-full overflow-y-auto">
      <AppHeader className="flex gap-2">
        <button onClick={() => setPage("main")} className="back-btn">
          <FaArrowLeft />
        </button>
        <p>{locales?.phonePosition || "Handy Position"}</p>
      </AppHeader>

      <div className="flex gap-1 flex-col mb-6">
        <div className="flex items-center gap-2 p-4 bg-black dark:bg-white !bg-opacity-5 rounded-md">
          <div className="p-[.4rem] rounded-md bg-blue-500">
            <FaMobile />
          </div>
          <div>
            <h1 className="text-lg font-semibold">{locales?.adjustPhonePosition || "Handy Position anpassen"}</h1>
            <p className="opacity-60 text-sm font-normal">
              {locales?.adjustPhonePositionDesc || "Position des Handy-UI auf dem Bildschirm individuell einstellen"}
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
                X: {uiPosition.x}px, Y: {uiPosition.y}px
              </div>
            </div>
          </div>
        )}

        {hasUnsavedChanges && !isDragMode && (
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
        </div>

        {hasUnsavedChanges && (
          <button
            onClick={savePosition}
            className="flex justify-center items-center gap-2 px-6 py-4 w-full bg-blue-500 hover:bg-blue-600 text-white rounded-md font-medium transition-colors mt-3"
          >
            <FaMobile />
            {locales?.savePosition || "Position speichern"}
          </button>
        )}
      </div>
    </AppTemplate>
  );
};


export default Position;
