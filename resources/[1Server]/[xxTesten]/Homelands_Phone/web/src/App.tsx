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
import Wallet from "./apps/Wallet";
import Blackmarket from "./apps/Blackmarket";
import Plug from "./apps/Plug";
import Payphone from "./components/Payphone";
import PlugInterrogation from "./components/PlugInterrogation";
import NearbyRing from "./components/NearbyRing";
import SimTopup from "./components/SimTopup";
import ContactShare from "./components/ContactShare";
import PowerOff from "./components/PowerOff";
import PowerBoot from "./components/PowerBoot";
import PowerScreen from "./components/PowerScreen";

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
    setWeather,
    flightMode,
    setLocales,
    locales,
    notifications: notifyEnabled,
    uiPosition,
    setUIPosition,
    uiScale,
    setUIScale,
    device,
    setDevice,
    tabletUiPosition,
    setTabletUiPosition,
    tabletUiScale,
    setTabletUiScale,
    setBattery,
    setBatteryConfig,
  } = useCore();
  const { notifications, notify } = useNotifications();

  // Tablet: gleiche UI in groesserem Rahmen, aber ohne Telefonie-Apps.
  // Die Liste kommt aus Config.Tablet.excludedApps (open-Message), der
  // Fallback greift nur im Dev-Preview.
  const [tabletExcluded, setTabletExcluded] = useState<string[]>([
    "phone",
    "contacts",
    "messages",
    "voicemail",
  ]);
  const isTablet = device === "tablet";
  const dims = isTablet ? { w: 520, h: 800 } : { w: 315, h: 665 };
  const actScale = isTablet ? tabletUiScale : uiScale;
  const actPosition = isTablet ? tabletUiPosition : uiPosition;
  const setActScale = isTablet ? setTabletUiScale : setUIScale;
  const setActPosition = isTablet ? setTabletUiPosition : setUIPosition;

  const visibleApps = isTablet
    ? (apps || []).filter((a: any) => !tabletExcluded.includes(a.id))
    : apps;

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
    // Aktuelle App/Route bleibt beim Wegstecken erhalten. Nur die Kamera
    // muss verlassen werden, weil ihr Unmount-Cleanup den GTA-Sucher beendet.
    if (location.pathname === "/camera") {
      navigate("/");
    }

    // Fokussierte Eingabefelder loslassen (der Text bleibt erhalten) — sonst
    // faengt das Feld beim naechsten Oeffnen Tastendruecke ab, ohne dass
    // focusin/focusout erneut feuern und die Laufsteuerung umschalten.
    if (document.activeElement instanceof HTMLElement) {
      document.activeElement.blur();
    }

    if (open) {
      if (isTablet) {
        // Tablet kennt kein "halb geoeffnet" — Benachrichtigungen zeigt
        // danach wieder das Handy an
        setOpen(false);
      } else if (half) {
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

  // Handy an/aus: Slide-to-Power-Off-Overlay, schwarzer Power-Screen + Boot-Overlay
  const [showPowerOff, setShowPowerOff] = useState(false);
  const [powerScreen, setPowerScreen] = useState(false);
  const [powerBoot, setPowerBoot] = useState(false);

  // Resize handlers (Skalierung über Eck-Anfasser)
  const [isResizeModeEnabled, setIsResizeModeEnabled] = useState(false);
  const [isResizingPhone, setIsResizingPhone] = useState(false);
  const [resizeCorner, setResizeCorner] = useState<string | null>(null);
  const [resizeStart, setResizeStart] = useState({ x: 0, y: 0, scale: 1, posX: 0, posY: 0 });

  const handleMouseMove = (e: MouseEvent) => {
    if (isDraggingPhone && isDragModeEnabled) {
      e.preventDefault();
      const deltaX = e.clientX - dragStart.x;
      const deltaY = e.clientY - dragStart.y;

      // Get screen dimensions
      const screenWidth = window.innerWidth;
      const screenHeight = window.innerHeight;
      const phoneWidth = dims.w * actScale;
      const phoneHeight = dims.h * actScale;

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
      
      setActPosition({ x: newX, y: newY });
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
      setTempPosition(actPosition);
    }
  };

  // Richtung, in der eine Ecke "nach außen" zeigt (für die Skalierungsberechnung)
  const resizeDirections: { [corner: string]: { cx: number; cy: number } } = {
    topLeft: { cx: -1, cy: -1 },
    topRight: { cx: 1, cy: -1 },
    bottomLeft: { cx: -1, cy: 1 },
    bottomRight: { cx: 1, cy: 1 },
  };

  const handleResizeMouseDown = (corner: string) => (e: React.MouseEvent) => {
    if (!isResizeModeEnabled) return;
    e.preventDefault();
    e.stopPropagation();
    setIsResizingPhone(true);
    setResizeCorner(corner);
    setResizeStart({ x: e.clientX, y: e.clientY, scale: actScale, posX: actPosition.x, posY: actPosition.y });
  };

  const handleResizeMouseMove = (e: MouseEvent) => {
    if (!isResizingPhone || !resizeCorner) return;
    e.preventDefault();

    const { cx, cy } = resizeDirections[resizeCorner];
    // Bewegung entlang der Ecken-Diagonale: nach außen = größer, nach innen = kleiner
    const outward = ((e.clientX - resizeStart.x) * cx + (e.clientY - resizeStart.y) * cy) / 2;

    // Geraet darf nicht größer werden als der Bildschirm
    const maxScale = Math.min(
      1.5,
      (window.innerHeight - 12) / dims.h,
      (window.innerWidth - 12) / dims.w
    );
    const newScale = Math.min(maxScale, Math.max(0.5, resizeStart.scale + outward / dims.h));
    const roundedScale = Math.round(newScale * 100) / 100;

    // Die gegenüberliegende Ecke bleibt verankert: Wer unten-rechts zieht, dessen Gerät
    // wächst nach unten-rechts (Position wird um den Größenzuwachs mitverschoben).
    // Gerendert ist das Gerät unten-rechts fixiert (transform-origin), daher:
    //  - rechte Ecken gegriffen -> linke Kante fixieren -> x um Breitenzuwachs erhöhen
    //  - untere Ecken gegriffen -> obere Kante fixieren -> y um Höhenzuwachs erhöhen
    const ds = roundedScale - resizeStart.scale;
    let newX = resizeStart.posX;
    let newY = resizeStart.posY;
    if (cx === 1) newX = resizeStart.posX + dims.w * ds;
    if (cy === 1) newY = resizeStart.posY + dims.h * ds;

    // Auf dem Bildschirm halten (gleiche Grenzen wie beim Verschieben)
    newX = Math.max(-(window.innerWidth - dims.w * roundedScale - 8), Math.min(0, newX));
    newY = Math.max(-(window.innerHeight - dims.h * roundedScale - 8), Math.min(0, newY));

    setActScale(roundedScale);
    setActPosition({ x: Math.round(newX), y: Math.round(newY) });
  };

  const handleResizeMouseUp = () => {
    if (isResizingPhone) {
      setIsResizingPhone(false);
      setResizeCorner(null);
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

    const handleResizeMode = (e: CustomEvent) => {
      setIsResizeModeEnabled(e.detail.enabled);
      if (!e.detail.enabled) {
        setIsResizingPhone(false);
        setResizeCorner(null);
      }
    };

    const handleShowPowerOff = () => setShowPowerOff(true);

    window.addEventListener('phoneDragMode', handleDragMode as EventListener);
    window.addEventListener('phoneResizeMode', handleResizeMode as EventListener);
    window.addEventListener('phoneShowPowerOff', handleShowPowerOff);

    return () => {
      window.removeEventListener('phoneDragMode', handleDragMode as EventListener);
      window.removeEventListener('phoneResizeMode', handleResizeMode as EventListener);
      window.removeEventListener('phoneShowPowerOff', handleShowPowerOff);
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
  }, [isDraggingPhone, actPosition, actScale, device]);

  // Global mouse events for resizing
  useEffect(() => {
    if (isResizingPhone) {
      document.addEventListener('mousemove', handleResizeMouseMove);
      document.addEventListener('mouseup', handleResizeMouseUp);

      return () => {
        document.removeEventListener('mousemove', handleResizeMouseMove);
        document.removeEventListener('mouseup', handleResizeMouseUp);
      };
    }
  }, [isResizingPhone, resizeCorner, resizeStart, device]);

  const listener = ({ data }: any) => {
    if (data.type === "boot") {
      console.log("🚀 Boot event received with settings:", data.settings);
      setRingtones(data.ringtones);
      setBackgrounds(data.backgrounds);
      setSettings(data.settings, data.ringtones);
      setPlayerId(data.id);
      setLocales(data.locales);
      setBatteryConfig(data.batteryConfig || null);
      setBattery(data.battery || null);
    } else if (data.type === "updateBattery") {
      setBattery(data.data || null);
    } else if (data.type === "powerScreen") {
      setPowerScreen(!!data.state);
    } else if (data.type === "powerBoot") {
      setPowerBoot(!!data.state);
      if (data.state) {
        setShowPowerOff(false);
        setPowerScreen(false);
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
      // Welches Geraet faehrt heraus? (Handy schickt "phone", Tablet "tablet")
      const dev = data.device === "tablet" ? "tablet" : "phone";
      if (dev !== device) {
        // Geraetewechsel: immer auf dem Homescreen starten, damit keine
        // Route einer App offen bleibt, die es auf dem Geraet nicht gibt
        setHalf(false);
        navigate("/");
      }
      setDevice(dev);

      if (dev === "tablet") {
        if (Array.isArray(data.excludedApps) && data.excludedApps.length > 0) {
          setTabletExcluded(data.excludedApps);
        }
        if (data.tabletUi) {
          const p = data.tabletUi.position;
          if (p && typeof p.x === "number" && typeof p.y === "number") {
            setTabletUiPosition({ x: p.x, y: p.y });
          }
          const s = Number(data.tabletUi.scale);
          if (s > 0) setTabletUiScale(s);
        }
      }

      setWeather(data.weather);
      setShowPowerOff(false);
      // Ausgeschaltetes Handy faehrt mit schwarzem Power-Screen heraus
      setPowerScreen(!!data.poweredOff);

      if (open && half) {
        setHalf(false);
      } else {
        setOpen(true);
      }

      if (data.setup && !data.poweredOff) {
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

      // Ist die NUI zu, uebernimmt immer das Handy die Benachrichtigung
      // (halb herausfahren) — auch wenn zuletzt das Tablet offen war
      const activeDevice = open ? device : "phone";
      if (!open && device === "tablet") {
        setDevice("phone");
      }

      // Tablet: Anrufe laufen weiterhin nur auf dem Handy — hier gibt es
      // keine Call-UI, nur einen Hinweis; Benachrichtigungen von
      // Telefonie-Apps werden angezeigt, sind aber nicht anklickbar
      if (activeDevice === "tablet") {
        if (notification.app === "phone" && notification.CallID) {
          if (notification.incoming) {
            notify({
              ...notification,
              CallID: undefined,
              data: undefined,
              canClose: true,
              duration: 6000,
              content:
                locales?.tabletIncomingCall ||
                "Eingehender Anruf auf deinem Handy",
            });
          }
          return;
        }
        if (tabletExcluded.includes(notification.app)) {
          if (!flightMode && notifyEnabled) {
            notify({ ...notification, data: undefined });
          }
          return;
        }
      }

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

  // CEF hinkt beim Geraete-Wechsel (Tablet <-> Handy) manchmal einen Frame
  // hinterher: Breite/Hoehe und right/bottom springen ohne Animation auf die
  // neuen Werte, aber der gerenderte Rahmen bleibt bis zur naechsten Interaktion
  // an der alten Position stehen ("verschoben", bis man z.B. wischt). Erzwingt
  // hier sofort einen Reflow, damit CEF den Rahmen direkt neu positioniert.
  useEffect(() => {
    const el = phoneRef.current;
    if (!el) return;
    void el.offsetHeight;
    // Zweiter Reflow im naechsten Frame als Absicherung, falls der erste zu
    // frueh kam (z.B. bevor framer-motion seine eigenen Styles im selben
    // Tick angewendet hat)
    requestAnimationFrame(() => {
      void el.offsetHeight;
    });
  }, [device]);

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

      // Batterie-Anzeige im Dev-Preview testbar machen
      setBatteryConfig({ enabled: true, orangeAt: 25, redAt: 10 });
      setBattery({ level: 80, charging: false, canCharge: true });
    }
  }, []);

  useEffect(() => {
    window.addEventListener("message", listener);
    return () => {
      window.removeEventListener("message", listener);
    };
  }, [half, notifyEnabled, open, notifications, bigView, location, device, tabletExcluded, flightMode]);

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

        {/* Polizei-Befragung der Plug-Kunden (Memory-Minispiel) */}
        <PlugInterrogation />

        {/* Klingelnde Handys in der Naehe (Config.RingSound) */}
        <NearbyRing />

        {/* Das Handy bleibt dauerhaft gemountet und faehrt beim Schliessen nur
            aus dem Bild — so bleiben App-Zustand, Texteingaben und Scroll-
            Positionen beim Wegstecken erhalten. */}
        <motion.div
          ref={phoneRef}
          initial={{ y: 800, visibility: "hidden" }}
          animate={
            open
              ? { y: !half ? 0 : 550 * actScale, visibility: "visible" }
              : {
                  y: dims.h * actScale + 100,
                  transitionEnd: { visibility: "hidden" },
                }
          }
          transition={{
            type: "keyframes",
            duration: animations ? 0.25 : 0,
          }}
          className={`absolute bg-cover ${
            isDragModeEnabled
              ? (isDraggingPhone ? 'cursor-grabbing' : 'cursor-grab')
              : 'cursor-default'
          }`}
          style={{
            width: `${dims.w}px`,
            height: `${dims.h}px`,
            right: `${4 - actPosition.x}px`,
            bottom: `${4 - actPosition.y}px`,
            userSelect: 'none',
          }}
          onMouseDown={handlePhoneMouseDown}
        >
          {/* Skalierung als eigenes, nicht von framer-motion verwaltetes Element:
              framer-motion haengt an jeden von ihm animierten Transform automatisch
              translateZ(0) an, was den Layer dauerhaft GPU-compositet und Chrome/CEF
              daran hindert, den Text nach Abschluss des Resizes scharf neu zu
              rastern (bleibt sonst dauerhaft verschwommen, nicht nur waehrend des
              Ziehens). Ein normales (nicht von motion verwaltetes) style.transform
              wird von Chrome nach dem letzten Aenderungsframe neu gerastert. */}
          <div
            className="relative w-full h-full"
            style={{
              transform: `scale(${actScale})`,
              transformOrigin: 'bottom right',
            }}
          >
            <div
              className="case"
              style={{
                backgroundImage: isTablet
                  ? "url(./tabletcase.svg)"
                  : "url(./case.svg)",
              }}
            />

            {/* Skalierungs-Modus: Rahmen + Anfasser in allen vier Ecken (über der Case-Ebene, z-index 999) */}
            {isResizeModeEnabled && (
              <>
                <div
                  className="absolute -inset-2 border-2 border-dashed border-blue-400 rounded-[2.5rem] pointer-events-none"
                  style={{ zIndex: 1000 }}
                />
                {[
                  { corner: 'topLeft', pos: { top: -10, left: -10 }, cursor: 'nwse-resize' },
                  { corner: 'topRight', pos: { top: -10, right: -10 }, cursor: 'nesw-resize' },
                  { corner: 'bottomLeft', pos: { bottom: -10, left: -10 }, cursor: 'nesw-resize' },
                  { corner: 'bottomRight', pos: { bottom: -10, right: -10 }, cursor: 'nwse-resize' },
                ].map(({ corner, pos, cursor }) => (
                  <div
                    key={corner}
                    className="absolute w-5 h-5 bg-blue-500 border-2 border-white rounded-full shadow-lg hover:bg-blue-400"
                    style={{ ...pos, cursor, zIndex: 1001 }}
                    onMouseDown={handleResizeMouseDown(corner)}
                  />
                ))}
              </>
            )}
            <Screen background={background}>
              <Header />

            <Notifications />

            <AnimatePresence exitBeforeEnter={true}>
              <Routes location={location} key={location.pathname}>
                <Route path="/lock" element={<Lock />} />

                <Route
                  path="/"
                  element={<PrivateRoute element={<Home apps={visibleApps} />} />}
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
                <Route
                  path="/wallet"
                  element={<PrivateRoute element={<Wallet />} />}
                />
                <Route
                  path="/blackmarket"
                  element={<PrivateRoute element={<Blackmarket />} />}
                />
                <Route
                  path="/plug"
                  element={<PrivateRoute element={<Plug />} />}
                />

                {visibleApps?.map(({ id }: any) => {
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

            {/* Aufladekarte benutzt: SIM-Auswahl fuer Guthaben-Aufladung */}
            <SimTopup />

            {/* Eingehende Kontakt-Freigabe (AirDrop-Stil) */}
            <ContactShare />

            {/* Handy ausschalten (Slide-to-Power-Off), schwarzer Power-Screen +
                Boot-Overlay beim Einschalten */}
            <PowerOff show={showPowerOff} onClose={() => setShowPowerOff(false)} />
            <PowerScreen show={powerScreen} />
            <PowerBoot show={powerBoot} />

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
          </div>
        </motion.div>
      </div>
    </>
  );
};

export default App;
