'use client';

import { useEffect } from 'react';

/** Loads the animations after the page is usable, and only for visitors who accept motion. */
export function Motion() {
  useEffect(() => {
    const root = document.documentElement;
    const accepts = matchMedia('(prefers-reduced-motion: no-preference)');
    let stop: (() => void) | undefined;
    let run = 0;

    const update = () => {
      const current = ++run;
      stop?.();
      stop = undefined;
      if (!accepts.matches) {
        delete root.dataset.motion;
        return;
      }
      root.dataset.motion = 'on';
      import('@/motion/story').then(
        ({ startStory }) => {
          if (current === run) stop = startStory();
        },
        // Without the animations, the static page has everything.
        () => delete root.dataset.motion,
      );
    };

    update();
    accepts.addEventListener('change', update);
    return () => {
      run++;
      accepts.removeEventListener('change', update);
      stop?.();
    };
  }, []);
  return null;
}
