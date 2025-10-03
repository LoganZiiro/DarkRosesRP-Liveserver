import { FC, useEffect, useState } from "react";
import { FaCheck, FaTimes, FaMicrophone, FaMicrophoneSlash, FaVolumeUp, FaPlus } from "react-icons/fa";
import { useCore } from "../providers/CoreProvider";
import { playSound } from "../lib/sound";
import {
  INotification,
  useNotifications,
} from "../providers/NotificationProvider";
import { post } from "../lib/post";

interface ICall {
  notify: INotification;
  incoming: boolean;
  callid: number;
}

const Call: FC<ICall> = ({ notify, incoming, callid }) => {
  const [connected, setConnected] = useState(false);
  const [declined, setDeclined] = useState(false);
  const [interval, setIntervalId]: any = useState(null);
  const [timer, setTimer]: any = useState(null);
  const [isMuted, setIsMuted] = useState(false);
  const [isSpeakerOn, setIsSpeakerOn] = useState(false);
  const [participants, setParticipants] = useState<string[]>([]);
  const [showContactsModal, setShowContactsModal] = useState(false);

  const { removeNotification } = useNotifications();
  const { ringtone, volume, locales } = useCore();
  const [status, setStatus] = useState(
    incoming ? locales?.incomingCall : locales?.calling
  );

  const acceptCall = async (ser?: boolean) => {
    var time = 0;
    if (connected) return;

    setConnected(true);
    setStatus(locales?.connecting);

    if (ser) {
      post("answerCall", { callid });
    }

    // start timer
    setStatus(new Date(time * 1000).toISOString().substring(14, 19));
    let timer = setInterval(() => {
      if (declined) return;

      time += 1;
      setStatus(new Date(time * 1000).toISOString().substring(14, 19));
    }, 1000);
    setIntervalId(timer);
  };

  const declineCall = async (ser?: boolean) => {
    if (declined) return;

    // clear timer
    clearInterval(interval);
    setIntervalId(null);

    setTimeout(() => {
      setConnected(false);
      setDeclined(true);

      if (ser) {
        post("endCall", { callid, missed: true });
      }

      setStatus(locales?.disconnected);

      // remove notification
      setTimeout(() => {
        removeNotification(notify.id!);
      }, 500);
    }, 50);
  };

  const toggleMute = () => {
    setIsMuted(!isMuted);
    post("phone:toggleMute", { callid, muted: !isMuted });
  };

  const toggleSpeaker = () => {
    setIsSpeakerOn(!isSpeakerOn);
    post("phone:toggleSpeaker", { callid, speaker: !isSpeakerOn });
  };

  const addParticipant = (contactNumber: string) => {
    setParticipants([...participants, contactNumber]);
    post("phone:addParticipant", { callid, participant: contactNumber });
    setShowContactsModal(false);
  };

  useEffect(() => {
    if (!connected && !declined) {
      var time = setTimeout(() => {
        declineCall();
        post("endCall", { missed: incoming, callid });
      }, 30000);
      setTimer(time);
    } else {
      clearTimeout(timer);
      setTimer(null);
    }

    return () => {
      clearInterval(timer);
      setTimer(null);
    };
  }, [connected, declined, incoming, callid]);

  useEffect(() => {
    const sound: any = playSound(
      incoming
        ? ringtone
          ? ringtone.file
          : "./ringtones/rick.mp3"
        : "calling.mp3"
    );
    const playPromise = sound.play();
    sound.loop = true;
    sound.volume = volume / 100;

    if (connected || declined) {
      playPromise.then(() => {
        sound.pause();
      });
    }

    return () => {
      playPromise.then(() => {
        sound.pause();
      });
    };
  }, [ringtone, connected, declined, incoming, volume]);

  useEffect(() => {
    const listener = (e: any) => {
      if (e.data.type === `answerCall:${callid}`) {
        acceptCall(false);
      } else if (e.data.type === `endCall:${callid}`) {
        declineCall(false);
      } else if (e.data.type === "answerCallBtn") {
        if (incoming) {
          acceptCall(true);
        }
      } else if (e.data.type === "declineCallBtn") {
        declineCall(true);
      } else if (e.data.type === "muteCallBtn") {
        if (connected && !declined) {
          toggleMute();
        }
      } else if (e.data.type === `participantLeft:${callid}`) {
        const newParticipants = participants.filter(p => p !== e.data.participant);
        setParticipants(newParticipants);
        
        // Beende den Anruf, wenn nur noch ein Teilnehmer übrig ist
        if (connected && newParticipants.length === 0) {
          declineCall(true);
        }
      } else if (e.data.type === `participantAdded:${callid}`) {
        setParticipants([...participants, e.data.participant]);
      } else if (e.data.type === "yaca:external:microphoneMuteStateChanged") {
        // Yaca mute state changed event
        setIsMuted(e.data.muted);
      } else if (e.data.type === `participantMuted`) {
        // Notification about other participant's mute status
        // You can use this to show visual indicators for other participants
      }
    };

    window.addEventListener("message", listener);
    return () => {
      window.removeEventListener("message", listener);
    };
  }, [interval, connected, declined, incoming, callid, participants]);

  return (
    <>
      <div className="flex flex-col gap-2">
        <div className="flex items-center justify-between">
          <div>
            <p className="font-semibold text-lg">{notify.title}</p>
            <p className="text-sm opacity-80">{status}</p>
            {participants.length > 0 && (
              <p className="text-xs opacity-60">
                {participants.length + 1} {locales?.participants || "Teilnehmer"}
              </p>
            )}
          </div>
          <div className="flex gap-2">
            {!connected && !declined && incoming && (
              <button
                onClick={() => acceptCall(true)}
                className="w-8 h-8 text-sm transition-all focus:ring outline-none bg-green-500 rounded-full flex items-center justify-center cursor-pointer hover:bg-green-600"
                title={locales?.answerCall || "Anruf annehmen"}
              >
                <FaCheck />
              </button>
            )}
            {!declined && (
              <button
                onClick={() => declineCall(true)}
                className="w-8 h-8 text-sm transition-all focus:ring outline-none bg-red-500 rounded-full flex items-center justify-center cursor-pointer hover:bg-red-600"
                title={locales?.declineCall || "Anruf ablehnen"}
              >
                <FaTimes />
              </button>
            )}
          </div>
        </div>
        
        {connected && !declined && (
          <div className="flex gap-3 justify-center mt-2">
            <button
              onClick={toggleMute}
              className={`w-10 h-10 text-base transition-all focus:ring outline-none rounded-full flex items-center justify-center cursor-pointer hover:opacity-80 ${
                isMuted ? "bg-red-500" : "bg-gray-500"
              }`}
              title={isMuted ? locales?.unmute || "Stummschaltung aufheben" : locales?.mute || "Stummschalten"}
            >
              {isMuted ? <FaMicrophoneSlash /> : <FaMicrophone />}
            </button>
            
            <button
              onClick={toggleSpeaker}
              className={`w-10 h-10 text-base transition-all focus:ring outline-none rounded-full flex items-center justify-center cursor-pointer hover:opacity-80 ${
                isSpeakerOn ? "bg-blue-500" : "bg-gray-500"
              }`}
              title={locales?.speaker || "Lautsprecher"}
            >
              <FaVolumeUp />
            </button>
            
            <button
              onClick={() => setShowContactsModal(true)}
              className="w-10 h-10 text-base transition-all focus:ring outline-none bg-gray-500 rounded-full flex items-center justify-center cursor-pointer hover:opacity-80"
              title={locales?.addParticipant || "Teilnehmer hinzufügen"}
            >
              <FaPlus />
            </button>
          </div>
        )}
      </div>

      {showContactsModal && (
        <ContactsModal
          onClose={() => setShowContactsModal(false)}
          onSelectContact={addParticipant}
          locales={locales}
        />
      )}
    </>
  );
};

// Kontakt-Modal Komponente
interface IContactsModal {
  onClose: () => void;
  onSelectContact: (number: string) => void;
  locales: any;
}

const ContactsModal: FC<IContactsModal> = ({ onClose, onSelectContact, locales }) => {
  const [contacts, setContacts] = useState<any[]>([]);
  const [filtered, setFiltered] = useState<any[]>([]);
  const [searchTerm, setSearchTerm] = useState("");

  useEffect(() => {
    post("getContacts").then((contactList: any) => {
      setContacts(contactList || []);
      setFiltered(contactList || []);
    });
  }, []);

  const handleSearch = (e: any) => {
    const value = e.target.value.toLowerCase();
    setSearchTerm(value);
    const results = contacts.filter((contact: any) =>
      contact.name.toLowerCase().includes(value) ||
      contact.number.toLowerCase().includes(value)
    );
    setFiltered(results);
  };

  const selectContact = (contact: any) => {
    onSelectContact(contact.number);
  };

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50" onClick={onClose}>
      <div 
        className="bg-white dark:bg-gray-800 rounded-lg p-4 max-w-sm w-full max-h-96 flex flex-col"
        onClick={(e) => e.stopPropagation()}
      >
        <h3 className="text-lg font-semibold mb-3">
          {locales?.selectContact || "Kontakt auswählen"}
        </h3>
        
        <input
          className="w-full rounded-md bg-gray-100 dark:bg-gray-700 p-2 mb-3 text-zinc-900 dark:text-white placeholder:text-gray-500 focus:ring-2 ring-blue-400 outline-none"
          placeholder={locales?.searchContacts || "Kontakte suchen..."}
          value={searchTerm}
          onChange={handleSearch}
        />
        
        <div className="flex-1 overflow-y-auto">
          {filtered.length > 0 ? (
            filtered.map((contact: any) => (
              <div
                key={contact.number}
                onClick={() => selectContact(contact)}
                className="p-2 hover:bg-gray-100 dark:hover:bg-gray-700 cursor-pointer rounded-md flex justify-between items-center"
              >
                <div>
                  <p className="font-medium">{contact.name}</p>
                  <p className="text-sm opacity-60">{contact.number}</p>
                </div>
                <FaPlus className="opacity-50" />
              </div>
            ))
          ) : (
            <p className="text-center opacity-60">
              {locales?.noContactsFound || "Keine Kontakte gefunden"}
            </p>
          )}
        </div>
        
        <button
          onClick={onClose}
          className="mt-3 w-full py-2 bg-gray-200 dark:bg-gray-700 rounded-md hover:bg-gray-300 dark:hover:bg-gray-600 transition-colors"
        >
          {locales?.cancel || "Abbrechen"}
        </button>
      </div>
    </div>
  );
};

export default Call;
