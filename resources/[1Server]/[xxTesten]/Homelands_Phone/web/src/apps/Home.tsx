import { CircularProgress, Skeleton, Tooltip } from "@mui/material";
import { motion } from "framer-motion";
import {
  FC,
  useCallback,
  useEffect,
  useLayoutEffect,
  useMemo,
  useRef,
  useState,
} from "react";
import { useNavigate } from "react-router-dom";
import SwipeableViews from "react-swipeable-views";
import AppTemplate from "../components/AppTemplate";
import { post } from "../lib/post";
import { useCore } from "../providers/CoreProvider";

interface IHome {
  apps: any;
}

interface AppInfo {
  id: string;
  name?: string;
  hidden?: boolean;
  downloading?: boolean;
  notifications?: number;
}

type LayoutApp = { type: "app"; id: string };
type LayoutFolder = { type: "folder"; id: string; name: string; apps: string[] };
type LayoutItem = LayoutApp | LayoutFolder;

// Rastermasse des Homescreens. Die Kacheln werden absolut positioniert und
// per CSS-Transform verschoben — diese Konstanten sind die einzige Quelle
// fuer die Geometrie (Rendering UND Drag-Trefferberechnung).
const APPS_PER_PAGE = 28;
const GRID_COLS = 4;
const GRID_GAP_X = 8;
const GRID_PAD_X = 16;
const GRID_PAD_T = 45;
const TILE = 60;
const ROW_PITCH = 76;

// Rastermasse des geoeffneten Ordners
const FOLDER_COLS = 3;
const FOLDER_GAP = 12;
const FOLDER_ROW_PITCH = 72;

const LONG_PRESS_MS = 500;
const DRAG_START_DIST = 6;
// Innerhalb dieses Radius um die Kachelmitte gilt Ordner-Absicht (kombinieren),
// ausserhalb Umsortier-Absicht. Kombinieren hat Vorrang.
const COMBINE_RADIUS = 24;
// Umsortieren feuert erst nach kurzem Verweilen ueber derselben Zelle —
// sonst schiebt das blosse Ueberqueren alles durcheinander und die
// Ziel-Kachel "fluechtet", bevor man ihre Mitte erreicht (Ordner unmoeglich).
// Bei schnellem Loslassen wird die ausstehende Umsortierung sofort ausgefuehrt.
const REORDER_DELAY_MS = 180;
// So lange muss der Cursor ueber der Ziel-Kachel schweben, bevor ein
// Loslassen wirklich kombiniert — verhindert Ordner aus Versehen
const COMBINE_HOLD_MS = 80;
const PAGE_FLIP_ZONE = 14;
const PAGE_FLIP_DELAY = 500;

// Sanftes Ausgleiten beim Umsortieren (GPU-Transform, kein Layout-Reflow)
const TILE_TRANSITION = "transform 0.25s cubic-bezier(0.2, 0.8, 0.25, 1)";

const clamp = (v: number, min: number, max: number) =>
  Math.min(max, Math.max(min, v));

const arrayMove = <T,>(arr: T[], from: number, to: number): T[] => {
  const copy = [...arr];
  const [item] = copy.splice(from, 1);
  copy.splice(to, 0, item);
  return copy;
};

// Gespeichertes Layout mit der aktuellen App-Liste abgleichen: entfernte
// Apps rauswerfen, neue Apps hinten anfuegen, leere Ordner aufloesen
const normalizeLayout = (
  base: LayoutItem[],
  apps: AppInfo[]
): LayoutItem[] => {
  const available = new Set(
    apps.filter((a) => a.id !== "setup" && !a.hidden).map((a) => a.id)
  );
  const seen = new Set<string>();
  const result: LayoutItem[] = [];

  for (const item of base || []) {
    if (!item) continue;
    if (item.type === "app") {
      if (available.has(item.id) && !seen.has(item.id)) {
        seen.add(item.id);
        result.push({ type: "app", id: item.id });
      }
    } else if (item.type === "folder" && Array.isArray(item.apps)) {
      const inside = item.apps.filter(
        (id) => available.has(id) && !seen.has(id)
      );
      inside.forEach((id) => seen.add(id));
      if (inside.length > 0) {
        result.push({
          type: "folder",
          id: item.id,
          name: item.name || "Ordner",
          apps: inside,
        });
      }
    }
  }

  for (const a of apps) {
    if (a.id === "setup" || a.hidden || seen.has(a.id)) continue;
    seen.add(a.id);
    result.push({ type: "app", id: a.id });
  }

  return result;
};

// Layout ueber App-Wechsel hinweg merken, damit der Homescreen beim
// erneuten Mounten nicht kurz in der Standard-Reihenfolge aufblitzt
// (pro Geraet — Handy und Tablet haben getrennte Layouts)
const cachedLayouts: { [device: string]: LayoutItem[] | null } = {
  phone: null,
  tablet: null,
};

const Home: FC<IHome> = ({ apps }) => {
  const navigate = useNavigate();
  const { locales, device } = useCore();

  // Tablet: breiterer Screen -> 5 Spalten und mehr Apps pro Seite
  const cols = device === "tablet" ? 5 : GRID_COLS;
  const perPage = device === "tablet" ? 40 : APPS_PER_PAGE;

  const [layout, setLayout] = useState<LayoutItem[] | null>(
    cachedLayouts[device]
  );
  const [loadedSaved, setLoadedSaved] = useState(
    cachedLayouts[device] !== null
  );
  const [editMode, setEditMode] = useState(false);
  const [pageIdx, setPageIdx] = useState(0);
  const [openFolderId, setOpenFolderId] = useState<string | null>(null);
  const [drag, setDrag] = useState<null | {
    itemId: string;
    source: "home" | "folder";
  }>(null);
  const [combineId, setCombineId] = useState<string | null>(null);
  const [gridW, setGridW] = useState(0);

  const rootRef = useRef<HTMLDivElement>(null);
  const gridRefs = useRef<{ [page: number]: HTMLDivElement | null }>({});
  const folderGridRef = useRef<HTMLDivElement | null>(null);
  const ghostRef = useRef<HTMLDivElement | null>(null);
  const ghostPosRef = useRef({ x: 0, y: 0 });

  const savedRef = useRef<LayoutItem[]>(cachedLayouts[device] || []);
  const layoutRef = useRef<LayoutItem[]>(cachedLayouts[device] || []);
  const deviceRef = useRef(device);
  const pressRef = useRef<any>(null);
  const dragRef = useRef<any>(null);
  const combineRef = useRef<string | null>(null);
  const saveTimer = useRef<any>(null);
  const flipTimer = useRef<any>(null);
  const suppressClick = useRef(false);

  const editModeRef = useRef(editMode);
  const pageIdxRef = useRef(pageIdx);
  const openFolderRef = useRef(openFolderId);

  useEffect(() => {
    editModeRef.current = editMode;
  }, [editMode]);
  useEffect(() => {
    pageIdxRef.current = pageIdx;
  }, [pageIdx]);
  useEffect(() => {
    openFolderRef.current = openFolderId;
  }, [openFolderId]);
  // layoutRef IMMER synchron mit jeder Aenderung halten — ein useEffect-Sync
  // waere bei schnellen mousemove-Folgen stale (Effect laeuft erst nach dem
  // Render) und liesse den Drag mit veralteten Positionen rechnen
  const applyLayout = (next: LayoutItem[]) => {
    layoutRef.current = next;
    cachedLayouts[deviceRef.current] = next;
    setLayout(next);
  };

  // Breite des Screens einmal messen (vor dem ersten Paint), daraus werden
  // alle Kachel-Positionen berechnet
  useLayoutEffect(() => {
    if (rootRef.current) setGridW(rootRef.current.offsetWidth);
  }, []);

  // Geraetewechsel (Handy <-> Tablet): ausstehende Speicherung gehoert noch
  // zum alten Geraet, danach das Layout des neuen Geraets laden
  useEffect(() => {
    if (deviceRef.current === device) return;
    if (saveTimer.current) {
      clearTimeout(saveTimer.current);
      saveTimer.current = null;
      persistFor(layoutRef.current, deviceRef.current);
    }
    deviceRef.current = device;
    const cached = cachedLayouts[device] || null;
    savedRef.current = cached || [];
    layoutRef.current = cached || [];
    setLayout(cached);
    setLoadedSaved(cached !== null);
    setPageIdx(0);
    setEditMode(false);
    setOpenFolderId(null);
  }, [device]);

  // Gespeichertes Layout laden (im Dev-Preview ohne NUI: localStorage)
  useEffect(() => {
    if (loadedSaved) return;
    let cancelled = false;
    post("getHomeLayout", { device })
      .then((saved) => {
        if (cancelled) return;
        savedRef.current = Array.isArray(saved) ? saved : [];
        setLoadedSaved(true);
      })
      .catch(() => {
        if (cancelled) return;
        try {
          const raw = localStorage.getItem(
            device === "tablet" ? "homeLayout_tablet" : "homeLayout"
          );
          savedRef.current = raw ? JSON.parse(raw) : [];
        } catch {
          savedRef.current = [];
        }
        setLoadedSaved(true);
      });
    return () => {
      cancelled = true;
    };
  }, [loadedSaved, device]);

  // Layout mit der App-Liste abgleichen (neue/entfernte/versteckte Apps)
  useEffect(() => {
    if (!loadedSaved || !apps) return;
    if (dragRef.current) return;
    const base = layout ?? savedRef.current;
    const next = normalizeLayout(base, apps);
    if (!layout || JSON.stringify(layout) !== JSON.stringify(next)) {
      applyLayout(next);
    }
  }, [apps, loadedSaved]);

  const persistFor = (l: LayoutItem[], dev: string) => {
    post("saveHomeLayout", { layout: l, device: dev }).catch(() => {
      try {
        localStorage.setItem(
          dev === "tablet" ? "homeLayout_tablet" : "homeLayout",
          JSON.stringify(l)
        );
      } catch {}
    });
  };

  const persist = (l: LayoutItem[]) => persistFor(l, deviceRef.current);

  const scheduleSave = () => {
    clearTimeout(saveTimer.current);
    saveTimer.current = setTimeout(() => {
      saveTimer.current = null;
      persist(layoutRef.current);
    }, 600);
  };

  // Ausstehende Speicherung beim Verlassen des Homescreens ausfuehren
  useEffect(
    () => () => {
      if (saveTimer.current) {
        clearTimeout(saveTimer.current);
        persist(layoutRef.current);
      }
    },
    []
  );

  const appsById = useMemo(() => {
    const map: { [id: string]: AppInfo } = {};
    (apps || []).forEach((a: AppInfo) => (map[a.id] = a));
    return map;
  }, [apps]);

  const items = layout || [];
  const pageCount = Math.max(1, Math.ceil(items.length / perPage));
  const pages: LayoutItem[][] = [];
  for (let i = 0; i < pageCount; i++) {
    pages.push(items.slice(i * perPage, (i + 1) * perPage));
  }

  useEffect(() => {
    if (pageIdx > pageCount - 1) setPageIdx(pageCount - 1);
  }, [pageCount, pageIdx]);

  // ---- Geometrie ------------------------------------------------------
  // Das Handy ist per CSS skaliert (uiScale), Mauskoordinaten sind aber in
  // Bildschirm-Pixeln — daher alles ueber offsetWidth zurueckrechnen

  const trackW =
    gridW > 0
      ? (gridW - GRID_PAD_X * 2 - (cols - 1) * GRID_GAP_X) / cols
      : TILE;
  const tileX = (idx: number) =>
    GRID_PAD_X + (idx % cols) * (trackW + GRID_GAP_X) + (trackW - TILE) / 2;
  const tileY = (idx: number) =>
    GRID_PAD_T + Math.floor(idx / cols) * ROW_PITCH;

  const getScale = () => {
    const el = rootRef.current;
    if (!el || !el.offsetWidth) return 1;
    return el.getBoundingClientRect().width / el.offsetWidth || 1;
  };

  const toLocal = (el: HTMLElement, clientX: number, clientY: number) => {
    const rect = el.getBoundingClientRect();
    const scale = getScale();
    return {
      x: (clientX - rect.left) / scale,
      y: (clientY - rect.top) / scale,
      w: el.offsetWidth,
    };
  };

  const homeCellAt = (clientX: number, clientY: number) => {
    const grid = gridRefs.current[pageIdxRef.current];
    if (!grid) return null;
    const { x, y, w } = toLocal(grid, clientX, clientY);
    const tw =
      (w - GRID_PAD_X * 2 - (cols - 1) * GRID_GAP_X) / cols;
    const col = clamp(
      Math.floor((x - GRID_PAD_X) / (tw + GRID_GAP_X)),
      0,
      cols - 1
    );
    const row = clamp(
      Math.floor((y - GRID_PAD_T) / ROW_PITCH),
      0,
      Math.ceil(perPage / cols) - 1
    );
    const cx = GRID_PAD_X + col * (tw + GRID_GAP_X) + tw / 2;
    const cy = GRID_PAD_T + row * ROW_PITCH + TILE / 2;
    return {
      idx: row * cols + col,
      dist: Math.hypot(x - cx, y - cy),
      x,
      w,
    };
  };

  const folderCellAt = (clientX: number, clientY: number) => {
    const grid = folderGridRef.current;
    if (!grid) return null;
    const { x, y, w } = toLocal(grid, clientX, clientY);
    const tw = (w - (FOLDER_COLS - 1) * FOLDER_GAP) / FOLDER_COLS;
    const col = clamp(Math.floor(x / (tw + FOLDER_GAP)), 0, FOLDER_COLS - 1);
    const row = Math.max(0, Math.floor(y / FOLDER_ROW_PITCH));
    return { idx: row * FOLDER_COLS + col };
  };

  // ---- Drag & Drop ----------------------------------------------------
  // Eigene Maus-Logik statt HTML5-Drag: mousedown startet einen Long-Press
  // (Normalmodus) bzw. armiert den Drag (Bearbeitungsmodus); alles, was
  // sich waehrend des Drags aendert, laeuft ueber Refs, weil die
  // window-Listener an den Closure-Stand vom mousedown gebunden sind.

  const clearCombine = () => {
    if (combineRef.current) {
      combineRef.current = null;
      setCombineId(null);
    }
  };

  const moveGhost = (clientX: number, clientY: number) => {
    if (!rootRef.current) return;
    const local = toLocal(rootRef.current, clientX, clientY);
    ghostPosRef.current = { x: local.x, y: local.y };
    if (ghostRef.current) {
      ghostRef.current.style.left = `${local.x - TILE / 2}px`;
      ghostRef.current.style.top = `${local.y - TILE / 2}px`;
    }
  };

  const handleEdgeFlip = (cell: { x: number; w: number }, session: any) => {
    const totalPages = Math.max(
      1,
      Math.ceil(layoutRef.current.length / perPage)
    );
    const atLeft = cell.x < PAGE_FLIP_ZONE && pageIdxRef.current > 0;
    const atRight =
      cell.x > cell.w - PAGE_FLIP_ZONE && pageIdxRef.current < totalPages - 1;
    const dir = atLeft ? -1 : atRight ? 1 : 0;

    if (dir === 0) {
      clearTimeout(flipTimer.current);
      flipTimer.current = null;
      session.flipDir = 0;
      return;
    }
    if (session.flipDir === dir && flipTimer.current) return;

    session.flipDir = dir;
    clearTimeout(flipTimer.current);
    flipTimer.current = setTimeout(() => {
      flipTimer.current = null;
      session.flipDir = 0;
      const pagesNow = Math.max(
        1,
        Math.ceil(layoutRef.current.length / perPage)
      );
      const newPage = clamp(pageIdxRef.current + dir, 0, pagesNow - 1);
      if (newPage === pageIdxRef.current) return;
      setPageIdx(newPage);
      // Gezogenes Element auf die neue Seite mitnehmen
      const cur = layoutRef.current;
      const from = cur.findIndex((i) => i.id === session.itemId);
      if (from < 0) return;
      const to =
        dir > 0
          ? Math.min(newPage * perPage, cur.length - 1)
          : Math.min((newPage + 1) * perPage - 1, cur.length - 1);
      applyLayout(arrayMove(cur, from, to));
    }, PAGE_FLIP_DELAY);
  };

  const cancelPendingReorder = (session: any) => {
    if (session.reorderTimer) {
      clearTimeout(session.reorderTimer);
      session.reorderTimer = null;
    }
    session.pendingReorderTo = null;
  };

  const moveHomeDrag = (e: MouseEvent, session: any) => {
    const cell = homeCellAt(e.clientX, e.clientY);
    if (!cell) return;

    handleEdgeFlip(cell, session);

    const l = layoutRef.current;
    const fromIdx = l.findIndex((i) => i.id === session.itemId);
    if (fromIdx < 0) return;

    const pageStart = pageIdxRef.current * perPage;
    const pageItems = Math.min(perPage, l.length - pageStart);
    if (pageItems <= 0) return;
    const targetIdx = pageStart + Math.min(cell.idx, pageItems - 1);
    const target = l[targetIdx];
    if (!target || target.id === session.itemId) {
      clearCombine();
      cancelPendingReorder(session);
      return;
    }

    const dragged = l[fromIdx];

    // Ordner-Absicht hat Vorrang: nahe der Kachelmitte wird nie umsortiert
    if (
      dragged.type === "app" &&
      cell.dist < COMBINE_RADIUS &&
      cell.idx < pageItems
    ) {
      cancelPendingReorder(session);
      if (combineRef.current !== target.id) {
        combineRef.current = target.id;
        session.combineSince = performance.now();
        setCombineId(target.id);
      }
      return;
    }

    clearCombine();

    // Umsortieren erst nach kurzem Verweilen ueber derselben Zelle
    if (session.pendingReorderTo === targetIdx) return;
    cancelPendingReorder(session);
    session.pendingReorderTo = targetIdx;
    session.reorderTimer = setTimeout(() => {
      session.reorderTimer = null;
      session.pendingReorderTo = null;
      const cur = layoutRef.current;
      const from = cur.findIndex((i) => i.id === session.itemId);
      if (from < 0) return;
      const to = Math.min(targetIdx, cur.length - 1);
      if (from !== to) applyLayout(arrayMove(cur, from, to));
    }, REORDER_DELAY_MS);
  };

  const moveFolderDrag = (e: MouseEvent, session: any) => {
    const folderId = openFolderRef.current;
    if (!folderId) return;
    const cell = folderCellAt(e.clientX, e.clientY);
    if (!cell) return;
    const cur = layoutRef.current;
    const fi = cur.findIndex((i) => i.id === folderId);
    if (fi < 0) return;
    const folder = cur[fi];
    if (folder.type !== "folder") return;
    const from = folder.apps.indexOf(session.itemId);
    const to = Math.min(cell.idx, folder.apps.length - 1);
    if (from < 0 || from === to) return;
    const copy = [...cur];
    copy[fi] = { ...folder, apps: arrayMove(folder.apps, from, to) };
    applyLayout(copy);
  };

  const beginPress = useCallback(
    (e: React.MouseEvent, itemId: string, source: "home" | "folder") => {
      if (e.button !== 0) return;
      e.preventDefault();

      const session: any = {
        itemId,
        source,
        startX: e.clientX,
        startY: e.clientY,
        lastX: e.clientX,
        lastY: e.clientY,
        armed: editModeRef.current,
        dragging: false,
        flipDir: 0,
        combineSince: 0,
      };
      pressRef.current = session;

      if (!editModeRef.current) {
        session.timer = setTimeout(() => {
          suppressClick.current = true;
          session.armed = true;
          setEditMode(true);
        }, LONG_PRESS_MS);
      }

      const onMove = (ev: MouseEvent) => {
        const s = pressRef.current;
        if (s !== session) return;
        s.lastX = ev.clientX;
        s.lastY = ev.clientY;
        if (!s.dragging) {
          const dist = Math.hypot(ev.clientX - s.startX, ev.clientY - s.startY);
          if (dist <= DRAG_START_DIST) return;
          clearTimeout(s.timer);
          if (!s.armed) return; // Normalmodus: Bewegung = Swipe, kein Drag
          s.dragging = true;
          dragRef.current = s;
          suppressClick.current = true;
          setDrag({ itemId: s.itemId, source: s.source });
        }
        moveGhost(ev.clientX, ev.clientY);
        if (s.source === "folder") moveFolderDrag(ev, s);
        else moveHomeDrag(ev, s);
      };

      const onUp = () => {
        window.removeEventListener("mousemove", onMove);
        window.removeEventListener("mouseup", onUp);
        const s = pressRef.current;
        if (s !== session) return;
        pressRef.current = null;
        clearTimeout(s.timer);
        clearTimeout(flipTimer.current);
        flipTimer.current = null;

        // Der native Click direkt nach dem mouseup wird noch geschluckt;
        // kommt keiner (z.B. Drop neben einer Kachel), Flag wieder freigeben
        if (suppressClick.current) {
          setTimeout(() => {
            suppressClick.current = false;
          }, 150);
        }

        if (!s.dragging) return;

        // Kombinieren nur, wenn der Cursor beim Loslassen wirklich noch ueber
        // der Mitte der Ziel-Kachel steht (gegen veraltete Hover-Ziele) und
        // dort kurz verweilt wurde (gegen Ordner aus Versehen)
        const combineTarget = combineRef.current;
        const combineHeld = s.combineSince
          ? performance.now() - s.combineSince
          : 0;
        let combineValid = false;
        if (
          s.source === "home" &&
          combineTarget &&
          combineHeld >= COMBINE_HOLD_MS
        ) {
          const cell = homeCellAt(s.lastX, s.lastY);
          const cur = layoutRef.current;
          const pageStart = pageIdxRef.current * perPage;
          combineValid =
            !!cell &&
            cell.dist < COMBINE_RADIUS &&
            cur[pageStart + cell.idx]?.id === combineTarget;
        }

        if (combineValid && combineTarget) {
          cancelPendingReorder(s);
          // App auf App = neuen Ordner erstellen, App auf Ordner = einlegen
          const cur = layoutRef.current;
          const from = cur.findIndex((i) => i.id === s.itemId);
          const to = cur.findIndex((i) => i.id === combineTarget);
          if (from >= 0 && to >= 0 && from !== to) {
            const dragged = cur[from];
            const target = cur[to];
            if (dragged.type === "app") {
              const copy = [...cur];
              if (target.type === "folder") {
                copy[to] = { ...target, apps: [...target.apps, dragged.id] };
              } else {
                copy[to] = {
                  type: "folder",
                  id: "folder_" + Date.now(),
                  name: locales?.folderDefaultName || "Ordner",
                  apps: [target.id, dragged.id],
                };
              }
              copy.splice(from, 1);
              applyLayout(copy);
            }
          }
        } else if (s.pendingReorderTo != null) {
          // Schnell losgelassen, bevor der Verweil-Timer feuerte:
          // die beabsichtigte Umsortierung trotzdem ausfuehren
          const pendingTo = s.pendingReorderTo;
          cancelPendingReorder(s);
          const cur = layoutRef.current;
          const from = cur.findIndex((i) => i.id === s.itemId);
          const to = Math.min(pendingTo, cur.length - 1);
          if (from >= 0 && from !== to) applyLayout(arrayMove(cur, from, to));
        }

        dragRef.current = null;
        setDrag(null);
        combineRef.current = null;
        setCombineId(null);
        scheduleSave();
      };

      window.addEventListener("mousemove", onMove);
      window.addEventListener("mouseup", onUp);
    },
    // device: Spaltenzahl/Seitengroesse stecken in den Drag-Closures
    [locales, device]
  );

  // ---- Aktionen -------------------------------------------------------

  const finishEdit = () => {
    setEditMode(false);
    clearTimeout(saveTimer.current);
    saveTimer.current = null;
    persist(layoutRef.current);
  };

  const handleItemClick = (item: LayoutItem) => {
    if (suppressClick.current) {
      suppressClick.current = false;
      return;
    }
    if (item.type === "folder") {
      setOpenFolderId(item.id);
      return;
    }
    if (editModeRef.current) return;
    if (appsById[item.id]?.downloading) return;
    navigate("/" + item.id);
  };

  const handleFolderAppClick = (id: string) => {
    if (suppressClick.current) {
      suppressClick.current = false;
      return;
    }
    if (editModeRef.current) return;
    if (appsById[id]?.downloading) return;
    navigate("/" + id);
  };

  const removeFromFolder = (folderId: string, appId: string) => {
    const l = layoutRef.current;
    const idx = l.findIndex((i) => i.id === folderId);
    if (idx < 0) return;
    const folder = l[idx];
    if (folder.type !== "folder") return;
    const rest = folder.apps.filter((a) => a !== appId);
    const copy = [...l];
    if (rest.length === 0) copy.splice(idx, 1);
    else copy[idx] = { ...folder, apps: rest };
    copy.push({ type: "app", id: appId });
    applyLayout(copy);
    if (rest.length === 0) setOpenFolderId(null);
    scheduleSave();
  };

  const renameFolder = (folderId: string, name: string) => {
    applyLayout(
      layoutRef.current.map((i) =>
        i.id === folderId && i.type === "folder" ? { ...i, name } : i
      )
    );
    scheduleSave();
  };

  // ---- Render ---------------------------------------------------------

  const openFolder =
    openFolderId != null
      ? (items.find(
          (i) => i.id === openFolderId && i.type === "folder"
        ) as LayoutFolder | undefined)
      : undefined;

  const dragItem = drag
    ? drag.source === "folder"
      ? ({ type: "app", id: drag.itemId } as LayoutItem)
      : items.find((i) => i.id === drag.itemId)
    : undefined;

  const folderGridW = FOLDER_COLS * TILE + (FOLDER_COLS - 1) * FOLDER_GAP;

  return (
    <AppTemplate className="flex flex-col items-center !h-full !bg-transparent w-full">
      <div ref={rootRef} className="absolute inset-0 select-none">
        <SwipeableViews
          index={pageIdx}
          onChangeIndex={(index: number) => setPageIdx(index)}
          enableMouseEvents={!editMode}
          disabled={editMode}
          containerStyle={{ width: "100%", height: "100%" }}
          style={{ width: "100%", height: "100%" }}
        >
          {pages.map((pageItems, pi) => (
            <div
              key={pi}
              ref={(el) => {
                gridRefs.current[pi] = el;
              }}
              className="relative w-full h-full"
            >
              {pageItems.map((item, idx) => {
                const isDragged =
                  drag?.source === "home" && drag.itemId === item.id;
                return (
                  <div
                    key={item.id}
                    className="absolute left-0 top-0"
                    style={{
                      width: TILE,
                      height: TILE,
                      transform: `translate(${tileX(idx)}px, ${tileY(idx)}px)`,
                      transition: TILE_TRANSITION,
                      zIndex: isDragged ? 5 : combineId === item.id ? 2 : 1,
                    }}
                  >
                    <HomeTile
                      item={item}
                      appsById={appsById}
                      editMode={editMode}
                      wiggleAlt={idx % 2 === 1}
                      dragging={isDragged}
                      combineTarget={combineId === item.id}
                      onMouseDown={(e) => beginPress(e, item.id, "home")}
                      onClick={() => handleItemClick(item)}
                    />
                  </div>
                );
              })}
            </div>
          ))}
        </SwipeableViews>

        {editMode && (
          <button
            onClick={finishEdit}
            className="absolute left-1/2 -translate-x-1/2 top-[16px] z-[45] bg-black/40 text-white text-xs font-semibold px-4 py-[3px] rounded-full backdrop-blur-sm cursor-pointer"
          >
            {locales?.homeEditDone || "Fertig"}
          </button>
        )}

        {pageCount > 1 && (
          <div className="absolute flex bottom-12 gap-2 left-1/2 -translate-x-1/2 z-20">
            {pages.map((_, index) => (
              <div
                key={"home" + index}
                onClick={() => setPageIdx(index)}
                className={`w-3 h-3 rounded-full bg-white cursor-pointer ${
                  pageIdx === index ? "bg-opacity-70" : "bg-opacity-30"
                }`}
              />
            ))}
          </div>
        )}

        {openFolder && (
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            className="absolute inset-0 z-40 flex flex-col items-center justify-center bg-black/60 backdrop-blur-[2px]"
            onMouseDown={(e) => {
              if (e.target === e.currentTarget) setOpenFolderId(null);
            }}
          >
            {editMode ? (
              <input
                value={openFolder.name}
                maxLength={20}
                onChange={(e) => renameFolder(openFolder.id, e.target.value)}
                placeholder={locales?.folderNamePlaceholder || "Ordnername"}
                className="bg-white/20 text-white text-center text-lg rounded-md outline-none px-2 py-1 mb-4 w-[180px] placeholder-white/50"
              />
            ) : (
              <div className="text-white text-lg mb-4 select-none">
                {openFolder.name}
              </div>
            )}

            <div className="bg-white/10 rounded-2xl p-4 max-h-[420px] overflow-y-auto">
              <div
                ref={folderGridRef}
                className="relative"
                style={{
                  width: folderGridW,
                  height:
                    Math.max(1, Math.ceil(openFolder.apps.length / FOLDER_COLS)) *
                      FOLDER_ROW_PITCH -
                    FOLDER_GAP,
                }}
              >
                {openFolder.apps.map((id, idx) => (
                  <div
                    key={id}
                    className="absolute left-0 top-0"
                    style={{
                      width: TILE,
                      height: TILE,
                      transform: `translate(${
                        (idx % FOLDER_COLS) * (TILE + FOLDER_GAP)
                      }px, ${
                        Math.floor(idx / FOLDER_COLS) * FOLDER_ROW_PITCH
                      }px)`,
                      transition: TILE_TRANSITION,
                      zIndex:
                        drag?.source === "folder" && drag.itemId === id ? 5 : 1,
                    }}
                  >
                    <div
                      className={`relative w-full h-full ${
                        drag?.source === "folder" && drag.itemId === id
                          ? "opacity-30"
                          : ""
                      }`}
                    >
                      <Tooltip
                        title={appsById[id]?.name || id}
                        disableHoverListener={editMode}
                      >
                        <div
                          onMouseDown={(e) => beginPress(e, id, "folder")}
                          onClick={() => handleFolderAppClick(id)}
                          className={`cursor-pointer ${
                            editMode
                              ? idx % 2
                                ? "app-wiggle app-wiggle-alt"
                                : "app-wiggle"
                              : ""
                          }`}
                        >
                          <AppIcon app={appsById[id]} />
                        </div>
                      </Tooltip>
                      {editMode && (
                        <div
                          onClick={() => removeFromFolder(openFolder.id, id)}
                          className="absolute -left-1.5 -top-1.5 z-10 w-5 h-5 rounded-full bg-zinc-200 text-zinc-800 flex items-center justify-center cursor-pointer shadow"
                        >
                          <span className="text-sm font-bold leading-none -mt-[2px]">
                            –
                          </span>
                        </div>
                      )}
                    </div>
                  </div>
                ))}
              </div>
            </div>
          </motion.div>
        )}

        {drag && dragItem && (
          <div
            ref={(el) => {
              ghostRef.current = el;
              if (el) {
                el.style.left = `${ghostPosRef.current.x - TILE / 2}px`;
                el.style.top = `${ghostPosRef.current.y - TILE / 2}px`;
              }
            }}
            className="absolute z-50 pointer-events-none"
          >
            <div className="scale-110 drop-shadow-xl">
              {dragItem.type === "folder" ? (
                <FolderIcon folder={dragItem} appsById={appsById} />
              ) : (
                <div
                  className="w-[60px] h-[60px] bg-cover rounded-lg"
                  style={{ backgroundImage: `url(./apps/${dragItem.id}.svg)` }}
                />
              )}
            </div>
          </div>
        )}
      </div>
    </AppTemplate>
  );
};

interface IHomeTile {
  item: LayoutItem;
  appsById: { [id: string]: AppInfo };
  editMode: boolean;
  wiggleAlt: boolean;
  dragging: boolean;
  combineTarget: boolean;
  onMouseDown: (e: React.MouseEvent) => void;
  onClick: () => void;
}

const HomeTile: FC<IHomeTile> = ({
  item,
  appsById,
  editMode,
  wiggleAlt,
  dragging,
  combineTarget,
  onMouseDown,
  onClick,
}) => {
  const { locales } = useCore();
  const name =
    item.type === "folder"
      ? item.name
      : appsById[item.id]?.downloading
      ? locales?.installing
      : appsById[item.id]?.name || item.id;

  return (
    <Tooltip title={name || ""} disableHoverListener={editMode}>
      <div
        onMouseDown={onMouseDown}
        onClick={onClick}
        className={`relative w-full h-full cursor-pointer ${
          dragging ? "opacity-30" : ""
        }`}
      >
        <div
          className={`rounded-xl ${
            editMode && !dragging
              ? wiggleAlt
                ? "app-wiggle app-wiggle-alt"
                : "app-wiggle"
              : ""
          } ${combineTarget ? "ring-2 ring-white/90 bg-white/20" : ""}`}
        >
          {item.type === "folder" ? (
            <FolderIcon folder={item} appsById={appsById} />
          ) : (
            <AppIcon app={appsById[item.id]} />
          )}
        </div>
      </div>
    </Tooltip>
  );
};

const AppIcon: FC<{ app?: AppInfo }> = ({ app }) => {
  const [loading, setLoading] = useState(true);

  if (!app) return null;

  return !loading ? (
    <div
      className="w-[60px] h-[60px] bg-cover relative rounded-lg p-[0.3rem]"
      style={{ backgroundImage: `url(./apps/${app.id}.svg)` }}
    >
      {app.downloading ? (
        <div className="w-full h-full bg-zinc-900 bg-opacity-60 flex items-center justify-center rounded-full p-2">
          <CircularProgress size={"18pt"} sx={{ color: "white" }} />
        </div>
      ) : (
        (app.notifications || 0) > 0 && (
          <div className="flex px-2 select-none items-center justify-center text-white text-sm rounded-full bg-red-500 absolute -right-1 -top-1">
            {app.notifications}
          </div>
        )
      )}
    </div>
  ) : (
    <div>
      <img
        src={`./apps/${app.id}.svg`}
        onLoad={() => setLoading(false)}
        className="hidden"
      />
      <Skeleton
        variant="rectangular"
        width={"60px"}
        height={"60px"}
        className="w-[60px] h-[60px] rounded-lg !bg-slate-500"
      />
    </div>
  );
};

const FolderIcon: FC<{
  folder: LayoutFolder;
  appsById: { [id: string]: AppInfo };
}> = ({ folder, appsById }) => {
  const notifications = folder.apps.reduce(
    (sum, id) => sum + (appsById[id]?.notifications || 0),
    0
  );

  return (
    <div className="w-[60px] h-[60px] relative rounded-lg bg-white/25 backdrop-blur-sm p-[7px]">
      <div className="grid grid-cols-3 gap-[3px]">
        {folder.apps.slice(0, 9).map((id) => (
          <div
            key={id}
            className="w-[13px] h-[13px] rounded-[3px] bg-cover"
            style={{ backgroundImage: `url(./apps/${id}.svg)` }}
          />
        ))}
      </div>
      {notifications > 0 && (
        <div className="flex px-2 select-none items-center justify-center text-white text-sm rounded-full bg-red-500 absolute -right-1 -top-1">
          {notifications}
        </div>
      )}
    </div>
  );
};

export default Home;
