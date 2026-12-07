export default function Phone({ src, alt, eager = false, className = "" }) {
  return (
    <div className={`phone ${className}`}>
      <img
        className="phone__screen"
        src={src}
        alt={alt}
        width="786"
        height="1704"
        loading={eager ? "eager" : "lazy"}
        decoding="async"
      />
    </div>
  );
}
