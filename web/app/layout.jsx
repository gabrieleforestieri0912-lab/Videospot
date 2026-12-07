import localFont from "next/font/local";
import Nav from "@/components/Nav";
import Footer from "@/components/Footer";
import "./globals.css";

// Same families the Flutter app bundles (assets/fonts).
const display = localFont({
  src: "./fonts/FunnelDisplay-Medium.ttf",
  weight: "500",
  variable: "--font-display",
  display: "swap",
});

const text = localFont({
  src: [
    { path: "./fonts/FunnelSans-Regular.ttf", weight: "400" },
    { path: "./fonts/FunnelSans-Medium.ttf", weight: "500" },
    { path: "./fonts/FunnelSans-SemiBold.ttf", weight: "600" },
  ],
  variable: "--font-text",
  display: "swap",
});

const TITLE = "Videospot: ascolta YouTube a schermo spento";
const DESCRIPTION =
  "Salva i video di YouTube e ascoltali in background, con i comandi sulla schermata di blocco e il timer per dormire. Gratis per Android 8.0 o superiore.";

export const metadata = {
  metadataBase: new URL("https://videospot-app.vercel.app"),
  title: { default: TITLE, template: "%s - Videospot" },
  description: DESCRIPTION,
  applicationName: "Videospot",
  openGraph: {
    type: "website",
    locale: "it_IT",
    siteName: "Videospot",
    title: TITLE,
    description: DESCRIPTION,
    images: [{ url: "/share.jpg", width: 1200, height: 630 }],
  },
  twitter: {
    card: "summary_large_image",
    title: TITLE,
    description: DESCRIPTION,
    images: ["/share.jpg"],
  },
};

export const viewport = {
  width: "device-width",
  initialScale: 1,
  viewportFit: "cover",
  themeColor: "#000000",
  colorScheme: "dark",
};

export default function RootLayout({ children }) {
  return (
    <html lang="it" className={`${display.variable} ${text.variable}`}>
      <body>
        <Nav />
        {children}
        <Footer />
      </body>
    </html>
  );
}
