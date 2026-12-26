import type { Content } from '@/lib/content';
import type { Links } from '@/lib/site';

import { DownIcon, DownloadIcon } from './icons';
import { Receipt } from './receipt';

export function Hero({ text, links }: { text: Content; links: Links }) {
  const { hero } = text;
  return (
    <section
      data-hero
      className="wrap grid min-h-svh items-center gap-10 pt-28 pb-16 lg:grid-cols-[1.35fr_1fr]"
    >
      <div>
        <h1 className="text-[clamp(2.5rem,1.2rem+5.2vw,4.5rem)] leading-[1.25] lg:whitespace-nowrap">
          {hero.lines.map((line) => (
            <span key={line} className="line">
              <span>{line} </span>
            </span>
          ))}
        </h1>
        <p className="mt-6 max-w-[34rem] text-lg text-night-soft lg:text-xl">{hero.body}</p>
        <div className="mt-8 flex flex-wrap gap-3">
          {links.apk && (
            <a href={links.apk} className="button button-main">
              <DownloadIcon />
              {text.download}
            </a>
          )}
          <a
            href="#how"
            className={`button ${links.apk ? 'border border-night-line hover:bg-night-raised' : 'button-main'}`}
          >
            {hero.more}
            <DownIcon />
          </a>
        </div>
      </div>
      <div
        data-hero-stage
        aria-hidden
        className="relative mx-auto w-fit text-[clamp(0.875rem,0.6rem+0.7vw,1.25rem)]"
      >
        <div data-hero-paper>
          <Receipt text={text.receipt} />
        </div>
        <canvas className="pointer-events-none absolute -inset-[15%] size-[130%]" />
      </div>
    </section>
  );
}
