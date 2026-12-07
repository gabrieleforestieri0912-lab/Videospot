import Link from "next/link";
import { PROFILE } from "@/components/constants";

export const metadata = {
  title: "Termini di Servizio",
  description:
    "Le condizioni d'uso di Videospot: account, uso accettabile, contenuti di terzi, costi del servizio e responsabilità.",
};

export default function Termini() {
  return (
    <main id="contenuto">
      <article className="wrap legal-page">
        <Link className="back" href="/">
          ← Torna alla home
        </Link>
        <h1>Termini di Servizio</h1>
        <p className="updated">Ultimo aggiornamento: 4 dicembre 2026</p>

        <p>
          Accedendo o utilizzando l&apos;app <strong>Videospot</strong>{" "}
          (&quot;l&apos;app&quot;) accetti i presenti Termini di Servizio. Se non
          li accetti, non utilizzare l&apos;app.
        </p>

        <h2>1. Descrizione del servizio</h2>
        <p>
          Videospot è un&apos;app mobile che consente di riprodurre contenuti
          audio e video di YouTube in background con controlli su schermata di
          blocco, organizzandoli in libreria e playlist. Videospot è un&apos;app
          indipendente e non è affiliata, approvata o sponsorizzata da Google LLC
          o YouTube.
        </p>

        <h2>2. Account</h2>
        <ul>
          <li>L&apos;accesso avviene esclusivamente tramite il tuo account Google.</li>
          <li>
            Sei responsabile di ogni attività svolta con il tuo account e di
            mantenere riservate le tue credenziali.
          </li>
          <li>
            Puoi eliminare il tuo account in qualsiasi momento contattando lo
            sviluppatore; la cancellazione comporta la rimozione dei tuoi dati
            personali.
          </li>
        </ul>

        <h2>3. Uso accettabile</h2>
        <p>
          Ti impegni a utilizzare l&apos;app esclusivamente per uso personale e
          non a:
        </p>
        <ul>
          <li>violare le leggi applicabili o i diritti di terzi;</li>
          <li>
            utilizzare l&apos;app per attività automatiche, di estrazione massiva
            (scraping) o che interferiscano con il servizio;
          </li>
          <li>decompilare, modificare o distribuire l&apos;app senza autorizzazione.</li>
        </ul>

        <h2>4. Contenuti di terzi</h2>
        <p>
          I contenuti riprodotti provengono da YouTube e sono soggetti ai{" "}
          <a
            href="https://www.youtube.com/t/terms"
            target="_blank"
            rel="noreferrer"
          >
            Termini di Servizio di YouTube
          </a>{" "}
          e alle sue norme sul copyright. Videospot non ospita, copia né archivia
          tali contenuti. Sei responsabile del rispetto dei termini delle
          piattaforme sorgente.
        </p>

        <h2>5. Costi del servizio</h2>
        <p>
          Videospot è gratuita. Eventuali funzioni a pagamento future, se
          introdotte, saranno indicate chiaramente nell&apos;app prima
          dell&apos;acquisto.
        </p>

        <h2>6. Responsabilità</h2>
        <p>
          L&apos;app è fornita &quot;così com&apos;è&quot;, senza garanzie
          esplicite o implicite. Nella misura massima consentita dalla legge, non
          siamo responsabili per danni indiretti, perdita di dati derivante da
          guasti del dispositivo, da interruzioni dei servizi di terzi (Google,
          Supabase, YouTube) o da uso improprio dell&apos;app.
        </p>

        <h2>7. Sospensione e risoluzione</h2>
        <p>
          Ci riserviamo il diritto di sospendere o terminare l&apos;accesso in
          caso di violazione dei presenti Termini. Puoi cessare l&apos;utilizzo
          dell&apos;app e chiudere il tuo account in qualsiasi momento.
        </p>

        <h2>8. Modifiche ai Termini</h2>
        <p>
          Potremo aggiornare questi Termini; la data dell&apos;ultimo
          aggiornamento è sempre indicata in alto. Il proseguimento
          dell&apos;utilizzo dell&apos;app dopo la pubblicazione implica
          l&apos;accettazione dei Termini aggiornati.
        </p>

        <h2>9. Contatto</h2>
        <p>
          Per domande sui Termini:{" "}
          <a href={PROFILE} target="_blank" rel="noreferrer">
            github.com/gabrieleforestieri0912-lab
          </a>
          .
        </p>

        <p>
          <Link href="/">← Torna alla home</Link> ·{" "}
          <Link href="/privacy/">Privacy Policy</Link>
        </p>
      </article>
    </main>
  );
}
