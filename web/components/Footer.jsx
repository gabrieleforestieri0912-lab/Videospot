import Link from "next/link";
import { APK, REPO, PROFILE } from "./constants";

function Arrow() {
  return (
    <svg className="m-arrow" viewBox="0 0 12 12" aria-hidden="true">
      <path className="m-arrow__stem" d="M1 6h8" />
      <path className="m-arrow__head" d="M4.5 2.5 8 6l-3.5 3.5" />
    </svg>
  );
}

export default function Footer() {
  return (
    <footer className="footer closing" id="contatti" aria-labelledby="close-h">
      <div className="wrap">
        <div className="closing__cta close--type">
          <div className="section-head">
            <h2 id="close-h">Scarica l&apos;APK di Videospot.</h2>
            <p>
              Gratis, senza abbonamento. Accedi con Google e ascolta il primo
              video a telefono bloccato. Android 8.0 o superiore.
            </p>
          </div>
          <a className="btn btn--primary btn--xl btn--wide" href={APK}>
            Scarica l&apos;APK
            <Arrow />
          </a>
        </div>

        <div className="closing__links">
          <div className="grid">
            <div className="span-4 stack-4">
              <Link className="nav__logo" href="/" aria-label="Videospot, home">
                <span className="brandmark" aria-hidden="true">
                  {/* eslint-disable-next-line @next/next/no-img-element */}
                  <img src="/assets/videospot.png" alt="" />
                </span>
                Videospot
              </Link>
              <p className="footer__lede">
                L&apos;audio dei video di YouTube, TikTok e Instagram, anche a
                telefono bloccato.
              </p>
            </div>

            <div className="span-2 footer__col">
              <h3>Prodotto</h3>
              <ul>
                <li>
                  <Link href="/#player">Player</Link>
                </li>
                <li>
                  <Link href="/#funzioni">Funzioni</Link>
                </li>
                <li>
                  <Link href="/#come">Come funziona</Link>
                </li>
              </ul>
            </div>

            <div className="span-2 footer__col">
              <h3>Legale</h3>
              <ul>
                <li>
                  <Link href="/privacy/">Privacy</Link>
                </li>
                <li>
                  <Link href="/termini/">Termini</Link>
                </li>
              </ul>
            </div>

            <div className="span-4 footer__col">
              <h3>Progetto</h3>
              <ul>
                <li>
                  <a href={REPO} target="_blank" rel="noreferrer">
                    GitHub
                  </a>
                </li>
                <li>
                  <a href={`${REPO}/releases`} target="_blank" rel="noreferrer">
                    Release
                  </a>
                </li>
                <li>
                  <a href={PROFILE} target="_blank" rel="noreferrer">
                    Contatti
                  </a>
                </li>
              </ul>
            </div>
          </div>

          <div className="footer__legal">
            <span>
              &copy; 2026 Videospot. App indipendente, non affiliata a Google,
              YouTube, TikTok o Instagram.
            </span>
            <span className="footer__legal-links">
              <Link href="/privacy/">Privacy</Link>
              <Link href="/termini/">Termini</Link>
              <a href={`${REPO}/issues`} target="_blank" rel="noreferrer">
                Segnalazioni
              </a>
            </span>
          </div>

          <p className="footer__credit">
            Icone dei marchi tramite gilbarbara/logos (CC0). I nomi e i marchi
            citati appartengono ai rispettivi proprietari.
          </p>
        </div>
      </div>
    </footer>
  );
}
