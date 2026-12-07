import Link from "next/link";

export const metadata = {
  title: "Pagina non trovata",
};

export default function NotFound() {
  return (
    <main id="contenuto" className="notfound">
      <div className="wrap">
        <p className="label">Errore 404</p>
        <h1>Questa pagina non esiste.</h1>
        <p className="lead">
          Il link può essere vecchio o scritto male. La home ha tutto quello che
          serve.
        </p>
        <Link className="btn btn--primary" href="/">
          Torna alla home
        </Link>
      </div>
    </main>
  );
}
