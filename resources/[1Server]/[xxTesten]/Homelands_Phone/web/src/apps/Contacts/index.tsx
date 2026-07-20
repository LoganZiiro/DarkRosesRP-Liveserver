import { FC, useEffect, useMemo, useState } from "react";
import { FaPhone, FaPlus, FaSimCard, FaStar, FaUserFriends } from "react-icons/fa";
import { FiMessageCircle, FiShare2 } from "react-icons/fi";
import { useLocation, useNavigate } from "react-router-dom";
import AppTemplate, { AppHeader } from "../../components/AppTemplate";
import Avatar from "../../components/Avatar";
import { IPageElement, Pages } from "../../components/Pages";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";
import { useNuiEvent } from "../../lib/hooks/useNuiEvent";
import FlightModeActive from "../../components/FlightModeActive";
import AddContactPage from "./Add";
import ContactPage from "./Contact";
import SharePage from "./Share";
import { apiGetContacts, apiGetSimStatus, IContact } from "./lib";

const Contacts = () => {
  const location: any = useLocation();
  const [page, setPage] = useState<any>({ page: "main" });
  const { flightMode } = useCore();

  const pages = [
    { name: "main", Element: MainPage },
    { name: "contact", Element: ContactPage },
    { name: "add", Element: AddContactPage },
    { name: "share", Element: SharePage },
  ];

  useEffect(() => {
    if (location.state?.adding || location.state?.contact) {
      if (location.state.adding) {
        setPage({ page: "add", args: { number: location.state.number } });
      } else {
        setPage({
          page: "contact",
          args: location.state.contact,
        });
      }
    }
  }, [location]);

  if (flightMode) return <FlightModeActive />;

  return (
    <AppTemplate>
      <Pages page={page} setPage={setPage} pages={pages} />
    </AppTemplate>
  );
};

const MainPage: FC<IPageElement> = ({ setPage }) => {
  const [contacts, setContacts] = useState<IContact[]>([]);
  const [search, setSearch] = useState("");
  const [activeTab, setActiveTab] = useState<"contacts" | "favorites">(
    "contacts"
  );
  const [hasSim, setHasSim] = useState(true);
  const { locales } = useCore();
  const navigate = useNavigate();

  const loadSimStatus = () => {
    apiGetSimStatus().then((res) => setHasSim(res.hasSim));
  };

  useEffect(() => {
    apiGetContacts().then(setContacts);
    loadSimStatus();
  }, []);

  // SIM eingelegt/gewechselt -> Hinweis aktualisieren
  useNuiEvent("simsUpdated", loadSimStatus);

  const toggleFavorite = async (contactId: string) => {
    try {
      const result = await post("toggleFavorite", { id: contactId });
      setContacts((prev) =>
        prev.map((contact) =>
          contact.id === contactId ? { ...contact, favourite: result } : contact
        )
      );
    } catch (error) {
      console.error("Error toggling favorite:", error);
    }
  };

  const displayed = useMemo(() => {
    let list =
      activeTab === "favorites"
        ? contacts.filter((c) => c.favourite)
        : contacts;

    const value = search.toLowerCase();
    if (value) {
      list = list.filter(
        (c) =>
          c.name.toLowerCase().includes(value) ||
          c.number.toLowerCase().includes(value)
      );
    }

    return [...list].sort((a, b) => a.name.localeCompare(b.name, "de"));
  }, [contacts, activeTab, search]);

  const ownContacts = contacts.filter((c) => !c.default);

  return (
    <AppTemplate className="px-4 pt-10 pb-6 flex flex-col absolute">
      <AppHeader className="flex justify-between items-start !mb-4">
        <div>
          <h1 className="text-3xl font-bold leading-none">
            {locales?.contactsTitle || "Kontakte"}
          </h1>
          <p className="text-xs text-zinc-400 font-normal mt-1">
            {ownContacts.length}{" "}
            {ownContacts.length === 1 ? "Kontakt" : "Kontakte"}
          </p>
        </div>
        <div className="flex gap-1.5">
          <button
            onClick={() => hasSim && setPage("share")}
            disabled={!hasSim}
            title={locales?.shareContact || "Kontakt teilen"}
            className="h-10 w-10 rounded-full bg-black/5 dark:bg-white/5 hover:bg-black/10 dark:hover:bg-white/10 text-blue-500 flex items-center justify-center transition-all active:scale-95 disabled:opacity-30 disabled:pointer-events-none"
          >
            <FiShare2 size={16} />
          </button>
          <button
            onClick={() => hasSim && setPage("add")}
            disabled={!hasSim}
            title={locales?.add || "Hinzufügen"}
            className="h-10 w-10 rounded-full bg-blue-500 hover:bg-blue-400 text-white flex items-center justify-center transition-all active:scale-95 disabled:opacity-30 disabled:pointer-events-none"
          >
            <FaPlus size={14} />
          </button>
        </div>
      </AppHeader>

      {!hasSim && (
        <div className="mb-3 rounded-2xl bg-amber-500/10 border border-amber-500/20 p-3 flex gap-3">
          <div className="h-9 w-9 flex-none rounded-xl bg-amber-500/15 text-amber-500 flex items-center justify-center">
            <FaSimCard size={16} />
          </div>
          <div className="min-w-0">
            <p className="text-sm font-semibold text-amber-600 dark:text-amber-400">
              {locales?.noSimTitle || "Keine SIM-Karte"}
            </p>
            <p className="text-xs text-zinc-500 dark:text-zinc-400 mt-0.5 leading-snug">
              {locales?.noSimContacts ||
                "Ohne aktive SIM-Karte kannst du keine Kontakte speichern. Lege eine SIM ein: Einstellungen → SIM-Karten."}
            </p>
            <button
              onClick={() => navigate("/settings")}
              className="mt-2 text-xs font-semibold text-amber-600 dark:text-amber-400 hover:underline"
            >
              {locales?.noSimOpenSettings || "Zu den SIM-Karten"} →
            </button>
          </div>
        </div>
      )}

      <input
        className="w-full rounded-xl bg-black/5 dark:bg-white/5 p-2 px-3 text-sm text-zinc-900 dark:text-white placeholder:text-zinc-400 focus:ring-2 hover:bg-black/10 dark:hover:bg-white/10 transition-all ring-blue-400 outline-none font-medium"
        placeholder={locales?.searchContacts || "Kontakte durchsuchen..."}
        value={search}
        onChange={(e) => setSearch(e.target.value)}
      />

      {/* Segmentierte Tabs */}
      <div className="flex mt-2 mb-2 rounded-xl bg-black/5 dark:bg-white/5 p-1 text-sm font-medium">
        <button
          onClick={() => setActiveTab("contacts")}
          className={`flex-1 py-1.5 rounded-lg transition-all ${
            activeTab === "contacts"
              ? "bg-white dark:bg-zinc-700 shadow text-zinc-900 dark:text-white"
              : "text-zinc-500 hover:text-zinc-700 dark:hover:text-zinc-300"
          }`}
        >
          Alle
        </button>
        <button
          onClick={() => setActiveTab("favorites")}
          className={`flex-1 py-1.5 rounded-lg transition-all ${
            activeTab === "favorites"
              ? "bg-white dark:bg-zinc-700 shadow text-zinc-900 dark:text-white"
              : "text-zinc-500 hover:text-zinc-700 dark:hover:text-zinc-300"
          }`}
        >
          Favoriten
        </button>
      </div>

      <div className="flex-1 overflow-auto -mx-1 px-1 flex flex-col gap-1">
        {displayed.length > 0 ? (
          displayed.map((contact) => (
            <ContactRow
              key={contact.id || contact.number}
              contact={contact}
              onClick={() => setPage("contact", contact)}
              onToggleFavorite={toggleFavorite}
            />
          ))
        ) : (
          <EmptyState
            text={
              activeTab === "favorites"
                ? "Keine Favoriten"
                : locales?.noContactsFound || "Keine Kontakte gefunden"
            }
            hint={
              activeTab === "favorites"
                ? "Markiere Kontakte mit dem Stern"
                : "Füge Kontakte hinzu oder lass dir welche teilen"
            }
          />
        )}
      </div>
    </AppTemplate>
  );
};

interface IContactRow {
  contact: IContact;
  onClick: () => void;
  onToggleFavorite: (id: string) => void;
}

const ContactRow: FC<IContactRow> = ({ contact, onClick, onToggleFavorite }) => {
  const navigate = useNavigate();

  const call = (e: any) => {
    e.stopPropagation();
    post("call", { number: contact.number });
  };

  const message = (e: any) => {
    e.stopPropagation();
    navigate("/messages", { state: { data: { number: contact.number } } });
  };

  return (
    <div
      onClick={onClick}
      className="group select-none flex items-center gap-3 rounded-2xl p-2.5 cursor-pointer hover:bg-black/5 dark:hover:bg-white/5 transition-colors"
    >
      <Avatar
        name={contact.name}
        avatar={contact.profile}
        className="!w-11 !h-11 !text-sm flex-none"
      />

      <div className="flex-1 min-w-0">
        <div className="flex items-center gap-1.5">
          <p className="truncate text-[15px] font-medium">{contact.name}</p>
          {contact.favourite && (
            <FaStar className="flex-none text-yellow-500" size={11} />
          )}
        </div>
        <p className="text-[13px] text-zinc-500 dark:text-zinc-400 truncate">
          {contact.number}
        </p>
      </div>

      <div className="flex gap-1 items-center">
        <button
          onClick={call}
          className="h-8 w-8 rounded-full flex items-center justify-center text-green-500 opacity-60 hover:opacity-100 hover:bg-black/5 dark:hover:bg-white/10 transition-all"
        >
          <FaPhone size={13} />
        </button>
        <button
          onClick={message}
          className="h-8 w-8 rounded-full flex items-center justify-center text-blue-500 opacity-60 hover:opacity-100 hover:bg-black/5 dark:hover:bg-white/10 transition-all"
        >
          <FiMessageCircle size={15} />
        </button>
        {!contact.default && contact.id && (
          <button
            onClick={(e) => {
              e.stopPropagation();
              onToggleFavorite(contact.id!);
            }}
            className={`h-8 w-8 rounded-full flex items-center justify-center transition-all hover:bg-black/5 dark:hover:bg-white/10 ${
              contact.favourite
                ? "text-yellow-500 opacity-90"
                : "text-zinc-400 opacity-40 hover:opacity-100"
            }`}
          >
            <FaStar size={13} />
          </button>
        )}
      </div>
    </div>
  );
};

const EmptyState: FC<{ text: string; hint?: string }> = ({ text, hint }) => (
  <div className="h-full flex flex-col items-center justify-center text-center text-zinc-400 gap-3 py-16">
    <div className="h-16 w-16 rounded-2xl bg-black/5 dark:bg-white/5 flex items-center justify-center">
      <FaUserFriends className="opacity-40" size={24} />
    </div>
    <div>
      <p className="text-sm font-medium">{text}</p>
      {hint && <p className="text-xs opacity-70 mt-1">{hint}</p>}
    </div>
  </div>
);

export default Contacts;
