import { differenceInDays, format } from "date-fns";
import { FC, useEffect, useState, useCallback } from "react";
import { FaPlay, FaStop, FaTrash, FaPhone } from "react-icons/fa";
import { v4 } from "uuid";
import AppTemplate, {
  AppHeader,
  Modal,
  Splitter,
} from "../../components/AppTemplate";
import { IPageElement } from "../../components/Pages";
import { post } from "../../lib/post";
import { useCore } from "../../providers/CoreProvider";
import { useNuiEvent } from "../../lib/hooks/useNuiEvent";

const VoicemailPage: FC<IPageElement> = ({ setPage, args }) => {
  const [voicemails, setVoicemails] = useState<any[]>([]);
  const [delModal, setDelModal] = useState(false);
  const [currentVoicemail, setCurrentVoicemail] = useState<any>(null);
  const [playingVoicemail, setPlayingVoicemail] = useState<string | null>(null);
  const { locales } = useCore();

  useEffect(() => {
    post("getVoicemails").then((voicemails: any) => {
      setVoicemails(voicemails);
    });
  }, []);

  const handleVoicemailAdded = useCallback((voicemail: any) => {
    setVoicemails((prev: any[]) => [voicemail, ...prev]);
  }, []);

  useNuiEvent("voicemailAdded", handleVoicemailAdded);

  const deleteVoicemailModal = (voicemail: any) => {
    setCurrentVoicemail(voicemail);
    setDelModal(true);
  };

  const handleDelete = () => {
    post("deleteVoicemail", { voicemailId: currentVoicemail.id }).then(() => {
      post("getVoicemails").then((voicemails: any) => {
        setVoicemails(voicemails);
        setCurrentVoicemail(null);
        setDelModal(false);
      });
    });
  };

  const handlePlay = (voicemail: any) => {
    if (playingVoicemail === voicemail.id) {
      setPlayingVoicemail(null);
      // Stop audio
      const audio = document.getElementById('voicemail-audio') as HTMLAudioElement;
      if (audio) {
        audio.pause();
        audio.currentTime = 0;
      }
    } else {
      setPlayingVoicemail(voicemail.id);
      
      // Play audio from URL (Zipline)
      if (voicemail.audioUrl) {
        const audio = document.getElementById('voicemail-audio') as HTMLAudioElement;
        if (audio) {
          audio.src = voicemail.audioUrl;
          audio.play();
        }
      } else if (voicemail.audioData) {
        // Fallback to base64 data
        const audioBlob = new Blob([voicemail.audioData], { type: 'audio/wav' });
        const audioUrl = URL.createObjectURL(audioBlob);
        const audio = document.getElementById('voicemail-audio') as HTMLAudioElement;
        if (audio) {
          audio.src = audioUrl;
          audio.play();
        }
      }
      
      // Mark as listened
      post("markVoicemailListened", { voicemailId: voicemail.id });
    }
  };

  const handleCallBack = (number: string) => {
    post("call", { number: number });
  };

  return (
    <AppTemplate>
      <AppHeader title="Voicemail" />
      
      {/* Hidden audio element for playback */}
      <audio id="voicemail-audio" style={{ display: 'none' }} />
      
      <div className="flex flex-col gap-2 p-4">
        {voicemails.length === 0 ? (
          <div className="text-center text-slate-500 dark:text-slate-400 py-8">
            Keine Voicemails
          </div>
        ) : (
          voicemails.map((voicemail: any) => (
            <VoicemailItem
              key={voicemail.id}
              voicemail={voicemail}
              isPlaying={playingVoicemail === voicemail.id}
              onPlay={() => handlePlay(voicemail)}
              onDelete={() => deleteVoicemailModal(voicemail)}
              onCallBack={() => handleCallBack(voicemail.from)}
            />
          ))
        )}
      </div>

      <Modal isOpen={delModal} close={() => setDelModal(false)}>
        <h1 className="text-lg mb-1">Voicemail löschen</h1>
        <p className="text-gray-600 dark:text-gray-300 mb-4">
          Möchten Sie diese Voicemail wirklich löschen?
        </p>
        <div className="flex gap-2 mt-3">
          <button 
            className="btn flex-1" 
            onClick={() => setDelModal(false)}
          >
            Abbrechen
          </button>
          <button 
            className="btn btn-red flex-1" 
            onClick={handleDelete}
          >
            Löschen
          </button>
        </div>
      </Modal>
    </AppTemplate>
  );
};

interface IVoicemailItem {
  voicemail: any;
  isPlaying: boolean;
  onPlay: () => void;
  onDelete: () => void;
  onCallBack: () => void;
}

const VoicemailItem: FC<IVoicemailItem> = ({ 
  voicemail, 
  isPlaying, 
  onPlay, 
  onDelete, 
  onCallBack 
}) => {
  const { locales } = useCore();

  const formatDuration = (seconds: number) => {
    const mins = Math.floor(seconds / 60);
    const secs = seconds % 60;
    return `${mins}:${secs.toString().padStart(2, '0')}`;
  };

  return (
    <div className="flex justify-between items-center w-full h-fit !bg-opacity-5 bg-black dark:bg-white p-3 rounded-md hover:!bg-opacity-10">
      <div className="flex items-center gap-3">
        <button
          onClick={onPlay}
          className={`p-2 rounded-full transition-colors ${
            isPlaying 
              ? 'bg-red-500 text-white' 
              : 'bg-blue-500 text-white hover:bg-blue-600'
          }`}
        >
          {isPlaying ? <FaStop /> : <FaPlay />}
        </button>
        
        <div className="flex flex-col">
          <div className="flex items-center gap-2">
            <p className="font-medium">{voicemail.from}</p>
            {!voicemail.listened && (
              <div className="w-2 h-2 bg-blue-500 rounded-full"></div>
            )}
          </div>
          <p className="text-sm text-slate-500 dark:text-slate-400">
            {formatDuration(voicemail.duration)} • {format(
              new Date(voicemail.timestamp * 1000),
              differenceInDays(new Date(), new Date(voicemail.timestamp * 1000)) < 1
                ? "HH:mm"
                : "dd/LL/yyyy"
            )}
          </p>
        </div>
      </div>

      <div className="flex items-center gap-2">
        <button
          onClick={onCallBack}
          className="p-2 opacity-50 hover:opacity-100 hover:text-green-400 transition-colors"
          title="Zurückrufen"
        >
          <FaPhone />
        </button>
        <button
          onClick={onDelete}
          className="p-2 opacity-50 hover:opacity-100 hover:text-red-400 transition-colors"
          title="Löschen"
        >
          <FaTrash />
        </button>
      </div>
    </div>
  );
};

export default VoicemailPage;
