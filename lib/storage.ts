import type { AppState, Wishlist } from "./types";

const stateKey = "my-wishlist-state";
const listeners = new Set<() => void>();

export const makeId = () =>
  typeof crypto !== "undefined" && "randomUUID" in crypto
    ? crypto.randomUUID()
    : `${Date.now()}-${Math.random()}`;

export const cleanTitle = (value: string) => value.trim().replace(/\s+/g, " ");

export const createWishlist = (name: string): Wishlist => ({
  id: makeId(),
  name: cleanTitle(name) || "My Wishlist",
  items: [],
});

export const defaultState = (): AppState => {
  const wishlist = createWishlist("My Wishlist");
  return {
    user: null,
    activeWishlistId: wishlist.id,
    wishlists: [wishlist],
  };
};

const serverState = defaultState();
let memory: AppState | null = null;

const readState = (): AppState => {
  if (typeof window === "undefined") return serverState;
  if (memory) return memory;

  try {
    const saved = window.localStorage.getItem(stateKey);
    const parsed = saved ? (JSON.parse(saved) as AppState) : null;
    memory = parsed?.wishlists?.length ? parsed : defaultState();
  } catch {
    memory = defaultState();
  }

  return memory;
};

export const subscribe = (listener: () => void) => {
  listeners.add(listener);
  return () => listeners.delete(listener);
};

export const getSnapshot = () => readState();

export const getServerSnapshot = () => serverState;

export const updateState = (updater: (current: AppState) => AppState) => {
  memory = updater(readState());
  window.localStorage.setItem(stateKey, JSON.stringify(memory));
  listeners.forEach((listener) => listener());
};
