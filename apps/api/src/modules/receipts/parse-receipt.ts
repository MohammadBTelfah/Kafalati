import { addDays, type CalendarDate } from '../products/calendar-date.js';
import type { CATEGORIES } from '../products/products.schema.js';

type Category = (typeof CATEGORIES)[number];

/** Something read from the receipt. Confidence is from 0 to 1. */
export interface Found<T> {
  value: T;
  confidence: number;
}

export interface ReceiptFields {
  name: Found<string> | null;
  category: Found<Category> | null;
  store: Found<string> | null;
  /** In minor units of the currency, or of JOD when the receipt does not name one. */
  price: Found<number> | null;
  currency: Found<string> | null;
  purchaseDate: Found<CalendarDate> | null;
  warrantyMonths: Found<number> | null;
  serialNumber: Found<string> | null;
}

// How sure each kind of match is.
const LABELED = 0.9;
const LIKELY = 0.7;
const GUESS = 0.5;

const found = <T>(value: T, confidence: number): Found<T> => ({ value, confidence });

const westernDigits = (text: string) =>
  text.replace(/[٠-٩۰-۹]/g, (digit) => String(digit.charCodeAt(0) & 0xf));

/** Makes different spellings of the same Arabic word equal. Keeps the length unchanged. */
const normalize = (text: string) =>
  text
    .toLowerCase()
    .replace(/[أإآٱ]/g, 'ا')
    .replace(/ة/g, 'ه')
    .replace(/ى/g, 'ي');

/** `text` is what is shown, `key` is what the rules below look at. */
interface Line {
  text: string;
  key: string;
}

function clean(raw: string): Line {
  const text = westernDigits(raw)
    // Marks above letters and invisible direction marks.
    .replace(/[\u064b-\u065f\u0670\u0640\u200e\u200f\u202a-\u202e\u2066-\u2069]/g, '')
    .replace(/٫/g, '.')
    .replace(/٬/g, ',')
    .replace(/\s+/g, ' ')
    .trim();
  return { text, key: normalize(text) };
}

const DATE =
  /(?<!\d)(?:(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})|(\d{1,2})[-/.](\d{1,2})[-/.](\d{4}|\d{2}))(?![\d])/g;
const DATE_LABEL = /تاريخ|date/;
const OTHER_DATE = /انتهاء|صلاحيه|استحقاق|ميلاد|expir|valid|due/;

function toDate(year: number, month: number, day: number): CalendarDate | null {
  const date = new Date(Date.UTC(year, month - 1, day));
  return date.getUTCMonth() === month - 1 && date.getUTCDate() === day
    ? date.toISOString().slice(0, 10)
    : null;
}

function findDate(lines: Line[], today: CalendarDate): Found<CalendarDate> | null {
  const dates: Found<CalendarDate>[] = [];
  for (const { key } of lines) {
    if (OTHER_DATE.test(key)) continue;
    for (const match of key.matchAll(DATE)) {
      let [year, month, day] = [match[1], match[2], match[3]].map(Number) as [
        number,
        number,
        number,
      ];
      let certainty = 1;
      if (!match[1]) {
        // Day first, as in the region, unless only the other order is possible.
        [day, month, year] = [Number(match[4]), Number(match[5]), Number(match[6])];
        if (year < 100) {
          year += 2000;
          certainty = 0.8;
        }
        if (month > 12 && day <= 12) [day, month] = [month, day];
        else if (day <= 12 && day !== month) certainty *= 0.9;
      }
      const date = toDate(year, month, day);
      // One day of room, because the receipt may come from a time zone ahead of UTC.
      if (!date || date < '2000-01-01' || date > addDays(today, 1)) continue;
      dates.push(found(date, (DATE_LABEL.test(key) ? LABELED : LIKELY) * certainty));
    }
  }
  const best = dates.toSorted((a, b) => b.confidence - a.confidence)[0];
  if (!best) return null;
  const competing = dates.some(
    (d) => d.value !== best.value && d.confidence >= best.confidence * 0.9,
  );
  return competing ? found(best.value, Math.min(best.confidence, GUESS)) : best;
}

const CURRENCIES: [code: string, pattern: string][] = [
  ['JOD', 'jod?|jd|د\\.? ?ا|دينار اردني'],
  ['AED', 'aed|درهم اماراتي'],
  ['SAR', 'sar|sr|ر\\.? ?س|ريال سعودي'],
  ['EGP', 'egp|ج\\.? ?م|جنيه مصري'],
  ['KWD', 'kwd|د\\.? ?ك|دينار كويتي'],
  ['QAR', 'qar|ر\\.? ?ق|ريال قطري'],
  ['BHD', 'bhd|دينار بحريني'],
  ['OMR', 'omr|ريال عماني'],
  ['IQD', 'iqd|دينار عراقي'],
  ['ILS', 'ils|nis|₪|شيكل|شيقل'],
  ['USD', 'usd|\\$|دولار'],
  ['EUR', 'eur|€|يورو'],
];
/** Whole words only, so a symbol never matches inside a longer word. */
const CURRENCY_PATTERNS = CURRENCIES.map(
  ([code, pattern]) => [code, new RegExp(`(?<!\\p{L})(?:${pattern})(?!\\p{L})`, 'u')] as const,
);
const THREE_DECIMALS = new Set(['JOD', 'KWD', 'BHD', 'OMR', 'IQD', 'TND', 'LYD']);

const currencyIn = ({ text, key }: Line) =>
  // Only the letter under the hamza separates the dirham from the Jordanian dinar.
  /(?<!\p{L})د\.? ?إ(?!\p{L})/u.test(text)
    ? 'AED'
    : CURRENCY_PATTERNS.find(([, pattern]) => pattern.test(key))?.[0];

function findCurrency(lines: Line[]): Found<string> | null {
  // The line with the total says it best.
  const total = lines.filter(({ key }) => TOTAL.test(key));
  for (const [group, confidence] of [
    [total, LABELED],
    [lines, LIKELY],
  ] as const) {
    const codes = new Set(group.flatMap((line) => currencyIn(line) ?? []));
    const [code] = codes;
    if (code && codes.size === 1) return found(code, confidence);
  }
  return null;
}

const TOTAL = /اجمالي|مجموع|صافي|المطلوب|\btotal\b|amount due|\bnet\b/;
const FINAL_TOTAL = /النهائي|صافي|المطلوب|grand|amount due|\bnet\b/;
const NOT_TOTAL =
  /فرعي|قبل|ضريب|خصم|عدد|كميه|sub ?-?total|before|\btax\b|\bvat\b|discount|qty|items/;
const AMOUNT = /(?<![\d.,/-])(\d{1,3}(?:,\d{3})+|\d{1,9})(?:\.(\d{1,3}))?(?![\d/-]|[.,]\d)/g;

function amountsIn(key: string, decimals: number): number[] {
  return [...key.matchAll(AMOUNT)].flatMap(([, whole = '', fraction = '']) =>
    fraction.length > decimals && Number(fraction.slice(decimals)) !== 0
      ? []
      : [Number(whole.replaceAll(',', '') + fraction.slice(0, decimals).padEnd(decimals, '0'))],
  );
}

function findPrice(lines: Line[], currency: Found<string> | null): Found<number> | null {
  const decimals = THREE_DECIMALS.has(currency?.value ?? 'JOD') ? 3 : 2;
  const totals = lines.flatMap(({ key }, index) => {
    if (!TOTAL.test(key) || NOT_TOTAL.test(key)) return [];
    let amount = amountsIn(key, decimals).at(-1);
    let confidence = FINAL_TOTAL.test(key) ? 0.95 : LABELED;
    const next = lines[index + 1];
    if (amount === undefined && next && !/\p{L}{3}/u.test(next.key)) {
      amount = amountsIn(next.key, decimals).at(-1);
      confidence = LIKELY;
    }
    return amount ? [found(amount, confidence)] : [];
  });
  const best = totals.toSorted((a, b) => b.confidence - a.confidence)[0];
  if (!best) return null;
  const competing = totals.some((t) => t.value !== best.value && t.confidence === best.confidence);
  const confidence = competing ? GUESS : best.confidence;
  return found(best.value, currency ? confidence : Math.min(confidence, LIKELY));
}

const WARRANTY = /كفال|ضمان|warrant|guarant/;
const WARRANTY_LENGTHS: [RegExp, (n: number) => number][] = [
  [/(\d{1,3}) ?-? ?(?:سنه|سنوات|سنين|عام|اعوام|years?|yrs?)(?!\p{L})/u, (n) => n * 12],
  [/(\d{1,3}) ?-? ?(?:شهر|اشهر|شهور|months?|mos?)(?!\p{L})/u, (n) => n],
  [/(?:سنتان|سنتين|عامان|عامين|two years)(?!\p{L})/u, () => 24],
  [/(?:شهران|شهرين|two months)(?!\p{L})/u, () => 2],
  [/(?:ثلاث|three) (?:سنوات|اعوام|years)/u, () => 36],
  [/(?:خمس|five) (?:سنوات|اعوام|years)/u, () => 60],
  [/(?:سته|ست|six) (?:اشهر|شهور|months)/u, () => 6],
  [/(?<!\p{L})(?:سنه|عام|one year)(?!\p{L})/u, () => 12],
];

function findWarranty(lines: Line[]): Found<number> | null {
  const lengths = new Set<number>();
  for (const { key } of lines) {
    if (!WARRANTY.test(key)) continue;
    for (const [pattern, toMonths] of WARRANTY_LENGTHS) {
      const match = pattern.exec(key);
      if (!match) continue;
      const months = toMonths(Number(match[1]));
      if (months >= 1 && months <= 600) lengths.add(months);
      break;
    }
  }
  const [months] = lengths;
  if (months === undefined) return null;
  // Several lengths, such as one for the motor and one for the rest: the shortest is safest.
  return lengths.size === 1 ? found(months, LABELED) : found(Math.min(...lengths), GUESS);
}

const SERIAL =
  /(?:\bs ?\/ ?n\b|\bserial(?: ?(?:number|no))?\b|\bimei\b|الرقم التسلسلي|رقم تسلسلي|رقم الجهاز|السيريال)[ .:#-]*([a-z0-9][a-z0-9/-]{4,39})/;

function findSerial(lines: Line[]): Found<string> | null {
  for (const { text, key } of lines) {
    const match = SERIAL.exec(key);
    const serial = match?.[1];
    if (!match || !serial || !/\d/.test(serial)) continue;
    const start = match.index + match[0].length - serial.length;
    return found(text.slice(start, start + serial.length), LABELED);
  }
  return null;
}

const PRODUCTS: [Category, RegExp][] = [
  ['phones', /هاتف|موبايل|جوال|ايفون|iphone|galaxy|smartphone|\bphone\b/],
  ['computers', /لابتوب|حاسوب|كمبيوتر|طابعه|تابلت|ايباد|laptop|notebook|macbook|ipad|printer/],
  ['tv_audio', /تلفزيون|شاشه|تلفاز|سماع|\btv\b|television|speaker|headphone|soundbar/],
  [
    'home_appliances',
    /غساله|مكيف|مكنسه|نشافه|سخان|مدفاه|مروحه|washing|washer|dryer|air condition|vacuum/,
  ],
  [
    'kitchen',
    /ثلاجه|براد|فريزر|فرن|غاز|ميكروويف|خلاط|جلايه|قلايه|غلايه|fridge|refrigerator|freezer|oven|microwave|blender|dishwasher/,
  ],
  ['tools', /مثقاب|دريل|منشار|صاروخ|drill|\bsaw\b|grinder/],
];
/** Lines that are never a product. */
const NOT_PRODUCT =
  /كفال|ضمان|تاريخ|هاتف ?:|تلفون|فاكس|معرض|شركه|موسسه|محلات|متجر|warrant|guarant|\btel\b|phone ?:|store|\bdate\b/;

function findProduct(lines: Line[]): Pick<ReceiptFields, 'name' | 'category'> {
  const products = lines.flatMap(({ text, key }) => {
    if (NOT_PRODUCT.test(key) || TOTAL.test(key) || SERIAL.test(key)) return [];
    const category = PRODUCTS.find(([, pattern]) => pattern.test(key))?.[0];
    if (!category) return [];
    // The quantity and the price stand at the ends of the line.
    const name = text
      .replace(/^\d{1,2} ?[x×*] ?/i, '')
      .replace(/(?: +(?:\d{1,2} ?[x×*]|\d[\d,]*\.\d{2,3}|\d{1,2}(?= +\d[\d,]*\.\d{2,3})))+$/i, '')
      .slice(0, 120)
      .trim();
    return [{ name, category }];
  });
  const [first] = products;
  if (!first) return { name: null, category: null };
  const confidence = products.length === 1 ? LIKELY : GUESS;
  return { name: found(first.name, confidence), category: found(first.category, confidence) };
}

const STORE = /معرض|شركه|موسسه|محلات|متجر|مركز|سوق|store|company|\bco\b|electronics|market|center/;
const NOT_STORE =
  /فاتوره|ايصال|ضريب|تاريخ|رقم|هاتف|تلفون|اهلا|مرحبا|بسم الله|عميل|زبون|invoice|receipt|\btax\b|\bvat\b|\bdate\b|\btel\b|phone|welcome|customer|cash/;

function findStore(lines: Line[]): Found<string> | null {
  const top = lines
    .slice(0, 6)
    .filter(({ key }) => /\p{L}{3}/u.test(key) && !NOT_STORE.test(key) && !TOTAL.test(key));
  const named = top.find(({ key }) => STORE.test(key));
  if (named) return found(named.text.slice(0, 120), LIKELY);
  const first = lines.find(({ key }) => /\p{L}{3}/u.test(key));
  // The name is usually printed first, unless that line is clearly something else.
  return first && top[0] === first && !PRODUCTS.some(([, p]) => p.test(first.key))
    ? found(first.text.slice(0, 120), GUESS)
    : null;
}

/** Finds the product's details in the text of a receipt. What is not clear stays null. */
export function parseReceipt(text: string[], today: CalendarDate): ReceiptFields {
  const lines = text.map(clean).filter((line) => line.text !== '');
  const currency = findCurrency(lines);
  return {
    ...findProduct(lines),
    store: findStore(lines),
    price: findPrice(lines, currency),
    currency,
    purchaseDate: findDate(lines, today),
    warrantyMonths: findWarranty(lines),
    serialNumber: findSerial(lines),
  };
}
