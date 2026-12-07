import Link from "next/link";
import { Brand } from "./Nav";
import { REPO, PROFILE } from "./constants";

export default function Footer() {
  return (
    <footer className="footer">
      <div className="wrap footer__grid">
        <div className="footer__brand">
          <Brand />
          <p>L&apos;audio dei video di YouTube, anche a telefono bloccato.</p>
        </div>
        <nav aria-label="Sito">
          <h2>Sito</h2>
          <Link href="/#app">L&apos;app</Link>
          <Link href="/#funzioni">Funzioni</Link>
          <Link href="/#plus">Plus</Link>
          <Link href="/#domande">Domande</Link>
        </nav>
        <nav aria-label="Legale">
          <h2>Legale</h2>
          <Link href="/privacy/">Privacy</Link>
          <Link href="/termini/">Termini</Link>
        </nav>
        <nav aria-label="Progetto">
          <h2>Progetto</h2>
          <a href={REPO} target="_blank" rel="noreferrer">
            GitHub
          </a>
          <a href={`${REPO}/issues`} target="_blank" rel="noreferrer">
            Segnala un problema
          </a>
          <a href={PROFILE} target="_blank" rel="noreferrer">
            Contatti
          </a>
        </nav>
      </div>
      <div className="wrap footer__legal">
        <p>
          &copy; 2026 Videospot. App indipendente, non affiliata a Google o
          YouTube.
        </p>
      </div>
    </footer>
  );
}
