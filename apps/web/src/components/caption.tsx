export function Caption({
  step,
  index,
  className,
}: {
  step: { title: string; body: string };
  index: number;
  className: string;
}) {
  return (
    <div data-index={index} className="caption">
      <h3 className="text-xl font-semibold lg:text-2xl">{step.title}</h3>
      <p className={`mt-1 ${className}`}>{step.body}</p>
    </div>
  );
}
