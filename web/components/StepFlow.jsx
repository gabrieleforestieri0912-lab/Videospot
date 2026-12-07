const STEPS = [
  {
    n: "1",
    title: "Scarica e accedi",
    body: "Installa l'APK e accedi con il tuo account Google. Nessuna password, nessuna email da confermare.",
  },
  {
    n: "2",
    title: "Incolla il link",
    body: "Copia il link di un video YouTube, TikTok o Instagram e incollalo nella schermata di importazione.",
  },
  {
    n: "3",
    title: "Spegni lo schermo",
    body: "Premi play e blocca il telefono: l'audio continua, con i controlli nella notifica e sulla lockscreen.",
  },
];

export default function StepFlow() {
  return (
    <div className="stepflow">
      {STEPS.map((step) => (
        <div className="stepflow__step" key={step.n}>
          <span className="stepflow__n">{step.n}</span>
          <h3>{step.title}</h3>
          <p>{step.body}</p>
        </div>
      ))}
    </div>
  );
}
