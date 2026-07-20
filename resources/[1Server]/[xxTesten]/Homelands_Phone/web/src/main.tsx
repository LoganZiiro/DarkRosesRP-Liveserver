import React from "react";
import ReactDOM from "react-dom";
import "./index.css";
import App from "./App";
import { HashRouter } from "react-router-dom";
import NotificationProvider from "./providers/NotificationProvider";
import CoreProvider from "./providers/CoreProvider";

// Nur Dev-Preview: In headless/inaktiven Browser-Panes feuert
// requestAnimationFrame nie, wodurch framer-motion-Uebergaenge (z.B.
// AnimatePresence beim Routenwechsel) ewig haengen. Timer-basierte Frames
// halten die Animationen am Laufen; der Produktions-Build (FiveM NUI)
// bleibt unveraendert.
if (process.env.NODE_ENV === "development") {
  window.requestAnimationFrame = (cb: FrameRequestCallback) =>
    window.setTimeout(() => cb(performance.now()), 16);
  window.cancelAnimationFrame = (id: number) => window.clearTimeout(id);
}

ReactDOM.render(
  <React.StrictMode>
    <HashRouter>
      <CoreProvider>
        <NotificationProvider>
          <App />
        </NotificationProvider>
      </CoreProvider>
    </HashRouter>
  </React.StrictMode>,
  document.getElementById("root")
);
