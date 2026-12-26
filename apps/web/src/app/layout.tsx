import type { Metadata, Viewport } from 'next';
import { IBM_Plex_Sans_Arabic } from 'next/font/google';
import { headers } from 'next/headers';
import type { ReactNode } from 'react';

import { siteUrl } from '@/lib/site';

import './globals.css';

const plex = IBM_Plex_Sans_Arabic({
  subsets: ['arabic', 'latin'],
  weight: ['400', '600'],
  variable: '--font-plex',
  display: 'swap',
});

export const metadata: Metadata = { metadataBase: siteUrl() };

export const viewport: Viewport = { themeColor: '#151617', colorScheme: 'dark' };

/** Before the first paint, so nothing jumps when the animations start. */
const motionScript = `if(matchMedia('(prefers-reduced-motion: no-preference)').matches)document.documentElement.dataset.motion='on'`;

export default async function RootLayout({ children }: { children: ReactNode }) {
  const requestHeaders = await headers();
  const lang = requestHeaders.get('x-lang') === 'en' ? 'en' : 'ar';
  return (
    <html
      lang={lang}
      dir={lang === 'ar' ? 'rtl' : 'ltr'}
      className={plex.variable}
      suppressHydrationWarning
    >
      <head>
        <script
          nonce={requestHeaders.get('x-nonce') ?? undefined}
          // The browser hides the nonce from scripts, so React would report a difference.
          suppressHydrationWarning
          dangerouslySetInnerHTML={{ __html: motionScript }}
        />
      </head>
      <body className="font-sans antialiased">{children}</body>
    </html>
  );
}
