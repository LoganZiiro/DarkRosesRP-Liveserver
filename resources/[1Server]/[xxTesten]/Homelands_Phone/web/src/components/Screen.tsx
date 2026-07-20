import { FC } from "react";
import { useCore } from "../providers/CoreProvider";

interface IScreen {
  background: string;
}

const Screen: FC<IScreen> = ({ children, background }) => {
  const { brightness, device } = useCore();

  // Bildschirm-Ausschnitt muss zum Rahmen passen:
  // case.svg (Handy) bzw. tabletcase.svg (Tablet, 520x800, Screen 12/14/12/12)
  const inset =
    device === "tablet"
      ? "left-[12px] right-[12px] top-[14px] bottom-[12px] rounded-[1.25rem]"
      : "left-[4px] right-[4px] top-[9px] bottom-[5px] rounded-[1rem]";

  return (
    <div
      className={`absolute overflow-hidden bg-black ${inset} bg-cover bg-no-repeat`}
      style={{
        backgroundImage: `url(${background})`,
        backgroundPosition: "32% center",
        filter: `brightness(${brightness / 100})`,
      }}
    >
      <div className="bg-black bg-opacity-20 w-full h-full">{children}</div>
    </div>
  );
};

export default Screen;
