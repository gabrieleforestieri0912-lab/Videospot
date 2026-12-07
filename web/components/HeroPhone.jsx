"use client";

import { useEffect, useState } from "react";
import Bars from "./Bars";

/**
 * The hero's one moment: the phone shows the player, then the screen goes
 * off and only the lock-screen controls remain, with the audio still going.
 * The button lets you switch it back and forth.
 */
export default function HeroPhone() {
  const [off, setOff] = useState(false);
  const [touched, setTouched] = useState(false);

  useEffect(() => {
    if (touched) return;
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    const t = setTimeout(() => setOff(true), 2200);
    return () => clearTimeout(t);
  }, [touched]);

  function toggle() {
    setTouched(true);
    setOff((v) => !v);
  }

  return (
    <div className={`hero-phone${off ? " is-off" : ""}`}>
      <div className="hero-phone__glow" aria-hidden="true" />
      <div className="phone phone--hero">
        <img
          className="phone__screen hero-phone__on"
          src="/app/player.webp"
          alt="Il player di Videospot con un video in riproduzione"
          width="786"
          height="1704"
          fetchPriority="high"
        />
        <div className="lock" aria-hidden={!off}>
          <p className="lock__time">22:41</p>
          <p className="lock__date">lunedì 7 dicembre</p>
          <div className="lock__media">
            <div className="lock__row">
              <img src="/app/artwork.webp" alt="" width="248" height="122" />
              <div className="lock__meta">
                <p className="lock__title">Lofi beats per studiare</p>
                <p className="lock__channel">
                  <Bars /> Chillhop Music
                </p>
              </div>
            </div>
            <div className="lock__progress">
              <span />
            </div>
            <div className="lock__controls">
              <svg viewBox="0 0 24 24">
                <path d="M7 6v12M18 6 9.5 12 18 18Z" />
              </svg>
              <svg viewBox="0 0 24 24" className="lock__pause">
                <path d="M9 6v12M15 6v12" />
              </svg>
              <svg viewBox="0 0 24 24">
                <path d="M17 6v12M6 6l8.5 6L6 18Z" />
              </svg>
            </div>
          </div>
        </div>
      </div>
      <button
        type="button"
        className="screen-toggle"
        aria-pressed={off}
        onClick={toggle}
      >
        <span className="screen-toggle__dot" aria-hidden="true" />
        {off ? "Riaccendi lo schermo" : "Spegni lo schermo"}
      </button>
      <p className="sr-only" aria-live="polite">
        {off
          ? "Schermo spento: l'audio continua e i comandi restano sulla schermata di blocco."
          : ""}
      </p>
    </div>
  );
}
