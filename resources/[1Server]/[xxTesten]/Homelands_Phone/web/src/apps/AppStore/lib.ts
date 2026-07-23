export interface IStoreApp {
  id: string;
  name: string;
  category?: string;
  price?: number;
  publisher?: string;
  description?: string;
  featured?: boolean;
}

export interface IRatingSummary {
  count: number;
  average: number;
}

export interface IReview {
  id: number;
  author: string;
  rating: number;
  review?: string;
  timestamp: number;
  own?: boolean;
}

export const getPrice = (app: IStoreApp) => Number(app.price) || 0;

export const isGame = (app: IStoreApp) => app.category === "game";

export const formatCurrency = (amount: number) =>
  new Intl.NumberFormat("de-DE", {
    style: "currency",
    currency: "USD",
  }).format(amount);

export const formatDate = (timestamp: number) =>
  new Date(timestamp * 1000).toLocaleDateString("de-DE", {
    day: "2-digit",
    month: "2-digit",
    year: "numeric",
  });

// Bewertungs-Verteilung (5 -> 1 Sterne) aus den geladenen Rezensionen
export const getDistribution = (reviews: IReview[]) => {
  const dist = [0, 0, 0, 0, 0];
  reviews.forEach((r) => {
    if (r.rating >= 1 && r.rating <= 5) dist[r.rating - 1]++;
  });
  return dist;
};
