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

export const siteUrl = () => new URL(process.env.SITE_URL || 'http://localhost:3000');
