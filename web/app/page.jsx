import HeroPhone from "@/components/HeroPhone";
import ListenSteps from "@/components/ListenSteps";
import Phone from "@/components/Phone";
import { APK } from "@/components/constants";

const SCREENS = [
  {
    src: "/app/library.webp",
    alt: "La libreria di Videospot con i filtri Tutti, Preferiti e Da finire",
    title: "Libreria",
    body: "I tuoi video con il punto in cui eri rimasto. Filtra i preferiti o quelli da finire.",
  },
  {
    src: "/app/player.webp",
    alt: "Il player di Videospot con velocità, timer e coda",
    title: "Player",
    body: "Velocità da 0,75× a 2×, coda, ripetizione e un timer che ferma l'audio quando ti addormenti.",
  },
  {
    src: "/app/import.webp",
    alt: "La schermata Aggiungi un video con il campo per il link",
    title: "Aggiungi un video",
    body: "Su YouTube tocca Condividi e scegli Videospot, oppure incolla il link. Con Plus aggiungi in un tocco gli ultimi video di un canale.",
  },
];

const ICONS = {
  lock: "M7 11V8a5 5 0 0 1 10 0v3M6 11h12v9H6Z",
  controls: "M5 6v12M19 6 9 12l10 6Z",
  resume: "M4 12a8 8 0 1 0 2.4-5.7M4 4v4h4M12 8v4l3 2",
  moon: "M20 14.5A8 8 0 0 1 9.5 4a8 8 0 1 0 10.5 10.5Z",
  list: "M4 7h11M4 12h11M4 17h7M18 14v6M15 17h6",
  speed: "M5 18a8 8 0 1 1 14 0M12 14l4-5",
};

const FEATURES = [
  {
    icon: "lock",
    title: "Riproduzione in background",
    body: "L'audio continua quando blocchi il telefono o passi a un'altra app.",
  },
  {
    icon: "controls",
    title: "Comandi sulla schermata di blocco",
    body: "Play, pausa e salto nella notifica, anche dalle cuffie.",
  },
  {
    icon: "resume",
    title: "Riprendi da dove eri",
    body: "Il punto di ascolto resta salvato per ogni video, anche dopo aver chiuso l'app.",
  },
  {
    icon: "moon",
    title: "Timer per dormire",
    body: "Scegli 15, 30, 45, 60 o 90 minuti: poi l'audio si ferma da solo.",
  },
  {
    icon: "list",
    title: "Playlist e preferiti",
    body: "Raggruppa i video per umore o argomento e ritrovali in un tocco.",
  },
  {
    icon: "speed",
    title: "Velocità di riproduzione",
    body: "Da 0,75× a 2×, per podcast, lezioni e interviste.",
  },
];

const STEPS = [
  {
    title: "Scarica l'APK",
    body: "Aprilo dal telefono quando il download è finito. Serve Android 8.0 o superiore.",
  },
  {
    title: "Consenti l'installazione",
    body: "Android ti chiede il permesso di installare app da questa fonte: accetta una volta e basta.",
  },
  {
    title: "Tocca Inizia",
    body: "Nessun account da creare: la libreria resta sul tuo telefono. Da qui Videospot compare tra le app in Condividi.",
  },
];

const FREE = [
  "Riproduzione in background",
  "Comandi sulla schermata di blocco",
  "Playlist e preferiti",
  "Fino a 10 video nuovi all'ora",
];

const PLUS = [
  "Importa tutti i video di un canale in un tocco",
  "Aggiungi video senza limiti",
  "Sostieni lo sviluppo di nuove funzioni",
];

const FAQ = [
  {
    q: "Come installo l'APK?",
    a: "Scarica il file dal telefono e aprilo. Android ti chiede di consentire l'installazione da questa fonte: accetta una volta e l'app si installa come le altre.",
  },
  {
    q: "Serve un account Google?",
    a: "No. Libreria, playlist, preferiti e punto di ascolto restano sul tuo telefono. Accedi con Google solo se vuoi Plus: l'abbonamento resta legato al tuo account.",
  },
  {
    q: "Da dove posso aggiungere i video?",
    a: "Da YouTube: video, Shorts e dirette. Il modo più veloce è toccare Condividi nell'app di YouTube e scegliere Videospot; puoi anche incollare il link. Con Plus aggiungi gli ultimi video di un intero canale. Instagram e TikTok per ora non sono supportati.",
  },
  {
    q: "Posso ascoltare senza connessione?",
    a: "Sì. Dal menu di un video scegli Scarica: l'audio si salva nella memoria dell'app e lo ascolti anche offline. Senza download l'audio arriva in streaming.",
  },
  {
    q: "Quanto costa?",
    a: "L'app è gratuita e ti permette di aggiungere fino a 10 video nuovi all'ora. Plus toglie il limite e costa 4,99 € al mese o 39,99 € all'anno; il prezzo finale è quello mostrato da Google Play.",
  },
  {
    q: "Come disdico Plus?",
    a: "Da Google Play, in Pagamenti e abbonamenti. Plus resta attivo fino alla fine del periodo già pagato.",
  },
  {
    q: "C'è una versione per iPhone?",
    a: "Non ancora: per ora Videospot è disponibile solo per Android.",
  },
];

function Icon({ name }) {
  return (
    <svg className="icon" viewBox="0 0 24 24" aria-hidden="true">
      <path d={ICONS[name]} />
    </svg>
  );
}

function Check() {
  return (
    <svg className="check" viewBox="0 0 24 24" aria-hidden="true">
      <path d="m5 12.5 4.5 4.5L19 7.5" />
    </svg>
  );
}

export default function Home() {
  return (
    <main id="contenuto">
      <section className="hero" aria-labelledby="hero-title">
        <div className="wrap hero__grid">
          <div className="hero__copy">
            <h1 id="hero-title">
              Ascolta YouTube <span className="nowrap">a schermo spento.</span>
            </h1>
            <p className="lead">
              Salva i video che ami e ascoltali in background, con i comandi
              sulla schermata di blocco e un timer per quando ti addormenti.
            </p>
            <div className="actions">
              <a className="btn btn--primary" href={APK}>
                Scarica l&apos;APK
              </a>
              <a className="btn btn--quiet" href="#app">
                Guarda l&apos;app
              </a>
            </div>
            <p className="fineprint">
              Gratis per Android 8.0 o superiore. Plus è facoltativo.
            </p>
          </div>
          <HeroPhone />
        </div>
      </section>

      <ListenSteps />

      <section
        className="section section--line"
        id="app"
        aria-labelledby="app-title"
      >
        <div className="wrap">
          <header className="section__head">
            <h2 id="app-title">Una libreria, un player, niente distrazioni.</h2>
            <p>
              Lo schermo è nero perché passerà quasi tutto il tempo spento. Il
              colore lo mettono i tuoi video.
            </p>
          </header>
          <ul className="screens">
            {SCREENS.map((s) => (
              <li key={s.title} className="screens__item">
                <Phone src={s.src} alt={s.alt} />
                <h3>{s.title}</h3>
                <p>{s.body}</p>
              </li>
            ))}
          </ul>
        </div>
      </section>

      <section
        className="section section--line"
        id="funzioni"
        aria-labelledby="funzioni-title"
      >
        <div className="wrap split">
          <header className="section__head split__aside">
            <h2 id="funzioni-title">Fatta per ascoltare, non per guardare.</h2>
            <p>Tutto quello che ti serve quando il telefono è in tasca.</p>
          </header>
          <ul className="rows">
            {FEATURES.map((f) => (
              <li key={f.title} className="row">
                <span className="row__icon">
                  <Icon name={f.icon} />
                </span>
                <div>
                  <h3>{f.title}</h3>
                  <p>{f.body}</p>
                </div>
              </li>
            ))}
          </ul>
        </div>
      </section>

      <section
        className="section section--line"
        id="come"
        aria-labelledby="come-title"
      >
        <div className="wrap">
          <header className="section__head">
            <h2 id="come-title">Installala in due minuti.</h2>
          </header>
          <ol className="steps">
            {STEPS.map((s, i) => (
              <li key={s.title} className="step">
                <span className="step__n" aria-hidden="true">
                  {i + 1}
                </span>
                <h3>{s.title}</h3>
                <p>{s.body}</p>
              </li>
            ))}
          </ol>
        </div>
      </section>

      <section
        className="section section--line plus"
        id="plus"
        aria-labelledby="plus-title"
      >
        <div className="wrap split">
          <div className="split__aside">
            <header className="section__head">
              <h2 id="plus-title">Videospot Plus</h2>
              <p>
                Per chi ascolta tanto: canali interi in un tocco e nessun limite
                ai video nuovi. Il piano gratuito resta completo per ascoltare.
              </p>
            </header>
            <div className="plans-compare">
              <div>
                <h3>Gratis</h3>
                <ul className="checks checks--muted">
                  {FREE.map((t) => (
                    <li key={t}>
                      <Check />
                      {t}
                    </li>
                  ))}
                </ul>
              </div>
              <div>
                <h3>
                  Plus <span className="tag">in più</span>
                </h3>
                <ul className="checks">
                  {PLUS.map((t) => (
                    <li key={t}>
                      <Check />
                      {t}
                    </li>
                  ))}
                </ul>
              </div>
            </div>
          </div>

          <div className="paywall">
            <div className="plan plan--best">
              <span className="plan__radio" aria-hidden="true" />
              <div className="plan__name">
                <p>
                  Annuale <span className="plan__save">risparmi il 33%</span>
                </p>
                <p className="plan__sub">3,33 € al mese</p>
              </div>
              <p className="plan__price">39,99 €</p>
            </div>
            <div className="plan">
              <span className="plan__radio" aria-hidden="true" />
              <div className="plan__name">
                <p>Mensile</p>
              </div>
              <p className="plan__price">4,99 €</p>
            </div>
            <p className="paywall__note">
              Plus si attiva dall&apos;app, con Google Play. Si rinnova finché
              non lo disdici e puoi disdirlo quando vuoi. Il prezzo finale è
              quello mostrato dallo store.
            </p>
          </div>
        </div>
      </section>

      <section
        className="section section--line"
        id="domande"
        aria-labelledby="domande-title"
      >
        <div className="wrap split">
          <header className="section__head split__aside">
            <h2 id="domande-title">Domande frequenti</h2>
            <p>
              Manca qualcosa?{" "}
              <a
                href="https://github.com/gabrieleforestieri0912-lab/Videospot/issues"
                target="_blank"
                rel="noreferrer"
              >
                Scrivici su GitHub
              </a>
              .
            </p>
          </header>
          <div className="faq">
            {FAQ.map((f) => (
              <details key={f.q}>
                <summary>{f.q}</summary>
                <p>{f.a}</p>
              </details>
            ))}
          </div>
        </div>
      </section>

      <section className="closing" aria-labelledby="closing-title">
        <div className="wrap closing__inner">
          <h2 id="closing-title">Premi play, poi spegni lo schermo.</h2>
          <a className="btn btn--primary btn--lg" href={APK}>
            Scarica l&apos;APK
          </a>
          <p className="fineprint">Gratis per Android 8.0 o superiore.</p>
        </div>
      </section>
    </main>
  );
}
