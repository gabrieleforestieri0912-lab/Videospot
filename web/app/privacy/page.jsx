import Link from "next/link";
import { PROFILE } from "@/components/constants";

export const metadata = {
  title: "Privacy Policy",
  description:
    "Come Videospot raccoglie, utilizza e tutela i dati personali: account Google, libreria, playlist e servizi di terze parti.",
};

export default function Privacy() {
  return (
    <main id="contenuto">
      <article className="wrap legal-page">
        <Link className="back" href="/">
          ← Torna alla home
        </Link>
        <h1>Privacy Policy</h1>
        <p className="updated">Ultimo aggiornamento: 4 dicembre 2026</p>

        <p>
          Questa Privacy Policy spiega come l&apos;app <strong>Videospot</strong>{" "}
          (&quot;l&apos;app&quot;) raccoglie, utilizza e tutela i tuoi dati
          personali quando la utilizzi. Videospot è un&apos;app indipendente e
          non è affiliata con Google LLC o YouTube.
        </p>

        <h2>1. Titolare del trattamento</h2>
        <p>
          Il titolare del trattamento è lo sviluppatore di Videospot. Puoi
          contattarci per qualsiasi richiesta relativa ai dati personali tramite
          il profilo GitHub:{" "}
          <a href={PROFILE} target="_blank" rel="noreferrer">
            github.com/gabrieleforestieri0912-lab
          </a>
          .
        </p>

        <h2>2. Dati che raccogliamo</h2>
        <ul>
          <li>
            <strong>Dati dell&apos;account Google:</strong> indirizzo email, nome
            visualizzato e, se presente, l&apos;immagine del profilo. Otteniamo
            questi dati solo quando scegli di accedere con Google.
          </li>
          <li>
            <strong>Dati del tuo uso dell&apos;app:</strong> elementi salvati in
            libreria, playlist, posizioni e durate di riproduzione, preferiti e
            velocità di riproduzione preferita.
          </li>
        </ul>

        <h2>3. Come utilizziamo i dati</h2>
        <ul>
          <li>Per autenticarti e creare il tuo account;</li>
          <li>
            Per sincronizzare la tua libreria e i tuoi progressi di ascolto tra i
            dispositivi;
          </li>
          <li>
            Per fornire la riproduzione in background e i comandi su schermata di
            blocco.
          </li>
        </ul>
        <p>
          Non vendiamo i tuoi dati a terzi e non li utilizziamo per profilazione
          pubblicitaria.
        </p>

        <h2>4. Servizi di terze parti</h2>
        <ul>
          <li>
            <strong>Google (Google Sign-In):</strong> per l&apos;accesso al tuo
            account. Vedi la{" "}
            <a
              href="https://policies.google.com/privacy"
              target="_blank"
              rel="noreferrer"
            >
              Privacy Policy di Google
            </a>
            .
          </li>
          <li>
            <strong>Supabase:</strong> ospita il database e il servizio di
            autenticazione dei dati dell&apos;app.
          </li>
          <li>
            <strong>YouTube, TikTok e Instagram:</strong> i contenuti riprodotti
            provengono dalle piattaforme originali; l&apos;app non ne copia né ne
            archivia i file.
          </li>
        </ul>

        <h2>5. Conservazione e sicurezza</h2>
        <p>
          I dati sono conservati per il tempo necessario al funzionamento del
          servizio, fino alla chiusura del tuo account. I dati vengono protetti
          con connessioni cifrate (HTTPS) e accessi limitati.
        </p>

        <h2>6. I tuoi diritti (GDPR)</h2>
        <p>
          Hai diritto di accedere, rettificare, cancellare o limitare il
          trattamento dei tuoi dati e di opporti al trattamento. Per esercitare
          questi diritti contattaci tramite il link qui sopra; provvederemo senza
          ingiustificato ritardo. Hai inoltre il diritto di rivolgerti al garante
          per la protezione dei dati personali del tuo Paese.
        </p>

        <h2>7. Minori</h2>
        <p>
          Il servizio non è rivolto a minori di 16 anni. Se ritieni che un minore
          ci abbia fornito dati personali, contattaci per la cancellazione.
        </p>

        <h2>8. Modifiche</h2>
        <p>
          Potremo aggiornare questa Privacy Policy; la data dell&apos;ultimo
          aggiornamento è sempre indicata in alto. L&apos;uso continuato
          dell&apos;app dopo la pubblicazione delle modifiche implica
          l&apos;accettazione delle stesse.
        </p>

        <p>
          <Link href="/">← Torna alla home</Link> ·{" "}
          <Link href="/termini/">Termini di Servizio</Link>
        </p>
      </article>
    </main>
  );
}
