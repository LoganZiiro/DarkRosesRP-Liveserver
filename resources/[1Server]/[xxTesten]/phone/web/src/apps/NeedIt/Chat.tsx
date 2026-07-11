import { FC, useEffect, useRef, useState } from "react";
import { FiChevronLeft, FiSend, FiTag } from "react-icons/fi";
import { Modal } from "../../components/AppTemplate";
import { post } from "../../lib/post";
import { Spinner } from "./components";
import { Listing, Message, asArray, money } from "./lib";
import { useNeedIt } from "./index";

interface ChatData {
  id: number;
  role: "buyer" | "seller";
  partnerName: string;
  listing?: Listing;
  messages: Message[];
}

const STATUS_LABELS: { [key: string]: string } = {
  pending: "Offen",
  accepted: "Angenommen",
  declined: "Abgelehnt",
  expired: "Abgelaufen",
};

const Chat: FC<{ id: number }> = ({ id }) => {
  const { setPage, refreshTick, showToast } = useNeedIt();

  const [data, setData] = useState<ChatData | null>(null);
  const [loading, setLoading] = useState(true);
  const [text, setText] = useState("");
  const [busy, setBusy] = useState(false);

  const [counterFor, setCounterFor] = useState<number | null>(null);
  const [counterAmount, setCounterAmount] = useState("");
  const [offerOpen, setOfferOpen] = useState(false);
  const [offerAmount, setOfferAmount] = useState("");

  const bottomRef = useRef<HTMLDivElement>(null);

  const load = (silent?: boolean) => {
    if (!silent) setLoading(true);
    post("needit:getMessages", { id })
      .then((result: any) => {
        if (result && !result.error) {
          setData({ ...result, messages: asArray<Message>(result.messages) });
        }
      })
      .catch(() => {})
      .finally(() => setLoading(false));
  };

  useEffect(() => load(), [id]);
  useEffect(() => load(true), [refreshTick]);

  useEffect(() => {
    bottomRef.current?.scrollIntoView({ behavior: "auto" });
  }, [data?.messages?.length, loading]);

  const send = () => {
    const content = text.trim();
    if (!content || busy) return;
    setBusy(true);
    post("needit:sendMessage", { conversationId: id, content })
      .then((result: any) => {
        if (result?.error) showToast(result.error, true);
        else setText("");
        load(true);
      })
      .catch(() => {})
      .finally(() => setBusy(false));
  };

  const respond = (messageId: number, action: string, amount?: number) => {
    if (busy) return;
    setBusy(true);
    post("needit:respondOffer", { messageId, action, amount })
      .then((result: any) => {
        if (result?.error) {
          showToast(result.error, true);
        } else if (result?.sold) {
          showToast("Verkauf abgeschlossen!");
        } else if (result?.reserved) {
          showToast("Angebot angenommen – der Käufer schließt den Kauf ab.");
        }
        setCounterFor(null);
        setCounterAmount("");
        load(true);
      })
      .catch(() => showToast("Etwas ist schiefgelaufen.", true))
      .finally(() => setBusy(false));
  };

  const makeOffer = () => {
    if (!data?.listing || busy || !offerAmount) return;
    setBusy(true);
    post("needit:makeOffer", { id: data.listing.id, amount: Number(offerAmount) })
      .then((result: any) => {
        if (result?.error) showToast(result.error, true);
        else {
          showToast("Preisvorschlag gesendet!");
          setOfferOpen(false);
          setOfferAmount("");
        }
        load(true);
      })
      .catch(() => {})
      .finally(() => setBusy(false));
  };

  if (loading || !data) {
    return (
      <div className="absolute inset-0 flex flex-col pt-10">
        <Spinner />
      </div>
    );
  }

  const canOffer =
    data.role === "buyer" &&
    data.listing &&
    data.listing.type === "direct" &&
    data.listing.status === "active";

  return (
    <div className="absolute inset-0 flex flex-col">
      {/* Kopf */}
      <div className="shrink-0 flex items-center gap-2 px-3 pt-8 pb-2 border-b border-black/10 dark:border-white/10">
        <button onClick={() => setPage({ page: "messages" })} className="back-btn">
          <FiChevronLeft />
        </button>
        <button
          className="flex-1 min-w-0 text-left"
          onClick={() =>
            data.listing && setPage({ page: "detail", id: data.listing.id })
          }
        >
          <p className="text-sm font-bold truncate">{data.partnerName}</p>
          <p className="text-[0.6rem] opacity-50 truncate">
            {data.listing
              ? `${data.listing.title} • ${money(data.listing.price)}`
              : "Anzeige"}
          </p>
        </button>
      </div>

      {/* Nachrichten */}
      <div className="flex-1 overflow-y-auto scrollbar-hide px-3 py-2 space-y-1.5">
        {data.messages.map((message) => {
          // Systemnachricht
          if (message.sender === "system") {
            return (
              <div key={message.id} className="text-center">
                <span className="inline-block text-[0.6rem] opacity-60 bg-black/5 dark:bg-white/10 rounded-full px-2.5 py-1">
                  {message.content}
                </span>
              </div>
            );
          }

          const isMe = message.sender === data.role;
          const isOffer = message.type === "offer" || message.type === "counter";

          // Angebots-Karte
          if (isOffer) {
            const canRespond =
              message.status === "pending" &&
              !isMe &&
              data.listing &&
              (data.listing.status === "active" || data.listing.status === "reserved");

            return (
              <div
                key={message.id}
                className={`flex ${isMe ? "justify-end" : "justify-start"}`}
              >
                <div
                  className={`max-w-[85%] rounded-xl p-2.5 ring-1 ${
                    message.status === "pending"
                      ? "bg-emerald-500/10 ring-emerald-500/40"
                      : "bg-black/5 dark:bg-white/5 ring-black/10 dark:ring-white/10"
                  }`}
                >
                  <p className="text-[0.6rem] font-bold opacity-50 uppercase tracking-wider">
                    {message.type === "counter" ? "Gegenangebot" : "Preisvorschlag"}
                  </p>
                  <p className="text-lg font-extrabold text-emerald-600 dark:text-emerald-400">
                    {money(message.amount)}
                  </p>
                  <span
                    className={`inline-block text-[0.55rem] font-semibold rounded-full px-1.5 py-0.5 mt-0.5 ${
                      message.status === "pending"
                        ? "bg-amber-500/15 text-amber-600 dark:text-amber-400"
                        : message.status === "accepted"
                        ? "bg-emerald-500/15 text-emerald-600 dark:text-emerald-400"
                        : "bg-zinc-500/15 text-zinc-500"
                    }`}
                  >
                    {STATUS_LABELS[message.status || "pending"]}
                  </span>

                  {canRespond && (
                    <div className="mt-2 space-y-1">
                      <div className="flex gap-1">
                        <button
                          disabled={busy}
                          onClick={() => respond(message.id, "accept")}
                          className="flex-1 rounded-lg py-1.5 text-[0.65rem] font-bold bg-emerald-500 hover:bg-emerald-400 text-white transition-colors"
                        >
                          Annehmen
                        </button>
                        <button
                          disabled={busy}
                          onClick={() => respond(message.id, "decline")}
                          className="flex-1 rounded-lg py-1.5 text-[0.65rem] font-bold bg-red-500/80 hover:bg-red-500 text-white transition-colors"
                        >
                          Ablehnen
                        </button>
                      </div>

                      {counterFor === message.id ? (
                        <div className="flex gap-1">
                          <input
                            type="number"
                            value={counterAmount}
                            onChange={(e) => setCounterAmount(e.target.value)}
                            placeholder="Betrag in $"
                            className="input !rounded-lg !py-1 text-xs"
                          />
                          <button
                            disabled={busy || !counterAmount}
                            onClick={() =>
                              respond(message.id, "counter", Number(counterAmount))
                            }
                            className="shrink-0 rounded-lg px-2.5 text-[0.65rem] font-bold bg-amber-500 hover:bg-amber-400 text-white transition-colors disabled:opacity-40"
                          >
                            Senden
                          </button>
                        </div>
                      ) : (
                        <button
                          disabled={busy}
                          onClick={() => setCounterFor(message.id)}
                          className="w-full rounded-lg py-1.5 text-[0.65rem] font-bold bg-black/10 dark:bg-white/10 hover:bg-black/20 dark:hover:bg-white/20 transition-colors"
                        >
                          Gegenangebot machen
                        </button>
                      )}
                    </div>
                  )}
                </div>
              </div>
            );
          }

          // Text-Nachricht
          return (
            <div
              key={message.id}
              className={`flex ${isMe ? "justify-end" : "justify-start"}`}
            >
              <div
                className={`max-w-[80%] rounded-2xl px-3 py-1.5 text-xs break-words ${
                  isMe
                    ? "bg-emerald-500 text-white rounded-br-md"
                    : "bg-black/5 dark:bg-white/10 rounded-bl-md"
                }`}
              >
                {message.content}
              </div>
            </div>
          );
        })}
        <div ref={bottomRef} />
      </div>

      {/* Eingabe */}
      <div className="shrink-0 flex items-center gap-1.5 px-3 pb-6 pt-2 border-t border-black/10 dark:border-white/10">
        {canOffer && (
          <button
            onClick={() => setOfferOpen(true)}
            className="shrink-0 w-8 h-8 rounded-full bg-emerald-500/15 text-emerald-500 flex items-center justify-center"
          >
            <FiTag />
          </button>
        )}
        <input
          value={text}
          onChange={(e) => setText(e.target.value)}
          onKeyDown={(e) => e.key === "Enter" && send()}
          placeholder="Nachricht schreiben..."
          className="input !rounded-full !py-1.5 text-xs"
        />
        <button
          disabled={busy || !text.trim()}
          onClick={send}
          className="shrink-0 w-8 h-8 rounded-full bg-emerald-500 hover:bg-emerald-400 text-white flex items-center justify-center transition-colors disabled:opacity-40"
        >
          <FiSend className="text-sm" />
        </button>
      </div>

      {/* Preisvorschlag-Modal */}
      <Modal isOpen={offerOpen} close={() => setOfferOpen(false)}>
        <p className="font-bold text-sm mb-2">Preis vorschlagen</p>
        <input
          type="number"
          value={offerAmount}
          onChange={(e) => setOfferAmount(e.target.value)}
          placeholder="Betrag in $"
          className="input !rounded-lg text-sm"
        />
        <button
          disabled={busy || !offerAmount}
          onClick={makeOffer}
          className="btn-2 mt-2 !py-2 text-sm font-bold bg-emerald-500 hover:bg-emerald-400 text-white disabled:opacity-40"
        >
          Vorschlag senden
        </button>
      </Modal>
    </div>
  );
};

export default Chat;
