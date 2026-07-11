import { FC, useEffect, useState } from "react";
import {
  FaAngleLeft,
  FaGamepad,
  FaPen,
  FaStar,
  FaThLarge,
  FaTrashAlt,
} from "react-icons/fa";
import AppTemplate, { Modal } from "../../components/AppTemplate";
import { IPageElement } from "../../components/Pages";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";
import { BalanceChip, PillButton, StarPicker, Stars } from "./components";
import {
  formatCurrency,
  formatDate,
  getDistribution,
  getPrice,
  IReview,
  isGame,
} from "./lib";
import { useStore } from "./index";

const AppDetail: FC<IPageElement> = ({ setPage, args }) => {
  const { locales } = useCore();
  const {
    apps,
    installed,
    ratings,
    balanceEnabled,
    uninstall,
    updateRatings,
  } = useStore();

  const app = apps.find((a) => a.id === args?.appId);
  const [reviews, setReviews] = useState<IReview[]>([]);
  const [reviewOpen, setReviewOpen] = useState(false);

  useEffect(() => {
    if (!app) return;
    post("appstore:getReviews", { app: app.id }).then((data: any) => {
      setReviews(Array.isArray(data?.reviews) ? data.reviews : []);
      if (data?.ratings) updateRatings(data.ratings);
    });
  }, []);

  if (!app) return null;

  const price = getPrice(app);
  const isInstalled = installed.includes(app.id);
  const rating = ratings?.[app.id];
  const ownReview = reviews.find((r) => r.own);
  const categoryLabel = isGame(app)
    ? locales?.storeCategoryGame || "Spiel"
    : locales?.storeCategoryApp || "App";

  const onReviewsChanged = (data: any) => {
    setReviews(Array.isArray(data?.reviews) ? data.reviews : []);
    if (data?.ratings) updateRatings(data.ratings);
  };

  return (
    <AppTemplate className="flex flex-col pt-10">
      <header className="flex items-center justify-between px-4 pb-1">
        <button
          onClick={() => setPage("main")}
          className="flex items-center gap-0.5 text-blue-500 font-medium text-sm outline-none"
        >
          <FaAngleLeft className="text-lg" />
          {locales?.appstoreTitle || "App Store"}
        </button>
        <BalanceChip />
      </header>

      <div className="flex-1 overflow-y-auto px-5 pb-10 pt-2">
        {/* Kopfbereich */}
        <div className="flex gap-4">
          <img
            src={`./apps/${app.id}.svg`}
            className="w-20 h-20 shrink-0 rounded-2xl shadow-md"
          />
          <div className="flex flex-col justify-between min-w-0 py-0.5">
            <div>
              <h1 className="text-xl font-bold leading-tight truncate">
                {app.name}
              </h1>
              {app.publisher && (
                <p className="text-sm opacity-60 truncate">{app.publisher}</p>
              )}
            </div>
            <div className="flex items-center gap-2">
              <PillButton app={app} />
              {isInstalled && app.id !== "appstore" && (
                <button
                  onClick={() => uninstall(app.id)}
                  className="flex items-center justify-center w-7 h-7 rounded-full bg-black/5 dark:bg-white/10 text-red-500 hover:bg-red-500/10 transition-colors outline-none"
                >
                  <FaTrashAlt className="text-xs" />
                </button>
              )}
            </div>
          </div>
        </div>

        {/* Info-Leiste */}
        <div className="flex justify-around border-y border-black/5 dark:border-white/10 py-3 my-4 text-center select-none">
          <div className="flex-1">
            <p className="text-sm font-bold">
              {rating && rating.count > 0 ? rating.average.toFixed(1) : "–"}
            </p>
            <div className="flex justify-center text-[0.55rem] text-amber-400 mt-0.5">
              <Stars value={rating?.average || 0} />
            </div>
            <p className="text-[0.6rem] opacity-50 mt-0.5">
              {rating?.count || 0} {locales?.storeRatings || "Bewertungen"}
            </p>
          </div>
          <div className="flex-1 border-x border-black/5 dark:border-white/10">
            <p className="text-sm font-bold flex justify-center mt-0.5">
              {isGame(app) ? <FaGamepad /> : <FaThLarge />}
            </p>
            <p className="text-[0.6rem] opacity-50 mt-1.5">
              {locales?.storeCategory || "Kategorie"}: {categoryLabel}
            </p>
          </div>
          <div className="flex-1">
            <p className="text-sm font-bold">
              {balanceEnabled && price > 0
                ? formatCurrency(price)
                : locales?.storeFree || "Gratis"}
            </p>
            <p className="text-[0.6rem] opacity-50 mt-2">
              {locales?.storePrice || "Preis"}
            </p>
          </div>
        </div>

        {/* Beschreibung */}
        {app.description && (
          <p className="text-sm opacity-80 leading-relaxed">{app.description}</p>
        )}

        {/* Bewertungen */}
        <h2 className="font-bold mt-5 mb-2 select-none">
          {locales?.storeRatings || "Bewertungen"}
        </h2>

        <RatingSummaryBlock reviews={reviews} rating={rating} />

        {isInstalled ? (
          <button
            onClick={() => setReviewOpen(true)}
            className="w-full mt-3 py-2 rounded-xl bg-blue-500/10 text-blue-500 font-medium text-sm flex items-center justify-center gap-2 hover:bg-blue-500/20 transition-colors outline-none select-none"
          >
            <FaPen className="text-xs" />
            {ownReview
              ? locales?.storeEditReview || "Bewertung bearbeiten"
              : locales?.storeWriteReview || "Bewertung schreiben"}
          </button>
        ) : (
          <p className="text-xs opacity-40 text-center mt-3 select-none">
            {locales?.storeReviewInstallFirst ||
              "Installiere die App, um sie zu bewerten"}
          </p>
        )}

        <div className="mt-3 space-y-2">
          {reviews.map((review) => (
            <ReviewCard
              key={review.id}
              review={review}
              onEdit={() => setReviewOpen(true)}
            />
          ))}
        </div>
      </div>

      <ReviewModal
        isOpen={reviewOpen}
        close={() => setReviewOpen(false)}
        appId={app.id}
        ownReview={ownReview}
        onChanged={onReviewsChanged}
      />
    </AppTemplate>
  );
};

// Durchschnitt + Verteilungs-Balken
const RatingSummaryBlock: FC<{
  reviews: IReview[];
  rating?: { count: number; average: number };
}> = ({ reviews, rating }) => {
  const { locales } = useCore();

  if (!rating || rating.count < 1) {
    return (
      <p className="text-xs opacity-40 select-none">
        {locales?.storeNoRatings || "Noch keine Bewertungen"}
      </p>
    );
  }

  const dist = getDistribution(reviews);
  const total = Math.max(
    dist.reduce((a, b) => a + b, 0),
    1
  );

  return (
    <div className="flex items-center gap-4 select-none">
      <div className="text-center shrink-0">
        <p className="text-4xl font-bold leading-none">
          {rating.average.toFixed(1)}
        </p>
        <p className="text-[0.65rem] opacity-50 mt-1">von 5</p>
      </div>
      <div className="flex-1">
        {[5, 4, 3, 2, 1].map((stars) => (
          <div key={stars} className="flex items-center gap-1.5">
            <span className="text-[0.6rem] opacity-50 w-2 text-right">
              {stars}
            </span>
            <FaStar className="text-[0.5rem] opacity-50" />
            <div className="flex-1 h-1 rounded-full bg-black/10 dark:bg-white/10 overflow-hidden">
              <div
                className="h-full rounded-full bg-amber-400"
                style={{ width: `${(dist[stars - 1] / total) * 100}%` }}
              />
            </div>
          </div>
        ))}
        <p className="text-[0.65rem] opacity-50 text-right mt-1">
          {rating.count} {locales?.storeRatings || "Bewertungen"}
        </p>
      </div>
    </div>
  );
};

const ReviewCard: FC<{ review: IReview; onEdit: () => void }> = ({
  review,
  onEdit,
}) => {
  const { locales } = useCore();

  return (
    <div
      className={`rounded-xl p-3 ${
        review.own
          ? "bg-blue-500/10 border border-blue-500/20"
          : "bg-black/5 dark:bg-white/5"
      }`}
    >
      <div className="flex items-center justify-between gap-2">
        <p className="text-sm font-semibold truncate">
          {review.own ? locales?.storeYourReview || "Deine Bewertung" : review.author}
        </p>
        <div className="flex items-center gap-2 shrink-0">
          <p className="text-[0.6rem] opacity-50">
            {formatDate(review.timestamp)}
          </p>
          {review.own && (
            <button
              onClick={onEdit}
              className="text-blue-500 text-[0.65rem] outline-none"
            >
              <FaPen />
            </button>
          )}
        </div>
      </div>
      <Stars
        value={review.rating}
        className="text-amber-400 text-[0.6rem] mt-1"
      />
      {review.review && (
        <p className="text-xs opacity-80 mt-1.5 break-words whitespace-pre-wrap">
          {review.review}
        </p>
      )}
    </div>
  );
};

// Modal: Bewertung schreiben / bearbeiten / loeschen
const ReviewModal: FC<{
  isOpen: boolean;
  close: () => void;
  appId: string;
  ownReview?: IReview;
  onChanged: (data: any) => void;
}> = ({ isOpen, close, appId, ownReview, onChanged }) => {
  const { locales } = useCore();
  const [rating, setRating] = useState(0);
  const [text, setText] = useState("");
  const [saving, setSaving] = useState(false);

  useEffect(() => {
    if (isOpen) {
      setRating(ownReview?.rating || 0);
      setText(ownReview?.review || "");
    }
  }, [isOpen]);

  const submit = () => {
    if (rating < 1 || saving) return;
    setSaving(true);
    post("appstore:submitReview", { app: appId, rating, review: text.trim() })
      .then((data: any) => {
        onChanged(data);
        close();
      })
      .finally(() => setSaving(false));
  };

  const remove = () => {
    if (saving) return;
    setSaving(true);
    post("appstore:deleteReview", { app: appId })
      .then((data: any) => {
        onChanged(data);
        close();
      })
      .finally(() => setSaving(false));
  };

  return (
    <Modal isOpen={isOpen} close={close}>
      <p className="font-medium select-none">
        {ownReview
          ? locales?.storeEditReview || "Bewertung bearbeiten"
          : locales?.storeWriteReview || "Bewertung schreiben"}
      </p>

      <StarPicker value={rating} onChange={setRating} />

      <textarea
        className="input resize-none !rounded-md text-sm"
        rows={3}
        maxLength={500}
        value={text}
        onChange={(e) => setText(e.target.value)}
        placeholder={
          locales?.storeReviewPlaceholder || "Wie gefällt dir die App? (optional)"
        }
      />

      <div className="flex gap-2 mt-2">
        {ownReview && (
          <button
            onClick={remove}
            disabled={saving}
            className="flex items-center justify-center w-10 rounded-md bg-red-500/10 text-red-500 hover:bg-red-500/20 transition-colors outline-none disabled:opacity-50"
          >
            <FaTrashAlt className="text-sm" />
          </button>
        )}
        <button
          onClick={submit}
          disabled={rating < 1 || saving}
          className="flex-1 py-2 rounded-md bg-blue-500 hover:bg-blue-600 text-white font-medium text-sm transition-colors outline-none disabled:opacity-40 disabled:cursor-not-allowed select-none"
        >
          {locales?.storeReviewSave || "Absenden"}
        </button>
      </div>
    </Modal>
  );
};

export default AppDetail;
