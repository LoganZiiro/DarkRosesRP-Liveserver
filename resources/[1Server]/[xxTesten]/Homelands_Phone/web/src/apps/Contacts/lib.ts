import { post } from "../../lib/post";

export interface IContact {
  id?: string;
  name: string;
  number: string;
  profile?: string | null;
  favourite?: boolean;
  default?: boolean;
}

export interface INearbyDevice {
  id: number;
  name: string;
  distance: number;
}

/* -------------------------------------------------------------------------- */
/* API-Wrapper: nutzt die NUI-Callbacks, faellt im Browser-Dev auf Testdaten   */
/* zurueck, damit Redesign + Teilen-Flow in der Vorschau testbar sind.         */
/* -------------------------------------------------------------------------- */

const DEV: boolean = Boolean((import.meta as any).env?.DEV);
const LS_CONTACTS = "contacts_dev_v1";
const LS_DEVICENAME = "contacts_devicename_dev_v1";

const devSeed = (): IContact[] => [
  { id: "seed-1", name: "Bob Miller", number: "555-0142", favourite: true },
  { id: "seed-2", name: "Sarah Klein", number: "555-0199" },
  { id: "seed-3", name: "Mike Ross", number: "555-0177" },
  { id: "seed-4", name: "Lena Fischer", number: "555-0163", favourite: true },
  { id: "seed-5", name: "Anna Weber", number: "555-0125" },
];

function devLoad(): IContact[] {
  try {
    const raw = localStorage.getItem(LS_CONTACTS);
    if (raw) return JSON.parse(raw);
  } catch {}
  const seed = devSeed();
  devStore(seed);
  return seed;
}

function devStore(contacts: IContact[]) {
  try {
    localStorage.setItem(LS_CONTACTS, JSON.stringify(contacts));
  } catch {}
}

export async function apiGetContacts(): Promise<IContact[]> {
  try {
    const data = await post<IContact[]>("getContacts");
    return Array.isArray(data) ? data : [];
  } catch {
    if (DEV) return devLoad();
    return [];
  }
}

// SIM-Status: ohne aktive SIM lassen sich keine Kontakte speichern.
export async function apiGetSimStatus(): Promise<{ hasSim: boolean; number?: string }> {
  try {
    const res = await post<{ hasSim: boolean; number?: string }>(
      "contacts:getSimStatus"
    );
    return { hasSim: !!res?.hasSim, number: res?.number };
  } catch {
    if (DEV) {
      // In der Vorschau ueber localStorage testbar: "contacts_dev_nosim" = "1"
      const noSim = localStorage.getItem("contacts_dev_nosim") === "1";
      return { hasSim: !noSim, number: noSim ? undefined : "555-0100" };
    }
    return { hasSim: true };
  }
}

export async function apiGetDeviceName(): Promise<{ name: string; fallback: string }> {
  try {
    return await post("contactshare:getDeviceName");
  } catch {
    if (DEV) {
      return {
        name: localStorage.getItem(LS_DEVICENAME) || "",
        fallback: "Handy von Max Mustermann",
      };
    }
    return { name: "", fallback: "" };
  }
}

export async function apiSetDeviceName(name: string): Promise<boolean> {
  try {
    return await post("contactshare:setDeviceName", { name });
  } catch {
    if (DEV) {
      localStorage.setItem(LS_DEVICENAME, name);
      return true;
    }
    return false;
  }
}

export async function apiGetNearby(): Promise<{
  devices: INearbyDevice[];
  deviceName?: string;
  error?: string;
}> {
  try {
    return await post("contactshare:getNearby");
  } catch {
    if (DEV) {
      return {
        deviceName:
          localStorage.getItem(LS_DEVICENAME) || "Handy von Max Mustermann",
        devices: [
          { id: 2, name: "Handy von Bob Miller", distance: 2 },
          { id: 3, name: "Sarahs iFruit", distance: 5 },
          { id: 4, name: "Handy von Mike Ross", distance: 8 },
        ],
      };
    }
    return { devices: [] };
  }
}

export async function apiShareSend(target: number): Promise<{ ok?: boolean; error?: string }> {
  try {
    return await post("contactshare:send", { target });
  } catch {
    if (DEV) {
      // Vorschau: nach kurzer Zeit eine eingehende Freigabe simulieren
      setTimeout(() => {
        window.postMessage(
          {
            type: "contactshare:incoming",
            data: { name: "Handy von Bob Miller", number: "555-0142", timeout: 60 },
          },
          "*"
        );
      }, 1500);
      return { ok: true };
    }
    return { error: "Fehler beim Senden" };
  }
}

export async function apiShareRespond(accepted: boolean): Promise<{
  ok?: boolean;
  declined?: boolean;
  error?: string;
  name?: string;
  number?: string;
}> {
  try {
    return await post("contactshare:respond", { accepted });
  } catch {
    if (DEV) {
      if (accepted) {
        const contacts = devLoad();
        contacts.push({ id: `dev-${Date.now()}`, name: "Handy von Bob Miller", number: "555-0142" });
        devStore(contacts);
      }
      return { ok: true };
    }
    return { error: "Fehler" };
  }
}
