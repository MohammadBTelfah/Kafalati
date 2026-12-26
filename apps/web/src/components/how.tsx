import type { ReactNode } from 'react';

import type { Content } from '@/lib/content';

import { Caption } from './caption';
import { AlertIcon, CheckIcon, FridgeIcon } from './icons';
import { PrintedRow, Receipt } from './receipt';

function Phone({ index, children }: { index: number; children: ReactNode }) {
  return (
    <div aria-hidden className="picture mx-auto">
      <div data-screen={index} className="phone rounded-[2.6em] bg-ink p-[0.55em]">
        <div className="relative h-full overflow-clip rounded-[2.05em] bg-table text-ink">
          {children}
        </div>
      </div>
    </div>
  );
}

export function How({ text }: { text: Content }) {
  const { how, receipt, reminder } = text;
  const [scan, check, save] = how.steps;
  return (
    <section
      id="how"
      data-how
      data-step="1"
      aria-labelledby="how-title"
      className="moving:h-[420svh]"
    >
      <div className="wrap flex flex-col justify-center py-20 moving:sticky moving:top-0 moving:h-svh moving:py-6">
        <h2
          id="how-title"
          className="title mb-10 moving:mb-4 moving:max-lg:text-center lg:moving:mb-0"
        >
          {how.title}
        </h2>
        <ol className="steps moving:lg:-mt-24">
          <li>
            <Caption step={scan} index={1} className="text-soft" />
            <Phone index={1}>
              <div className="grid h-full place-items-center bg-night">
                <div className="relative">
                  <Receipt text={receipt} className="text-[0.72em]" />
                  <div data-scan className="absolute inset-x-[-1em] top-0 h-[0.2em] bg-plum" />
                </div>
                <p className="absolute inset-x-0 bottom-[2em] text-center text-night-text">
                  {how.reading}
                </p>
              </div>
            </Phone>
          </li>
          <li>
            <Caption step={check} index={2} className="text-soft" />
            <Phone index={2}>
              <div className="flex h-full flex-col gap-[1em] px-[1.1em] pt-[2.2em] pb-[1.4em]">
                <p className="text-[1.25em] font-semibold">{how.review}</p>
                {how.fields.map(([label, value], index) => (
                  <div
                    key={label}
                    data-field
                    className="border-b border-line bg-paper px-[1em] py-[0.6em] leading-normal"
                  >
                    <p className="text-[0.85em] text-soft">{label}</p>
                    <p className="font-semibold">{value}</p>
                    {index === 2 && (
                      <p className="mt-[0.3em] flex items-center gap-[0.4em] text-[0.85em] text-soon">
                        <AlertIcon className="size-[1.3em]" />
                        {how.check}
                      </p>
                    )}
                  </div>
                ))}
                <p
                  data-save
                  className="mt-auto rounded-[0.8em] bg-coral py-[0.7em] text-center font-semibold text-on-coral"
                >
                  {how.save}
                </p>
              </div>
            </Phone>
          </li>
          <li>
            <Caption step={save} index={3} className="text-soft" />
            <Phone index={3}>
              <div className="grid h-full content-center px-[0.9em]">
                <div className="torn-bottom grid gap-[0.8em] bg-paper px-[1.2em] pt-[1.6em] pb-[2.2em] leading-normal">
                  <FridgeIcon className="size-[2.2em]" />
                  <p className="text-[1.25em] font-semibold">{reminder.product}</p>
                  <p className="flex items-baseline gap-[0.4em] text-valid">
                    {how.left[0]}
                    <span className="text-[3.6em] leading-none font-semibold">{how.left[1]}</span>
                    {how.left[2]}
                  </p>
                  <div className="h-[0.3em] overflow-clip rounded-full bg-line">
                    <div data-bar className="h-full origin-left bg-valid rtl:origin-right" />
                  </div>
                  <div
                    data-stamp
                    className="my-[0.6em] flex w-fit -rotate-6 items-center gap-[0.4em] justify-self-end rounded-[0.3em] border-[0.16em] border-current px-[0.8em] py-[0.3em] text-[1.15em] font-semibold text-valid"
                  >
                    {how.valid}
                    <CheckIcon className="size-[1.3em]" />
                  </div>
                  <div className="printed" />
                  <PrintedRow row={how.end} />
                </div>
              </div>
            </Phone>
          </li>
        </ol>
      </div>
    </section>
  );
}
