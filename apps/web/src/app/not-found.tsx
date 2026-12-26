import { headers } from 'next/headers';

import { content } from '@/lib/content';

export default async function NotFound() {
  const lang = (await headers()).get('x-lang') === 'en' ? 'en' : 'ar';
  const { missing } = content[lang];
  return (
    <main className="wrap grid min-h-svh place-content-center justify-items-center gap-6 text-center">
      <h1 className="title">{missing.title}</h1>
      {/* A full page load, because the root layout sets the language. */}
      <a href={lang === 'ar' ? '/' : '/en'} className="button button-main">
        {missing.back}
      </a>
    </main>
  );
}
