import { Slider } from "@mui/material";
import { FC, ReactElement, useEffect, useState } from "react";
import { FaArrowsAlt, FaMobile, FaUndo } from "react-icons/fa";
import AppTemplate, { AppHeader, Splitter } from "../../components/AppTemplate";
import { IPageElement } from "../../components/Pages";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";

const Position: FC<IPageElement> = ({ setPage }) => {
  const { locales } = useCore();
  const [position, setPosition] = useState({
    x: 0.0,
    y: 0.0,
    z: 0.0,
    rx: 0.0,
    ry: 0.0,
    rz: 0.0
  });
  const [isAdjusting, setIsAdjusting] = useState(false);

  useEffect(() => {
    post("getPhonePosition").then((pos: any) => {
      if (pos) {
        setPosition(pos);
      }
    });
  }, []);

  const handlePositionChange = (axis: string, value: number) => {
    const newPosition = { ...position, [axis]: value };
    setPosition(newPosition);
    
    if (isAdjusting) {
      post("setPhonePosition", newPosition);
    }
  };

  const startAdjusting = () => {
    setIsAdjusting(true);
    post("startPhonePositionAdjustment");
  };

  const stopAdjusting = () => {
    setIsAdjusting(false);
    post("stopPhonePositionAdjustment");
  };

  const resetPosition = () => {
    const defaultPosition = {
      x: 0.0,
      y: 0.0,
      z: 0.0,
      rx: 0.0,
      ry: 0.0,
      rz: 0.0
    };
    setPosition(defaultPosition);
    post("setPhonePosition", defaultPosition);
  };

  const savePosition = () => {
    post("savePhonePosition", position);
  };

  return (
    <AppTemplate className="pt-10 px-5 absolute w-full">
      <AppHeader>{locales?.phonePosition || "Handy Position"}</AppHeader>

      <div className="flex gap-1 flex-col mb-4">
        <div className="flex items-center gap-2 p-2 bg-black dark:bg-white !bg-opacity-5 rounded-md">
          <div className="p-[.3rem] rounded-md bg-blue-500">
            <FaMobile />
          </div>
          <div>
            <h1>{locales?.adjustPhonePosition || "Handy Position anpassen"}</h1>
            <p className="opacity-60 text-sm font-normal">
              {locales?.adjustPhonePositionDesc || "Position und Rotation des Handys individuell einstellen"}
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
          label="X Position"
          value={position.x}
          min={-0.5}
          max={0.5}
          step={0.01}
          onChange={(value) => handlePositionChange('x', value)}
        />
        
        <PositionSlider
          icon={<FaArrowsAlt />}
          color="bg-blue-500"
          label="Y Position"
          value={position.y}
          min={-0.5}
          max={0.5}
          step={0.01}
          onChange={(value) => handlePositionChange('y', value)}
        />
        
        <PositionSlider
          icon={<FaArrowsAlt />}
          color="bg-purple-500"
          label="Z Position"
          value={position.z}
          min={-0.5}
          max={0.5}
          step={0.01}
          onChange={(value) => handlePositionChange('z', value)}
        />
      </div>

      <Splitter />

      <div className="flex gap-1 flex-col">
        <h2 className="text-lg font-semibold mb-2">{locales?.rotation || "Rotation"}</h2>
        
        <PositionSlider
          icon={<FaArrowsAlt />}
          color="bg-red-500"
          label="X Rotation"
          value={position.rx}
          min={-180}
          max={180}
          step={1}
          onChange={(value) => handlePositionChange('rx', value)}
        />
        
        <PositionSlider
          icon={<FaArrowsAlt />}
          color="bg-orange-500"
          label="Y Rotation"
          value={position.ry}
          min={-180}
          max={180}
          step={1}
          onChange={(value) => handlePositionChange('ry', value)}
        />
        
        <PositionSlider
          icon={<FaArrowsAlt />}
          color="bg-yellow-500"
          label="Z Rotation"
          value={position.rz}
          min={-180}
          max={180}
          step={1}
          onChange={(value) => handlePositionChange('rz', value)}
        />
      </div>

      <Splitter />

      <div className="flex gap-1 flex-col">
        <button
          onClick={isAdjusting ? stopAdjusting : startAdjusting}
          className={`flex justify-center items-center gap-2 px-4 py-3 w-full rounded-md font-medium ${
            isAdjusting 
              ? 'bg-red-500 hover:bg-red-600' 
              : 'bg-green-500 hover:bg-green-600'
          } text-white transition-colors`}
        >
          <FaArrowsAlt />
          {isAdjusting 
            ? (locales?.stopAdjusting || "Anpassung beenden") 
            : (locales?.startAdjusting || "Anpassung starten")
          }
        </button>

        <button
          onClick={resetPosition}
          className="flex justify-center items-center gap-2 px-4 py-3 w-full bg-gray-500 hover:bg-gray-600 text-white rounded-md font-medium transition-colors"
        >
          <FaUndo />
          {locales?.resetPosition || "Position zurücksetzen"}
        </button>

        <button
          onClick={savePosition}
          className="flex justify-center items-center gap-2 px-4 py-3 w-full bg-blue-500 hover:bg-blue-600 text-white rounded-md font-medium transition-colors"
        >
          <FaMobile />
          {locales?.savePosition || "Position speichern"}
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
    <div className="flex items-center select-none relative gap-2 px-2 w-full bg-black dark:bg-white !bg-opacity-5 rounded-md py-2">
      {icon && <div className={`p-[.3rem] rounded-md ${color}`}>{icon}</div>}
      <div className="flex-1">
        <h1 className="text-sm">{label}</h1>
        <div className="text-xs opacity-60">{value.toFixed(2)}</div>
      </div>
      <div className="flex w-[120px] items-center">
        <Slider
          min={min}
          max={max}
          step={step}
          value={value}
          onChange={(e, newValue) => onChange?.(newValue as number)}
          size="small"
        />
      </div>
    </div>
  );
};

export default Position;
