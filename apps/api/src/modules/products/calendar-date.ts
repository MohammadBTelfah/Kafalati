/** Calendar dates are "YYYY-MM-DD" strings, so no time zone can ever move them by a day. */
export type CalendarDate = string;

const format = (date: Date): CalendarDate => date.toISOString().slice(0, 10);

function parts(date: CalendarDate): [year: number, month: number, day: number] {
  const [year, month, day] = date.split('-').map(Number);
  if (year === undefined || month === undefined || day === undefined) {
    throw new Error(`Invalid calendar date: ${date}`);
  }
  return [year, month, day];
}

/** Adds months and clamps to the last valid day: 31 January + 1 month is 28 or 29 February. */
export function addMonths(date: CalendarDate, months: number): CalendarDate {
  const [year, month, day] = parts(date);
  // Day 0 of the following month is the last day of the target month.
  const lastDay = new Date(Date.UTC(year, month + months, 0)).getUTCDate();
  return format(new Date(Date.UTC(year, month - 1 + months, Math.min(day, lastDay))));
}

export function addDays(date: CalendarDate, days: number): CalendarDate {
  const [year, month, day] = parts(date);
  return format(new Date(Date.UTC(year, month - 1, day + days)));
}

export const todayUtc = (): CalendarDate => format(new Date());
