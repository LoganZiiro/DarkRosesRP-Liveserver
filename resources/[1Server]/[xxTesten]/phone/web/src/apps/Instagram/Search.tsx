import { useEffect, useRef, useState } from "react";
import { FaCheckCircle, FaSearch } from "react-icons/fa";
import Avatar from "../../components/Avatar";
import { post } from "../../lib/post";
import { useInstagram } from "./index";
import { IGUser } from "./lib";

interface ISearchResult extends IGUser {
  followers: number;
}

const Search = () => {
  const { setPage } = useInstagram();
  const [query, setQuery] = useState("");
  const [results, setResults] = useState<ISearchResult[]>([]);
  const [searched, setSearched] = useState(false);
  const debounce = useRef<any>(null);

  useEffect(() => {
    if (debounce.current) clearTimeout(debounce.current);

    if (query.trim().length < 1) {
      setResults([]);
      setSearched(false);
      return;
    }

    debounce.current = setTimeout(() => {
      post("instagram:search", { query: query.trim() }).then((data: any) => {
        setResults(Array.isArray(data) ? data : []);
        setSearched(true);
      });
    }, 300);

    return () => clearTimeout(debounce.current);
  }, [query]);

  return (
    <div className="w-full h-full flex flex-col px-4 pt-2">
      <div className="relative mb-3">
        <FaSearch className="absolute left-3 top-1/2 -translate-y-1/2 text-sm opacity-40" />
        <input
          className="input !p-2 !pl-9 !rounded-lg"
          placeholder="Suchen"
          value={query}
          onChange={(e) => setQuery(e.target.value)}
          maxLength={50}
        />
      </div>

      <div className="flex-1 overflow-y-auto scrollbar-hide">
        {results.length > 0 ? (
          <div className="grid gap-1">
            {results.map((user) => (
              <div
                key={user.id}
                onClick={() =>
                  setPage({
                    page: "profile",
                    username: user.username,
                    back: { page: "main", tab: "search" },
                  })
                }
                className="flex items-center gap-3 p-2 rounded-lg cursor-pointer hover:bg-black dark:hover:bg-white hover:!bg-opacity-5 transition-colors"
              >
                <Avatar
                  className="!w-11 !h-11 !text-sm flex-none"
                  name={user.username}
                  avatar={user.avatar}
                />
                <div className="min-w-0">
                  <p className="text-sm flex items-center gap-1 truncate">
                    {user.username}
                    {user.verified && (
                      <FaCheckCircle className="text-[#0095F6] text-xs flex-none" />
                    )}
                  </p>
                  <p className="text-xs opacity-50 font-normal truncate">
                    {user.display_name || user.username} · {user.followers}{" "}
                    Follower
                  </p>
                </div>
              </div>
            ))}
          </div>
        ) : (
          <div className="text-center mt-16 opacity-60 font-normal px-6">
            {searched
              ? "Keine Nutzer gefunden"
              : "Suche nach Nutzern auf Instagram"}
          </div>
        )}
      </div>
    </div>
  );
};

export default Search;
