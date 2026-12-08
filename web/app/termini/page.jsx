import LegalPage from "@/components/LegalPage";
import { SUPPORT_EMAIL } from "@/components/constants";

export const metadata = {
  title: "Termini di servizio",
  description:
    "Le regole per usare Videospot e Videospot Plus: uso senza account, download, piano gratuito, prezzi, rinnovo, disdetta, rimborsi e contenuti di YouTube.",
};

function Ext({ href, children }) {
  return (
    <a href={href} target="_blank" rel="noreferrer">
      {children}
    </a>
  );
}

const SUMMARY = [
  "Videospot è gratis. Plus è un abbonamento facoltativo che toglie il limite ai video nuovi.",
  "Plus si paga e si disdice su Google Play e si rinnova finché non lo disdici.",
  "Non serve un account: lo chiede solo Plus. La libreria resta sul tuo telefono.",
  "I video restano di YouTube: usa l'app, e i download, per il tuo ascolto personale.",
  "L'app è fatta da uno sviluppatore indipendente e viene fornita così com'è.",
];

const SECTIONS = [
  {
    id: "servizio",
    title: "Il servizio",
    body: (
      <>
        <p>
          Usando <strong>Videospot</strong> accetti questi Termini. Se non li
          accetti, non usare l&apos;app.
        </p>
        <p>
          Videospot ti permette di salvare video di YouTube e ascoltarne
          l&apos;audio in background, con i comandi sulla schermata di blocco,
          playlist e preferiti. È un&apos;app indipendente: non è affiliata,
          approvata o sponsorizzata da Google LLC o YouTube.
        </p>
      </>
    ),
  },
  {
    id: "account",
    title: "Account",
    body: (
      <ul>
        <li>
          Per usare Videospot non serve un account: libreria, playlist,
          preferiti e download restano sul tuo telefono. Se disinstalli
          l&apos;app o ne cancelli i dati, si perdono.
        </li>
        <li>
          Per Plus serve accedere con il tuo account Google. Sei responsabile
          di quello che fai con il tuo account e di tenerne al sicuro
          l&apos;accesso.
        </li>
        <li>
          Puoi eliminare l&apos;account quando vuoi da{" "}
          <strong>Account &gt; Elimina account</strong>: i dati sul server
          vengono cancellati per sempre, la libreria sul telefono resta.
        </li>
        <li>
          Eliminare l&apos;account o disinstallare l&apos;app{" "}
          <strong>non disdice Plus</strong>: disdicilo prima da Google Play.
        </li>
      </ul>
    ),
  },
  {
    id: "piani",
    title: "Piano gratuito e Plus",
    body: (
      <ul>
        <li>
          <strong>Gratis, senza account.</strong> Riproduzione in background,
          comandi sulla schermata di blocco, playlist, preferiti e download per
          l&apos;ascolto offline. Puoi aggiungere fino a 10 video nuovi alla
          libreria in ogni ora.
        </li>
        <li>
          <strong>Plus, con account Google.</strong> Aggiungi video senza
          limiti e importi in un tocco gli ultimi video di un canale.
        </li>
      </ul>
    ),
  },
  {
    id: "pagamenti",
    title: "Prezzi, pagamento e rinnovo",
    body: (
      <ul>
        <li>
          Plus costa <strong>4,99 € al mese</strong> o{" "}
          <strong>39,99 € all&apos;anno</strong>. Il prezzo finale, tasse
          incluse, è quello che Google Play ti mostra prima di confermare.
        </li>
        <li>
          Paghi con il tuo account Google Play quando confermi
          l&apos;acquisto. Plus si attiva subito.
        </li>
        <li>
          L&apos;abbonamento si rinnova da solo alla fine di ogni mese o anno,
          allo stesso prezzo, finché non lo disdici.
        </li>
        <li>
          Se il prezzo cambia, Google Play ti avvisa prima del rinnovo e, dove
          richiesto, ti chiede di accettarlo.
        </li>
        <li>
          Se un rinnovo non va a buon fine, Google Play può concederti qualche
          giorno per sistemare il pagamento. Dopo, Plus si disattiva e torni al
          piano gratuito senza perdere la libreria.
        </li>
      </ul>
    ),
  },
  {
    id: "disdetta",
    title: "Disdetta e rimborsi",
    body: (
      <>
        <ul>
          <li>
            Disdici quando vuoi da Google Play, in{" "}
            <strong>Pagamenti e abbonamenti &gt; Abbonamenti</strong>. Plus resta
            attivo fino alla fine del periodo già pagato e poi non si rinnova.
          </li>
          <li>
            I rimborsi passano da Google Play e seguono le sue{" "}
            <Ext href="https://support.google.com/googleplay/answer/2479637">
              norme sui rimborsi
            </Ext>
            .
          </li>
        </ul>
        <p>
          Restano fermi i diritti che la legge riconosce ai consumatori,
          compreso il diritto di recesso dove si applica. Per esercitarli
          scrivici o rivolgiti a Google Play.
        </p>
      </>
    ),
  },
  {
    id: "uso",
    title: "Uso consentito",
    body: (
      <>
        <p>Usa Videospot per il tuo ascolto personale. Non puoi:</p>
        <ul>
          <li>violare la legge o i diritti di altre persone;</li>
          <li>
            usare l&apos;app per scaricare o raccogliere contenuti in modo
            automatico, o in modi che rallentino il servizio;
          </li>
          <li>
            copiare, condividere o pubblicare l&apos;audio scaricato, o usarlo
            fuori dall&apos;app;
          </li>
          <li>
            aggirare il limite del piano gratuito o i controlli
            dell&apos;abbonamento;
          </li>
          <li>
            decompilare, modificare o ridistribuire l&apos;app senza
            autorizzazione.
          </li>
        </ul>
      </>
    ),
  },
  {
    id: "youtube",
    title: "Contenuti di YouTube",
    body: (
      <p>
        I video appartengono ai loro autori e restano su YouTube: Videospot non
        li ospita e non li conserva sui propri server. Se scarichi l&apos;audio
        di un video, il file resta solo nella memoria dell&apos;app sul tuo
        telefono, per il tuo ascolto personale, e lo cancelli quando vuoi.
        Valgono i{" "}
        <Ext href="https://www.youtube.com/t/terms">
          Termini di servizio di YouTube
        </Ext>{" "}
        e le sue regole sul copyright, che sei tenuto a rispettare.
      </p>
    ),
  },
  {
    id: "disponibilita",
    title: "Disponibilità del servizio",
    body: (
      <p>
        Videospot dipende da servizi di terzi come YouTube, Google, Supabase e
        RevenueCat. Se cambiano, alcune funzioni possono smettere di funzionare
        per un periodo. Facciamo il possibile per ripristinarle, ma non
        garantiamo che il servizio sia sempre disponibile. Se smettessimo di
        offrire Plus, lo comunicheremo in anticipo e gli abbonamenti non si
        rinnoveranno più.
      </p>
    ),
  },
  {
    id: "responsabilita",
    title: "Responsabilità",
    body: (
      <p>
        L&apos;app è fornita così com&apos;è, senza garanzie oltre a quelle
        previste dalla legge. Nei limiti consentiti, non rispondiamo di danni
        indiretti, di dati persi per guasti del dispositivo, di interruzioni dei
        servizi di terzi o di un uso improprio dell&apos;app. Restano salvi i
        diritti che la legge riconosce ai consumatori e che non si possono
        escludere.
      </p>
    ),
  },
  {
    id: "sospensione",
    title: "Sospensione e chiusura",
    body: (
      <p>
        Possiamo sospendere o chiudere un account che viola questi Termini. Tu
        puoi smettere di usare l&apos;app e, se ne hai uno, chiudere
        l&apos;account quando vuoi.
      </p>
    ),
  },
  {
    id: "legge",
    title: "Legge applicabile",
    body: (
      <p>
        Questi Termini sono regolati dalla legge italiana. Se sei un
        consumatore, restano valide le tutele che non si possono escludere del
        Paese in cui vivi, e per le controversie è competente il giudice del
        luogo in cui risiedi.
      </p>
    ),
  },
  {
    id: "modifiche",
    title: "Modifiche ai Termini",
    body: (
      <p>
        Se aggiorniamo questi Termini cambiamo la data in cima alla pagina. Le
        modifiche che riguardano Plus valgono dal rinnovo successivo alla loro
        pubblicazione, così hai sempre il tempo di disdire.
      </p>
    ),
  },
  {
    id: "contatti",
    title: "Contatti",
    body: (
      <p>
        Per domande su questi Termini, su Plus o sui rimborsi scrivi a{" "}
        <a href={`mailto:${SUPPORT_EMAIL}`}>{SUPPORT_EMAIL}</a>, anche
        dall&apos;app con <strong>Account &gt; Scrivi al supporto</strong>.
      </p>
    ),
  },
];

export default function Termini() {
  return (
    <LegalPage
      doc="termini"
      title="Termini di servizio"
      lead="Le regole per usare Videospot e Videospot Plus, scritte in modo che si capiscano."
      updated="8 dicembre 2026"
      updatedISO="2026-12-08"
      summary={SUMMARY}
      sections={SECTIONS}
    />
  );
}
