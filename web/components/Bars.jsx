/** The app's now-playing mark: three bars that move while audio plays. */
export default function Bars({ playing = true, className = "" }) {
  return (
    <span
      className={`bars${playing ? " bars--on" : ""} ${className}`}
      aria-hidden="true"
    >
      <i />
      <i />
      <i />
    </span>
  );
}
