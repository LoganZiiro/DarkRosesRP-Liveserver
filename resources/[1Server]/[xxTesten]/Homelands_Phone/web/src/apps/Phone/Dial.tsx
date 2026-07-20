import { FC, ReactElement, useEffect, useState } from "react";
import { FaBackspace, FaPhone } from "react-icons/fa";
import { useNavigate } from "react-router-dom";
import AppTemplate from "../../components/AppTemplate";
import { IPageElement } from "../../components/Pages";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";

// Geheime Waehlcodes: Code -> Route
const SECRET_CODES: { [code: string]: string } = {
  "#06#": "/hidden",
};

// Buchstaben unter den Ziffern (iOS-Stil)
const KEY_LETTERS: { [key: string]: string } = {
  "2": "ABC",
  "3": "DEF",
  "4": "GHI",
  "5": "JKL",
  "6": "MNO",
  "7": "PQRS",
  "8": "TUV",
  "9": "WXYZ",
};

const DialPage: FC<IPageElement> = () => {
  const [number, setNumber] = useState("");
  const { locales } = useCore();
  const navigate = useNavigate();

  const addNumber = (num: number | string) => {
    if (number.length < 11) {
      setNumber((nums) => (nums += num));
    }
  };

  const removeNumber = () => {
    setNumber((nums) => nums.substring(0, nums.length - 1));
  };

  useEffect(() => {
    const route = SECRET_CODES[number];
    if (route) {
      setNumber("");
      navigate(route);
    }
  }, [number]);

  const callNumber = () => {
    if (/[#*]/.test(number)) return;
    post("call", { number });
  };

  const keys: (number | string)[] = [1, 2, 3, 4, 5, 6, 7, 8, 9, "*", 0, "#"];

  return (
    <AppTemplate className="px-5 pt-10 pb-[7rem] absolute flex flex-col">
      <div className="flex-1 flex flex-col items-center justify-end gap-6">
        {/* Nummern-Anzeige */}
        <div className="h-[3.5rem] flex items-center justify-center select-none">
          {number ? (
            <p className="text-[2rem] font-light tracking-wider leading-none">
              {number}
            </p>
          ) : (
            <p className="opacity-30 text-xl">{locales?.enterNumber}</p>
          )}
        </div>

        {/* Waehltasten */}
        <div className="grid grid-cols-3 gap-x-6 gap-y-3.5 pb-2">
          {keys.map((key) => (
            <Key
              key={key}
              onClick={() => addNumber(key)}
              label={
                <>
                  <span
                    className={`leading-none ${
                      typeof key === "number" ? "text-2xl" : "text-xl"
                    } font-light`}
                  >
                    {key}
                  </span>
                  {KEY_LETTERS[String(key)] && (
                    <span className="text-[8px] tracking-[0.15em] opacity-50 font-semibold mt-0.5">
                      {KEY_LETTERS[String(key)]}
                    </span>
                  )}
                </>
              }
            />
          ))}

          {/* Untere Reihe: Platzhalter / Anrufen / Loeschen */}
          <div className="w-[3.75rem] h-[3.75rem]" />
          <Key
            onClick={callNumber}
            className="!bg-green-500 hover:!bg-green-400 text-white shadow-lg shadow-green-500/30"
            label={<FaPhone className="text-xl" />}
          />
          <div className="w-[3.75rem] h-[3.75rem] flex items-center justify-center">
            {number.length > 0 && (
              <button
                onClick={removeNumber}
                className="h-full w-full rounded-full flex items-center justify-center text-zinc-400 hover:text-zinc-600 dark:hover:text-zinc-200 active:scale-90 transition-all"
              >
                <FaBackspace className="text-xl" />
              </button>
            )}
          </div>
        </div>
      </div>
    </AppTemplate>
  );
};

interface IKey {
  label: ReactElement;
  className?: string;
  onClick: () => void;
}

const Key: FC<IKey> = ({ label, className, onClick }) => (
  <button
    onClick={onClick}
    className={`w-[3.75rem] h-[3.75rem] rounded-full select-none cursor-pointer flex flex-col items-center justify-center bg-black/5 dark:bg-white/5 hover:bg-black/10 dark:hover:bg-white/10 active:scale-90 transition-all ${
      className || ""
    }`}
  >
    {label}
  </button>
);

export default DialPage;
