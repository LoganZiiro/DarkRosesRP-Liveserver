// Need it ? - Typen & Helfer

export interface ListingItem {
  name: string;
  label: string;
  amount: number;
}

export interface ListingVehicle {
  label: string;
  model?: number;
  plate: string;
}

export interface Bid {
  bidder_name: string;
  amount: number;
  time: number;
}

export type ListingType = "ad" | "direct" | "auction";

export interface Listing {
  id: number;
  type: ListingType;
  category: string;
  title: string;
  description?: string;
  image?: string;
  price: number;
  status: "active" | "reserved" | "sold" | "cancelled" | "expired";
  escrowState?: "held" | "delivered" | "returned" | null;
  sellerName: string;
  mine: boolean;
  boughtByMe: boolean;
  buyerName?: string;
  soldPrice?: number;
  createdAt: number;
  items?: ListingItem[];
  vehicle?: ListingVehicle;
  // Auktion
  endsIn?: number;
  highestBid?: number;
  highestBidderMe?: boolean;
  bidCount?: number;
  minBid?: number;
  bids?: Bid[];
  // Betrachter-Kontext
  conversationId?: number;
  acceptedAmount?: number;
}

export interface Conversation {
  id: number;
  listingId: number;
  title: string;
  image?: string;
  listingType: ListingType;
  listingStatus: string;
  price: number;
  partnerName: string;
  role: "buyer" | "seller";
  unread: number;
  lastMessage?: string;
  updatedAt: number;
}

export interface Message {
  id: number;
  sender: "buyer" | "seller" | "system";
  type: "text" | "offer" | "counter" | "system";
  content?: string;
  amount?: number;
  status?: "pending" | "accepted" | "declined" | "expired" | null;
  time: number;
}

export interface Category {
  id: string;
  label: string;
}

export interface NeedItConfig {
  categories: Category[];
  saleFeePercent: number;
  minPrice: number;
  maxPrice: number;
  maxItemsPerListing: number;
  auctionDurations: number[];
  minRaise: number;
  points: string[];
}

export interface PointStatus {
  nearPoint: boolean;
  pointLabel?: string;
  vehicle?: { plate: string; model: number; label: string } | null;
}

export const DEFAULT_CONFIG: NeedItConfig = {
  categories: [{ id: "sonstiges", label: "Sonstiges" }],
  saleFeePercent: 0,
  minPrice: 1,
  maxPrice: 10000000,
  maxItemsPerListing: 5,
  auctionDurations: [15, 30, 60],
  minRaise: 10,
  points: [],
};

// $-Formatierung mit deutschen Tausenderpunkten
export const money = (amount?: number | null): string => {
  const value = Math.floor(Number(amount) || 0);
  return "$" + value.toLocaleString("de-DE");
};

// Restzeit einer Auktion, z.B. "2T 4h", "3h 12m", "4m 20s"
export const formatCountdown = (seconds: number): string => {
  if (seconds <= 0) return "beendet";
  const d = Math.floor(seconds / 86400);
  const h = Math.floor((seconds % 86400) / 3600);
  const m = Math.floor((seconds % 3600) / 60);
  const s = Math.floor(seconds % 60);

  if (d > 0) return `${d}T ${h}h`;
  if (h > 0) return `${h}h ${m}m`;
  if (m > 0) return `${m}m ${s}s`;
  return `${s}s`;
};

// Zeitstempel relativ, z.B. "vor 5 Min."
export const timeAgo = (unix?: number): string => {
  if (!unix) return "";
  const diff = Math.max(0, Math.floor(Date.now() / 1000) - unix);
  if (diff < 60) return "gerade eben";
  if (diff < 3600) return `vor ${Math.floor(diff / 60)} Min.`;
  if (diff < 86400) return `vor ${Math.floor(diff / 3600)} Std.`;
  return `vor ${Math.floor(diff / 86400)} Tg.`;
};

export const listingTypeLabel = (type: ListingType): string => {
  if (type === "direct") return "Sofortkauf";
  if (type === "auction") return "Auktion";
  return "Anzeige";
};

export const statusLabel = (listing: Listing): string => {
  switch (listing.status) {
    case "active":
      return listing.type === "auction" ? "Läuft" : "Aktiv";
    case "reserved":
      return "Reserviert";
    case "sold":
      return listing.escrowState === "held" ? "Verkauft – Abholung offen" : "Verkauft";
    case "cancelled":
      return listing.escrowState === "held" ? "Zurückgezogen – Ware am Punkt" : "Zurückgezogen";
    case "expired":
      return listing.escrowState === "held" ? "Abgelaufen – Ware am Punkt" : "Abgelaufen";
    default:
      return listing.status;
  }
};

// Lua kann leere Arrays als {} liefern
export const asArray = <T>(value: any): T[] => (Array.isArray(value) ? value : []);
