import type { ReactNode } from 'react';

function icon(children: ReactNode) {
  return function Icon({ className = 'size-5' }: { className?: string }) {
    return (
      <svg
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        strokeWidth="1.75"
        strokeLinecap="round"
        strokeLinejoin="round"
        aria-hidden
        className={`shrink-0 ${className}`}
      >
        {children}
      </svg>
    );
  };
}

export const DownloadIcon = icon(<path d="M12 4v11m-5-5 5 5 5-5M5 20h14" />);
export const DownIcon = icon(<path d="M12 5v14m-6-6 6 6 6-6" />);
export const CheckIcon = icon(
  <>
    <circle cx="12" cy="12" r="9" />
    <path d="m8 12 3 3 5-6" />
  </>,
);
export const AlertIcon = icon(
  <>
    <circle cx="12" cy="12" r="9" />
    <path d="M12 7.5v5m0 3.5v.01" />
  </>,
);
export const FridgeIcon = icon(
  <>
    <rect x="6" y="3" width="12" height="18" rx="2" />
    <path d="M6 10h12M9 6v1.5M9 13v3" />
  </>,
);
export const WasherIcon = icon(
  <>
    <rect x="4" y="3" width="16" height="18" rx="2" />
    <circle cx="12" cy="14" r="4" />
    <path d="M8 6.5h.01M11 6.5h.01" />
  </>,
);
export const WifiIcon = icon(
  <path d="M3 9.5a13 13 0 0 1 18 0M6 13a8.5 8.5 0 0 1 12 0m-9 3.5a4.3 4.3 0 0 1 6 0m-3 3v.01" />,
);
export const NoWifiIcon = icon(
  <path d="M3 9.5a13 13 0 0 1 5-3m4-.7a13 13 0 0 1 9 3.7M6 13a8.500 8.500 0 0 1 4-2.200M9 16.500a4.300 4.300 0 0 1 6 0m-3 3v.01M4 3l16 18" />,
);

export function Mark({ className = 'size-9' }: { className?: string }) {
  return (
    <svg viewBox="26 10 108 140" aria-hidden className={className}>
      <path
        fill="#fff"
        d="M38 14H122A8 8 0 0 1 130 22V134L120 146L110 134L100 146L90 134L80 146L70 134L60 146L50 134L40 146L30 134V22A8 8 0 0 1 38 14Z"
      />
      <path fill="#4a1f4f" d="M48 31H112V39H48ZM82 47H112V55H82Z" />
      <path
        fill="#ff8a5b"
        d="M44.34 93.66L55.66 82.34L72 98.69L106.34 64.34L117.66 75.66L72 121.31Z"
      />
    </svg>
  );
}
