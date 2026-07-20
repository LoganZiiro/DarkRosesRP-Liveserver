import { FC, useEffect, useState, useRef, useCallback } from "react";
import { FaStop, FaMicrophone, FaVolumeUp } from "react-icons/fa";
import { post } from "../lib/post";
import AppTemplate from "./AppTemplate";
import { useCore } from "../providers/CoreProvider";

interface IVoicemailInterface {
  callid: number;
  callerNumber: string;
  onEnd: () => void;
  isOfflineMode?: boolean;
}

interface VoicemailUploadSession {
  serverURL: string;
  apiToken: string;
  folderId?: string;
}

const VoicemailInterface: FC<IVoicemailInterface> = ({ 
  callid, 
  callerNumber, 
  onEnd,
  isOfflineMode = false
}) => {
  const { locales } = useCore();
  const [phase, setPhase] = useState<'tts' | 'recording' | 'processing'>('tts');
  const [duration, setDuration] = useState(0);
  const [ttsText] = useState(locales?.voicemailGreeting || "Hinterlassen Sie bitte eine Nachricht nach dem Signalton.");
  const audioDataRef = useRef<Blob | null>(null);
  const mimeTypeRef = useRef<string>("");
  const mediaRecorderRef = useRef<MediaRecorder | null>(null);
  const streamRef = useRef<MediaStream | null>(null);
  const isEndingRef = useRef<boolean>(false);
  const ttsFinishedRef = useRef<boolean>(false);

  // TTS abspielen mit Web Speech API
  const playTTS = useCallback(() => {
    return new Promise<void>((resolve) => {
      if ('speechSynthesis' in window) {
        // Abbrechen laufender TTS
        window.speechSynthesis.cancel();
        
        const utterance = new SpeechSynthesisUtterance(ttsText);
        utterance.lang = 'de-DE';
        utterance.rate = 0.9;
        utterance.pitch = 1;
        utterance.volume = 1;

        // Versuche eine deutsche Stimme zu finden
        const voices = window.speechSynthesis.getVoices();
        const germanVoice = voices.find(voice => voice.lang.startsWith('de'));
        if (germanVoice) {
          utterance.voice = germanVoice;
        }

        utterance.onend = () => {
          ttsFinishedRef.current = true;
          // Kurze Pause nach TTS, dann Signalton
          setTimeout(() => {
            playBeep().then(resolve);
          }, 500);
        };

        utterance.onerror = () => {
          ttsFinishedRef.current = true;
          // Bei Fehler trotzdem fortfahren
          playBeep().then(resolve);
        };

        window.speechSynthesis.speak(utterance);
      } else {
        // Fallback: Kein TTS verfügbar, direkt zum Beep
        ttsFinishedRef.current = true;
        playBeep().then(resolve);
      }
    });
  }, [ttsText]);

  // Signalton abspielen
  const playBeep = useCallback(() => {
    return new Promise<void>((resolve) => {
      try {
        const audioContext = new (window.AudioContext || (window as any).webkitAudioContext)();
        const oscillator = audioContext.createOscillator();
        const gainNode = audioContext.createGain();

        oscillator.connect(gainNode);
        gainNode.connect(audioContext.destination);

        oscillator.frequency.value = 800; // Frequenz in Hz
        oscillator.type = 'sine';
        
        gainNode.gain.setValueAtTime(0.3, audioContext.currentTime);
        gainNode.gain.exponentialRampToValueAtTime(0.01, audioContext.currentTime + 0.5);

        oscillator.start(audioContext.currentTime);
        oscillator.stop(audioContext.currentTime + 0.5);

        setTimeout(() => {
          audioContext.close();
          resolve();
        }, 600);
      } catch (e) {
        // Fallback wenn Audio nicht funktioniert
        setTimeout(resolve, 600);
      }
    });
  }, []);

  // Aufnahme starten
  const startRecording = useCallback(() => {
    setPhase('recording');
    setDuration(0);
    console.log("[Voicemail] Starting audio recording after TTS");
    
    navigator.mediaDevices.getUserMedia({ audio: true })
      .then(stream => {
        console.log("[Voicemail] Microphone access granted");
        streamRef.current = stream;
        
        // MIME-Typen in Präferenzreihenfolge
        const mimeTypes = [
          'audio/webm;codecs=opus',
          'audio/webm',
          'audio/mp4',
          'audio/wav'
        ];
        
        let selectedMimeType = '';
        for (const mimeType of mimeTypes) {
          if (MediaRecorder.isTypeSupported(mimeType)) {
            selectedMimeType = mimeType;
            break;
          }
        }
        
        if (!selectedMimeType) {
          console.error("[Voicemail] No supported MIME type found");
          return;
        }
        
        console.log("[Voicemail] Using MediaRecorder with:", selectedMimeType);
        mimeTypeRef.current = selectedMimeType;
        const mediaRecorder = new MediaRecorder(stream, { mimeType: selectedMimeType });
        mediaRecorderRef.current = mediaRecorder;
        const chunks: Blob[] = [];
        
        mediaRecorder.ondataavailable = (event) => {
          if (event.data.size > 0) {
            chunks.push(event.data);
            console.log("[Voicemail] Audio chunk received, size:", event.data.size);
          }
        };
        
        mediaRecorder.onstop = () => {
          console.log("[Voicemail] Audio recording stopped, chunks:", chunks.length);
          if (chunks.length > 0) {
            const audioBlob = new Blob(chunks, { type: selectedMimeType });
            console.log("[Voicemail] Created audio blob, size:", audioBlob.size);
            audioDataRef.current = audioBlob;
          }
        };
        
        mediaRecorder.start(1000); // 1-Sekunden-Chunks
      })
      .catch(err => {
        console.error("Error accessing microphone:", err);
      });
  }, []);

  // Aufnahme beenden und hochladen
  const stopAndUpload = useCallback(async () => {
    if (isEndingRef.current) return;
    isEndingRef.current = true;
    
    setPhase('processing');
    console.log("[Voicemail] Stopping recording and uploading");
    
    // MediaRecorder stoppen
    if (mediaRecorderRef.current && mediaRecorderRef.current.state === 'recording') {
      mediaRecorderRef.current.stop();
    }
    
    // Stream stoppen
    if (streamRef.current) {
      streamRef.current.getTracks().forEach(track => track.stop());
    }
    
    // Warten auf Audio-Daten
    await new Promise<void>(resolve => {
      let attempts = 0;
      const maxAttempts = 30;
      
      const checkData = () => {
        attempts++;
        if (audioDataRef.current && audioDataRef.current.size > 0) {
          resolve();
        } else if (attempts < maxAttempts) {
          setTimeout(checkData, 100);
        } else {
          resolve();
        }
      };
      
      setTimeout(checkData, 300);
    });
    
    // Upload
    let audioUrl = "";
    if (audioDataRef.current && audioDataRef.current.size > 0) {
      try {
        const session = await post<VoicemailUploadSession>("getVoicemailUploadSession");
        if (session?.serverURL && session?.apiToken) {
          const formData = new FormData();
          formData.append("file", audioDataRef.current, `voicemail_${callerNumber}_${Date.now()}.webm`);

          const headers: Record<string, string> = {
            Authorization: session.apiToken,
            Accept: "application/json",
          };
          if (session.folderId) {
            headers["x-zipline-folder"] = session.folderId;
          }

          const response = await fetch(`${session.serverURL}api/upload`, {
            method: "POST",
            headers,
            body: formData,
          });

          if (response.ok) {
            const json = await response.json();
            audioUrl = json?.files?.[0]?.url || json?.url || json?.data?.url || json?.file?.url || "";
          }
        }
      } catch (error) {
        console.error("[Voicemail] Upload error:", error);
      }
    }
    
    // Voicemail speichern
    await post("endVoicemailRecording", {
      callid,
      audioUrl,
      duration,
      isOfflineMode,
      targetNumber: callerNumber,
      audioFormat: mimeTypeRef.current || 'audio/webm'
    });
    
    onEnd();
  }, [callid, callerNumber, duration, isOfflineMode, onEnd]);

  // Timer für Aufnahme
  useEffect(() => {
    let interval: NodeJS.Timeout;
    
    if (phase === 'recording') {
      interval = setInterval(() => {
        setDuration(prev => prev + 1);
      }, 1000);
    }
    
    return () => {
      if (interval) clearInterval(interval);
    };
  }, [phase]);

  // TTS starten beim Mount und dann automatisch aufnehmen
  useEffect(() => {
    // Warten auf Voices (können verzögert geladen werden)
    const startSequence = async () => {
      // Kurz warten damit Voices geladen werden
      if ('speechSynthesis' in window && window.speechSynthesis.getVoices().length === 0) {
        await new Promise<void>(resolve => {
          window.speechSynthesis.onvoiceschanged = () => resolve();
          setTimeout(resolve, 1000); // Timeout falls Event nicht feuert
        });
      }
      
      await playTTS();
      
      // Nur Aufnahme starten wenn nicht bereits beendet
      if (!isEndingRef.current) {
        startRecording();
      }
    };
    
    startSequence();
    
    return () => {
      // Cleanup
      if ('speechSynthesis' in window) {
        window.speechSynthesis.cancel();
      }
    };
  }, [playTTS, startRecording]);

  // Auf Anruf-Ende reagieren
  useEffect(() => {
    const handleMessage = (e: MessageEvent) => {
      // Wenn der Anruf beendet wird, Aufnahme beenden
      if (e.data.type === `endCall:${callid}` || e.data.type === 'endCallBtn' || e.data.type === 'declineCallBtn') {
        console.log("[Voicemail] Call ended, stopping recording");
        stopAndUpload();
      }
    };

    window.addEventListener('message', handleMessage);
    return () => window.removeEventListener('message', handleMessage);
  }, [callid, stopAndUpload]);

  const formatDuration = (seconds: number) => {
    const mins = Math.floor(seconds / 60);
    const secs = seconds % 60;
    return `${mins}:${secs.toString().padStart(2, '0')}`;
  };

  return (
    <AppTemplate className="z-20">
      <div className="h-full flex flex-col p-4 pt-16 text-center">
        <h2 className="text-lg font-bold mb-2">
          {locales?.voicemail || "Voicemail"}
        </h2>
        <p className="text-sm text-gray-600 dark:text-gray-300 mb-4">
          {isOfflineMode 
            ? `${locales?.messageFor || "Nachricht für"} ${callerNumber}`
            : `${locales?.callFrom || "Anruf von"} ${callerNumber}`
          }
        </p>

        <div className="flex-1 flex flex-col items-center justify-center gap-4">
          {/* Status Icon */}
          <div className={`w-20 h-20 rounded-full flex items-center justify-center transition-colors ${
            phase === 'tts' 
              ? 'bg-blue-100 dark:bg-blue-900' 
              : phase === 'recording'
                ? 'bg-red-100 dark:bg-red-900 animate-pulse'
                : 'bg-gray-100 dark:bg-gray-800'
          }`}>
            {phase === 'tts' ? (
              <FaVolumeUp className="text-2xl text-blue-500" />
            ) : (
              <FaMicrophone className={`text-2xl ${phase === 'recording' ? 'text-red-500' : 'text-gray-500'}`} />
            )}
          </div>

          {/* Status Text */}
          <div>
            {phase === 'tts' && (
              <>
                <p className="text-sm text-gray-500 dark:text-gray-400 mb-2">
                  {locales?.playingGreeting || "Ansage wird abgespielt..."}
                </p>
                <p className="text-xs text-gray-400 dark:text-gray-500 italic px-4">
                  "{ttsText}"
                </p>
              </>
            )}
            
            {phase === 'recording' && (
              <>
                <p className="text-2xl font-mono mb-1">
                  {formatDuration(duration)}
                </p>
                <p className="text-sm text-red-500 dark:text-red-400">
                  {locales?.recording || "Aufnahme läuft..."}
                </p>
              </>
            )}
            
            {phase === 'processing' && (
              <p className="text-sm text-gray-500 dark:text-gray-400">
                {locales?.processing || "Wird verarbeitet..."}
              </p>
            )}
          </div>
        </div>

        {/* Manuell beenden Button - nur während Aufnahme */}
        {phase === 'recording' && (
          <button
            onClick={stopAndUpload}
            className="mx-auto px-4 py-2 bg-red-500 text-white rounded-lg hover:bg-red-600 transition-colors flex items-center gap-2 text-sm"
          >
            <FaStop />
            {locales?.stopRecording || "Aufnahme beenden"}
          </button>
        )}
      </div>
    </AppTemplate>
  );
};

export default VoicemailInterface;
