import { FC, TextareaHTMLAttributes, useRef, useState } from "react";
import { FaCheckCircle } from "react-icons/fa";
import Avatar from "../../components/Avatar";
import { post } from "../../lib/post";

interface ISuggestion {
  username: string;
  display_name?: string;
  avatar?: string;
  verified: boolean;
}

interface IMentionTextarea
  extends Omit<
    TextareaHTMLAttributes<HTMLTextAreaElement>,
    "value" | "onChange"
  > {
  value: string;
  onChange: (value: string) => void;
}

// Textarea mit @Markierungs-Vorschlaegen
const MentionTextarea: FC<IMentionTextarea> = ({
  value,
  onChange,
  ...rest
}) => {
  const [suggestions, setSuggestions] = useState<ISuggestion[]>([]);
  const mentionStart = useRef<number | null>(null);
  const debounce = useRef<any>(null);
  const textareaRef = useRef<HTMLTextAreaElement>(null);

  const detectMention = (text: string, cursor: number) => {
    const upToCursor = text.slice(0, cursor);
    const match = upToCursor.match(/(?:^|\s)@(\w*)$/);

    if (!match) {
      mentionStart.current = null;
      setSuggestions([]);
      return;
    }

    const query = match[1];
    // Position des "@" merken, damit es beim Vervollstaendigen ersetzt wird
    mentionStart.current = cursor - query.length - 1;

    if (debounce.current) clearTimeout(debounce.current);
    debounce.current = setTimeout(async () => {
      try {
        const results = await post<ISuggestion[]>("threadly:search", { query });
        setSuggestions(Array.isArray(results) ? results.slice(0, 5) : []);
      } catch (error) {
        setSuggestions([]);
      }
    }, 200);
  };

  const handleChange = (e: React.ChangeEvent<HTMLTextAreaElement>) => {
    onChange(e.target.value);
    detectMention(e.target.value, e.target.selectionStart);
  };

  const selectSuggestion = (username: string) => {
    const textarea = textareaRef.current;
    if (mentionStart.current === null || !textarea) return;

    const cursor = textarea.selectionStart;
    const before = value.slice(0, mentionStart.current);
    const after = value.slice(cursor);
    const newValue = `${before}@${username} ${after}`;

    onChange(newValue);
    setSuggestions([]);
    mentionStart.current = null;

    setTimeout(() => {
      const pos = before.length + username.length + 2;
      textarea.focus();
      textarea.setSelectionRange(pos, pos);
    }, 0);
  };

  return (
    <div className="relative">
      {suggestions.length > 0 && (
        <div className="absolute z-50 left-0 right-0 top-full mt-1 max-h-40 overflow-y-auto scrollbar-hide rounded-lg bg-white dark:bg-zinc-800 shadow-lg border border-black dark:border-white !border-opacity-10">
          {suggestions.map((s) => (
            <div
              key={s.username}
              onMouseDown={(e) => {
                e.preventDefault();
                selectSuggestion(s.username);
              }}
              className="flex items-center gap-2 p-2 cursor-pointer hover:bg-black dark:hover:bg-white hover:!bg-opacity-5 transition-colors"
            >
              <Avatar
                name={s.username}
                avatar={s.avatar}
                className="!w-8 !h-8 !text-xs flex-none"
              />
              <p className="text-sm flex items-center gap-1">
                @{s.username}
                {s.verified && (
                  <FaCheckCircle className="text-violet-500 text-xs" />
                )}
              </p>
            </div>
          ))}
        </div>
      )}
      <textarea
        {...rest}
        ref={textareaRef}
        value={value}
        onChange={handleChange}
        onBlur={() => setTimeout(() => setSuggestions([]), 150)}
      />
    </div>
  );
};

export default MentionTextarea;
