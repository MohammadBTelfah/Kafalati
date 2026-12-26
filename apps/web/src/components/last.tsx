import type { Content } from '@/lib/content';
import type { Links } from '@/lib/site';

import { DownloadIcon } from './icons';
import { PrintedRow } from './receipt';

export function Last({ text, links }: { text: Content; links: Links }) {
  const { last } = text;
  return (
    <section
      id="download"
      data-last
      aria-labelledby="download-title"
      className="wrap grid justify-items-center py-24 lg:py-36"
    >
      <div
        data-last-paper
        className="torn-bottom on-paper w-full max-w-[34rem] bg-paper px-6 pt-12 pb-16 text-ink sm:px-12"
      >
        <h2 id="download-title" className="title text-center">
          {last.title}
        </h2>
        <p className="mt-3 text-center text-lg text-soft">{last.body}</p>
        <div className="printed my-8" />
        <div className="grid gap-3">
          {last.rows.map((row) => (
            <PrintedRow key={row[0]} row={row} className="*:last:font-semibold" />
          ))}
        </div>
        <div className="printed my-8" />
        <div className="grid gap-3">
          {links.apk ? (
            <a href={links.apk} className="button button-main">
              <DownloadIcon />
              {text.download}
            </a>
          ) : (
            <p className="text-center font-semibold">{last.soon}</p>
          )}
          {links.github && (
            <a href={links.github} className="button border border-soft hover:bg-table">
              {text.github}
            </a>
          )}
        </div>
      </div>
    </section>
  );
}
