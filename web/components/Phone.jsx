export default function Phone({
  src,
  alt,
  size = "phone--lg",
  className = "",
  eager = false,
}) {
  return (
    <div className={`phone ${size} ${className}`}>
      <div className="phone__screen">
        <img
          src={src}
          alt={alt}
          loading={eager ? "eager" : "lazy"}
          fetchPriority={eager ? "high" : "auto"}
        />
      </div>
    </div>
  );
}
