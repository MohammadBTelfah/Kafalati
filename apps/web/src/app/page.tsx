import { Landing, landingMetadata } from '@/components/landing';

export const metadata = landingMetadata('ar');

export default function Page() {
  return <Landing lang="ar" />;
}
