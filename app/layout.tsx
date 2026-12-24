import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "My Wishlist",
  description: "A personal wishlist for saving and sharing products.",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
