import { FC, useCallback, useEffect, useState } from "react";
import { FiArrowLeft, FiSend, FiStar, FiTrash2 } from "react-icons/fi";
import TextareaAutosize from "react-textarea-autosize";
import AppTemplate from "../../components/AppTemplate";
import { IPageElement } from "../../components/Pages";
import { Stars } from "./components";
import {
  IBusinessDetail,
  IRating,
  IReview,
  accentOf,
  apiDeleteReview,
  apiGetReviews,
  apiSaveReview,
  timeAgo,
} from "./lib";

// Bewertungen: Zusammenfassung, eigene Bewertung schreiben/bearbeiten, Liste
const Reviews: FC<IPageElement> = ({ setPage, args }) => {
  const business: IBusinessDetail | undefined = args?.business;

  const [reviews, setReviews] = useState<IReview[]>([]);
  const [rating, setRating] = useState<IRating | null | undefined>(business?.rating);
  const [myRating, setMyRating] = useState(0);
  const [myText, setMyText] = useState("");
  const [writing, setWriting] = useState(false);
  const [sending, setSending] = useState(false);

  const load = useCallback(() => {
    if (!business) return;
    apiGetReviews(business.id).then((res) => {
      setReviews(res.reviews || []);
      setRating(res.rating);
      const own = (res.reviews || []).find((r) => r.isOwn);
      if (own) {
        setMyRating(own.rating);
        setMyText(own.content || "");
      }
    });
  }, [business?.id]);

  useEffect(() => {
    load();
  }, [load]);

  // Live-Sync: neue Bewertungen anderer Spieler
  useEffect(() => {
    const listener = (e: MessageEvent) => {
      if (
        e.data?.type === "businessRefresh" &&
        e.data?.what === "reviews" &&
        e.data?.business === business?.id
      ) {
        load();
      }
    };
    window.addEventListener("message", listener);
    return () => window.removeEventListener("message", listener);
  }, [load, business?.id]);

  if (!business) {
    return (
      <AppTemplate className="flex flex-col">
        <div className="flex items-center gap-2 px-4 pt-10 pb-3 shrink-0">
          <button onClick={() => setPage("main")} className="back-btn shrink-0">
            <FiArrowLeft />
          </button>
        </div>
      </AppTemplate>
    );
  }

  const accent = accentOf(business.color);
  const ownReview = reviews.find((r) => r.isOwn);

  const submit = async () => {
    if (myRating < 1 || sending) return;
    setSending(true);
    const res = await apiSaveReview(business.id, myRating, myText.trim());
    setSending(false);
    if (res.ok) {
      setWriting(false);
      if (res.reviews) {
        setReviews(res.reviews);
        setRating(res.rating);
      } else {
        load();
      }
    }
  };

  const removeOwn = async () => {
    const res = await apiDeleteReview(business.id);
    if (res.ok) {
      setMyRating(0);
      setMyText("");
      setWriting(false);
      if (res.reviews) {
        setReviews(res.reviews);
        setRating(res.rating);
      } else {
        load();
      }
    }
  };

  return (
    <AppTemplate className="flex flex-col">
      <div className="flex items-center gap-2 px-4 pt-10 pb-3 shrink-0">
        <button
          onClick={() => setPage("detail", { id: business.id })}
          className="back-btn shrink-0"
        >
          <FiArrowLeft />
        </button>
        <span className="text-sm font-bold flex-1">Bewertungen</span>
      </div>

      <div className="flex-1 overflow-auto px-4 pb-6 space-y-2.5">
        {/* Zusammenfassung */}
        <div className="rounded-2xl p-4 bg-white dark:bg-zinc-800 shadow-sm ring-1 ring-black/5 dark:ring-white/10 flex items-center gap-4">
          <div className="text-center">
            <div className="text-3xl font-bold leading-none">
              {rating && rating.count > 0 ? rating.average.toFixed(1) : "–"}
            </div>
            <Stars rating={rating?.average || 0} size={11} className="mt-1.5" />
          </div>
          <div className="flex-1">
            <p className="text-xs font-semibold">{business.label}</p>
            <p className="text-[10px] text-zinc-400 mt-0.5">
              {rating?.count || 0} {rating?.count === 1 ? "Bewertung" : "Bewertungen"}
            </p>
          </div>
        </div>

        {/* Eigene Bewertung schreiben */}
        {business.canReview && !writing && (
          <button
            onClick={() => setWriting(true)}
            className={`w-full py-2.5 rounded-2xl text-xs font-bold text-white shadow-lg transition-all active:scale-[0.98] ${accent.btn}`}
          >
            {ownReview ? "Meine Bewertung bearbeiten" : "Bewertung schreiben"}
          </button>
        )}

        {business.canReview && writing && (
          <div className="rounded-2xl p-3.5 bg-white dark:bg-zinc-800 shadow-sm ring-1 ring-black/5 dark:ring-white/10">
            <p className="text-xs font-bold mb-2">
              {ownReview ? "Bewertung bearbeiten" : "Wie war deine Erfahrung?"}
            </p>

            {/* Sterne-Auswahl */}
            <div className="flex gap-1.5 mb-2.5">
              {[1, 2, 3, 4, 5].map((i) => (
                <button
                  key={i}
                  onClick={() => setMyRating(i)}
                  className="transition-transform active:scale-90"
                >
                  <FiStar
                    size={22}
                    className={
                      i <= myRating
                        ? "text-amber-400 fill-amber-400"
                        : "text-zinc-300 dark:text-zinc-600"
                    }
                  />
                </button>
              ))}
            </div>

            <TextareaAutosize
              value={myText}
              onChange={(e) => setMyText(e.target.value)}
              maxLength={500}
              minRows={3}
              placeholder="Erzähl anderen von deiner Erfahrung (optional)"
              className="w-full bg-black/5 dark:bg-white/10 rounded-xl px-3 py-2 outline-none text-xs resize-none placeholder-zinc-400 leading-snug"
            />

            <div className="flex gap-2 mt-2">
              <button
                onClick={() => setWriting(false)}
                className="flex-1 py-2 rounded-xl text-xs font-bold bg-black/5 dark:bg-white/10 text-zinc-500 dark:text-zinc-300 transition-all active:scale-[0.98]"
              >
                Abbrechen
              </button>
              <button
                onClick={submit}
                disabled={myRating < 1 || sending}
                className={`flex-1 py-2 rounded-xl text-xs font-bold text-white flex items-center justify-center gap-1.5 transition-all active:scale-[0.98] disabled:opacity-40 ${accent.btn}`}
              >
                <FiSend size={11} />
                Absenden
              </button>
            </div>
          </div>
        )}

        {/* Liste */}
        {reviews.length === 0 ? (
          <div className="flex flex-col items-center justify-center text-center text-zinc-400 gap-2 py-10">
            <p className="text-sm">Noch keine Bewertungen</p>
            {business.canReview && (
              <p className="text-[10px]">Sei der Erste und teile deine Erfahrung!</p>
            )}
          </div>
        ) : (
          reviews.map((review) => (
            <div
              key={review.id}
              className={`rounded-2xl p-3.5 bg-white dark:bg-zinc-800 shadow-sm ring-1 ${
                review.isOwn
                  ? `${accent.ring} ring-2`
                  : "ring-black/5 dark:ring-white/10"
              }`}
            >
              <div className="flex items-center gap-2">
                <span className="text-xs font-semibold flex-1">
                  {review.authorName}
                  {review.isOwn && (
                    <span className="text-[9px] font-semibold text-zinc-400 ml-1.5">(Du)</span>
                  )}
                </span>
                {review.isOwn && (
                  <button
                    onClick={removeOwn}
                    className="h-6 w-6 rounded-full bg-black/5 dark:bg-white/10 flex items-center justify-center text-red-500 transition-all active:scale-95"
                    title="Bewertung löschen"
                  >
                    <FiTrash2 size={10} />
                  </button>
                )}
              </div>
              <div className="flex items-center gap-2 mt-1">
                <Stars rating={review.rating} size={11} />
                <span className="text-[10px] text-zinc-400">{timeAgo(review.updatedAt)}</span>
              </div>
              {review.content && (
                <p className="text-xs text-zinc-500 dark:text-zinc-400 leading-snug mt-1.5 whitespace-pre-wrap">
                  {review.content}
                </p>
              )}
            </div>
          ))
        )}
      </div>
    </AppTemplate>
  );
};

export default Reviews;
