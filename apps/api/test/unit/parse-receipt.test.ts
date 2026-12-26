import { parseReceipt } from '../../src/modules/receipts/parse-receipt.js';

const today = '2026-12-26';
const parse = (...lines: string[]) => parseReceipt(lines, today);
const value = (field: { value: unknown } | null) => field && field.value;

describe('parseReceipt', () => {
  it('reads an Arabic receipt with Arabic-Indic digits', () => {
    const result = parse(
      'معرض النور للأجهزة',
      'فاتورة ضريبية رقم ١٠٢٣٤',
      'التاريخ: ١٤/١١/٢٠٢٦',
      'ثلاجة سامسونج ٤٥٠ لتر ١ ٤٨٥٫٥٠٠',
      'الرقم التسلسلي: RS68A8820S9',
      'المجموع الفرعي ٤١٨٫٥٣٤',
      'ضريبة المبيعات ٦٦٫٩٦٦',
      'المجموع: ٤٨٥٫٥٠٠ د.أ',
      'كفالة الوكيل سنتان',
    );
    expect(Object.fromEntries(Object.entries(result).map(([k, v]) => [k, value(v)]))).toEqual({
      name: 'ثلاجة سامسونج 450 لتر',
      category: 'kitchen',
      store: 'معرض النور للأجهزة',
      price: 485500,
      currency: 'JOD',
      purchaseDate: '2026-11-14',
      warrantyMonths: 24,
      serialNumber: 'RS68A8820S9',
    });
  });

  it('reads an English receipt', () => {
    const result = parse(
      'SMART BUY',
      'Date: 2026-03-05 14:22',
      '1 x iPhone 17 128GB 1,049.00',
      'IMEI 356789104422331',
      'Subtotal 1,049.00',
      'VAT 0.00',
      'TOTAL USD 1,049.00',
      '12 months warranty',
    );
    expect(Object.fromEntries(Object.entries(result).map(([k, v]) => [k, value(v)]))).toEqual({
      name: 'iPhone 17 128GB',
      category: 'phones',
      store: 'SMART BUY',
      price: 104900,
      currency: 'USD',
      purchaseDate: '2026-03-05',
      warrantyMonths: 12,
      serialNumber: '356789104422331',
    });
  });

  it('leaves everything empty when nothing is clear', () => {
    const fields = Object.values(parse('شكرًا لزيارتكم 0791234567', '---', '12345'));
    // The first line could be a store name, but only as a guess.
    expect(fields.filter((f) => f && f.confidence > 0.5)).toEqual([]);
    expect(Object.values(parse())).toEqual(Array(8).fill(null));
  });

  it.each([
    ['31/12/2025', '2025-12-31'],
    ['12/31/2025', '2025-12-31'],
    ['5-3-26', '2026-03-05'],
    ['2026/2/9', '2026-02-09'],
  ])('reads the date %s', (text, expected) => {
    expect(value(parse(`التاريخ ${text}`).purchaseDate)).toBe(expected);
  });

  it.each(['31/02/2026', '01/06/2027', '14/11/1990', 'تاريخ الانتهاء 01/01/2026', '079/123/4567'])(
    'does not take %s as the purchase date',
    (text) => {
      expect(parse(text).purchaseDate).toBeNull();
    },
  );

  it('prefers the labeled date and is unsure when dates compete', () => {
    expect(parse('طباعة 20/11/2026', 'تاريخ الفاتورة 14/11/2026').purchaseDate).toMatchObject({
      value: '2026-11-14',
    });
    expect(parse('20/11/2026', '14/11/2026').purchaseDate?.confidence).toBeLessThanOrEqual(0.5);
  });

  it('takes the final total, also from the next line', () => {
    expect(value(parse('الإجمالي 100.000', 'الصافي 90.000 دينار').price)).toBe(90000);
    expect(value(parse('المجموع', '1,250.5 JD').price)).toBe(1250500);
    expect(parse('عدد المجموع 3', 'ضريبة 16%').price).toBeNull();
    expect(value(parse('TOTAL $12.50').price)).toBe(1250);
  });

  it('tells the dirham from the Jordanian dinar', () => {
    expect(value(parse('المجموع 50.00 د.إ').currency)).toBe('AED');
    expect(value(parse('المجموع 50.000 د.أ').currency)).toBe('JOD');
    expect(value(parse('المجموع 50.00 ر.س').currency)).toBe('SAR');
  });

  it.each([
    ['كفالة 3 سنوات', 36],
    ['ضمان سنة واحدة', 12],
    ['كفالة ٦ أشهر', 6],
    ['Warranty: 2 Years', 24],
    ['ضمان شامل', null],
    ['خصم سنة', null],
  ])('reads the warranty from %s', (text, months) => {
    expect(value(parse(text).warrantyMonths)).toBe(months);
  });

  it('takes the shorter of two warranties, as a guess', () => {
    expect(parse('كفالة الموتور 10 سنوات', 'كفالة سنتان').warrantyMonths).toEqual({
      value: 24,
      confidence: 0.5,
    });
  });
});
