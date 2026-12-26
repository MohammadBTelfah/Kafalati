import { gsap } from 'gsap';
import { ScrollTrigger } from 'gsap/ScrollTrigger';
import Lenis from 'lenis';

import { crumple } from './crumple';

gsap.registerPlugin(ScrollTrigger);

const wide = '(min-width: 56rem)';

/** Starts every scene. The returned function stops them and restores the page. */
export function startStory() {
  const lenis = new Lenis({ anchors: true });
  const raf = (time: number) => lenis.raf(time * 1000);
  lenis.on('scroll', () => ScrollTrigger.update());
  // The only animation loop on the page.
  gsap.ticker.add(raf);
  gsap.ticker.lagSmoothing(0);

  const stopHero = hero();
  const media = gsap.matchMedia();
  media.add({ wide, narrow: `not all and ${wide}` }, (context) => {
    const isWide = Boolean(context.conditions?.wide);
    problem(isWide);
    how(isWide);
    reminder(isWide);
    offline();
    last();
  });
  void document.fonts.ready.then(() => ScrollTrigger.refresh());

  return () => {
    media.revert();
    stopHero();
    gsap.ticker.remove(raf);
    lenis.destroy();
  };
}

const find = (selector: string) => document.querySelector<HTMLElement>(selector)!;

/** A pinned scene. The section is taller than the screen, and its content is sticky. */
function scene(selector: string, onUpdate?: (progress: number) => void) {
  return gsap.timeline({
    defaults: { ease: 'none' },
    scrollTrigger: {
      trigger: selector,
      start: 'top top',
      end: 'bottom bottom',
      scrub: true,
      invalidateOnRefresh: true,
      onUpdate: ({ progress }) => onUpdate?.(progress),
      onRefresh: ({ progress }) => onUpdate?.(progress),
    },
  });
}

function markStep(selector: string, from: readonly [number, number]) {
  const section = find(selector);
  return (progress: number) => {
    const step = progress < from[0] ? '1' : progress < from[1] ? '2' : '3';
    if (section.dataset.step !== step) section.dataset.step = step;
  };
}

function hero() {
  const stage = find('[data-hero-stage]');
  const context = gsap.context(() => {
    gsap.to(stage, {
      yPercent: -18,
      rotation: -5,
      ease: 'none',
      scrollTrigger: { trigger: '[data-hero]', start: 'top top', end: 'bottom top', scrub: true },
    });
  });
  const stop = crumple(stage);
  return () => {
    stop();
    context.revert();
  };
}

/** Where each paper ends, from the middle of the screen. 1 is the edge. */
const places = [
  [-0.95, -0.75, -24],
  [0.9, -0.85, 18],
  [-0.4, 0.95, 12],
  [0.98, 0.35, -14],
  [-1.05, 0.25, 30],
  [0.45, 1, -22],
  [0.3, -1.05, 26],
  [-0.35, -1, -10],
] as const;

function problem(isWide: boolean) {
  const timeline = scene('[data-problem]').fromTo(
    '[data-problem-text]',
    { opacity: 0 },
    { opacity: 1, duration: 0.25 },
    0.12,
  );
  gsap.utils.toArray<HTMLElement>('[data-paper]').forEach((paper, index) => {
    const [x, y, rotation] = places[index % places.length]!;
    timeline
      .fromTo(
        paper,
        {
          x: (index % 3) * 26 - 26,
          y: (index % 4) * 18 - 27,
          rotation: ((index * 37) % 28) - 14,
        },
        {
          x: () => (x * innerWidth) / 2,
          y: () => (y * innerHeight) / 2,
          rotation: isWide ? rotation * 2 : rotation,
          duration: 1,
          ease: 'power1.inOut',
        },
        (index % 4) * 0.06,
      )
      .to(paper.querySelector('[data-ink]'), { opacity: 0.06, duration: 0.8 }, 0.3)
      .to(paper, { opacity: 0.2, duration: 0.5 }, 0.9);
  });
  timeline.to({}, { duration: 0.35 });
}

function how(isWide: boolean) {
  // Not in the timeline, because the scene is on screen before it starts.
  gsap.set('[data-screen="2"], [data-screen="3"]', { opacity: 0 });
  const height = () => find('[data-scan]').parentElement!.offsetHeight;
  const timeline = scene('[data-how]', markStep('[data-how]', [0.31, 0.68]))
    .fromTo('[data-scan]', { y: 0 }, { y: height, duration: 1 }, 0)
    .to('[data-screen="2"]', { opacity: 1, duration: 0.15 }, 1.05)
    .fromTo(
      '[data-field]',
      { opacity: 0, y: isWide ? -14 : 0 },
      { opacity: 1, y: 0, duration: 0.2, stagger: 0.2 },
      1.2,
    )
    .fromTo('[data-save]', { opacity: 0 }, { opacity: 1, duration: 0.15 }, 2)
    .to('[data-save]', { scale: 0.95, duration: 0.07, yoyo: true, repeat: 1 }, 2.3)
    .to('[data-screen="3"]', { opacity: 1, duration: 0.15 }, 2.45)
    .fromTo('[data-bar]', { scaleX: 0 }, { scaleX: 1, duration: 0.35 }, 2.6)
    .fromTo(
      '[data-stamp]',
      { opacity: 0, scale: isWide ? 2.2 : 1.5, rotation: 10 },
      { opacity: 1, scale: 1, rotation: -6, duration: 0.25, ease: 'power3.in' },
      2.8,
    );
  timeline.to({}, { duration: 0.5 });
}

function reminder(isWide: boolean) {
  const axis = isWide ? 'scaleX' : 'scaleY';
  const [first, second, third] = gsap.utils.toArray<HTMLElement>('[data-segment]');
  const dots = gsap.utils.toArray<HTMLElement>('[data-dot]');
  gsap
    .timeline({
      defaults: { ease: 'none' },
      scrollTrigger: {
        trigger: '[data-line]',
        start: 'top 80%',
        end: isWide ? 'top 25%' : 'bottom 60%',
        scrub: true,
      },
    })
    .fromTo(first!, { [axis]: 0 }, { [axis]: 1, duration: 2 })
    .fromTo(dots[1]!, { scale: 0 }, { scale: 1, duration: 0.2 })
    .fromTo(
      '[data-notice]',
      { opacity: 0, y: 28 },
      { opacity: 1, y: 0, duration: 0.5, ease: 'power2.out' },
      '<',
    )
    .fromTo(second!, { [axis]: 0 }, { [axis]: 1, duration: 1.1 })
    .fromTo(dots[2]!, { scale: 0 }, { scale: 1, duration: 0.2 })
    .fromTo(third!, { [axis]: 0 }, { [axis]: 1, duration: 0.8 })
    .fromTo(dots[3]!, { scale: 0 }, { scale: 1, duration: 0.2 });
}

function offline() {
  const stage = find('[data-stage]');
  const part = (name: string) => stage.querySelectorAll<HTMLElement>(`[data-${name}]`);
  const phone = stage.querySelector<HTMLElement>('[data-saved="phone"]')!;
  const account = stage.querySelector<HTMLElement>('[data-saved="account"]')!;
  gsap.set([...part('offline'), phone, account], { opacity: 0 });
  scene('[data-offline-scene]', markStep('[data-offline-scene]', [0.33, 0.64]))
    .to(part('wire'), { scaleX: 0.35, duration: 0.25 }, 0.2)
    .to(part('online'), { opacity: 0, duration: 0.1 }, 0.25)
    .to(part('offline'), { opacity: 1, duration: 0.1 }, 0.35)
    .fromTo(
      phone,
      { opacity: 0, y: -90, rotation: -8 },
      { opacity: 1, y: 0, rotation: 0, duration: 0.45, ease: 'power2.out' },
      1.1,
    )
    .to(part('offline'), { opacity: 0, duration: 0.1 }, 2.05)
    .to(part('online'), { opacity: 1, duration: 0.1 }, 2.15)
    .to(part('wire'), { scaleX: 1, duration: 0.25 }, 2.05)
    .fromTo(
      account,
      {
        // From its twin on the phone, in either reading direction.
        x: () => phone.offsetLeft - account.offsetLeft,
        opacity: 0,
      },
      { x: 0, duration: 0.6, ease: 'power2.inOut' },
      2.3,
    )
    .to(account, { opacity: 1, duration: 0.05 }, 2.3)
    .to({}, { duration: 0.35 });
}

function last() {
  gsap.from('[data-last-paper]', {
    y: 90,
    rotation: 2,
    ease: 'none',
    scrollTrigger: { trigger: '[data-last]', start: 'top bottom', end: 'top 35%', scrub: true },
  });
}
