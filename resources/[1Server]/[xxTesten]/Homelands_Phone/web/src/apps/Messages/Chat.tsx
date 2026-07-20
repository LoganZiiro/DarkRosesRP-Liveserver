import { TextareaAutosize } from "@mui/material";
import { format } from "date-fns";
import { FC, Fragment, useEffect, useRef, useState } from "react";
import {
  FaArrowLeft,
  FaCamera,
  FaEllipsisV,
  FaImage,
  FaLocationArrow,
  FaPaperPlane,
  FaPlus,
  FaSmile,
  FaTimes,
  FaUserPlus,
} from "react-icons/fa";
import { useLocation, useNavigate } from "react-router-dom";
import { v4 } from "uuid";
import AppTemplate, { Modal } from "../../components/AppTemplate";
import Avatar from "../../components/Avatar";
import ContactPicker from "../../components/ContactPicker";
import EmojiPicker from "../../components/EmojiPicker";
import { IPageElement } from "../../components/Pages";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";
import { PicModal } from "../../components/PicModal";
import {
  dayLabel,
  GroupAvatar,
  senderColor,
  Ticks,
  WallpaperModal,
  wallpaperStyle,
} from "./components";

const ChatPage: FC<IPageElement> = ({ setPage, args }) => {
  const location: any = useLocation();
  const navigate = useNavigate();

  const isGroup = !!args?.group;

  const [chat, setChat] = useState<any>([]);
  const [contact, setContact] = useState<any>(null);
  const [group, setGroup] = useState<any>(null);
  const [wallpaper, setWallpaper] = useState<string | null>(null);
  const msgBox = useRef<any>(null);
  const [cameraModal, setCameraModal] = useState(false);
  const [attachModal, setAttachModal] = useState(false);
  const [menuModal, setMenuModal] = useState(false);
  const [wallpaperModal, setWallpaperModal] = useState(false);
  const [options, setOptions] = useState(false);
  const [currentMsg, setCurrentMsg] = useState<any>(null);
  const [images, setImages] = useState(
    location?.state?.images ? location?.state?.images : []
  );
  const { setBigView, locales } = useCore();
  const chatRef: any = useRef(null);

  const [gps, setGps] = useState(false);
  const [emojiPickerOpen, setEmojiPickerOpen] = useState(false);
  const [contactPickerOpen, setContactPickerOpen] = useState(false);

  const scrollDown = () => {
    setTimeout(() => {
      if (chatRef.current) {
        chatRef.current!.scrollTop = chatRef.current!.scrollHeight;
      }
    });
  };

  const load = () => {
    if (isGroup) {
      post("getGroup", { group: args.group }).then((data: any) => {
        if (!data || data.error) {
          setPage("main");
          return;
        }
        setChat(data.chat);
        setGroup(data.group);
        setWallpaper(data.group?.wallpaper || null);
        scrollDown();
      });
    } else {
      post("getChat", { number: args?.number }).then((data: any) => {
        setChat(data.chat);
        setContact(data.contact);
        setWallpaper(data.wallpaper || null);
        scrollDown();
      });
    }
  };

  useEffect(() => {
    load();
  }, [args]);

  useEffect(() => {
    if (location?.state?.images) {
      msgBox.current.value = location?.state?.data?.msg || "";
    }

    const refreshKey = isGroup
      ? `refreshChat:group:${args.group}`
      : `refreshChat:${args.number}`;

    const listener = (evt: any) => {
      if (evt.data.type === refreshKey) {
        load();
      }
    };

    window.addEventListener("message", listener);

    return () => {
      location.state = null;
      window.removeEventListener("message", listener);
    };
  }, [chatRef]);

  const onPress = (evt: any) => {
    if (evt.key == "Enter") {
      evt.preventDefault();
      sendMessage();
    }
  };

  const sendMessage = () => {
    if (msgBox.current?.value.length > 0 || images.length > 0) {
      if (isGroup) {
        post("sendGroupMessage", {
          id: v4(),
          group: args.group,
          msg: msgBox.current?.value,
          gps,
          images,
        });
      } else {
        post("sendMessage", {
          id: v4(),
          msg: msgBox.current?.value,
          number: args.number,
          gps,
          images,
        });
      }
      msgBox.current.value = "";
      setImages([]);
      setGps(false);
    }
  };

  const takePic = () => {
    navigate("/camera", {
      state: {
        images,
        app: "messages",
        data: {
          msg: msgBox.current?.value,
          number: args.number,
          group: args.group,
        },
      },
    });
  };

  const selectPic = (img: string) => {
    setImages((images: any) => [...images, img]);
    setCameraModal(false);
  };

  const deleteImage = (e: any, index: number) => {
    e.stopPropagation();
    setImages((images: any) =>
      images.filter((val: any, i: number) => i !== index)
    );
  };

  const openOptions = (e: any, msg: any) => {
    e.preventDefault();
    setCurrentMsg(msg);
    setOptions(true);
  };

  const delMessage = () => {
    if (isGroup) {
      post("delGroupMessage", { group: args.group, id: currentMsg.id });
    } else {
      post("delMessage", { id: currentMsg.id, target: args.number });
    }
    setCurrentMsg(null);
    setOptions(false);
  };

  const goToContact = () => {
    if (isGroup) {
      setPage("groupInfo", { group: args.group });
      return;
    }

    if (!contact?.exists) {
      navigate("/contacts", { state: { adding: true, number: args.number } });
    } else {
      navigate("/contacts", { state: { adding: false, contact: contact } });
    }
  };

  const onEmojiClick = (emoji: string) => {
    if (msgBox.current) {
      const cursorPosition = msgBox.current.selectionStart;
      const textBefore = msgBox.current.value.substring(0, cursorPosition);
      const textAfter = msgBox.current.value.substring(cursorPosition);
      msgBox.current.value = textBefore + emoji + textAfter;
      msgBox.current.focus();
      msgBox.current.setSelectionRange(
        cursorPosition + emoji.length,
        cursorPosition + emoji.length
      );
    }
  };

  const sendContact = (sharedContact: any) => {
    if (isGroup) {
      post("sendGroupMessage", {
        id: v4(),
        group: args.group,
        msg: "",
        contact: sharedContact,
      });
    } else {
      post("sendMessage", {
        id: v4(),
        msg: "",
        number: args.number,
        contact: sharedContact,
      });
    }
  };

  const addContact = (sharedContact: any) => {
    navigate("/contacts", {
      state: {
        adding: true,
        number: sharedContact.number,
        name: sharedContact.name,
        profile: sharedContact.profile,
      },
    });
  };

  const changeWallpaper = (value: string | null) => {
    setWallpaper(value);
    if (isGroup) {
      post("setGroupWallpaper", { group: args.group, wallpaper: value || "" });
    } else {
      post("setWallpaper", { number: args.number, wallpaper: value || "" });
    }
  };

  const canWrite = !isGroup || !group || group.canWrite;
  const title = isGroup ? group?.name : contact?.name;
  const subtitle = isGroup
    ? group
      ? `${group.memberCount} Mitglieder`
      : ""
    : contact && contact.name !== contact.number
    ? contact.number
    : "";

  return (
    <AppTemplate>
      <div className="dark:bg-zinc-800 bg-slate-100 fixed z-20 w-full top-0 pt-9 flex gap-2 items-center px-4 pb-2 border-b dark:border-white border-black !border-opacity-10">
        <button onClick={() => setPage("main")} className="back-btn flex-none">
          <FaArrowLeft />
        </button>

        <div
          className="flex gap-2 items-center cursor-pointer overflow-hidden flex-1"
          onClick={goToContact}
        >
          {isGroup ? (
            <GroupAvatar avatar={group?.avatar} className="w-9 h-9 text-sm" />
          ) : (
            <Avatar
              className="flex-none !w-9 !h-9 !text-xs"
              name={contact && !parseInt(contact.name) ? contact.name : undefined}
              avatar={contact?.avatar}
            />
          )}
          <div className="overflow-hidden">
            <p className="text-ellipsis whitespace-nowrap overflow-hidden font-semibold leading-tight">
              {title}
            </p>
            {subtitle && (
              <p className="text-[11px] opacity-50 leading-tight text-ellipsis whitespace-nowrap overflow-hidden">
                {subtitle}
              </p>
            )}
          </div>
        </div>

        <button onClick={() => setMenuModal(true)} className="back-btn flex-none">
          <FaEllipsisV />
        </button>
      </div>

      <div className="flex flex-col h-full w-full pt-[5.2rem]">
        <div className="overflow-hidden h-full" style={wallpaperStyle(wallpaper)}>
          <div
            ref={chatRef}
            className="h-full px-3 flex gap-[3px] flex-col overflow-auto scrollbar-hide py-2"
          >
            {chat?.map((msg: any, index: number) => {
              const sent = isGroup ? msg.sent : msg.from !== args.number;
              const prev = index > 0 ? chat[index - 1] : null;
              const newDay =
                !prev ||
                dayLabel(prev.timestamp) !== dayLabel(msg.timestamp);
              const showSender =
                isGroup && !sent && (!prev || prev.from !== msg.from || newDay);

              return (
                <Fragment key={msg.id}>
                  {newDay && (
                    <div className="self-center my-2 px-3 py-1 rounded-full bg-black bg-opacity-10 dark:bg-white dark:bg-opacity-10 backdrop-blur-sm text-[11px] font-medium opacity-80 select-none">
                      {dayLabel(msg.timestamp)}
                    </div>
                  )}
                  <Message
                    msg={msg}
                    sent={sent}
                    isGroup={isGroup}
                    showSender={showSender}
                    click={openOptions}
                    onAddContact={addContact}
                  />
                </Fragment>
              );
            })}
          </div>
        </div>

        <div className="h-fit dark:bg-zinc-800 bg-slate-100 pb-11 border-t dark:border-white border-black !border-opacity-10">
          <div className="h-full px-3 pt-2 flex-grow w-full">
            {images.length > 0 && (
              <div className="grid grid-cols-3 gap-1 mb-2">
                {images.map((img: string, index: number) => (
                  <div
                    key={v4()}
                    onClick={() => setBigView(img)}
                    className="w-full h-[50px] relative rounded-md bg-cover bg-center"
                    style={{ backgroundImage: `url(${img})` }}
                  >
                    <button
                      onClick={(e) => deleteImage(e, index)}
                      className="w-[20px] h-[20px] flex items-center justify-center bg-black text-white bg-opacity-75 rounded-full absolute right-1 top-1 text-xs"
                    >
                      <FaTimes />
                    </button>
                  </div>
                ))}
              </div>
            )}

            {gps && (
              <div
                onClick={() => setGps(false)}
                className="mb-1 w-fit cursor-pointer flex items-center gap-1 text-[11px] px-2 py-1 rounded-full bg-emerald-500 bg-opacity-20 text-emerald-500 font-medium"
              >
                <FaLocationArrow /> Standort wird angehängt
                <FaTimes className="opacity-70" />
              </div>
            )}

            {canWrite ? (
              <div className="flex gap-1.5 items-end">
                <button
                  onClick={() => setAttachModal(true)}
                  className="back-btn flex-none"
                >
                  <FaPlus />
                </button>
                <button
                  onClick={() => setEmojiPickerOpen(!emojiPickerOpen)}
                  className={`back-btn flex-none ${
                    emojiPickerOpen ? "!bg-emerald-500 !bg-opacity-100 text-white" : ""
                  }`}
                >
                  <FaSmile />
                </button>
                <TextareaAutosize
                  className="input resize-none !rounded-2xl !transition-shadow !py-1.5"
                  maxRows={5}
                  placeholder={locales?.enterMessage}
                  ref={msgBox}
                  onKeyDown={onPress}
                  maxLength={244}
                />
                <button
                  onClick={sendMessage}
                  className="flex-none h-9 w-9 rounded-full bg-emerald-500 hover:bg-emerald-600 text-white flex items-center justify-center transition-colors"
                >
                  <FaPaperPlane className="text-sm -ml-0.5" />
                </button>
              </div>
            ) : (
              <div className="text-center text-[13px] opacity-60 py-2">
                Nur Admins können in dieser Gruppe schreiben
              </div>
            )}
          </div>
        </div>
      </div>

      {/* Anhang-Menü */}
      <Modal isOpen={attachModal} close={() => setAttachModal(false)}>
        <div className="grid gap-1">
          <h2 className="text-lg mb-1 font-semibold">Anhängen</h2>
          <button
            className="btn flex items-center gap-2 justify-center"
            onClick={() => {
              setAttachModal(false);
              setCameraModal(true);
            }}
          >
            <FaCamera /> Foto
          </button>
          <button
            className="btn flex items-center gap-2 justify-center"
            onClick={() => {
              setAttachModal(false);
              setContactPickerOpen(true);
            }}
          >
            <FaUserPlus /> Kontakt teilen
          </button>
          <button
            className={`flex items-center gap-2 justify-center ${
              gps ? "btn-2 bg-emerald-500 text-white" : "btn"
            }`}
            onClick={() => {
              setGps(!gps);
              setAttachModal(false);
            }}
          >
            <FaLocationArrow /> {gps ? "Standort entfernen" : "Standort senden"}
          </button>
        </div>
      </Modal>

      {/* Chat-Menü (⋮) */}
      <Modal isOpen={menuModal} close={() => setMenuModal(false)}>
        <div className="grid gap-1">
          <h2 className="text-lg mb-1 font-semibold">{title}</h2>
          {isGroup && (
            <button
              className="btn"
              onClick={() => {
                setMenuModal(false);
                setPage("groupInfo", { group: args.group });
              }}
            >
              Gruppeninfo
            </button>
          )}
          {!isGroup && (
            <button
              className="btn"
              onClick={() => {
                setMenuModal(false);
                goToContact();
              }}
            >
              {contact?.exists ? "Kontakt anzeigen" : "Kontakt hinzufügen"}
            </button>
          )}
          <button
            className="btn flex items-center gap-2 justify-center"
            onClick={() => {
              setMenuModal(false);
              setWallpaperModal(true);
            }}
          >
            <FaImage /> Chat-Hintergrund
          </button>
        </div>
      </Modal>

      <Modal isOpen={cameraModal} close={() => setCameraModal(false)}>
        <PicModal takePic={takePic} selectPic={selectPic} />
      </Modal>

      <Modal isOpen={options} close={() => setOptions(false)}>
        <div className="grid gap-1">
          <button className="btn" onClick={delMessage}>
            {locales?.deleteMsg}
          </button>
        </div>
      </Modal>

      <WallpaperModal
        isOpen={wallpaperModal}
        close={() => setWallpaperModal(false)}
        current={wallpaper}
        onSelect={changeWallpaper}
      />

      <EmojiPicker
        isOpen={emojiPickerOpen}
        onEmojiClick={onEmojiClick}
        onClose={() => setEmojiPickerOpen(false)}
      />

      <ContactPicker
        isOpen={contactPickerOpen}
        onClose={() => setContactPickerOpen(false)}
        onContactSelect={sendContact}
      />
    </AppTemplate>
  );
};

interface IMessage {
  msg: any;
  sent: boolean;
  isGroup: boolean;
  showSender: boolean;
  click: any;
  onAddContact?: (contact: any) => void;
}

const Message: FC<IMessage> = ({
  msg,
  sent,
  isGroup,
  showSender,
  click,
  onAddContact,
}) => {
  const { setBigView } = useCore();

  const setWaypoint = () => {
    post("setWaypoint", { coords: msg.gps });
  };

  // Telefonnummern in Nachrichten anklickbar machen
  const formatMessage = (text: string) => {
    const phoneRegex = /(\d{3,})/g;
    const parts = text.split(phoneRegex);

    return parts.map((part, index) => {
      if (phoneRegex.test(part)) {
        return (
          <button
            key={index}
            onClick={() => post("call", { number: part })}
            className="text-blue-500 underline hover:text-blue-600 cursor-pointer"
          >
            {part}
          </button>
        );
      }
      return part;
    });
  };

  return (
    <div
      className={`flex flex-col max-w-[85%] ${
        sent ? "self-end items-end" : "self-start items-start"
      }`}
    >
      <div
        onContextMenu={(e) => click(e, { id: msg.id, from: msg.from })}
        className={`relative break-words max-w-full w-fit px-3 py-1.5 shadow-sm text-[14px] text-zinc-900 dark:text-white ${
          sent
            ? "bg-[#d9fdd3] dark:bg-[#005c4b] rounded-2xl rounded-br-md"
            : "bg-white dark:bg-[#202c33] rounded-2xl rounded-bl-md"
        }`}
      >
        {showSender && (
          <p
            className="text-[12px] font-semibold leading-tight mb-0.5"
            style={{ color: senderColor(msg.from) }}
          >
            {msg.senderName || msg.from}
          </p>
        )}

        {msg.msg && <span>{formatMessage(msg.msg)}</span>}

        {msg.contact && (
          <div
            className={`mt-1 p-2 rounded-xl border ${
              sent
                ? "bg-black bg-opacity-5 dark:bg-white dark:bg-opacity-10 border-black dark:border-white border-opacity-10 dark:border-opacity-10"
                : "bg-black bg-opacity-5 dark:bg-white dark:bg-opacity-5 border-black dark:border-white border-opacity-10 dark:border-opacity-10"
            }`}
          >
            <div className="flex items-center">
              <div className="w-9 h-9 rounded-full flex flex-none items-center justify-center text-white font-semibold mr-2 bg-slate-500">
                {msg.contact.name.charAt(0).toUpperCase()}
              </div>
              <div className="flex-1 mr-2 overflow-hidden">
                <p className="font-medium text-ellipsis overflow-hidden whitespace-nowrap">
                  {msg.contact.name}
                </p>
                <p className="text-xs opacity-60">{msg.contact.number}</p>
              </div>
              {!sent && (
                <button
                  onClick={() => onAddContact && onAddContact(msg.contact)}
                  className="back-btn flex-none"
                >
                  <FaUserPlus />
                </button>
              )}
            </div>
          </div>
        )}

        {msg.images && msg.images.length > 0 && (
          <div
            className={`grid min-w-[180px] ${
              msg.images.length < 2 ? "grid-cols-1" : "grid-cols-2"
            } gap-1 mt-1`}
          >
            {msg.images.map((img: string) => (
              <div
                key={v4()}
                onClick={() => setBigView(img)}
                className={`w-full ${
                  msg.images.length < 2 ? "h-[130px]" : "h-[60px]"
                } relative rounded-lg bg-cover bg-center cursor-pointer`}
                style={{ backgroundImage: `url(${img})` }}
              />
            ))}
          </div>
        )}

        {msg.gps && (
          <button
            className="btn mt-1 !py-1 text-[12px] flex items-center gap-1 justify-center"
            onClick={setWaypoint}
          >
            <FaLocationArrow /> Route setzen
          </button>
        )}

        <span
          className={`float-right flex items-center gap-0.5 ml-2 mt-2 -mr-1 -mb-0.5 text-[10px] leading-none opacity-60 select-none`}
        >
          {format(new Date(msg.timestamp * 1000), "HH:mm")}
          {sent && <Ticks delivered={msg.delivered} seen={msg.seen} />}
        </span>
      </div>
    </div>
  );
};

export default ChatPage;
