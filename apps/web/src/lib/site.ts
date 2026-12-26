import 'server-only';

function httpsUrl(name: string) {
  const value = process.env[name];
  if (!value) return undefined;
  if (URL.canParse(value) && new URL(value).protocol === 'https:') return value;
  console.warn(`${name} is not an https address, so its button is hidden`);
  return undefined;
}

export const links = () => ({ apk: httpsUrl('APK_URL'), github: httpsUrl('GITHUB_URL') });

export type Links = ReturnType<typeof links>;

/** Vercel sets its own variable to the main address of the project. */
export function siteUrl() {
  const { SITE_URL, VERCEL_PROJECT_PRODUCTION_URL: vercel } = process.env;
  return new URL(SITE_URL || (vercel ? `https://${vercel}` : 'http://localhost:3000'));
}
