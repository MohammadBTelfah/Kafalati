import type { Metadata } from 'next';

import { content, type Lang } from '@/lib/content';
import { links } from '@/lib/site';

import { Header } from './header';
import { Hero } from './hero';
import { How } from './how';
import { Last } from './last';
import { Motion } from './motion';
import { Offline } from './offline';
import { Problem } from './problem';
import { Reminder } from './reminder';

export function landingMetadata(lang: Lang): Metadata {
  const { title, description } = content[lang];
  const url = lang === 'ar' ? '/' : '/en';
  return {
    title,
    description,
    alternates: { canonical: url, languages: { ar: '/', en: '/en', 'x-default': '/' } },
    openGraph: {
      title,
      description,
      url,
      type: 'website',
      locale: lang === 'ar' ? 'ar_JO' : 'en_US',
      images: [{ url: `/og-${lang}.png`, width: 1200, height: 630, alt: title }],
    },
    twitter: { card: 'summary_large_image' },
  };
}

export function Landing({ lang }: { lang: Lang }) {
  const text = content[lang];
  const urls = links();
  return (
    <>
      <a href="#main" className="button button-main absolute start-4 top-4 z-50 not-focus:sr-only">
        {text.skip}
      </a>
      <Header text={text} links={urls} />
      <main id="main" className="overflow-x-clip">
        <Hero text={text} links={urls} />
        <Problem text={text} />
        <div className="torn on-paper relative bg-table py-8 text-ink">
          <How text={text} />
          <Reminder text={text} />
        </div>
        <Offline text={text} />
        <Last text={text} links={urls} />
      </main>
      <Motion />
    </>
  );
}
