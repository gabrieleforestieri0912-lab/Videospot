import Bars from "./Bars";

const EPISODE = {
  title: "Abitudini che durano · Episodio 42",
  channel: "Il podcast del mattino",
};

function ShareScene() {
  return (
    <div className="scene scene--share" aria-hidden="true">
      <div className="scene__video">
        <span className="scene__video-title">{EPISODE.title}</span>
      </div>
      <div className="sheet">
        <span className="sheet__grip" />
        <p className="sheet__title">Condividi</p>
        <ul className="sheet__apps">
          <li>
            <span className="sheet__icon">
              <svg viewBox="0 0 24 24">
                <path d="M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1" />
              </svg>
            </span>
            Copia link
          </li>
          <li className="is-target">
            <span className="sheet__icon sheet__icon--app">
              <img src="/app/mark.png" alt="" width="96" height="96" />
            </span>
            Videospot
          </li>
          <li>
            <span className="sheet__icon">
              <svg viewBox="0 0 24 24">
                <path d="M6 12h.01M12 12h.01M18 12h.01" />
              </svg>
            </span>
            Altro
          </li>
        </ul>
      </div>
    </div>
  );
}

function PlayScene() {
  return (
    <div className="scene scene--play" aria-hidden="true">
      <p className="scene__toast">
        <svg viewBox="0 0 24 24">
          <path d="m5 12.5 4.5 4.5L19 7.5" />
        </svg>
        Aggiunto alla libreria
      </p>
      <div className="scene__row">
        <span className="scene__art" />
        <div className="scene__meta">
          <p className="scene__title">{EPISODE.title}</p>
          <p className="scene__channel">{EPISODE.channel}</p>
        </div>
      </div>
      <span className="scene__play">
        <svg viewBox="0 0 24 24">
          <path d="M8 5.5v13l11-6.5Z" />
        </svg>
      </span>
    </div>
  );
}

function LockScene() {
  return (
    <div className="scene scene--lock" aria-hidden="true">
      <p className="scene__time">07:12</p>
      <p className="scene__date">martedì 8 dicembre</p>
      <div className="scene__media">
        <div className="scene__row">
          <span className="scene__art" />
          <div className="scene__meta">
            <p className="scene__title">{EPISODE.title}</p>
            <p className="scene__channel">
              <Bars /> {EPISODE.channel}
            </p>
          </div>
        </div>
        <div className="scene__controls">
          <svg viewBox="0 0 24 24">
            <path d="M7 6v12M18 6 9.5 12 18 18Z" />
          </svg>
          <svg viewBox="0 0 24 24" className="scene__pause">
            <path d="M9 6v12M15 6v12" />
          </svg>
          <svg viewBox="0 0 24 24">
            <path d="M17 6v12M6 6l8.5 6L6 18Z" />
          </svg>
        </div>
      </div>
    </div>
  );
}

const STEPS = [
  {
    scene: <ShareScene />,
    title: "Condividi da YouTube",
    body: "Sotto il video tocca Condividi e scegli Videospot. Il video entra in libreria da solo, senza copiare e incollare link.",
  },
  {
    scene: <PlayScene />,
    title: "Premi play",
    body: "Va bene un podcast, un'intervista o un discorso motivazionale: tutto quello che vale la pena ascoltare.",
  },
  {
    scene: <LockScene />,
    title: "Spegni lo schermo",
    body: "Blocca il telefono o apri un'altra app: l'audio continua e i comandi restano sulla schermata di blocco.",
  },
];

/** "Listen in the background in 3 steps", each with a small scene. */
export default function ListenSteps() {
  return (
    <section
      className="section section--line"
      id="ascolta"
      aria-labelledby="ascolta-title"
    >
      <div className="wrap">
        <header className="section__head">
          <h2 id="ascolta-title">Ascolta in background in 3 passaggi.</h2>
          <p>
            Dall&apos;app di YouTube alle cuffie, con il telefono in tasca.
          </p>
        </header>
        <ol className="listen">
          {STEPS.map((s, i) => (
            <li key={s.title} className="listen__step">
              {s.scene}
              <div className="listen__copy">
                <span className="step__n" aria-hidden="true">
                  {i + 1}
                </span>
                <h3>{s.title}</h3>
                <p>{s.body}</p>
              </div>
            </li>
          ))}
        </ol>
      </div>
    </section>
  );
}
