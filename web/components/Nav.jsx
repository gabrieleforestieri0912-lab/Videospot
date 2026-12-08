import Link from "next/link";
import { APK } from "./constants";

const LINKS = [
  { href: "/#ascolta", label: "Come funziona" },
  { href: "/#app", label: "L'app" },
  { href: "/#funzioni", label: "Funzioni" },
  { href: "/#plus", label: "Plus" },
  { href: "/#domande", label: "Domande" },
];

export function Brand() {
  return (
    <Link className="brand" href="/" aria-label="Videospot, home">
      <img src="/app/mark.png" alt="" width="32" height="32" />
      <span>Videospot</span>
    </Link>
  );
}

export default function Nav() {
  return (
    <header className="nav">
      <a className="skip" href="#contenuto">
        Vai al contenuto
      </a>
      <div className="wrap nav__bar">
        <Brand />
        <nav className="nav__links" aria-label="Sezioni">
          {LINKS.map((l) => (
            <Link key={l.href} href={l.href}>
              {l.label}
            </Link>
          ))}
        </nav>
        <a className="btn btn--primary btn--sm" href={APK}>
          Scarica l&apos;APK
        </a>
      </div>
    </header>
  );
}
