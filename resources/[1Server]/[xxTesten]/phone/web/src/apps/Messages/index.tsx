import { Tooltip } from "@mui/material";
import { FC, useEffect, useState } from "react";
import { FaBook, FaPen, FaSearch, FaUsers } from "react-icons/fa";
import { useLocation, useNavigate } from "react-router-dom";
import AppTemplate, { AppHeader, Modal } from "../../components/AppTemplate";
import Avatar from "../../components/Avatar";
import FlightModeActive from "../../components/FlightModeActive";
import { IPageElement, Pages } from "../../components/Pages";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";
import ChatPage from "./Chat";
import { GroupAvatar, listTime, Ticks } from "./components";
import GroupInfoPage from "./GroupInfo";
import NewGroupPage from "./NewGroup";

const Messages = () => {
  const location: any = useLocation();
  const [page, setPage] = useState(
    location.state
      ? {
          page: "chat",
          args: {
            number: location.state.data?.number,
            group: location.state.data?.group,
          },
        }
      : { page: "main" }
  );
  const { flightMode } = useCore();

  const pages = [
    { name: "main", Element: MainPage },
    { name: "chat", Element: ChatPage },
    { name: "groupInfo", Element: GroupInfoPage },
    { name: "newGroup", Element: NewGroupPage },
  ];

  if (flightMode) return <FlightModeActive />;

  return (
    <AppTemplate>
      <Pages page={page} pages={pages} setPage={setPage} />
    </AppTemplate>
  );
};

const MainPage: FC<IPageElement> = ({ setPage }) => {
  const [conversations, setConversations] = useState<any[]>([]);
  const [search, setSearch] = useState("");
  const [closeChatModal, setCloseChat] = useState(false);
  const [deleteChatModal, setDeleteChat] = useState(false);
  const [newMsg, setNewMsg] = useState(false);
  const [selectedChat, setSelectedChat] = useState<any>(null);
  const [contextItem, setContextItem] = useState<any>(null);
  const { locales } = useCore();

  const refresh = () => {
    post("getMessages").then((data: any) => {
      setConversations(Array.isArray(data) ? data.filter(Boolean) : []);
    });
  };

  useEffect(() => {
    refresh();

    const listener = (evt: any) => {
      if (evt.data.type.includes("refreshChat")) {
        refresh();
      }
    };

    window.addEventListener("message", listener);
    return () => {
      window.removeEventListener("message", listener);
    };
  }, []);

  const openConversation = (item: any) => {
    if (item.type === "group") {
      setPage("chat", { group: item.group });
    } else {
      setPage("chat", { number: item.contact.number });
    }
  };

  const handleCloseChat = () => {
    post("closeMessage", { number: selectedChat }).then(() => {
      setSelectedChat(null);
      setCloseChat(false);
      refresh();
    });
  };

  const handleDeleteChat = () => {
    post("deleteChat", { number: selectedChat }).then(() => {
      setSelectedChat(null);
      setDeleteChat(false);
      refresh();
    });
  };

  const term = search.toLowerCase();
  const filtered = term
    ? conversations.filter((item: any) => {
        const name = item.type === "group" ? item.name : item.contact?.name;
        return (
          (name || "").toLowerCase().includes(term) ||
          (item.msg || "").toLowerCase().includes(term)
        );
      })
    : conversations;

  return (
    <AppTemplate className="pt-10 pb-10 flex flex-col px-4">
      <div className="flex items-center justify-between mb-2">
        <AppHeader className="!mb-0 font-bold">{locales?.messagesTitle}</AppHeader>
        <div className="flex gap-1">
          <Tooltip title="Neue Gruppe">
            <button onClick={() => setPage("newGroup")} className="back-btn">
              <FaUsers />
            </button>
          </Tooltip>
          <Tooltip title={locales?.startMessage}>
            <button onClick={() => setNewMsg(true)} className="back-btn">
              <FaPen />
            </button>
          </Tooltip>
        </div>
      </div>

      <div className="relative mb-2">
        <FaSearch className="absolute left-3 top-1/2 -translate-y-1/2 text-xs opacity-40" />
        <input
          className="input !rounded-full !pl-8"
          placeholder={locales?.searchMessages}
          value={search}
          onChange={(e) => setSearch(e.target.value)}
        />
      </div>

      <div className="flex gap-0.5 flex-col overflow-auto scrollbar-hide">
        {filtered.length > 0 ? (
          filtered.map((item: any) => (
            <ConversationRow
              key={item.id}
              item={item}
              open={openConversation}
              onContextMenu={(e: any) => {
                e.preventDefault();
                e.stopPropagation();
                setContextItem(item);
              }}
            />
          ))
        ) : (
          <div className="text-center mt-8 opacity-50 text-sm">
            {locales?.noMessagesFound}
          </div>
        )}
      </div>

      <Modal isOpen={newMsg} close={() => setNewMsg(false)}>
        <NewMessage setPage={setPage} />
      </Modal>

      <Modal isOpen={closeChatModal} close={() => setCloseChat(false)}>
        <h1 className="text-lg mb-1">{locales?.closeChat}</h1>
        <div className="flex gap-1 mt-3">
          <button className="btn" onClick={() => setCloseChat(false)}>
            {locales?.no}
          </button>
          <button onClick={handleCloseChat} className="btn-2 bg-red-500 text-white">
            {locales?.yes}
          </button>
        </div>
      </Modal>

      <Modal isOpen={deleteChatModal} close={() => setDeleteChat(false)}>
        <h1 className="text-lg mb-1">Chat löschen</h1>
        <p className="text-sm opacity-60 mb-3">
          Möchtest du diesen Chat wirklich dauerhaft löschen? Diese Aktion kann
          nicht rückgängig gemacht werden.
        </p>
        <div className="flex gap-1 mt-3">
          <button className="btn" onClick={() => setDeleteChat(false)}>
            Abbrechen
          </button>
          <button onClick={handleDeleteChat} className="btn-2 bg-red-500 text-white">
            Löschen
          </button>
        </div>
      </Modal>

      {/* Kontextmenü (Rechtsklick / ⋯) */}
      <Modal isOpen={!!contextItem} close={() => setContextItem(null)}>
        {contextItem?.type === "group" ? (
          <div className="grid gap-1">
            <h2 className="text-lg mb-1 font-semibold">{contextItem?.name}</h2>
            <button
              className="btn"
              onClick={() => {
                setPage("groupInfo", { group: contextItem.group });
                setContextItem(null);
              }}
            >
              Gruppeninfo
            </button>
            <button
              className="btn"
              onClick={() => {
                setPage("chat", { group: contextItem.group });
                setContextItem(null);
              }}
            >
              Öffnen
            </button>
          </div>
        ) : (
          <div className="grid gap-1">
            <h2 className="text-lg mb-1 font-semibold">
              {contextItem?.contact?.name}
            </h2>
            <button
              className="btn"
              onClick={() => {
                setSelectedChat(contextItem.contact.number);
                setCloseChat(true);
                setContextItem(null);
              }}
            >
              Chat schließen
            </button>
            <button
              className="btn-2 bg-red-500 text-white"
              onClick={() => {
                setSelectedChat(contextItem.contact.number);
                setDeleteChat(true);
                setContextItem(null);
              }}
            >
              Chat löschen
            </button>
          </div>
        )}
      </Modal>
    </AppTemplate>
  );
};

const ConversationRow = ({ item, open, onContextMenu }: any) => {
  const isGroup = item.type === "group";
  const name = isGroup ? item.name : item.contact?.name;
  const unread = item.unread || 0;

  let preview = item.msg;
  if ((!preview || preview === "") && item.hasImages) {
    preview = "📷 Bild";
  }

  return (
    <div
      onContextMenu={onContextMenu}
      onClick={() => open(item)}
      className="select-none flex gap-3 items-center cursor-pointer rounded-xl p-2 hover:bg-black hover:bg-opacity-5 dark:hover:bg-white dark:hover:bg-opacity-5 transition-colors"
    >
      {isGroup ? (
        <GroupAvatar avatar={item.avatar} className="w-12 h-12 text-lg" />
      ) : (
        <Avatar
          className="flex-none !w-12 !h-12 !text-sm"
          name={!parseInt(item.contact?.name) ? item.contact?.name : undefined}
          avatar={item.contact?.avatar}
        />
      )}

      <div className="w-full overflow-hidden">
        <div className="flex w-full gap-1 justify-between items-center">
          <h1 className="text-ellipsis overflow-hidden whitespace-nowrap font-semibold text-[15px]">
            {name}
          </h1>
          <p
            className={`text-[11px] flex-none font-medium ${
              unread > 0 ? "text-emerald-500" : "opacity-50"
            }`}
          >
            {item.date ? listTime(item.date) : ""}
          </p>
        </div>

        <div className="flex w-full gap-2 justify-between items-center">
          <p className="opacity-60 text-[13px] font-normal text-ellipsis overflow-hidden whitespace-nowrap flex items-center gap-1">
            {item.fromMe && (
              <Ticks delivered={item.delivered} seen={item.seen} />
            )}
            {isGroup && item.lastSender && (
              <span className="font-medium flex-none">{item.lastSender}:</span>
            )}
            <span className="text-ellipsis overflow-hidden whitespace-nowrap">
              {preview || (isGroup ? "Gruppe erstellt" : "")}
            </span>
          </p>

          {unread > 0 && (
            <span className="flex-none min-w-[20px] h-5 px-1.5 rounded-full bg-emerald-500 text-white text-[11px] font-bold flex items-center justify-center">
              {unread > 99 ? "99+" : unread}
            </span>
          )}
        </div>
      </div>
    </div>
  );
};

const NewMessage = ({ setPage }: any) => {
  const navigate = useNavigate();
  const { locales } = useCore();

  const startMessage = (e: any) => {
    e.preventDefault();
    setPage("chat", {
      number: e.target.number.value,
    });
  };

  return (
    <form onSubmit={startMessage} className="grid gap-2">
      <h1 className="text-lg font-semibold">{locales?.startMessage}</h1>
      <div className="flex gap-1">
        <input
          name="number"
          className="input"
          placeholder={locales?.phoneNumber}
          required
        />
        <Tooltip title={locales?.contactsTitle}>
          <button
            type="button"
            onClick={() => navigate("/contacts")}
            className="btn !w-fit !rounded-sm"
          >
            <FaBook />
          </button>
        </Tooltip>
      </div>
      <button type="submit" className="btn">
        {locales?.startMessage}
      </button>
    </form>
  );
};

export default Messages;
