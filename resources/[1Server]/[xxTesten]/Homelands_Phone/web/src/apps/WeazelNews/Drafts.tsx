import { FC, useEffect, useState } from "react";
import { FiArrowLeft, FiFileText } from "react-icons/fi";
import AppTemplate from "../../components/AppTemplate";
import { IPageElement } from "../../components/Pages";
import { EMPTY_FEED_STATE, IArticleSummary, IFeedState, apiGetMyDrafts, timeAgo } from "./lib";

const Drafts: FC<IPageElement> = ({ setPage, args }) => {
  const state: IFeedState = args?.state || EMPTY_FEED_STATE;
  const [drafts, setDrafts] = useState<IArticleSummary[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    apiGetMyDrafts().then((d) => {
      setDrafts(d);
      setLoading(false);
    });
  }, []);

  const categoryLabel = (id?: string | null) =>
    state.config.categories.find((c) => c.id === id)?.label;

  const openDraft = (d: IArticleSummary) => setPage("editor", { state, id: d.id });

  return (
    <AppTemplate className="flex flex-col">
      <div className="flex items-center gap-2 px-4 pt-10 pb-3 shrink-0">
        <button onClick={() => setPage("main")} className="back-btn shrink-0">
          <FiArrowLeft />
        </button>
        <h2 className="font-bold text-lg flex-1">Meine Entwürfe</h2>
      </div>

      <div className="flex-1 overflow-auto px-4 pb-6 space-y-2.5">
        {loading ? null : drafts.length === 0 ? (
          <EmptyState />
        ) : (
          drafts.map((d) => (
            <button
              key={d.id}
              onClick={() => openDraft(d)}
              className="text-left w-full rounded-2xl p-3.5 bg-white dark:bg-zinc-800 shadow-sm ring-1 ring-black/5 dark:ring-white/10 hover:ring-black/10 dark:hover:ring-white/20 transition-all flex flex-col gap-1.5"
            >
              <div className="flex items-center gap-2">
                <span className="text-[10px] font-semibold px-2 py-0.5 rounded-full bg-amber-500 text-white">
                  Entwurf
                </span>
                {categoryLabel(d.category) && (
                  <span className="text-[10px] font-semibold px-2 py-0.5 rounded-full bg-black/5 dark:bg-white/10 text-zinc-500 dark:text-zinc-400">
                    {categoryLabel(d.category)}
                  </span>
                )}
              </div>
              <h3 className="font-bold text-sm leading-tight">{d.title || "Ohne Titel"}</h3>
              <p className="text-[11px] text-zinc-400">Zuletzt bearbeitet {timeAgo(d.updatedAt)}</p>
            </button>
          ))
        )}
      </div>
    </AppTemplate>
  );
};

const EmptyState: FC = () => (
  <div className="h-full flex flex-col items-center justify-center text-center text-zinc-400 gap-3 py-16">
    <div className="h-16 w-16 rounded-2xl bg-black/5 dark:bg-white/5 flex items-center justify-center">
      <FiFileText className="opacity-40" size={22} />
    </div>
    <p className="text-sm">Keine Entwürfe vorhanden</p>
  </div>
);

export default Drafts;
