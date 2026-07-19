import { useEffect, useState } from 'react';
import { useReducedMotion } from 'framer-motion';

/** Counts up from 0 to `value` on mount. Used in the Hero, which is already in view on load —
    no scroll-triggered gating needed here (unlike RevealOnScroll, meant for below-the-fold content). */
export function AnimatedCounter({ value, suffix = '', duration = 1.2 }) {
  const shouldReduceMotion = useReducedMotion();
  const [display, setDisplay] = useState(shouldReduceMotion ? value : 0);

  useEffect(() => {
    if (shouldReduceMotion) {
      setDisplay(value);
      return;
    }

    let frame;
    const start = performance.now();

    const tick = (now) => {
      const progress = Math.min((now - start) / (duration * 1000), 1);
      setDisplay(Math.round(progress * value));
      if (progress < 1) frame = requestAnimationFrame(tick);
    };

    frame = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(frame);
  }, [value, duration, shouldReduceMotion]);

  return (
    <span className="text-4xl font-bold tabular-nums text-ink dark:text-ink-dark">
      {display}
      {suffix}
    </span>
  );
}
