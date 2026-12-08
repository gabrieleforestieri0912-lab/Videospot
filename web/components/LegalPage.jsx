import Link from "next/link";

const DOCS = [
  { key: "privacy", href: "/privacy/", label: "Privacy" },
  { key: "termini", href: "/termini/", label: "Termini" },
];

const NEXT = {
  privacy: {
    href: "/termini/",
    title: "Termini di servizio",
    body: "Le regole per usare Videospot e per abbonarsi a Plus.",
  },
  termini: {
    href: "/privacy/",
    title: "Informativa privacy",
    body: "Quali dati usa Videospot, con chi li condivide e come cancellarli.",
  },
};

function Check() {
  return (
    <svg className="check" viewBox="0 0 24 24" aria-hidden="true">
      <path d="m5 12.5 4.5 4.5L19 7.5" />
    </svg>
  );
}

/**
 * Shared layout for the privacy and terms pages: a header with the
 * Privacy/Termini switch (the app's filter chips), a summary card, then
 * numbered sections with a sticky table of contents on wide screens.
 */
export default function LegalPage({
  doc,
  title,
  lead,
  updated,
  updatedISO,
  summary,
  sections,
}) {
  const next = NEXT[doc];
  return (
    <main id="contenuto" className="legal">
      <header className="wrap legal__head">
        <nav className="switch" aria-label="Documenti legali">
          {DOCS.map((d) => (
            <Link
              key={d.key}
              href={d.href}
              className="switch__item"
              aria-current={d.key === doc ? "page" : undefined}
            >
              {d.label}
            </Link>
          ))}
        </nav>
        <h1>{title}</h1>
        <p className="lead">{lead}</p>
        <p className="fineprint">
          Aggiornata il <time dateTime={updatedISO}>{updated}</time>
        </p>
      </header>

      <div className="wrap legal__grid">
        <aside className="legal__aside">
          <nav className="toc" aria-labelledby="toc-title">
            <p className="toc__title" id="toc-title">
              In questa pagina
            </p>
            <ol>
              {sections.map((s, i) => (
                <li key={s.id}>
                  <a href={`#${s.id}`}>
                    <span className="toc__n" aria-hidden="true">
                      {String(i + 1).padStart(2, "0")}
                    </span>
                    {s.title}
                  </a>
                </li>
              ))}
            </ol>
          </nav>
        </aside>

        <div className="legal__body">
          <section className="brief" aria-labelledby="in-breve">
            <h2 id="in-breve">In breve</h2>
            <ul className="checks">
              {summary.map((t) => (
                <li key={t}>
                  <Check />
                  {t}
                </li>
              ))}
            </ul>
          </section>

          {sections.map((s, i) => (
            <section
              key={s.id}
              id={s.id}
              className="clause"
              aria-labelledby={`${s.id}-title`}
            >
              <h2 id={`${s.id}-title`}>
                <span className="clause__n" aria-hidden="true">
                  {i + 1}
                </span>
                {s.title}
              </h2>
              <div className="prose">{s.body}</div>
            </section>
          ))}

          <Link className="next-doc" href={next.href}>
            <span>
              <span className="next-doc__label">Leggi anche</span>
              <span className="next-doc__title">{next.title}</span>
              <span className="next-doc__body">{next.body}</span>
            </span>
            <svg viewBox="0 0 24 24" aria-hidden="true">
              <path d="M5 12h14M13 6l6 6-6 6" />
            </svg>
          </Link>
        </div>
      </div>
    </main>
  );
}
