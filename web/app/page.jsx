import { APK, REPO } from "../components/constants";

function Arrow() {
  return (
    <svg className="m-arrow" viewBox="0 0 12 12" aria-hidden="true">
      <path className="m-arrow__stem" d="M1 6h8" />
      <path className="m-arrow__head" d="M4.5 2.5 8 6l-3.5 3.5" />
    </svg>
  );
}

const I = {
  play: (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <path d="M8 5.2v13.6L19 12z" fill="currentColor" />
    </svg>
  ),
  pause: (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <rect x="7" y="5.5" width="3.4" height="13" rx="1.2" fill="currentColor" />
      <rect x="13.6" y="5.5" width="3.4" height="13" rx="1.2" fill="currentColor" />
    </svg>
  ),
  prev: (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <path d="M18 5.5v13L9.6 12z" fill="currentColor" />
      <rect x="5" y="5.5" width="2.4" height="13" rx="1.2" fill="currentColor" />
    </svg>
  ),
  next: (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <path d="M6 5.5v13L14.4 12z" fill="currentColor" />
      <rect x="16.6" y="5.5" width="2.4" height="13" rx="1.2" fill="currentColor" />
    </svg>
  ),
  shuffle: (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <path d="M4 7h3.4c4.6 0 4.6 10 9.2 10H20" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" />
      <path d="M4 17h3.4c1.7 0 2.7-1.3 3.8-2.7M13.2 8.8C14.2 7.7 15.2 7 16.6 7H20" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" />
      <path d="m17.6 4.6 2.7 2.4-2.7 2.4M17.6 14.6l2.7 2.4-2.7 2.4" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  ),
  repeat: (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <path d="M17 7H8.5A3.5 3.5 0 0 0 5 10.5v1M7 17h8.5a3.5 3.5 0 0 0 3.5-3.5v-1" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" />
      <path d="m15 4.8 2.4 2.4L15 9.6M9 14.4l-2.4 2.4L9 19.2" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  ),
  down: (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <path d="m6 9.5 6 6 6-6" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  ),
  dots: (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <circle cx="5.5" cy="12" r="1.5" fill="currentColor" />
      <circle cx="12" cy="12" r="1.5" fill="currentColor" />
      <circle cx="18.5" cy="12" r="1.5" fill="currentColor" />
    </svg>
  ),
  heart: (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <path d="M12 19.5s-7-4.4-7-9.3A4 4 0 0 1 12 7.4a4 4 0 0 1 7 2.8c0 4.9-7 9.3-7 9.3Z" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinejoin="round" />
    </svg>
  ),
  link: (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <path d="M10.5 13.5a4 4 0 0 0 5.7 0l2.3-2.3a4 4 0 0 0-5.7-5.7L11 7.2" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" />
      <path d="M13.5 10.5a4 4 0 0 0-5.7 0l-2.3 2.3a4 4 0 0 0 5.7 5.7l1.8-1.7" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" />
    </svg>
  ),
  plus: (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <path d="M12 5v14M5 12h14" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" />
    </svg>
  ),
  grab: (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <circle cx="9" cy="6" r="1.4" fill="currentColor" />
      <circle cx="15" cy="6" r="1.4" fill="currentColor" />
      <circle cx="9" cy="12" r="1.4" fill="currentColor" />
      <circle cx="15" cy="12" r="1.4" fill="currentColor" />
      <circle cx="9" cy="18" r="1.4" fill="currentColor" />
      <circle cx="15" cy="18" r="1.4" fill="currentColor" />
    </svg>
  ),
  check: (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <path d="m5 12.5 4.2 4.2L19 6.9" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  ),
  lock: (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <rect x="5" y="10" width="14" height="10" rx="3" fill="none" stroke="currentColor" strokeWidth="1.7" />
      <path d="M8.5 10V8a3.5 3.5 0 0 1 7 0v2" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" />
    </svg>
  ),
  logo: (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <rect x="2" y="9" width="2.2" height="6" rx="1.1" fill="currentColor" />
      <rect x="5.6" y="6.6" width="2.2" height="10.8" rx="1.1" fill="currentColor" />
      <rect x="9.2" y="4.2" width="2.2" height="15.6" rx="1.1" fill="currentColor" />
      <path d="M14 7.2v9.6l7.2-4.8z" fill="currentColor" />
    </svg>
  ),
  download: (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <path d="M12 4v10M7.5 10.5 12 15l4.5-4.5M5 19h14" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  ),
};

function Player({ compact = false }) {
  return (
    <div className={`vp${compact ? " vp--compact" : ""}`} aria-hidden="true">
      <div className="vp__bar">
        <span className="vp__glyph">{I.down}</span>
        <span className="vp__status">In riproduzione</span>
        <span className="vp__glyph">{I.dots}</span>
      </div>

      <div className="vp__art">
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img src="/assets/thumb-rick.webp" alt="" />
        <span className="vp__quality">4K</span>
      </div>

      <div className="vp__meta">
        <div>
          <p className="vp__title">Never Gonna Give You Up</p>
          <p className="vp__by">Rick Astley</p>
        </div>
        <span className="vp__heart">{I.heart}</span>
      </div>

      <div className="vp__seek">
        <span style={{ width: "13%" }} />
      </div>
      <div className="vp__times">
        <span>0:29</span>
        <span>3:33</span>
      </div>

      <div className="vp__controls">
        <span className="vp__ctl">{I.shuffle}</span>
        <span className="vp__ctl">{I.prev}</span>
        <span className="vp__play">{I.play}</span>
        <span className="vp__ctl">{I.next}</span>
        <span className="vp__ctl">{I.repeat}</span>
      </div>

      <div className="vp__speeds">
        <span>0.5x</span>
        <span>0.75x</span>
        <span className="is-on">{I.check}1.0x</span>
        <span>1.25x</span>
        <span>1.5x</span>
      </div>
    </div>
  );
}

function PhonePlayer() {
  return (
    <div className="hero-phone" aria-hidden="true">
      <div className="hero-phone__bar">
        <span>22:41</span>
        <span className="hero-phone__sys">
          <i />
          <i />
          <i />
        </span>
      </div>
      <Player compact />
    </div>
  );
}

function Hero() {
  return (
    <section className="hero hero--collage" id="top" data-enter aria-labelledby="hero-h">
      <div className="wrap">
        <div className="hero-text grid hero__grid">
          <div className="hero__text span-5">
            <p className="hero-notice">APK Android, versione 1.0</p>
            <h1 id="hero-h">L&apos;app Android per ascoltare i video in background</h1>
            <p className="hero__lead">
              Incolla un link di YouTube, TikTok o Instagram: play, pausa e salto
              restano nella notifica e sulla schermata di blocco.
            </p>
            <div className="btn-row">
              <a className="btn btn--primary" href={APK}>
                Scarica l&apos;APK
                <Arrow />
              </a>
              <a className="btn btn--secondary" href="#funzioni">
                Vedi come funziona
              </a>
            </div>
            <dl className="hero-facts">
              <div>
                <dt>Sistema</dt>
                <dd>Android 8.0+</dd>
              </div>
              <div>
                <dt>Costo</dt>
                <dd>Gratis</dd>
              </div>
              <div>
                <dt>Accesso</dt>
                <dd>Account Google</dd>
              </div>
            </dl>
          </div>

          <div
            className="hero__art span-6 start-7"
            role="img"
            aria-label="Il player di Videospot aperto sul telefono, con la notifica di riproduzione sopra"
          >
            <PhonePlayer />
            <div className="hero-note">
              <div className="hero-note__top">
                <span className="hero-note__brand">
                  <span className="brandmark">
                    {/* eslint-disable-next-line @next/next/no-img-element */}
                    <img src="/assets/videospot.png" alt="" />
                  </span>
                  Videospot
                </span>
                <span className="hero-note__time">ora</span>
              </div>
              <div className="hero-note__row">
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img src="/assets/thumb-rick-small.webp" alt="" />
                <div>
                  <b>Never Gonna Give You Up</b>
                  <small>Rick Astley</small>
                </div>
              </div>
              <div className="hero-note__controls">
                <span>{I.prev}</span>
                <span className="hero-note__play">{I.play}</span>
                <span>{I.next}</span>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}

function AppFrame() {
  const rows = [
    { img: "/assets/thumb-zoo.webp", title: "Me at the zoo", by: "jawed", time: "0:19", on: false },
    { img: "/assets/thumb-rick.webp", title: "Never Gonna Give You Up", by: "Rick Astley", time: "3:33", on: true },
    { img: "/assets/thumb-zoo.webp", title: "Lo zoo di Berlino", by: "Berlino", time: "2:04", on: false },
    { img: "/assets/thumb-zoo.webp", title: "Me at the zoo", by: "jawed", time: "0:19", on: false },
    { img: "/assets/thumb-rick-small.webp", title: "Never Gonna Give You Up", by: "Rick Astley", time: "3:33", on: false },
  ];

  return (
    <section className="section" id="player" aria-labelledby="player-h">
      <div className="wrap">
        <div className="grid app-head">
          <h2 id="player-h" className="span-5">
            Libreria e player Videospot
          </h2>
          <p className="t-lead span-6 start-7">
            Scegli un video dalla libreria e premi play. La coda, la velocità e
            il punto di ascolto restano dove li hai lasciati.
          </p>
        </div>

        <div
          className="appv fill"
          role="img"
          aria-label="La libreria di Videospot a sinistra e il player aperto a destra"
        >
          <div className="appv__pane appv__pane--list" aria-hidden="true">
            <div className="appv__bar">
              <span className="brandmark appv__mark">
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img src="/assets/videospot.png" alt="" />
              </span>
              <span className="appv__name">Videospot</span>
              <span className="appv__user">Utente</span>
            </div>

            <div className="appv__libhead">
              <div>
                <b>La tua libreria</b>
                <small>Tocca un video per ascoltarlo.</small>
              </div>
              <span className="appv__count">5</span>
            </div>

            <ul className="appv__rows">
              {rows.map((row, index) => (
                <li className={row.on ? "is-on" : ""} key={`${row.title}-${index}`}>
                  {/* eslint-disable-next-line @next/next/no-img-element */}
                  <img src={row.img} alt="" />
                  <span className="appv__rowtext">
                    <b>{row.title}</b>
                    <small>{row.by}</small>
                  </span>
                  <span className="appv__time">{row.time}</span>
                  {row.on ? <span className="appv__playing">In corso</span> : null}
                </li>
              ))}
            </ul>

            <div className="appv__tabs">
              <span className="is-on">Libreria</span>
              <span>Playlist</span>
              <span className="appv__import">Importa</span>
            </div>
          </div>

          <div className="appv__pane appv__pane--open" aria-hidden="true">
            <span className="appv__glow" />
            <Player />
          </div>
        </div>
      </div>
    </section>
  );
}

function Lockscreen() {
  return (
    <div className="mock-lock" aria-hidden="true">
      <div className="mock-lock__status">
        <span>22:41</span>
        <span>lun 7 dic</span>
      </div>
      <div className="mock-lock__clock">
        <b>22:41</b>
        <small>Lunedì 7 dicembre</small>
      </div>
      <div className="mock-lock__card">
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img src="/assets/thumb-rick-small.webp" alt="" />
        <div className="mock-lock__meta">
          <b>Never Gonna Give You Up</b>
          <small>Rick Astley</small>
        </div>
        <div className="mock-lock__controls">
          <span>{I.prev}</span>
          <span className="mock-lock__play">{I.play}</span>
          <span>{I.next}</span>
        </div>
        <div className="mock-lock__seek">
          <i style={{ width: "38%" }} />
        </div>
      </div>
      <div className="mock-lock__hint">
        <span className="mock-lock__lock">{I.lock}</span>
        <small>Scorri per sbloccare</small>
      </div>
    </div>
  );
}

function ImportPanel() {
  return (
    <div className="mock-import" aria-hidden="true">
      <div className="mock-import__head">
        <b>Importa un video</b>
        <small>Incolla il link e aggiungilo</small>
      </div>
      <span className="mock-import__label">Link del video</span>
      <div className="mock-import__field">
        {I.link}
        <span>https://youtu.be/dQw4w9WgXcQ</span>
      </div>
      <div className="mock-import__apps">
        <span className="ic-tile ic-tile--40">
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img className="ic ic-land" src="/assets/icons/youtube.svg" alt="" />
        </span>
        <span className="ic-tile ic-tile--40">
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img className="ic ic-tall" src="/assets/icons/tiktok.svg" alt="" />
        </span>
        <span className="ic-tile ic-tile--40">
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img className="ic" src="/assets/icons/instagram.svg" alt="" />
        </span>
        <span className="mock-import__names">YouTube, TikTok, Instagram</span>
      </div>
      <div className="mock-import__recent">
        <span className="mock-import__label">Ultimi importati</span>
        <div className="mock-import__row">
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img src="/assets/thumb-zoo.webp" alt="" />
          <span>
            <b>Me at the zoo</b>
            <small>jawed</small>
          </span>
          <span className="mock-import__time">0:19</span>
        </div>
        <div className="mock-import__row">
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img src="/assets/thumb-rick.webp" alt="" />
          <span>
            <b>Never Gonna Give You Up</b>
            <small>Rick Astley</small>
          </span>
          <span className="mock-import__time">3:33</span>
        </div>
      </div>
      <span className="mock-import__btn">{I.plus} Aggiungi alla libreria</span>
    </div>
  );
}

function QueuePanel() {
  const items = [
    ["Me at the zoo", "0:19"],
    ["Never Gonna Give You Up", "3:33"],
    ["Lo zoo di Berlino", "2:04"],
    ["Me at the zoo", "0:19"],
    ["Never Gonna Give You Up", "3:33"],
  ];
  return (
    <div className="mock-queue" aria-hidden="true">
      <div className="mock-queue__head">
        <div>
          <b>In coda</b>
          <small>L&apos;ordine di riproduzione</small>
        </div>
        <span>5 video</span>
      </div>
      {items.map(([title, time], index) => (
        <div className={`mock-queue__row${index === 0 ? " is-on" : ""}`} key={`${title}-${index}`}>
          <span className="mock-queue__grab">{I.grab}</span>
          <span className="mock-queue__n">{index + 1}</span>
          <span className="mock-queue__title">{title}</span>
          <span className="mock-queue__time">{time}</span>
        </div>
      ))}
      <div className="mock-queue__foot">
        <span>{I.play} Riproduci la coda</span>
      </div>
    </div>
  );
}

function ProgressPanel() {
  const items = [
    ["Me at the zoo", 72],
    ["Never Gonna Give You Up", 13],
    ["Lo zoo di Berlino", 45],
    ["Me at the zoo", 8],
  ];
  return (
    <div className="mock-progress" aria-hidden="true">
      <div className="mock-progress__head">
        <b>Riprendi l&apos;ascolto</b>
        <small>Il punto salvato per ogni video</small>
      </div>
      {items.map(([title, value]) => (
        <div className="mock-progress__row" key={title}>
          <div className="mock-progress__top">
            <b>{title}</b>
            <span>{value}%</span>
          </div>
          <div className="mock-progress__bar">
            <i style={{ width: `${value}%` }} />
          </div>
        </div>
      ))}
      <span className="mock-progress__resume">{I.play} Riprendi l&apos;ultimo</span>
    </div>
  );
}

function Features() {
  const cards = [
    {
      title: "Lo schermo bloccato",
      body: "La riproduzione passa a un servizio audio Android e continua quando blocchi il telefono.",
      visual: <Lockscreen />,
      label: "I controlli di Videospot sulla schermata di blocco",
    },
    {
      title: "Il link nella libreria",
      body: "YouTube, TikTok e Instagram: incolli l'URL e il video entra nella libreria.",
      visual: <ImportPanel />,
      label: "Il campo per incollare un link e le tre piattaforme",
    },
    {
      title: "La coda di riproduzione",
      body: "Sposti i video in coda e passi al prossimo senza tornare alla libreria.",
      visual: <QueuePanel />,
      label: "La coda di riproduzione con tre video",
    },
    {
      title: "Il punto di ascolto",
      body: "Resta salvato per ogni video, anche dopo aver chiuso l'app.",
      visual: <ProgressPanel />,
      label: "Le barre di avanzamento salvate per tre video",
    },
  ];

  return (
    <section className="section g2 ground-surface" id="funzioni" aria-labelledby="funzioni-h">
      <div className="wrap">
        <div className="group">
          <div className="section-head">
            <h2 id="funzioni-h">
              Funzioni dell&apos;app Videospot
            </h2>
            <a className="link features__next" href="#come">
              I tre passi per iniziare
            </a>
          </div>
          <div className="grid">
            {cards.slice(0, 2).map((card) => (
              <article className="card card--row card--open span-6" key={card.title}>
                <h3>{card.title}</h3>
                <p>{card.body}</p>
                <div className="panel" role="img" aria-label={card.label}>
                  {card.visual}
                </div>
              </article>
            ))}
          </div>
        </div>

        <div className="group">
          <div className="grid">
            {cards.slice(2).map((card) => (
              <article className="card card--row card--open span-6" key={card.title}>
                <h3>{card.title}</h3>
                <p>{card.body}</p>
                <div className="panel" role="img" aria-label={card.label}>
                  {card.visual}
                </div>
              </article>
            ))}
          </div>
        </div>
      </div>
    </section>
  );
}

function DownloadPanel() {
  return (
    <div className="mock-step mock-step--file" aria-hidden="true">
      <span className="mock-step__fileicon">{I.download}</span>
      <div className="mock-step__filemeta">
        <b>videospot.apk</b>
        <small>versione 1.0 · Android 8.0+</small>
      </div>
      <span className="mock-step__ok">{I.check}</span>
      <div className="mock-step__track">
        <i />
      </div>
    </div>
  );
}

function AccountPanel() {
  return (
    <div className="mock-step mock-step--account" aria-hidden="true">
      <span className="mock-step__avatar">U</span>
      <div>
        <b>Utente</b>
        <small>utente@gmail.com</small>
      </div>
      <span className="mock-step__ok">{I.check}</span>
      <span className="mock-step__btn">Continua con Google</span>
    </div>
  );
}

function FirstVideoPanel() {
  return (
    <div className="mock-step mock-step--first" aria-hidden="true">
      {/* eslint-disable-next-line @next/next/no-img-element */}
      <img src="/assets/thumb-rick-small.webp" alt="" />
      <div>
        <b>Never Gonna Give You Up</b>
        <small>Rick Astley · 3:33</small>
      </div>
      <span className="mock-step__play">{I.play}</span>
    </div>
  );
}

function Steps() {
  const steps = [
    {
      n: "01",
      title: "L'APK",
      body: "Scarica il file e aprilo. Android chiede il permesso per l'installazione da origini sconosciute.",
      visual: <DownloadPanel />,
      label: "Il file videospot.apk pronto per l'installazione",
    },
    {
      n: "02",
      title: "L'account Google",
      body: "Un tap e la libreria si lega al tuo account. Non serve un'altra password.",
      visual: <AccountPanel />,
      label: "L'accesso con l'account Google",
    },
    {
      n: "03",
      title: "Il primo video",
      body: "Incolla un link o apri la libreria. Il player parte e resta in background.",
      visual: <FirstVideoPanel />,
      label: "Un video importato pronto per la riproduzione",
    },
  ];

  return (
    <section
      className="section g2m"
      id="come"
      aria-labelledby="come-h"
      data-moment="line-carries-colour"
      data-moment-opts='{"from":"surface"}'
    >
      <div className="wrap">
        <div className="section-head">
          <h2 id="come-h">L&apos;installazione in tre passi</h2>
          <p>Dall&apos;APK al primo video, senza creare un altro account.</p>
          <a className="link" href="#faq">
            Domande sull&apos;installazione
          </a>
        </div>
        <div className="grid steps">
          {steps.map((step) => (
            <article className="card card--row span-4" key={step.n}>
              <span className="step-num">{step.n}</span>
              <h3>{step.title}</h3>
              <p>{step.body}</p>
              <div className="panel panel--step" role="img" aria-label={step.label}>
                {step.visual}
              </div>
            </article>
          ))}
        </div>
      </div>
    </section>
  );
}

function Statement() {
  return (
    <section className="section statement-band ground-surface" id="ascolto" aria-labelledby="ascolto-h">
      <div className="wrap">
        <p className="t-label mono">Il servizio audio Android</p>
        <h2 id="ascolto-h" data-moment="liquid-type">
          Riproduzione in background Android
        </h2>
        <p className="t-lead statement-band__lead">
          Blocca lo schermo o cambia app: play, pausa e salto restano nella
          notifica, anche con le cuffie.
        </p>
        <p className="t-lead statement-band__lead">
          Blocca lo schermo o cambia app: play, pausa e salto restano nella
          notifica, anche con le cuffie.
        </p>
        <dl className="stats">
          <div>
            <dt>Costo</dt>
            <dd className="t-stat">Gratis</dd>
          </div>
          <div>
            <dt>Abbonamento</dt>
            <dd className="t-stat">Nessuno</dd>
          </div>
          <div>
            <dt>Sistema</dt>
            <dd className="t-stat">Android 8.0+</dd>
          </div>
        </dl>
      </div>
    </section>
  );
}

function PlatformMap() {
  return (
    <div className="platform-map" role="img" aria-label="YouTube, TikTok e Instagram mandano l'audio a Videospot; nessun file resta sul telefono">
      <div className="platform-map__sources" aria-hidden="true">
        <span className="platform-map__source">
          <span className="ic-tile ic-tile--48">
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img className="ic ic-land" src="/assets/icons/youtube.svg" alt="" />
          </span>
          YouTube
        </span>
        <span className="platform-map__source">
          <span className="ic-tile ic-tile--48">
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img className="ic ic-tall" src="/assets/icons/tiktok.svg" alt="" />
          </span>
          TikTok
        </span>
        <span className="platform-map__source">
          <span className="ic-tile ic-tile--48">
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img className="ic" src="/assets/icons/instagram.svg" alt="" />
          </span>
          Instagram
        </span>
      </div>

      <div className="platform-map__wires" aria-hidden="true">
        <span />
        <span />
        <span />
      </div>

      <div className="platform-map__target" aria-hidden="true">
        <span className="platform-map__phone">
          <span className="platform-map__wave">{I.logo}</span>
          <b>Videospot</b>
          <small>audio in background</small>
        </span>
      </div>
    </div>
  );
}

function Platforms() {
  return (
    <section className="section" id="piattaforme" aria-labelledby="piattaforme-h">
      <div className="wrap">
        <div className="grid split">
          <div className="span-5 split__copy">
            <h2 id="piattaforme-h">Piattaforme dei video</h2>
            <p className="t-lead">
              Videospot non scarica i file. Apre il video dalla piattaforma e
              tiene l&apos;audio in riproduzione, anche a schermo spento.
            </p>
            <p className="t-small muted">
              Funziona con i link pubblici di YouTube, TikTok e Instagram.
            </p>
            <a className="link" href="#faq">
              Leggi le domande sui download
            </a>
            <div className="platform-zero">
              <span className="t-stat">0</span>
              <small>file scaricati sul telefono</small>
            </div>
            <details open>
              <summary>Altre domande? </summary>
              <p>Videospot non modifica o salva i tuoi video. Usa link pubblici da YouTube, TikTok o Instagram. L'audio riproduzione in background con controllo nelle notifiche.</p>
            </details>
          </div>

          <div className="span-6 start-7 split__visual">
            <div className="frame frame--fill frame--dark">
              <PlatformMap />
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}

function Faq() {
  const items = [
    {
      q: "Come installo un APK?",
      a: "Scarichi il file e autorizzi l'installazione da origini sconosciute. Nessun altro permesso.",
    },
    {
      q: "Serve un account Google?",
      a: "Sì, per sincronizzare libreria, playlist e progresso. Legge nome, email e immagine del profilo.",
    },
    {
      q: "Videospot scarica i video?",
      a: "No. Riproduce solo l'audio in background sulla piattaforma.",
    },
    {
      q: "Funziona a schermo spento?",
      a: "Sì. Resta nel servizio audio Android, con i comandi nella notifica e sulla schermata di blocco.",
    },
    {
      q: "Quanto costa?",
      a: "L'APK è gratuito, senza abbonamento.",
    },
  ];

  return (
    <section className="section ground-surface" id="faq" aria-labelledby="faq-h">
      <div className="wrap">
        <div className="grid faq-grid">
          <div className="span-5 faq-head">
            <h2 id="faq-h">Domande su Videospot</h2>
            <p className="t-small muted">
              Installazione, accesso e riproduzione. Se manca qualcosa, apri una
              segnalazione su GitHub.
            </p>
            <a className="link" href={`${REPO}/issues`} target="_blank" rel="noreferrer">
              Apri una segnalazione
            </a>
          </div>
          <div className="span-6 start-7 faq">
            {items.map((item) => (
              <div className="faq__item" key={item.q}>
                <h3>{item.q}</h3>
                <p>{item.a}</p>
              </div>
            ))}
          </div>
        </div>
      </div>
    </section>
  );
}

export default function Home() {
  return (
    <main id="contenuto">
      <Hero />
      <AppFrame />
      <Features />
      <Steps />
      <Statement />
      <Platforms />
      <Faq />
    </main>
  );
}
