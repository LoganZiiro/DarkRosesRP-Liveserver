import { Slider } from "@mui/material";
import { FC, ReactElement, useEffect, useState } from "react";
import { FaArrowsAlt, FaMobile, FaUndo } from "react-icons/fa";
import AppTemplate, { AppHeader, Splitter } from "../../components/AppTemplate";
import { IPageElement } from "../../components/Pages";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";

const Position: FC<IPageElement> = ({ setPage }) => {
  const { locales, uiPosition, setUIPosition } = useCore();
  const [position, setPosition] = useState({
    x: 0,
    y: 0
  });
  const [savedPosition, setSavedPosition] = useState({
    x: 0,
    y: 0
  });
  const [hasUnsavedChanges, setHasUnsavedChanges] = useState(false);

  useEffect(() => {
    setPosition(uiPosition);
    setSavedPosition(uiPosition);
  }, [uiPosition]);

  const handlePositionChange = (axis: string, value: number) => {
    const newPosition = { ...position, [axis]: value };
    setPosition(newPosition);
    setHasUnsavedChanges(true);
    
    // Update UI position in real-time
    setUIPosition(newPosition);
  };


  const resetPosition = () => {
    const defaultPosition = {
      x: 0,
      y: 0
    };
    setPosition(defaultPosition);
    setHasUnsavedChanges(true);
    setUIPosition(defaultPosition);
  };

  const savePosition = () => {
    post("setSetting", { key: "uiPosition", value: position });
    setSavedPosition(position);
    setHasUnsavedChanges(false);
  };

  const discardChanges = () => {
    setPosition(savedPosition);
    setHasUnsavedChanges(false);
    setUIPosition(savedPosition);
  };

  return (
    <AppTemplate className="pt-10 px-5 w-full h-full overflow-y-auto">
      <AppHeader>{locales?.phonePosition || "Handy Position"}</AppHeader>

      <div className="flex gap-1 flex-col mb-4">
        <div className="flex items-center gap-2 p-2 bg-black dark:bg-white !bg-opacity-5 rounded-md">
          <div className="p-[.3rem] rounded-md bg-blue-500">
            <FaMobile />
          </div>
          <div>
            <h1>{locales?.adjustPhonePosition || "Handy Position anpassen"}</h1>
            <p className="opacity-60 text-sm font-normal">
              {locales?.adjustPhonePositionDesc || "Position des Handy-UI auf dem Bildschirm individuell einstellen"}
            </p>
          </div>
        </div>
      </div>

      <Splitter />

      <div className="flex gap-1 flex-col">
        <h2 className="text-lg font-semibold mb-2">{locales?.position || "Position"}</h2>
        
        <PositionSlider
          icon={<FaArrowsAlt />}
          color="bg-green-500"
          label="X Position (Horizontal)"
          value={position.x}
          min={-200}
          max={200}
          step={5}
          onChange={(value) => handlePositionChange('x', value)}
        />
        
        <PositionSlider
          icon={<FaArrowsAlt />}
          color="bg-blue-500"
          label="Y Position (Vertikal)"
          value={position.y}
          min={-200}
          max={200}
          step={5}
          onChange={(value) => handlePositionChange('y', value)}
        />
      </div>

      <Splitter />

      <div className="flex gap-1 flex-col">
        {hasUnsavedChanges && (
          <div className="bg-yellow-500 bg-opacity-20 border border-yellow-500 rounded-md p-3 mb-2">
            <p className="text-yellow-200 text-sm text-center">
              {locales?.unsavedChanges || "Ungespeicherte Änderungen vorhanden"}
            </p>
          </div>
        )}

        <div className="grid grid-cols-2 gap-2">
          <button
            onClick={savePosition}
            disabled={!hasUnsavedChanges}
            className={`flex justify-center items-center gap-2 px-4 py-3 rounded-md font-medium transition-colors ${
              hasUnsavedChanges 
                ? 'bg-green-500 hover:bg-green-600 text-white' 
                : 'bg-gray-500 text-gray-300 cursor-not-allowed'
            }`}
          >
            <FaMobile />
            {locales?.savePosition || "Speichern"}
          </button>

          <button
            onClick={discardChanges}
            disabled={!hasUnsavedChanges}
            className={`flex justify-center items-center gap-2 px-4 py-3 rounded-md font-medium transition-colors ${
              hasUnsavedChanges 
                ? 'bg-red-500 hover:bg-red-600 text-white' 
                : 'bg-gray-500 text-gray-300 cursor-not-allowed'
            }`}
          >
            <FaUndo />
            {locales?.discardChanges || "Verwerfen"}
          </button>
        </div>

        <button
          onClick={resetPosition}
          className="flex justify-center items-center gap-2 px-4 py-3 w-full bg-gray-500 hover:bg-gray-600 text-white rounded-md font-medium transition-colors"
        >
          <FaUndo />
          {locales?.resetPosition || "Position zurücksetzen"}
        </button>
      </div>
    </AppTemplate>
  );
};

interface IPositionSlider {
  icon?: ReactElement;
  color?: string;
  label: string;
  value: number;
  min: number;
  max: number;
  step: number;
  onChange?: (value: number) => void;
}

export const PositionSlider: FC<IPositionSlider> = ({
  icon,
  color,
  label,
  value,
  min,
  max,
  step,
  onChange,
}) => {
  return (
    <div className="flex items-center select-none relative gap-3 px-3 w-full bg-black dark:bg-white !bg-opacity-5 rounded-md py-3">
      {icon && <div className={`p-[.4rem] rounded-md ${color} flex-shrink-0`}>{icon}</div>}
      <div className="flex-1 min-w-0">
        <h1 className="text-sm font-medium">{label}</h1>
        <div className="text-xs opacity-60 font-mono">{value}px</div>
      </div>
      <div className="flex w-[140px] items-center">
        <Slider
          min={min}
          max={max}
          step={step}
          value={value}
          onChange={(e, newValue) => onChange?.(newValue as number)}
          size="small"
          sx={{
            color: '#3b82f6',
            '& .MuiSlider-thumb': {
              width: 16,
              height: 16,
            },
            '& .MuiSlider-track': {
              height: 4,
            },
            '& .MuiSlider-rail': {
              height: 4,
              opacity: 0.3,
            },
          }}
        />
      </div>
    </div>
  );
};

export default Position;
