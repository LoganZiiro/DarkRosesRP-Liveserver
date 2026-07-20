import { useEffect, useRef, useState } from "react";
import { FaCheckCircle, FaSearch } from "react-icons/fa";
import Avatar from "../../components/Avatar";
import { post } from "../../lib/post";
import { useThreadly } from "./index";
import { TUser } from "./lib";

interface TSearchResult extends TUser {
  followers: number;
}

const Search = () => {
  const { setPage } = useThreadly();
  const [query, setQuery] = useState("");
  const [results, setResults] = useState<TSearchResult[]>([]);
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
      post("threadly:search", { query: query.trim() })
        .then((data: any) => {
          setResults(Array.isArray(data) ? data : []);
          setSearched(true);
        })
        .catch(() => setSearched(true));
    }, 250);
  }, [query]);

  return (
    <div className="w-full h-full flex flex-col">
      <div className="px-4 pb-2 flex-none">
        <div className="relative">
          <FaSearch className="absolute left-3 top-1/2 -translate-y-1/2 text-sm opacity-40" />
          <input
            className="input !p-2 !pl-9 !rounded-full"
            placeholder="Nutzer suchen..."
            value={query}
            onChange={(e) => setQuery(e.target.value)}
          />
        </div>
      </div>

      <div className="flex-1 overflow-y-auto scrollbar-hide px-4 pb-4">
        {results.length > 0 ? (
          <div className="grid gap-1">
            {results.map((user) => (
              <div
                key={user.username}
                onClick={() =>
                  setPage({
                    page: "profile",
                    username: user.username,
                    back: { page: "main" },
                  })
                }
                className="flex items-center gap-3 p-2 rounded-lg cursor-pointer hover:bg-black dark:hover:bg-white hover:!bg-opacity-5 transition-colors"
              >
                <Avatar
                  className="!w-10 !h-10 !text-sm flex-none"
                  name={user.username}
                  avatar={user.avatar}
                />
                <div className="flex-1 min-w-0">
                  <p className="text-sm flex items-center gap-1 truncate">
                    {user.display_name || user.username}
                    {user.verified && (
                      <FaCheckCircle className="text-violet-500 text-xs flex-none" />
                    )}
                  </p>
                  <p className="text-xs opacity-50 font-normal truncate">
                    @{user.username} · {user.followers} Follower
                  </p>
                </div>
              </div>
            ))}
          </div>
        ) : (
          <div className="text-center mt-16 opacity-60 font-normal px-8">
            {searched ? (
              "Keine Nutzer gefunden"
            ) : (
              <>
                <FaSearch className="text-3xl mx-auto mb-3 opacity-50" />
                Suche nach Nutzern auf Threadly
              </>
            )}
          </div>
        )}
      </div>
    </div>
  );
};

export default Search;
