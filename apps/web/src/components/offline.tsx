import type { Content } from '@/lib/content';

import { Caption } from './caption';
import { NoWifiIcon, WasherIcon, WifiIcon } from './icons';

function Paper({ text, name }: { text: Content['offline']; name: string }) {
  return (
    <div
      data-saved={name}
      className="torn-bottom grid w-full justify-items-center gap-1 bg-paper px-2 pt-4 pb-6 text-center text-ink"
    >
      <WasherIcon className="size-8" />
      <p className="font-semibold">{text.product}</p>
      <p className="text-sm text-soft">{text.price}</p>
    </div>
  );
}

function Stage({ text, state }: { text: Content['offline']; state?: 1 | 2 | 3 }) {
  const on = state === undefined || state === 3;
  const place =
    'flex h-64 flex-col rounded-3xl border-2 border-night-line bg-night-raised p-3 sm:p-4';
  return (
    <div className="mx-auto w-full max-w-[30rem]">
      <div className="mb-6 grid justify-items-center *:[grid-area:1/1]">
        {on && (
          <p data-online className="flex items-center gap-2 text-valid-night">
            <WifiIcon />
            {text.online}
          </p>
        )}
        {(state === undefined || !on) && (
          <p data-offline className="flex items-center gap-2 text-soon-night">
            <NoWifiIcon />
            {text.offline}
          </p>
        )}
      </div>
      <div className="grid grid-cols-[1fr_4rem_1fr] items-center sm:grid-cols-[1fr_7rem_1fr]">
        <div className={place}>
          <p className="mb-auto text-center text-night-soft">{text.phone}</p>
          {state !== 1 && <Paper text={text} name="phone" />}
        </div>
        <div className="flex">
          <span
            data-wire
            className={`h-0.5 flex-1 origin-left bg-night-soft rtl:origin-right ${on ? '' : 'scale-x-[0.35]'}`}
          />
          <span
            data-wire
            className={`h-0.5 flex-1 origin-right bg-night-soft rtl:origin-left ${on ? '' : 'scale-x-[0.35]'}`}
          />
        </div>
        <div className={place}>
          <p className="mb-auto text-center text-night-soft">{text.account}</p>
          {on && <Paper text={text} name="account" />}
        </div>
      </div>
    </div>
  );
}

export function Offline({ text: { offline } }: { text: Content }) {
  return (
    <section
      id="offline"
      data-offline-scene
      data-step="1"
      aria-labelledby="offline-title"
      className="moving:h-[340svh]"
    >
      <div className="wrap flex flex-col justify-center py-24 moving:sticky moving:top-0 moving:h-svh moving:py-6">
        <h2 id="offline-title" className="title mb-10 moving:max-lg:text-center">
          {offline.title}
        </h2>
        <ol className="steps">
          {offline.steps.map((step, index) => (
            <li key={step.title}>
              <Caption step={step} index={index + 1} className="text-night-soft" />
              {/* With motion, the first picture plays all three states. */}
              <div aria-hidden className="picture w-full moving:hidden">
                <Stage text={offline} state={(index + 1) as 1 | 2 | 3} />
              </div>
              {index === 0 && (
                <div aria-hidden data-stage className="picture hidden w-full moving:block">
                  <Stage text={offline} />
                </div>
              )}
            </li>
          ))}
        </ol>
      </div>
    </section>
  );
}
