import { FC } from "react";
import EmojiPicker, { Theme } from "emoji-picker-react";
import { useCore } from "../providers/CoreProvider";

interface IEmojiPicker {
  onEmojiClick: (emoji: string) => void;
  isOpen: boolean;
  onClose: () => void;
}

const CustomEmojiPicker: FC<IEmojiPicker> = ({ onEmojiClick, isOpen, onClose }) => {
  const { darkMode } = useCore();

  const handleEmojiClick = (emojiData: any) => {
    onEmojiClick(emojiData.emoji);
    onClose();
  };

  if (!isOpen) return null;

  return (
    <div className="absolute bottom-16 right-2 z-50">
      <div className="relative">
        <button
          onClick={onClose}
          className="absolute -top-2 -right-2 z-10 w-6 h-6 bg-red-500 text-white rounded-full text-xs flex items-center justify-center"
        >
          ×
        </button>
        <EmojiPicker
          onEmojiClick={handleEmojiClick}
          theme={darkMode ? Theme.DARK : Theme.LIGHT}
          width={300}
          height={400}
          previewConfig={{
            showPreview: false
          }}
        />
      </div>
    </div>
  );
};

export default CustomEmojiPicker;
