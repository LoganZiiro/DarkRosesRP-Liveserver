import { FC, useEffect, useState, useRef } from "react";
import { FaStop, FaMicrophone } from "react-icons/fa";
import { post } from "../lib/post";
import AppTemplate from "./AppTemplate";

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
  const [isRecording, setIsRecording] = useState(false);
  const [duration, setDuration] = useState(0);
  const audioDataRef = useRef<Blob | null>(null);
  const mimeTypeRef = useRef<string>("");

  const handleUploadToZipline = async (blob: Blob): Promise<string | null> => {
    try {
      const session = await post<VoicemailUploadSession>("getVoicemailUploadSession");
      if (!session || !session.serverURL || !session.apiToken) {
        console.error("[Voicemail] Kein Upload-Session-Objekt erhalten", session);
        return null;
      }

      const formData = new FormData();
      formData.append("file", blob, `voicemail_${callerNumber}_${Date.now()}.webm`);

      const headers: Record<string, string> = {
        Authorization: session.apiToken,
        Accept: "application/json",
      };
      if (session.folderId) {
        headers["x-zipline-folder"] = session.folderId;
      }

      const uploadUrl = `${session.serverURL}api/upload`;
      const response = await fetch(uploadUrl, {
        method: "POST",
        headers,
        body: formData,
      });

      if (!response.ok) {
        const text = await response.text();
        console.error("[Voicemail] Zipline Upload fehlgeschlagen", response.status, text);
        return null;
      }

      const contentType = response.headers.get("content-type");
      let json: any = null;
      if (contentType && contentType.includes("application/json")) {
        json = await response.json();
      } else {
        const text = await response.text();
        console.error("[Voicemail] Unerwarteter Response-Typ", contentType, text);
        return null;
      }

      if (json?.files?.[0]?.url) return json.files[0].url;
      if (json?.url) return json.url;
      if (json?.data?.url) return json.data.url;
      if (json?.file?.url) return json.file.url;

      console.error("[Voicemail] Keine URL im Zipline-Response", json);
      return null;
    } catch (error) {
      console.error("[Voicemail] Fehler beim Upload zu Zipline", error);
      return null;
    }
  };

  useEffect(() => {
    let interval: NodeJS.Timeout;
    
    if (isRecording) {
      interval = setInterval(() => {
        setDuration(prev => prev + 1);
      }, 1000);
    }
    
    return () => {
      if (interval) {
        clearInterval(interval);
      }
    };
  }, [isRecording]);

  const startRecording = () => {
    setIsRecording(true);
    setDuration(0);
    console.log("[Voicemail] Starting audio recording");
    
    // Try different audio recording approaches
    navigator.mediaDevices.getUserMedia({ audio: true })
      .then(stream => {
        console.log("[Voicemail] Microphone access granted");
        
        // Try different MIME types in order of preference (WAV first as recommended)
        const mimeTypes = [
          'audio/wav',
          'audio/webm;codecs=opus',
          'audio/webm',
          'audio/mp4'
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
          setIsRecording(false);
          return;
        }
        
        console.log("[Voicemail] Using MediaRecorder with:", selectedMimeType);
        mimeTypeRef.current = selectedMimeType;
        const mediaRecorder = new MediaRecorder(stream, { mimeType: selectedMimeType });
        const chunks: Blob[] = [];
        
        mediaRecorder.ondataavailable = (event) => {
          if (event.data.size > 0) {
            chunks.push(event.data);
            console.log("[Voicemail] Audio chunk received, size:", event.data.size, "type:", event.data.type);
          }
        };
        
        mediaRecorder.onstop = () => {
          console.log("[Voicemail] Audio recording stopped, chunks:", chunks.length);
          if (chunks.length > 0) {
            const audioBlob = new Blob(chunks, { type: selectedMimeType });
            console.log("[Voicemail] Created audio blob, size:", audioBlob.size, "type:", audioBlob.type);
            
            // Test the audio blob
            const testAudio = new Audio();
            const testUrl = URL.createObjectURL(audioBlob);
            testAudio.src = testUrl;
            testAudio.onloadedmetadata = () => {
              console.log("[Voicemail] Audio duration:", testAudio.duration);
              URL.revokeObjectURL(testUrl);
            };
            testAudio.onerror = (e) => {
              console.log("[Voicemail] Audio test failed:", e);
              URL.revokeObjectURL(testUrl);
            };
            
            audioDataRef.current = audioBlob;
            mimeTypeRef.current = selectedMimeType;
            (window as any).currentMimeType = selectedMimeType;
          }
        };
        
        mediaRecorder.start(1000); // Record in 1-second chunks
        (window as any).currentMediaRecorder = mediaRecorder;
        (window as any).currentStream = stream;
      })
      .catch(err => {
        console.error("Error accessing microphone:", err);
        setIsRecording(false);
      });
  };

  const stopRecording = () => {
    setIsRecording(false);
    console.log("[Voicemail] Stopping audio recording");
    
    // Stop MediaRecorder if it exists
    const mediaRecorder = (window as any).currentMediaRecorder;
    const stream = (window as any).currentStream;
    
    if (mediaRecorder && mediaRecorder.state === 'recording') {
      console.log("[Voicemail] Stopping MediaRecorder");
      mediaRecorder.stop();
    }
    
    if (stream) {
      stream.getTracks().forEach((track: MediaStreamTrack) => track.stop());
    }
    
    // Check if we have audio data
    const currentAudioData = audioDataRef.current;
    if (!currentAudioData || currentAudioData.size === 0) {
      console.log("[Voicemail] No audio data captured");
    }
    
    // Wait for audio processing to complete
    let attempts = 0;
    const maxAttempts = 50; // 5 seconds max wait
    
    const checkAudioData = () => {
      attempts++;
      const currentAudioData = audioDataRef.current;
      console.log(`[Voicemail] Checking audio data, attempt ${attempts}/${maxAttempts}`);

      if (currentAudioData && currentAudioData.size > 0) {
        const blobMimeType = currentAudioData.type;
        const effectiveMimeType = mimeTypeRef.current || blobMimeType || (window as any).currentMimeType || 'audio/webm';
        console.log("[Voicemail] Uploading audio blob, size:", currentAudioData.size, "type:", effectiveMimeType);

        const processAndSend = async () => {
          try {
            let audioUrl = "";
            if (currentAudioData && currentAudioData.size > 0) {
              audioUrl = (await handleUploadToZipline(currentAudioData)) || "";
            }

            await post("endVoicemailRecording", {
              callid,
              audioUrl,
              duration,
              isOfflineMode,
              targetNumber: callerNumber,
              audioFormat: effectiveMimeType,
            });
          } catch (error) {
            console.error("[Voicemail] Fehler beim Verarbeiten der Voicemail", error);
            await post("endVoicemailRecording", {
              callid,
              audioUrl: "",
              duration,
              isOfflineMode,
              targetNumber: callerNumber,
              audioFormat: effectiveMimeType,
            });
          } finally {
            onEnd();
          }
        };

        processAndSend();
      } else if (attempts < maxAttempts) {
        console.log("[Voicemail] Audio data not ready, waiting... (" + attempts + "/" + maxAttempts + ")");
        setTimeout(checkAudioData, 100);
      } else {
        console.log("[Voicemail] Timeout waiting for audio data, sending empty");
        post("endVoicemailRecording", {
          callid,
          audioUrl: "",
          duration,
          isOfflineMode,
          targetNumber: callerNumber,
          audioFormat: mimeTypeRef.current || (window as any).currentMimeType || 'audio/webm'
        }).then(() => {
          onEnd();
        });
      }
    };
    
    // Start checking for audio data
    setTimeout(checkAudioData, 500);
  };

  const formatDuration = (seconds: number) => {
    const mins = Math.floor(seconds / 60);
    const secs = seconds % 60;
    return `${mins}:${secs.toString().padStart(2, '0')}`;
  };

  return (
    <AppTemplate>
      <div className="h-full flex flex-col p-6 text-center">
        <h2 className="text-xl font-bold mb-4">Voicemail</h2>
        <p className="text-gray-600 dark:text-gray-300 mb-6">
          {isOfflineMode 
            ? `Nachricht für ${callerNumber} (offline)`
            : `Anruf von ${callerNumber}`
          }
        </p>

        <div className="flex-1 flex flex-col items-center justify-center gap-6">
          <div className="w-24 h-24 rounded-full bg-red-100 dark:bg-red-900 flex items-center justify-center">
            <FaMicrophone className="text-2xl text-red-500" />
          </div>

          <div>
            <p className="text-2xl font-mono mb-2">
              {formatDuration(duration)}
            </p>

            <p className="text-sm text-gray-500 dark:text-gray-400">
              {isRecording ? "Aufnahme läuft..." : "Bereit für Aufnahme"}
            </p>
          </div>
        </div>

        <div className="flex gap-4 justify-center">
          {!isRecording ? (
            <button
              onClick={startRecording}
              className="px-6 py-2 bg-green-500 text-white rounded-lg hover:bg-green-600 transition-colors"
            >
              Aufnahme starten
            </button>
          ) : (
            <button
              onClick={stopRecording}
              className="px-6 py-2 bg-red-500 text-white rounded-lg hover:bg-red-600 transition-colors flex items-center gap-2"
            >
              <FaStop />
              Aufnahme beenden
            </button>
          )}
        </div>
      </div>
    </AppTemplate>
  );
};

export default VoicemailInterface;
