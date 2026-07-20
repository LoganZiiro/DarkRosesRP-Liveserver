import { FC, useEffect, useRef, useState } from "react";
import { FaCarSide, FaGavel } from "react-icons/fa";
import {
  FiBox,
  FiChevronLeft,
  FiMapPin,
  FiMessageCircle,
  FiShoppingCart,
  FiTag,
  FiUser,
  FiX,
} from "react-icons/fi";
import { Modal } from "../../components/AppTemplate";
import { post } from "../../lib/post";
import { Countdown, ListingImage, Spinner, StatusBadge, TypeBadge } from "./components";
import { Listing, asArray, money, timeAgo } from "./lib";
import { useNeedIt } from "./index";

const Detail: FC<{ id: number }> = ({ id }) => {
  const { setPage, config, refreshTick, showToast } = useNeedIt();

  const [listing, setListing] = useState<Listing | null>(null);
  const [loading, setLoading] = useState(true);
  const [loadedAt, setLoadedAt] = useState(Date.now());
  const [busy, setBusy] = useState(false);

  const [bidAmount, setBidAmount] = useState("");
  const [offerOpen, setOfferOpen] = useState(false);
  const [offerAmount, setOfferAmount] = useState("");
  const [confirmBuy, setConfirmBuy] = useState(false);

  const [nearPoint, setNearPoint] = useState(false);
  const statusPoll = useRef<any>(null);

  const load = (silent?: boolean) => {
    if (!silent) setLoading(true);
    post("needit:getListing", { id })
      .then((data: any) => {
        if (data?.listing) {
          setListing(data.listing);
          setLoadedAt(Date.now());
        }
      })
      .catch(() => {})
      .finally(() => setLoading(false));
  };

  useEffect(() => load(), [id]);
  useEffect(() => load(true), [refreshTick]);

  // Am Punkt? Nur pollen, wenn Abholen/Zurückholen ansteht
  const needsPickup =
    listing &&
    listing.escrowState === "held" &&
    ((listing.status === "sold" && listing.boughtByMe) ||
      ((listing.status === "cancelled" || listing.status === "expired") && listing.mine));

  useEffect(() => {
    if (!needsPickup) {
      if (statusPoll.current) clearInterval(statusPoll.current);
      return;
    }

    const check = () =>
      post("needit:getStatus")
        .then((data: any) => setNearPoint(!!data?.nearPoint))
        .catch(() => {});

    check();
    statusPoll.current = setInterval(check, 3000);
    return () => clearInterval(statusPoll.current);
  }, [needsPickup]);

  const run = (endpoint: string, payload: any, onOk?: (result: any) => void) => {
    if (busy) return;
    setBusy(true);
    post(endpoint, payload)
      .then((result: any) => {
        if (result?.error) {
          showToast(result.error, true);
        } else {
          onOk && onOk(result);
        }
        load(true);
      })
      .catch(() => showToast("Etwas ist schiefgelaufen.", true))
      .finally(() => setBusy(false));
  };

  if (loading || !listing) {
    return (
      <div className="absolute inset-0 flex flex-col pt-10">
        <Spinner />
      </div>
    );
  }

  const categoryLabel =
    config.categories.find((cat) => cat.id === listing.category)?.label ||
    listing.category;

  const items = asArray(listing.items);
  const bids = asArray(listing.bids);
  const auctionRunning = listing.type === "auction" && listing.status === "active";

  return (
    <div className="absolute inset-0 flex flex-col">
      {/* Kopf */}
      <div className="shrink-0 flex items-center gap-2 px-3 pt-8 pb-2">
        <button onClick={() => setPage({ page: "feed" })} className="back-btn">
          <FiChevronLeft />
        </button>
        <p className="flex-1 text-sm font-bold truncate">{listing.title}</p>
        <StatusBadge listing={listing} />
      </div>

      <div className="flex-1 overflow-y-auto scrollbar-hide px-3 pb-3 space-y-2.5">
        {/* Bild */}
        <ListingImage
          listing={listing}
          className="w-full h-36 rounded-xl overflow-hidden"
        />

        {/* Titel + Preis */}
        <div>
          <div className="flex items-center gap-1.5">
            <TypeBadge type={listing.type} />
            <span className="text-[0.6rem] opacity-50">{categoryLabel}</span>
            <span className="text-[0.6rem] opacity-50 ml-auto">
              {timeAgo(listing.createdAt)}
            </span>
          </div>
          <h2 className="text-base font-bold mt-1 leading-snug">{listing.title}</h2>

          {listing.type === "auction" ? (
            <div className="flex items-end justify-between mt-1">
              <div>
                <p className="text-[0.6rem] opacity-50">
                  {listing.highestBid ? "Höchstes Gebot" : "Startpreis"}
                </p>
                <p className="text-xl font-extrabold text-emerald-600 dark:text-emerald-400">
                  {money(listing.highestBid ?? listing.price)}
                </p>
                <p className="text-[0.6rem] opacity-50">
                  {listing.bidCount || 0} Gebote
                  {listing.highestBidderMe && " • Du bist Höchstbietender!"}
                </p>
              </div>
              {auctionRunning && (
                <Countdown
                  endsIn={listing.endsIn || 0}
                  loadedAt={loadedAt}
                  onExpired={() => load(true)}
                  className="text-sm"
                />
              )}
            </div>
          ) : (
            <p className="text-xl font-extrabold text-emerald-600 dark:text-emerald-400 mt-1">
              {listing.type === "ad" && listing.price === 0 ? "VB" : money(listing.price)}
              {listing.type === "ad" && listing.price > 0 && (
                <span className="text-xs font-semibold opacity-50"> VB</span>
              )}
            </p>
          )}
        </div>

        {/* Verkaeufer */}
        <div className="flex items-center gap-2 rounded-xl p-2 bg-black/5 dark:bg-white/5">
          <div className="w-8 h-8 rounded-full bg-emerald-500/15 text-emerald-500 flex items-center justify-center">
            <FiUser />
          </div>
          <div className="min-w-0">
            <p className="text-xs font-semibold truncate">{listing.sellerName}</p>
            <p className="text-[0.6rem] opacity-50">Verkäufer</p>
          </div>
        </div>

        {/* Beschreibung */}
        {listing.description && (
          <div className="rounded-xl p-2.5 bg-black/5 dark:bg-white/5">
            <p className="text-[0.65rem] font-bold opacity-50 uppercase tracking-wider mb-1">
              Beschreibung
            </p>
            <p className="text-xs whitespace-pre-wrap break-words">
              {listing.description}
            </p>
          </div>
        )}

        {/* Inhalt: Items / Fahrzeug */}
        {(items.length > 0 || listing.vehicle) && (
          <div className="rounded-xl p-2.5 bg-black/5 dark:bg-white/5">
            <p className="text-[0.65rem] font-bold opacity-50 uppercase tracking-wider mb-1">
              Im Angebot enthalten
            </p>

            {items.map((item: any, index: number) => (
              <div key={index} className="flex items-center gap-2 py-1">
                <FiBox className="text-emerald-500 shrink-0" />
                <span className="text-xs font-medium flex-1 truncate">{item.label}</span>
                <span className="text-xs font-bold">{item.amount}x</span>
              </div>
            ))}

            {listing.vehicle && (
              <div className="flex items-center gap-2 py-1">
                <FaCarSide className="text-emerald-500 shrink-0" />
                <span className="text-xs font-medium flex-1 truncate">
                  {listing.vehicle.label}
                </span>
                <span className="text-[0.6rem] font-mono opacity-60">
                  {listing.vehicle.plate}
                </span>
              </div>
            )}

            <p className="text-[0.6rem] opacity-40 mt-1">
              Die Ware liegt sicher am Need it ? Handelspunkt.
            </p>
          </div>
        )}

        {/* Gebotsliste */}
        {listing.type === "auction" && bids.length > 0 && (
          <div className="rounded-xl p-2.5 bg-black/5 dark:bg-white/5">
            <p className="text-[0.65rem] font-bold opacity-50 uppercase tracking-wider mb-1">
              Gebote
            </p>
            {bids.map((bid: any, index: number) => (
              <div key={index} className="flex items-center gap-2 py-0.5">
                <FaGavel
                  className={`shrink-0 text-xs ${
                    index === 0 ? "text-amber-500" : "opacity-30"
                  }`}
                />
                <span className="text-xs flex-1 truncate">{bid.bidder_name}</span>
                <span className={`text-xs font-bold ${index === 0 ? "text-emerald-500" : ""}`}>
                  {money(bid.amount)}
                </span>
              </div>
            ))}
          </div>
        )}

        {/* Abholung / Rueckholung */}
        {needsPickup && (
          <div className="rounded-xl p-2.5 bg-emerald-500/10 ring-1 ring-emerald-500/30">
            <p className="text-xs font-semibold flex items-center gap-1.5">
              <FiMapPin className="text-emerald-500" />
              {listing.mine ? "Ware zurückholen" : "Ware abholen"}
            </p>
            <p className="text-[0.65rem] opacity-60 mt-0.5">
              {nearPoint
                ? "Du bist am Handelspunkt."
                : "Gehe zu einem Need it ? Handelspunkt (grüner Blip auf der Karte)."}
            </p>
            <button
              disabled={!nearPoint || busy}
              onClick={() =>
                run(listing.mine ? "needit:reclaim" : "needit:pickup", { id }, () =>
                  showToast(listing.mine ? "Ware zurückgeholt!" : "Ware abgeholt!")
                )
              }
              className="btn-2 mt-2 !py-2 text-sm font-bold bg-emerald-500 hover:bg-emerald-400 text-white disabled:opacity-40 disabled:cursor-not-allowed"
            >
              {listing.mine ? "Jetzt zurückholen" : "Jetzt abholen"}
            </button>
          </div>
        )}

        {/* Aktionen: fremde Anzeige */}
        {!listing.mine && listing.status === "active" && (
          <div className="space-y-1.5">
            {listing.type === "direct" && (
              <>
                <button
                  disabled={busy}
                  onClick={() => {
                    if (!confirmBuy) {
                      setConfirmBuy(true);
                      setTimeout(() => setConfirmBuy(false), 4000);
                      return;
                    }
                    setConfirmBuy(false);
                    run("needit:buyNow", { id }, () =>
                      showToast("Gekauft! Hole deine Ware am Handelspunkt ab.")
                    );
                  }}
                  className={`btn-2 !py-2.5 text-sm font-bold text-white flex items-center justify-center gap-2 ${
                    confirmBuy
                      ? "bg-amber-500 hover:bg-amber-400"
                      : "bg-emerald-500 hover:bg-emerald-400"
                  }`}
                >
                  <FiShoppingCart />
                  {confirmBuy
                    ? `Wirklich für ${money(listing.price)} kaufen?`
                    : `Sofort kaufen • ${money(listing.price)}`}
                </button>
                <button
                  onClick={() => setOfferOpen(true)}
                  className="btn !py-2 text-sm flex items-center justify-center gap-2"
                >
                  <FiTag /> Preis vorschlagen
                </button>
              </>
            )}

            {auctionRunning && (
              <div className="rounded-xl p-2.5 bg-black/5 dark:bg-white/5">
                <p className="text-[0.65rem] font-bold opacity-50 uppercase tracking-wider mb-1.5">
                  Dein Gebot (mind. {money(listing.minBid)})
                </p>
                <div className="flex gap-1.5">
                  <input
                    type="number"
                    value={bidAmount}
                    onChange={(e) => setBidAmount(e.target.value)}
                    placeholder={String(listing.minBid || 0)}
                    className="input !rounded-lg text-sm"
                  />
                  <button
                    disabled={busy || !bidAmount}
                    onClick={() =>
                      run("needit:placeBid", { id, amount: Number(bidAmount) }, () => {
                        setBidAmount("");
                        showToast("Gebot abgegeben!");
                      })
                    }
                    className="btn-2 !w-auto px-3 !py-1.5 text-sm font-bold bg-amber-500 hover:bg-amber-400 text-white disabled:opacity-40"
                  >
                    Bieten
                  </button>
                </div>
                <p className="text-[0.6rem] opacity-40 mt-1">
                  Das Geld wird beim Bieten eingezogen. Wirst du überboten, bekommst du
                  es als Guthaben zurück.
                </p>
              </div>
            )}

            <button
              onClick={() =>
                listing.conversationId
                  ? setPage({ page: "chat", id: listing.conversationId })
                  : run("needit:sendMessage", { listingId: id, content: "Hi! Ich interessiere mich für deine Anzeige." }, (result) =>
                      setPage({ page: "chat", id: result.conversationId })
                    )
              }
              className="btn !py-2 text-sm flex items-center justify-center gap-2"
            >
              <FiMessageCircle />
              {listing.conversationId ? "Zur Unterhaltung" : "Nachricht schreiben"}
            </button>
          </div>
        )}

        {/* Reserviert: Kaeufer schliesst Kauf ab */}
        {!listing.mine && listing.status === "reserved" && listing.acceptedAmount && (
          <button
            disabled={busy}
            onClick={() =>
              run("needit:completePurchase", { id }, () =>
                showToast("Kauf abgeschlossen! Hole deine Ware am Handelspunkt ab.")
              )
            }
            className="btn-2 !py-2.5 text-sm font-bold bg-emerald-500 hover:bg-emerald-400 text-white"
          >
            Kauf abschließen • {money(listing.acceptedAmount)}
          </button>
        )}

        {/* Aktionen: eigene Anzeige */}
        {listing.mine && (listing.status === "active" || listing.status === "reserved") && (
          <div className="space-y-1.5">
            {listing.status === "reserved" && (
              <button
                disabled={busy}
                onClick={() => run("needit:unreserve", { id }, () => showToast("Reservierung aufgehoben."))}
                className="btn !py-2 text-sm"
              >
                Reservierung aufheben
              </button>
            )}
            <button
              disabled={busy || (listing.type === "auction" && (listing.bidCount || 0) > 0)}
              onClick={() =>
                run("needit:cancelListing", { id }, (result) =>
                  showToast(
                    result.reclaim
                      ? "Anzeige zurückgezogen. Hole deine Ware am Handelspunkt ab."
                      : "Anzeige zurückgezogen."
                  )
                )
              }
              className="btn !py-2 text-sm flex items-center justify-center gap-2 !text-red-500 disabled:opacity-40"
            >
              <FiX /> Anzeige zurückziehen
            </button>
            {listing.type === "auction" && (listing.bidCount || 0) > 0 && (
              <p className="text-[0.6rem] opacity-40 text-center">
                Auktionen mit Geboten können nicht abgebrochen werden.
              </p>
            )}
          </div>
        )}

        {/* Verkauft-Info */}
        {listing.status === "sold" && (
          <div className="rounded-xl p-2.5 bg-sky-500/10 text-center">
            <p className="text-xs font-semibold">
              Verkauft für {money(listing.soldPrice)}
              {listing.mine && listing.buyerName ? ` an ${listing.buyerName}` : ""}
            </p>
          </div>
        )}
      </div>

      {/* Preisvorschlag-Modal */}
      <Modal isOpen={offerOpen} close={() => setOfferOpen(false)}>
        <p className="font-bold text-sm mb-2">Preis vorschlagen</p>
        <p className="text-[0.65rem] opacity-50 mb-2">
          Der Verkäufer kann deinen Vorschlag annehmen, ablehnen oder ein
          Gegenangebot machen.
        </p>
        <input
          type="number"
          value={offerAmount}
          onChange={(e) => setOfferAmount(e.target.value)}
          placeholder="Betrag in $"
          className="input !rounded-lg text-sm"
        />
        <button
          disabled={busy || !offerAmount}
          onClick={() =>
            run("needit:makeOffer", { id, amount: Number(offerAmount) }, (result) => {
              setOfferOpen(false);
              setOfferAmount("");
              showToast("Preisvorschlag gesendet!");
              if (result.conversationId) {
                setPage({ page: "chat", id: result.conversationId });
              }
            })
          }
          className="btn-2 mt-2 !py-2 text-sm font-bold bg-emerald-500 hover:bg-emerald-400 text-white disabled:opacity-40"
        >
          Vorschlag senden
        </button>
      </Modal>
    </div>
  );
};

export default Detail;
