import type { Content } from '@/lib/content';

/** A label and its value, as a printer would set them. */
export function PrintedRow({
  row,
  className = '',
}: {
  row: readonly [string, string];
  className?: string;
}) {
  return (
    <div className={`flex justify-between gap-3 ${className}`}>
      <span>{row[0]}</span>
      <bdi>{row[1]}</bdi>
    </div>
  );
}

/** The receipt that the page follows from paper to phone. Its size follows the font size. */
export function Receipt({
  text,
  className = '',
}: {
  text: Content['receipt'];
  className?: string;
}) {
  return (
    <div
      className={`torn-bottom flex aspect-[2/3] w-[20em] flex-col gap-[0.75em] bg-paper px-[1.5em] pt-[1.75em] pb-[2em] leading-normal text-ink ${className}`}
    >
      <div className="text-center">
        <p className="text-[1.375em] font-semibold">{text.store}</p>
        <p className="text-soft">{text.title}</p>
      </div>
      <div className="printed shrink-0" />
      {text.rows.map((row) => (
        <PrintedRow key={row[0]} row={row} />
      ))}
      <div className="printed shrink-0" />
      <PrintedRow row={text.total} className="text-[1.25em] font-semibold" />
      <PrintedRow row={text.warranty} />
      <div className="barcode mt-auto h-[3em]" />
    </div>
  );
}
