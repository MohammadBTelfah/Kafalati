import type { Content } from '@/lib/content';

import { Mark } from './icons';

const segments = ['bg-valid', 'bg-soon', 'bg-expired'];
const dots = ['bg-valid', 'bg-soon', 'bg-expired', 'bg-expired'];

export function Reminder({ text: { reminder } }: { text: Content }) {
  return (
    <section
      id="reminder"
      data-reminder
      aria-labelledby="reminder-title"
      className="wrap py-24 lg:py-36"
    >
      <h2 id="reminder-title" className="title max-w-[40rem]">
        {reminder.title}
      </h2>
      <p className="mt-4 max-w-[38rem] text-lg text-soft">{reminder.body}</p>
      <ol data-line className="mt-14 grid lg:grid-cols-[2.4fr_1.5fr_1.1fr_auto]">
        {reminder.points.map(([label, date], index) => (
          <li
            key={label}
            className="relative min-h-28 ps-9 last:min-h-0 lg:min-h-0 lg:ps-0 lg:pt-9"
          >
            {segments[index] && (
              <span
                data-segment
                className={`absolute start-[7px] top-3 -bottom-3 w-1 origin-top lg:start-2 lg:-end-2 lg:top-[7px] lg:bottom-auto lg:h-1 lg:w-auto lg:origin-left lg:rtl:origin-right ${segments[index]}`}
              />
            )}
            <span
              data-dot
              className={`absolute start-0 top-1.5 size-[18px] rounded-full border-4 border-table lg:top-0 ${dots[index]}`}
            />
            <p className="font-semibold lg:text-lg">{label}</p>
            <p className="text-soft">{date}</p>
            {index === 1 && (
              <div
                data-notice
                className="my-6 flex max-w-[26rem] gap-3 rounded-2xl border border-line bg-paper p-4 lg:absolute lg:start-0 lg:top-full lg:my-5 lg:w-[26rem]"
              >
                <span className="grid size-11 shrink-0 place-items-center rounded-xl bg-plum">
                  <Mark className="h-7" />
                </span>
                <div>
                  <p className="text-sm text-soft">{reminder.app}</p>
                  <p className="font-semibold">{reminder.product}</p>
                  <p>{reminder.notice}</p>
                </div>
              </div>
            )}
          </li>
        ))}
      </ol>
      <div className="hidden h-44 lg:block" />
    </section>
  );
}
