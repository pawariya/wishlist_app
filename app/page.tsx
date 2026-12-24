"use client";

import { FormEvent, useMemo, useState, useSyncExternalStore } from "react";
import {
  cleanTitle,
  createWishlist,
  getServerSnapshot,
  getSnapshot,
  makeId,
  subscribe,
  updateState,
} from "@/lib/storage";
import type { Product } from "@/lib/types";

type ModalMode = "product" | "wishlist" | null;

const GRID_COLUMNS = 4;

export default function Home() {
  const app = useSyncExternalStore(subscribe, getSnapshot, getServerSnapshot);
  const [authMode, setAuthMode] = useState<"create" | "signin">("create");
  const [modal, setModal] = useState<ModalMode>(null);
  const [menuOpen, setMenuOpen] = useState(false);
  const [toast, setToast] = useState("");

  const activeWishlist = useMemo(
    () => app.wishlists.find((wishlist) => wishlist.id === app.activeWishlistId) ?? app.wishlists[0],
    [app],
  );

  const notify = (message: string) => {
    setToast(message);
    window.setTimeout(() => setToast(""), 2200);
  };

  const submitAuth = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    const form = new FormData(event.currentTarget);
    const email = String(form.get("email") || "");
    const typedName = cleanTitle(String(form.get("name") || "")).split(" ")[0];
    const name = typedName || email.split("@")[0] || "Riya";

    updateState((current) => ({
      ...current,
      user: { name, email },
      wishlists: current.wishlists.map((wishlist, index) =>
        index === 0 && wishlist.name === "My Wishlist"
          ? { ...wishlist, name: `${name}'s Wishlist` }
          : wishlist,
      ),
    }));
  };

  const addProduct = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    const form = new FormData(event.currentTarget);
    const product: Product = {
      id: makeId(),
      name: cleanTitle(String(form.get("name") || "Untitled product")),
      price: cleanTitle(String(form.get("price") || "")) || "Price unavailable",
      url: String(form.get("url") || "").trim(),
      image: String(form.get("image") || "").trim(),
    };

    updateState((current) => ({
      ...current,
      wishlists: current.wishlists.map((wishlist) =>
        wishlist.id === current.activeWishlistId
          ? { ...wishlist, items: [...wishlist.items, product] }
          : wishlist,
      ),
    }));
    setModal(null);
    notify("Product added");
  };

  const removeProduct = (id: string) => {
    updateState((current) => ({
      ...current,
      wishlists: current.wishlists.map((wishlist) =>
        wishlist.id === current.activeWishlistId
          ? { ...wishlist, items: wishlist.items.filter((item) => item.id !== id) }
          : wishlist,
      ),
    }));
    notify("Product removed");
  };

  const addWishlist = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    const form = new FormData(event.currentTarget);
    const wishlist = createWishlist(String(form.get("name") || ""));
    updateState((current) => ({
      ...current,
      activeWishlistId: wishlist.id,
      wishlists: [...current.wishlists, wishlist],
    }));
    setModal(null);
    notify("Wishlist created");
  };

  if (!app.user) {
    return (
      <main className="loginView">
        <section className="loginStack" aria-label="Account">
          <div className="avatar" aria-hidden="true">
            <span>♡</span>
          </div>
          <h1>MY WISHLIST</h1>
          <form className="authCard" onSubmit={submitAuth}>
            <div className="authTabs">
              <button
                className={authMode === "create" ? "active" : ""}
                type="button"
                onClick={() => setAuthMode("create")}
              >
                Create
              </button>
              <button
                className={authMode === "signin" ? "active" : ""}
                type="button"
                onClick={() => setAuthMode("signin")}
              >
                Sign In
              </button>
            </div>
            {authMode === "create" && (
              <>
                <label htmlFor="name">Name</label>
                <input id="name" name="name" placeholder="Riya" autoComplete="name" required />
              </>
            )}
            <label htmlFor="email">Email</label>
            <input id="email" name="email" type="email" placeholder="you@email.com" autoComplete="email" required />
            <label htmlFor="password">Password</label>
            <input
              id="password"
              name="password"
              type="password"
              placeholder="Password"
              autoComplete={authMode === "create" ? "new-password" : "current-password"}
              required
            />
            <button className="darkButton" type="submit">
              {authMode === "create" ? "Create Account" : "Sign In"}
            </button>
          </form>
          <p className="tagline">
            Your dream wishlist,
            <br />
            designed by you.
          </p>
        </section>
      </main>
    );
  }

  const remainder = activeWishlist.items.length % GRID_COLUMNS;
  const paddedToRow =
    remainder === 0 ? activeWishlist.items.length : activeWishlist.items.length + (GRID_COLUMNS - remainder);
  const totalCells = Math.max(paddedToRow + GRID_COLUMNS, GRID_COLUMNS * 2);

  return (
    <main className="appShell">
      <div className="cornerCell">
        <button
          className="plusButton"
          aria-label="Open menu"
          aria-expanded={menuOpen}
          onClick={() => setMenuOpen((open) => !open)}
        >
          <span />
        </button>
        {menuOpen && (
          <>
            <div className="menuScrim" onMouseDown={() => setMenuOpen(false)} />
            <div className="cornerMenu" role="menu">
              <button
                role="menuitem"
                onClick={() => {
                  setMenuOpen(false);
                  setModal("product");
                }}
              >
                Add product
              </button>
              <button
                role="menuitem"
                onClick={() => {
                  setMenuOpen(false);
                  setModal("wishlist");
                }}
              >
                New wishlist
              </button>
            </div>
          </>
        )}
      </div>

      <header className="topbar">
        <nav className="tabs" aria-label="Wishlists">
          {app.wishlists.map((wishlist) => (
            <button
              key={wishlist.id}
              className={`wishlistTab ${wishlist.id === app.activeWishlistId ? "selected" : ""}`}
              onClick={() => updateState((current) => ({ ...current, activeWishlistId: wishlist.id }))}
            >
              <span>{wishlist.name}</span>
            </button>
          ))}
        </nav>
        <div className="accountBar">
          <button onClick={() => updateState((current) => ({ ...current, user: null }))}>SIGN OUT</button>
          <div className="avatar smallAvatar" aria-hidden="true">
            <span>{app.user.name.charAt(0).toUpperCase()}</span>
          </div>
        </div>
      </header>

      <section className="gridWrap">
        {activeWishlist.items.length === 0 && (
          <p className="emptyState">
            Click the plus sign and add a product.
            <br />
            Your wishlist starts here.
          </p>
        )}
        <div className="productGrid">
          {Array.from({ length: totalCells }, (_, index) => {
            const item = activeWishlist.items[index];
            if (!item) {
              return <div className="productCell empty" key={`empty-${index}`} aria-hidden="true" />;
            }

            return (
              <article className="productCell" key={item.id}>
                <div className="cellActions">
                  <button aria-label="Remove product" onClick={() => removeProduct(item.id)}>
                    x
                  </button>
                </div>
                <div className="productCard">
                  {item.image ? (
                    // eslint-disable-next-line @next/next/no-img-element
                    <img src={item.image} alt="" />
                  ) : (
                    <div className="productFallback">{item.name.charAt(0).toUpperCase()}</div>
                  )}
                  {item.url ? (
                    <a href={item.url} target="_blank" rel="noreferrer" className="productName">
                      {item.name}
                    </a>
                  ) : (
                    <p className="productName">{item.name}</p>
                  )}
                  <p className="productPrice">{item.price}</p>
                </div>
              </article>
            );
          })}
        </div>
      </section>

      {modal === "product" && (
        <div className="modalBackdrop" onMouseDown={() => setModal(null)}>
          <section className="modal" role="dialog" aria-modal="true" onMouseDown={(event) => event.stopPropagation()}>
            <h2>ADD A PRODUCT</h2>
            <p>Save a product to this wishlist. A link and image are optional for now.</p>
            <form onSubmit={addProduct}>
              <label htmlFor="productName">Name</label>
              <input id="productName" name="name" placeholder="Product name" required />
              <label htmlFor="productPrice">Price</label>
              <input id="productPrice" name="price" placeholder="$24" />
              <label htmlFor="productUrl">Product link</label>
              <input id="productUrl" name="url" placeholder="https://store.com/product" />
              <label htmlFor="productImage">Image link</label>
              <input id="productImage" name="image" placeholder="https://store.com/image.jpg" />
              <div className="modalActions">
                <button className="lightButton" type="button" onClick={() => setModal(null)}>
                  Cancel
                </button>
                <button className="solidButton" type="submit">
                  Add
                </button>
              </div>
            </form>
          </section>
        </div>
      )}

      {modal === "wishlist" && (
        <div className="modalBackdrop" onMouseDown={() => setModal(null)}>
          <section className="modal" role="dialog" aria-modal="true" onMouseDown={(event) => event.stopPropagation()}>
            <h2>NEW WISHLIST</h2>
            <p>Make a personal list, a gift list, or a wishlist for someone else.</p>
            <form onSubmit={addWishlist}>
              <label htmlFor="wishlistName">Wishlist name</label>
              <input id="wishlistName" name="name" placeholder="Gift list" required />
              <div className="modalActions">
                <button className="lightButton" type="button" onClick={() => setModal(null)}>
                  Cancel
                </button>
                <button className="solidButton" type="submit">
                  Create
                </button>
              </div>
            </form>
          </section>
        </div>
      )}

      {toast && <div className="toast">{toast}</div>}
    </main>
  );
}
