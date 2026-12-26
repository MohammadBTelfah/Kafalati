export type Lang = 'ar' | 'en';

type Row = readonly [label: string, value: string];
type Step = { title: string; body: string };

export type Content = {
  title: string;
  description: string;
  brand: string;
  skip: string;
  sections: string;
  other: { label: string; lang: Lang; href: string };
  nav: { how: string; reminder: string; offline: string };
  download: string;
  github: string;
  /** One entry per line, so the lines never depend on the width. */
  hero: { lines: readonly string[]; body: string; more: string };
  receipt: { store: string; title: string; rows: readonly Row[]; total: Row; warranty: Row };
  problem: { title: string; body: string; papers: readonly Row[] };
  how: {
    title: string;
    steps: readonly [Step, Step, Step];
    reading: string;
    review: string;
    fields: readonly Row[];
    check: string;
    save: string;
    left: readonly [before: string, number: string, after: string];
    valid: string;
    end: Row;
  };
  reminder: {
    title: string;
    body: string;
    points: readonly [Row, Row, Row, Row];
    app: string;
    product: string;
    notice: string;
  };
  offline: {
    title: string;
    steps: readonly [Step, Step, Step];
    phone: string;
    account: string;
    online: string;
    offline: string;
    product: string;
    price: string;
  };
  last: { title: string; body: string; rows: readonly Row[]; soon: string };
  missing: { title: string; back: string };
};

const ar: Content = {
  title: 'كفالتي: فواتيرك وكفالاتك في مكان واحد',
  description: 'صوّر الفاتورة، وكفالتي يحسب نهاية الكفالة ويذكّرك قبلها، حتى بلا إنترنت.',
  brand: 'كفالتي',
  skip: 'انتقل إلى المحتوى',
  sections: 'أقسام الصفحة',
  other: { label: 'English', lang: 'en', href: '/en' },
  nav: { how: 'كيف يعمل', reminder: 'التذكير', offline: 'بلا إنترنت' },
  download: 'نزّل التطبيق لأندرويد',
  github: 'الكود على GitHub',
  hero: {
    lines: ['فاتورتك محفوظة', 'وكفالتك محسوبة'],
    body: 'صوّر الفاتورة مرة واحدة. كفالتي يقرأ المتجر والتاريخ والسعر، ويذكّرك قبل أن تنتهي الكفالة.',
    more: 'شاهد كيف يعمل',
  },
  receipt: {
    store: 'متجر الأنوار',
    title: 'فاتورة شراء',
    rows: [
      ['التاريخ', '12 مارس 2026'],
      ['ثلاجة 450 لتر', '349.500'],
      ['توصيل', '5.000'],
    ],
    total: ['المجموع', '354.500 د.أ'],
    warranty: ['الكفالة', '24 شهرًا'],
  },
  problem: {
    title: 'الحبر يبهت، والورقة تضيع',
    body: 'وعندما يتعطل الجهاز، تبحث عن فاتورة لم تعد مقروءة.',
    papers: [
      ['غسالة', '289.000'],
      ['هاتف', '415.000'],
      ['مكيّف', '365.000'],
      ['خلاط', '24.500'],
      ['شاشة', '310.000'],
      ['مكنسة', '89.900'],
      ['سماعة', '35.000'],
      ['فرن', '275.000'],
    ],
  },
  how: {
    title: 'من ورقة إلى كفالة محفوظة',
    steps: [
      { title: 'صوّر الفاتورة', body: 'بالكاميرا، أو اختر صورة من هاتفك.' },
      {
        title: 'راجع ما قرأه التطبيق',
        body: 'البيانات معبأة أمامك، وعلى غير المؤكد منها علامة. لا يُحفظ شيء قبل موافقتك.',
      },
      { title: 'احفظها', body: 'يحسب التطبيق نهاية الكفالة، ويعرض لك الوقت المتبقي.' },
    ],
    reading: 'نقرأ الفاتورة',
    review: 'راجع البيانات',
    fields: [
      ['المتجر', 'متجر الأنوار'],
      ['تاريخ الشراء', '12 مارس 2026'],
      ['السعر', '349.500 د.أ'],
      ['مدة الكفالة', '24 شهرًا'],
    ],
    check: 'تأكد منه، قد لا يكون صحيحًا',
    save: 'احفظ',
    left: ['باقي', '24', 'شهرًا'],
    valid: 'سارية',
    end: ['نهاية الكفالة', '12 مارس 2028'],
  },
  reminder: {
    title: 'يصلك التذكير قبل فوات الأوان',
    body: 'مرة قبل النهاية بـ30 يومًا، ومرة قبلها بـ7 أيام. يصدر التذكير من هاتفك نفسه، فيصلك بلا إنترنت.',
    points: [
      ['الشراء', '12 مارس 2026'],
      ['باقي 30 يومًا', '11 فبراير 2028'],
      ['باقي 7 أيام', '5 مارس 2028'],
      ['نهاية الكفالة', '12 مارس 2028'],
    ],
    app: 'كفالتي',
    product: 'ثلاجة 450 لتر',
    notice: 'باقي 30 يومًا على نهاية الكفالة. إذا في عطل، راجع المتجر الآن',
  },
  offline: {
    title: 'لا يوجد إنترنت؟ احفظ كالمعتاد',
    steps: [
      { title: 'ينقطع الاتصال', body: 'في المتجر أو على الطريق، يبقى التطبيق مفتوحًا بكل منتجاتك.' },
      { title: 'تضيف المنتج', body: 'يُحفظ على هاتفك فورًا، ولا تنتظر شيئًا.' },
      { title: 'يعود الاتصال', body: 'ينتقل المنتج إلى حسابك وحده، ويظهر على أجهزتك الأخرى.' },
    ],
    phone: 'هاتفك',
    account: 'حسابك',
    online: 'متصل',
    offline: 'لا يوجد اتصال',
    product: 'غسالة',
    price: '289.000 د.أ',
  },
  last: {
    title: 'ابدأ بأقرب فاتورة إليك',
    body: 'التي في محفظتك، أو على الثلاجة.',
    rows: [
      ['الأجهزة', 'أندرويد'],
      ['اللغات', 'العربية والإنجليزية'],
      ['بلا إنترنت', 'الحفظ والبحث والتذكير'],
      ['الإعلانات', 'لا يوجد'],
    ],
    soon: 'نسخة أندرويد قيد التجهيز',
  },
  missing: { title: 'هذه الصفحة غير موجودة', back: 'ارجع إلى البداية' },
};

const en: Content = {
  title: 'Kafalati: your receipts and warranties in one place',
  description:
    'Photograph a receipt, and Kafalati works out when the warranty ends and reminds you before it does, even offline.',
  brand: 'Kafalati',
  skip: 'Skip to content',
  sections: 'Page sections',
  other: { label: 'العربية', lang: 'ar', href: '/' },
  nav: { how: 'How it works', reminder: 'Reminders', offline: 'Offline' },
  download: 'Download for Android',
  github: 'Code on GitHub',
  hero: {
    lines: ['Receipts kept', 'Warranties counted'],
    body: 'Photograph a receipt once. Kafalati reads the store, date and price, and reminds you before the warranty ends.',
    more: 'See how it works',
  },
  receipt: {
    store: 'Al Anwar Store',
    title: 'Sales receipt',
    rows: [
      ['Date', '12 March 2026'],
      ['Fridge, 450 L', '349.500'],
      ['Delivery', '5.000'],
    ],
    total: ['Total', '354.500 JOD'],
    warranty: ['Warranty', '24 months'],
  },
  problem: {
    title: 'Ink fades, and paper gets lost',
    body: 'Then something breaks, and you are looking for a receipt nobody can read.',
    papers: [
      ['Washer', '289.000'],
      ['Phone', '415.000'],
      ['AC unit', '365.000'],
      ['Blender', '24.500'],
      ['Monitor', '310.000'],
      ['Vacuum', '89.900'],
      ['Headphones', '35.000'],
      ['Oven', '275.000'],
    ],
  },
  how: {
    title: 'From paper to a saved warranty',
    steps: [
      {
        title: 'Photograph the receipt',
        body: 'Use the camera, or choose an image on your phone.',
      },
      {
        title: 'Check what was read',
        body: 'The details are filled in, and anything uncertain is marked. Nothing is saved until you agree.',
      },
      {
        title: 'Save it',
        body: 'The app works out when the warranty ends and shows the time left.',
      },
    ],
    reading: 'Reading the receipt',
    review: 'Check the details',
    fields: [
      ['Store', 'Al Anwar Store'],
      ['Purchase date', '12 March 2026'],
      ['Price', '349.500 JOD'],
      ['Warranty', '24 months'],
    ],
    check: 'Check this, it may be wrong',
    save: 'Save',
    left: ['', '24', 'months left'],
    valid: 'Valid',
    end: ['Warranty ends', '12 March 2028'],
  },
  reminder: {
    title: 'The reminder comes while there is still time',
    body: 'Once 30 days before the end, and again 7 days before. It comes from your own phone, so it works offline.',
    points: [
      ['Purchase', '12 March 2026'],
      ['30 days left', '11 February 2028'],
      ['7 days left', '5 March 2028'],
      ['Warranty ends', '12 March 2028'],
    ],
    app: 'Kafalati',
    product: 'Fridge, 450 L',
    notice: '30 days of warranty left. If anything is wrong, contact the store now',
  },
  offline: {
    title: 'No internet? Save as usual',
    steps: [
      {
        title: 'The connection drops',
        body: 'In a shop or on the road, the app stays open with all your products.',
      },
      {
        title: 'You add a product',
        body: 'It is saved on your phone at once, with nothing to wait for.',
      },
      {
        title: 'The connection returns',
        body: 'The product moves to your account by itself and appears on your other devices.',
      },
    ],
    phone: 'Your phone',
    account: 'Your account',
    online: 'Connected',
    offline: 'No connection',
    product: 'Washer',
    price: '289.000 JOD',
  },
  last: {
    title: 'Start with the nearest receipt',
    body: 'The one in your wallet, or on the fridge.',
    rows: [
      ['Devices', 'Android'],
      ['Languages', 'Arabic and English'],
      ['Offline', 'Saving, search, reminders'],
      ['Ads', 'None'],
    ],
    soon: 'The Android version is being prepared',
  },
  missing: { title: 'This page does not exist', back: 'Back to the start' },
};

export const content: Record<Lang, Content> = { ar, en };
