import Nav from "@/components/Nav";
import Footer from "@/components/Footer";
import "./globals.css";

export const metadata = {
  metadataBase: new URL("https://videospot-app.vercel.app"),
  title: {
    default: "Videospot: l'audio dei video a schermo spento",
    template: "%s - Videospot",
  },
  description:
    "Videospot riproduce l'audio dei video di YouTube, TikTok e Instagram a telefono bloccato, con play, pausa e salto nella notifica. APK gratuito per Android 8.0 o superiore.",
  applicationName: "Videospot",
  other: {
    "site-kind": "software",
    "page-type": "software",
  },
  openGraph: {
    type: "website",
    locale: "it_IT",
    siteName: "Videospot",
    title: "Videospot: l'audio dei video a schermo spento",
    description:
      "Riproduce l'audio dei video di YouTube, TikTok e Instagram a telefono bloccato. APK gratuito per Android 8.0 o superiore.",
    images: [{ url: "/share.jpg", width: 1200, height: 630 }],
  },
  twitter: {
    card: "summary_large_image",
    title: "Videospot: l'audio dei video a schermo spento",
    description:
      "Riproduce l'audio dei video di YouTube, TikTok e Instagram a telefono bloccato.",
    images: ["/share.jpg"],
  },
  icons: {
    icon: "/icon.svg",
  },
};

export const viewport = {
  width: "device-width",
  initialScale: 1,
  viewportFit: "cover",
  themeColor: "#000000",
};

const ENTER =
  "document.documentElement.classList.add('m-enter');setTimeout(function(){document.documentElement.classList.add('m-enter-done')},700);";

export default function RootLayout({ children }) {
  return (
    <html
      lang="it"
      data-type="software"
      data-radius="round"
      data-buttons="solid"
      data-motion
    >
      <head>
        <link rel="preconnect" href="https://fonts.googleapis.com" />
        <link
          rel="preconnect"
          href="https://fonts.gstatic.com"
          crossOrigin="anonymous"
        />
        <link
          href="https://fonts.googleapis.com/css2?family=Funnel+Display:wght@400..700&family=Funnel+Sans:wght@400..600&family=DM+Mono:wght@400;500&display=swap"
          rel="stylesheet"
        />
        <link rel="stylesheet" href="/assets/motion/motion.css" />
        <script dangerouslySetInnerHTML={{ __html: ENTER }} />
      </head>
      <body>
        <Nav />
        {children}
        <Footer />
        <script type="module" src="/assets/skill/system.js" />
        <script type="module" src="/assets/skill/motion/motion.js" />
        <script type="module" src="/assets/skill/layout/layout.js" />
      </body>
    </html>
  );
}
