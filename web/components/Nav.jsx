import Link from "next/link";
import { APK } from "./constants";

const LINKS = [
  { href: "/#funzioni", label: "Funzioni" },
  { href: "/#come", label: "Come funziona" },
  { href: "/#piattaforme", label: "Piattaforme" },
  { href: "/#faq", label: "Domande" },
];

export default function Nav() {
  return (
    <header className="nav">
      <div className="wrap nav__bar">
        <a className="skip-link" href="#contenuto">
          Vai al contenuto
        </a>
        <Link className="nav__logo" href="/" aria-label="Videospot, home">
          <span className="brandmark" aria-hidden="true">
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img src="/assets/videospot.png" alt="" />
          </span>
          Videospot
        </Link>
        <nav className="nav__links" aria-label="Principale">
          {LINKS.map((link) => (
            <div className="nav__item" key={link.href}>
              <Link className="nav__link" href={link.href}>
                {link.label}
              </Link>
            </div>
          ))}
        </nav>
        <div className="nav__actions">
          <a className="btn btn--primary" href={APK}>
            Scarica l&apos;APK
          </a>
        </div>
        <button className="nav__toggle" type="button" aria-expanded="false" aria-label="Menu">
          <svg width="18" height="18" viewBox="0 0 18 18" aria-hidden="true">
            <path
              d="M2 5h14M2 13h14"
              fill="none"
              stroke="currentColor"
              strokeWidth="1.6"
              strokeLinecap="round"
            />
          </svg>
        </button>
      </div>
    </header>
  );
}
