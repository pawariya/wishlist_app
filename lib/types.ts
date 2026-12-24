export type Product = {
  id: string;
  name: string;
  price: string;
  url: string;
  image: string;
};

export type Wishlist = {
  id: string;
  name: string;
  items: Product[];
};

export type User = {
  name: string;
  email: string;
};

export type AppState = {
  user: User | null;
  activeWishlistId: string;
  wishlists: Wishlist[];
};
