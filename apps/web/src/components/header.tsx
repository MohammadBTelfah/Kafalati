import type { Content } from '@/lib/content';
import type { Links } from '@/lib/site';

import { Mark } from './icons';

export function Header({ text, links }: { text: Content; links: Links }) {
  const { nav, other } = text;
  return (
    <header className="wrap absolute inset-x-0 top-0 z-10 flex min-h-20 items-center gap-6">
      <span className="me-auto flex items-center gap-2.5 text-xl font-semibold">
        <Mark className="h-9" />
        {text.brand}
      </span>
      <nav aria-label={text.sections} className="hidden gap-2 md:flex">
        {(
          [
            ['#how', nav.how],
            ['#reminder', nav.reminder],
            ['#offline', nav.offline],
          ] as const
        ).map(([href, label]) => (
          <a
            key={href}
            href={href}
            className="flex min-h-12 items-center px-3 text-night-soft transition-colors hover:text-night-text"
          >
            {label}
          </a>
        ))}
      </nav>
      {/* A full page load, because the root layout sets the language. */}
      <a
        href={other.href}
        lang={other.lang}
        hrefLang={other.lang}
        className="flex min-h-12 items-center px-2 underline-offset-4 hover:underline"
      >
        {other.label}
      </a>
      {links.apk && (
        <a href="#download" className="hidden min-h-12 items-center font-semibold md:flex">
          {text.download}
        </a>
      )}
    </header>
  );
}
