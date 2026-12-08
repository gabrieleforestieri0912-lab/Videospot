import LegalPage from "@/components/LegalPage";
import { SUPPORT_EMAIL } from "@/components/constants";

export const metadata = {
  title: "Informativa privacy",
  description:
    "Quali dati usa Videospot, cosa resta sul telefono, con chi li condivide (Google, Supabase, RevenueCat, YouTube) e come cancellarli.",
};

function Ext({ href, children }) {
  return (
    <a href={href} target="_blank" rel="noreferrer">
      {children}
    </a>
  );
}

const SUMMARY = [
  "Libreria, playlist, preferiti, punto di ascolto e download restano sul tuo telefono: non ci arrivano.",
  "L'account Google serve solo per Plus: senza accesso non riceviamo nessun dato su di te.",
  "Non vendiamo i tuoi dati, non mostriamo pubblicità e non usiamo strumenti di analisi.",
  "Plus si paga con Google Play: non vediamo mai la tua carta né i tuoi dati di pagamento.",
  "Se hai un account puoi eliminarlo, con i dati che teniamo sul server, dall'app nella schermata Account.",
];

const SECTIONS = [
  {
    id: "titolare",
    title: "Chi tratta i dati",
    body: (
      <>
        <p>
          Il titolare del trattamento è lo sviluppatore di Videospot, un&apos;app
          indipendente non affiliata a Google LLC o YouTube. Per qualsiasi
          richiesta sui tuoi dati scrivi a{" "}
          <a href={`mailto:${SUPPORT_EMAIL}`}>{SUPPORT_EMAIL}</a>, anche
          dall&apos;app con <strong>Account &gt; Scrivi al supporto</strong>.
        </p>
      </>
    ),
  },
  {
    id: "dati",
    title: "Quali dati raccogliamo",
    body: (
      <ul>
        <li>
          <strong>Account Google.</strong> Email, nome e, se c&apos;è,
          l&apos;immagine del profilo. Li riceviamo solo se accedi con Google,
          cosa che serve soltanto per Plus: l&apos;app funziona anche senza
          accesso.
        </li>
        <li>
          <strong>Libreria e ascolto: restano sul tuo telefono.</strong> I
          video che salvi (titolo, canale, miniatura e link), playlist,
          preferiti, il punto in cui sei arrivato, la velocità scelta e
          l&apos;audio che scarichi sono salvati nella memoria dell&apos;app sul
          tuo dispositivo e non vengono inviati a noi. Se usavi Videospot con un
          account prima che la libreria passasse sul telefono, la copia salvata
          allora sul nostro server resta finché non elimini l&apos;account.
        </li>
        <li>
          <strong>Abbonamento Plus.</strong> Il piano, lo store, la scadenza,
          se il rinnovo è attivo, eventuali problemi di pagamento e lo storico
          degli eventi (acquisto, rinnovo, disdetta) che RevenueCat ci invia.
          Non riceviamo i dati della carta né l&apos;indirizzo di fatturazione.
        </li>
        <li>
          <strong>Feedback.</strong> Il messaggio che invii dall&apos;app e, se
          li scrivi, nome ed email per risponderti.
        </li>
      </ul>
    ),
  },
  {
    id: "finalita",
    title: "Perché li usiamo",
    body: (
      <>
        <ul>
          <li>
            <strong>Per darti il servizio</strong> (art. 6.1.b GDPR): accesso
            con Google e attivazione di Plus. Il limite di 10 video nuovi
            all&apos;ora del piano gratuito è calcolato sul tuo telefono.
          </li>
          <li>
            <strong>Per obblighi di legge</strong> (art. 6.1.c GDPR): ad
            esempio la conservazione dei dati sugli acquisti richiesta dalle
            norme fiscali.
          </li>
          <li>
            <strong>Per legittimo interesse</strong> (art. 6.1.f GDPR): tenere
            sicuro il servizio e rispondere ai tuoi messaggi.
          </li>
        </ul>
        <p>
          Non usiamo i tuoi dati per pubblicità o profilazione e non li vendiamo
          a nessuno.
        </p>
      </>
    ),
  },
  {
    id: "fornitori",
    title: "Con chi li condividiamo",
    body: (
      <>
        <p>
          Solo con i fornitori che fanno funzionare l&apos;app, ognuno per la sua
          parte:
        </p>
        <ul>
          <li>
            <strong>Google</strong>: accesso con Google Sign-In e pagamento
            degli abbonamenti con Google Play. Vedi la{" "}
            <Ext href="https://policies.google.com/privacy">
              Privacy Policy di Google
            </Ext>
            .
          </li>
          <li>
            <strong>Supabase</strong>: ospita il servizio di accesso e il
            database con account, stato di Plus e feedback (e la libreria
            salvata dagli account creati prima che passasse sul telefono).
          </li>
          <li>
            <strong>RevenueCat</strong>: verifica gli acquisti fatti su Google
            Play e ci dice se Plus è attivo. Riceve l&apos;identificativo
            anonimo del tuo account Videospot (non la tua email), le ricevute
            degli acquisti e dati tecnici del dispositivo come modello e
            versione di Android. Vedi la{" "}
            <Ext href="https://www.revenuecat.com/privacy">
              Privacy Policy di RevenueCat
            </Ext>
            .
          </li>
          <li>
            <strong>YouTube</strong>: titoli, miniature e audio arrivano dai
            server di YouTube direttamente al tuo telefono, in streaming o come
            download, quindi YouTube vede l&apos;indirizzo IP del dispositivo
            come in qualsiasi richiesta web. L&apos;audio scaricato resta solo
            sul tuo telefono: noi non lo riceviamo e non lo conserviamo.
          </li>
        </ul>
      </>
    ),
  },
  {
    id: "trasferimenti",
    title: "Trasferimenti fuori dall'UE",
    body: (
      <p>
        Alcuni fornitori, come Google e RevenueCat, possono trattare i dati
        negli Stati Uniti. In questi casi il trasferimento avviene con le
        garanzie previste dal GDPR, come l&apos;EU-US Data Privacy Framework o
        le clausole contrattuali standard della Commissione europea.
      </p>
    ),
  },
  {
    id: "conservazione",
    title: "Per quanto li conserviamo",
    body: (
      <ul>
        <li>
          <strong>Sul telefono.</strong> Libreria, playlist e download restano
          finché li togli dall&apos;app, ne cancelli i dati o la disinstalli.
          Senza un backup del telefono, a quel punto non si possono recuperare.
        </li>
        <li>
          <strong>Finché hai l&apos;account.</strong> Account e dati di Plus
          restano sul server finché non elimini l&apos;account.
        </li>
        <li>
          <strong>Quando elimini l&apos;account.</strong> Da{" "}
          <strong>Account &gt; Elimina account</strong> cancelliamo subito dal
          server profilo, dati dell&apos;abbonamento, storico degli eventi ed
          eventuale libreria salvata prima. La libreria sul telefono resta. I messaggi di feedback restano, scollegati dal
          tuo account: se vuoi che li cancelliamo, scrivici.
        </li>
        <li>
          <strong>Acquisti.</strong> Google Play e RevenueCat conservano i dati
          degli acquisti secondo le proprie policy e gli obblighi fiscali.
        </li>
      </ul>
    ),
  },
  {
    id: "sicurezza",
    title: "Come li proteggiamo",
    body: (
      <p>
        Tutte le connessioni sono cifrate (HTTPS). Ogni account può leggere e
        modificare solo i propri dati, e lo stato di Plus lo scrive soltanto il
        server dopo la conferma dello store, mai l&apos;app.
      </p>
    ),
  },
  {
    id: "diritti",
    title: "I tuoi diritti",
    body: (
      <>
        <p>
          Puoi chiedere di accedere ai tuoi dati, correggerli, cancellarli,
          limitarne il trattamento, riceverli in un formato leggibile e opporti
          al trattamento basato sul legittimo interesse. Scrivici dai contatti
          qui sopra: rispondiamo entro un mese.
        </p>
        <p>
          Puoi anche presentare un reclamo al{" "}
          <Ext href="https://www.garanteprivacy.it">
            Garante per la protezione dei dati personali
          </Ext>{" "}
          o all&apos;autorità del Paese in cui vivi.
        </p>
      </>
    ),
  },
  {
    id: "minori",
    title: "Minori",
    body: (
      <p>
        Videospot non è pensata per chi ha meno di 16 anni. Se pensi che un
        minore ci abbia dato dei dati, scrivici e li cancelliamo.
      </p>
    ),
  },
  {
    id: "modifiche",
    title: "Modifiche",
    body: (
      <p>
        Se cambiamo questa informativa aggiorniamo la data in cima alla pagina.
        Se cambia qualcosa di importante, come un nuovo fornitore o un nuovo
        uso dei dati, lo spieghiamo qui in modo chiaro prima che entri in
        vigore.
      </p>
    ),
  },
];

export default function Privacy() {
  return (
    <LegalPage
      doc="privacy"
      title="Informativa privacy"
      lead="Quali dati usa Videospot, perché, con chi li condivide e come puoi cancellarli."
      updated="8 dicembre 2026"
      updatedISO="2026-12-08"
      summary={SUMMARY}
      sections={SECTIONS}
    />
  );
}
