import { useEffect, useState, useRef } from "react";
import { Route, Routes, useLocation, useNavigate } from "react-router-dom";
import Home from "./apps/Home";
import Lock from "./apps/Lock";
import Header from "./components/Header";
import HomeBtn from "./components/HomeBtn";
import Screen from "./components/Screen";
import { AnimatePresence, motion } from "framer-motion";
import { useNotifications } from "./providers/NotificationProvider";
import Notifications from "./components/Notifications";
import { useCore } from "./providers/CoreProvider";
import PrivateRoute from "./components/PrivateRoute";
import { post } from "./lib/post";
import { elements } from "./manifest";
import BigView from "./components/BigView";
import Call from "./components/Call";
// @ts-ignore
import { RenderUI } from "./lib/cam.js";
import Setup from "./apps/Setup";
import VoicemailInterface from "./components/VoicemailInterface";
import Hidden from "./apps/Hidden";
import NullApp from "./apps/Null";
import Payphone from "./components/Payphone";

const App = () => {
  const location = useLocation();
  const navigate = useNavigate();

  const [apps, setApps] = useState([]);
  const [dragStart, setDragStart] = useState({ x: 0, y: 0 });
  const [tempPosition, setTempPosition] = useState({ x: 0, y: 0 });
  const phoneRef = useRef<HTMLDivElement>(null);

  const {
    open,
    half,
    setOpen,
    setHalf,
    animations,
    darkMode,
    background,
    setSettings,
    bigView,
    setBigView,
    ringtones,
    setRingtones,
    setBackgrounds,
    setPlayerId,
    setLocked,
    setSyncing,
    setWeather,
    flightMode,
    setLocales,
    locales,
    notifications: notifyEnabled,
    uiPosition,
    setUIPosition,
  } = useCore();
  const { notifications, notify } = useNotifications();

  const keyListener = (e: any) => {
    if (e.key === "Escape") {
      if (bigView) {
        setBigView(false);
      } else {
        closePhone();
      }
    }
  };

  const closePhone = () => {
    navigate("/");

    if (open) {
      if (half) {
        setHalf(false);
      } else {
        if (notifications.length < 1) {
          setOpen(false);
        } else {
          setHalf(true);
        }
      }
      post("close");
    }
  };

  // Drag & Drop handlers
  const [isDragModeEnabled, setIsDragModeEnabled] = useState(false);
  const [isDraggingPhone, setIsDraggingPhone] = useState(false);
  const [voicemailActive, setVoicemailActive] = useState(false);
  const [voicemailData, setVoicemailData] = useState<any>(null);

  const handleMouseMove = (e: MouseEvent) => {
    if (isDraggingPhone && isDragModeEnabled) {
      e.preventDefault();
      const deltaX = e.clientX - dragStart.x;
      const deltaY = e.clientY - dragStart.y;
      
      // Get screen dimensions
      const screenWidth = window.innerWidth;
      const screenHeight = window.innerHeight;
      const phoneWidth = 315;
      const phoneHeight = 665;
      
      // Calculate new position
      // Positive X moves phone to the right (away from right edge)
      // Positive Y moves phone up (away from bottom edge)
      const newX = Math.max(
        -(screenWidth - phoneWidth - 8), // Left boundary (phone can go off-screen to the left)
        Math.min(0, tempPosition.x + deltaX) // Right boundary (phone stays on right edge)
      );
      const newY = Math.max(
        -(screenHeight - phoneHeight - 8), // Top boundary (phone can go off-screen to the top)
        Math.min(0, tempPosition.y + deltaY) // Bottom boundary (phone stays on bottom edge)
      );
      
      setUIPosition({ x: newX, y: newY });
    }
  };

  const handleMouseUp = () => {
    if (isDraggingPhone) {
      setIsDraggingPhone(false);
    }
  };

  const handlePhoneMouseDown = (e: React.MouseEvent) => {
    if (isDragModeEnabled) {
      e.preventDefault();
      setIsDraggingPhone(true);
      setDragStart({ x: e.clientX, y: e.clientY });
      setTempPosition(uiPosition);
    }
  };

  // Listen for drag mode from settings
  useEffect(() => {
    const handleDragMode = (e: CustomEvent) => {
      setIsDragModeEnabled(e.detail.enabled);
      if (!e.detail.enabled) {
        setIsDraggingPhone(false);
      }
    };

    window.addEventListener('phoneDragMode', handleDragMode as EventListener);
    
    return () => {
      window.removeEventListener('phoneDragMode', handleDragMode as EventListener);
    };
  }, []);

  // Global mouse events for dragging
  useEffect(() => {
    if (isDraggingPhone) {
      document.addEventListener('mousemove', handleMouseMove);
      document.addEventListener('mouseup', handleMouseUp);
      
      return () => {
        document.removeEventListener('mousemove', handleMouseMove);
        document.removeEventListener('mouseup', handleMouseUp);
      };
    }
  }, [isDraggingPhone, uiPosition]);

  const listener = ({ data }: any) => {
    if (data.type === "boot") {
      console.log("🚀 Boot event received with settings:", data.settings);
      setRingtones(data.ringtones);
      setBackgrounds(data.backgrounds);
      setSettings(data.settings, data.ringtones);
      setPlayerId(data.id);
      setLocales(data.locales);
    } else if (data.type === "sync") {
      setSyncing(data.toggle);
      if (!data.toggle) {
        notify({
          app: "settings",
          title: locales?.syncing,
          content: locales?.allDataSaved,
        });
      }
    } else if (data.type === "settingsUpdated") {
      console.log("📲 Received settingsUpdated:", data.settings);
      console.log("📲 Current ringtones state:", ringtones);
      console.log("📲 Ringtones length:", ringtones ? ringtones.length : 0);
      if (data.settings) {
        // Use ringtones from data if available, otherwise use current state
        setSettings(data.settings, data.ringtones || ringtones);
      }
    } else if (data.type === "open") {
      setWeather(data.weather);

      if (open && half) {
        setHalf(false);
      } else {
        setOpen(true);
      }

      if (data.setup) {
        setLocked(false);
        setTimeout(() => {
          navigate("/setup");
        }, 100);
      }
    } else if (data.type === "close") {
      closePhone();
    } else if (data.type === "lock") {
      setLocked(true);
    } else if (data.type === "setApps") {
      setApps(data.apps);
    } else if (data.type === "notify") {
      const notification = data.notification;
      if (!notification || !notification.app) return;

      // Ein-/ausgehende Anrufe: Call-UI (Annehmen/Auflegen) als Notification-Inhalt rendern
      if (notification.app === "phone" && notification.CallID) {
        notify({
          ...notification,
          canClose: false,
          duration: -1,
          content: (n: any) => (
            <Call
              notify={n}
              incoming={notification.incoming}
              callid={notification.CallID}
            />
          ),
        });
        return;
      }

      const isCurrentApp = location.pathname.includes(notification.app);

      if (
        notification.app === "phone" ||
        (!flightMode && notifyEnabled && (notification.sameApp || !isCurrentApp))
      ) {
        notify(notification);
      }
      } else if (data.type === "startVoicemail") {
        setVoicemailActive(true);
        setVoicemailData({
          callid: data.callid,
          callerNumber: data.callerNumber,
          isOfflineMode: data.isOfflineMode || false
        });
      }
  };

  useEffect(() => {
    window.addEventListener("keyup", keyListener);
    return () => {
      window.removeEventListener("keyup", keyListener);
    };
  }, [half, open, notifications, bigView, location]);

  useEffect(() => {
    const focus = (e: any) => {
      if (e.target.nodeName === "INPUT" || e.target.nodeName === "TEXTAREA") {
        post("focus");
      }
    };

    const unfocus = (e: any) => {
      if (e.target.nodeName === "INPUT" || e.target.nodeName === "TEXTAREA") {
        post("unfocus");
      }
    };

    document.addEventListener("focusin", focus);
    document.addEventListener("focusout", unfocus);

    return () => {
      document.removeEventListener("focusin", focus);
      document.removeEventListener("focusout", unfocus);
    };
  }, [location]);

  useEffect(() => {
    // @ts-ignore
    window.mainRender = new RenderUI();
    // @ts-ignore
    window.mainRender.initialize();

    if (process.env.NODE_ENV === "development") {
      let devApps: any = [];
      Object.keys(elements).map(function (key, index) {
        devApps.push({ id: key, name: key });
      });
      setApps(devApps);
    }
  }, []);

  useEffect(() => {
    window.addEventListener("message", listener);
    return () => {
      window.removeEventListener("message", listener);
    };
  }, [half, notifyEnabled, open, notifications, bigView, location]);

  return (
    <>
      <div className="w-screen h-screen absolute top-0 left-0" id="app"></div>
      <div
        className={`w-screen h-screen font-medium overflow-hidden relative ${
          darkMode && "dark"
        }`}
      >
        <BigView />

        <Payphone />

        <AnimatePresence>
          {open && (
            <motion.div
              ref={phoneRef}
              initial={{ y: 800 }}
              animate={{
                y: !half ? 0 : 550,
              }}
              exit={{ y: 800 }}
              transition={{
                type: "keyframes",
                duration: animations ? 0.25 : 0,
              }}
              className={`absolute bg-cover w-[315px] h-[665px] ${
                isDragModeEnabled 
                  ? (isDraggingPhone ? 'cursor-grabbing' : 'cursor-grab') 
                  : 'cursor-default'
              }`}
              style={{
                right: `${4 - uiPosition.x}px`,
                bottom: `${4 - uiPosition.y}px`,
                userSelect: 'none',
              }}
              onMouseDown={handlePhoneMouseDown}
            >
              <div
                className="case"
                style={{ backgroundImage: "url(./case.svg)" }}
              />
              <Screen background={background}>
                <Header />

                <Notifications />

                <AnimatePresence exitBeforeEnter={true}>
                  <Routes location={location} key={location.pathname}>
                    <Route path="/lock" element={<Lock />} />

                    <Route
                      path="/"
                      element={<PrivateRoute element={<Home apps={apps} />} />}
                    />

                    <Route
                      path="/setup"
                      element={<PrivateRoute element={<Setup />} />}
                    />

                    {/* Versteckte Seite (#06# im Waehlfeld) + geheime Apps */}
                    <Route
                      path="/hidden"
                      element={<PrivateRoute element={<Hidden />} />}
                    />
                    <Route
                      path="/null"
                      element={<PrivateRoute element={<NullApp />} />}
                    />

                    {apps?.map(({ id }: any) => {
                      const Element = elements[id];
                      return (
                        <Route
                          key={"route" + id}
                          path={id}
                          element={<PrivateRoute element={Element} />}
                        />
                      );
                    })}
                  </Routes>
                </AnimatePresence>

                <AnimatePresence>
                  {["/setup", "/"].indexOf(location.pathname) < 0 && (
                    <HomeBtn />
                  )}
                </AnimatePresence>

                {/* Voicemail Interface - innerhalb des Telefon-Bildschirms */}
                {voicemailActive && voicemailData && (
                  <VoicemailInterface
                    callid={voicemailData.callid}
                    callerNumber={voicemailData.callerNumber}
                    isOfflineMode={voicemailData.isOfflineMode}
                    onEnd={() => {
                      setVoicemailActive(false);
                      setVoicemailData(null);
                    }}
                  />
                )}
              </Screen>
            </motion.div>
          )}
        </AnimatePresence>
      </div>
    </>
  );
};

export default App;
