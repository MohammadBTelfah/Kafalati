import type { Content } from '@/lib/content';

import { PrintedRow } from './receipt';

export function Problem({ text: { problem } }: { text: Content }) {
  return (
    <section data-problem className="moving:h-[240svh]">
      <div className="py-24 moving:sticky moving:top-0 moving:grid moving:h-svh moving:place-items-center moving:overflow-clip moving:py-0">
        <div data-problem-text className="wrap max-w-[44rem] text-center">
          <h2 className="title">{problem.title}</h2>
          <p className="mt-4 text-lg text-night-soft">{problem.body}</p>
        </div>
        <div aria-hidden className="wrap mt-12 flex flex-wrap justify-center gap-5 moving:contents">
          {problem.papers.map((row) => (
            <div
              key={row[0]}
              data-paper
              className="torn-bottom h-52 bg-paper px-4 pt-5 text-sm text-ink"
            >
              <div data-ink className="grid gap-3">
                <div className="mx-auto h-2 w-16 bg-current" />
                <div className="printed" />
                <PrintedRow row={row} className="font-semibold" />
                <div className="h-1.5 w-3/4 bg-line" />
                <div className="h-1.5 w-1/2 bg-line" />
                <div className="printed" />
                <div className="barcode h-8" />
              </div>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
