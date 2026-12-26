import { jest } from '@jest/globals';
import { createCloudinary } from '../../src/modules/receipts/cloudinary.js';
import { cloudinaryOcr } from '../../src/modules/receipts/ocr.js';
import { cloudinaryStorage } from '../../src/modules/receipts/receipt-storage.js';
import { toLines, type Word } from '../../src/modules/receipts/text-lines.js';

const word = (text: string, left: number, top: number, width = 60): Word => ({
  text,
  left,
  right: left + width,
  top,
  bottom: top + 20,
});

describe('toLines', () => {
  it('joins a label with the amount on the other side of the receipt', () => {
    expect(
      toLines(
        [word('المجموع:', 400, 100), word('الشراء', 330, 50), word('تاريخ', 400, 52)].concat(
          // The amount in three touching pieces.
          [word('485', 20, 103, 30), word('.', 50, 104, 5), word('500', 55, 102, 30)],
        ),
      ),
    ).toEqual(['تاريخ الشراء', 'المجموع: 485.500']);
  });

  it('keeps Latin text in order inside an Arabic line', () => {
    expect(
      toLines([
        word('ثلاجة', 300, 0),
        word('Side', 100, 0),
        word('by', 170, 0),
        word('Side', 235, 0),
      ]),
    ).toEqual(['ثلاجة Side by Side']);
  });
});

describe('Cloudinary', () => {
  const cloudinary = createCloudinary({
    cloudName: 'demo',
    apiKey: '1234',
    apiSecret: 'top-secret-value',
  });
  const answer = (body: unknown, status = 200) =>
    jest
      .spyOn(globalThis, 'fetch')
      .mockImplementation(() => Promise.resolve(Response.json(body, { status })));
  afterEach(() => jest.restoreAllMocks());

  it('reads the text of the OCR add-on', async () => {
    const box = (x: number, y: number) => ({
      vertices: [
        { x, y },
        { x: x + 60, y },
        { x: x + 60, y: y + 20 },
        { x, y: y + 20 },
      ],
    });
    const fetched = answer({
      info: {
        ocr: {
          adv_ocr: {
            status: 'complete',
            data: [
              {
                textAnnotations: [
                  { locale: 'ar', description: 'المجموع\n12.500', boundingPoly: box(0, 0) },
                  { description: 'المجموع', boundingPoly: box(200, 10) },
                  { description: '12.500', boundingPoly: box(10, 12) },
                ],
              },
            ],
          },
        },
      },
    });
    expect(await cloudinaryOcr(cloudinary).read('receipts/a/b')).toEqual(['المجموع 12.500']);
    const sent = fetched.mock.calls[0]?.[1]?.body as URLSearchParams;
    expect(sent.get('ocr')).toBe('adv_ocr:ar');
    expect(sent.toString()).not.toContain('top-secret-value');
  });

  it('says when the add-on is off, the image is gone or the service is down', async () => {
    const ocr = cloudinaryOcr(cloudinary);
    answer({ public_id: 'receipts/a/b' });
    await expect(ocr.read('x')).rejects.toMatchObject({ code: 'OCR_UNAVAILABLE' });
    answer({ error: { message: 'Resource not found' } }, 404);
    await expect(ocr.read('x')).rejects.toMatchObject({ code: 'NOT_FOUND' });
    answer({ error: { message: 'bad signature for top-secret-value' } }, 401);
    await expect(ocr.read('x')).rejects.toMatchObject({
      code: 'STORAGE_UNAVAILABLE',
      message: expect.not.stringContaining('secret') as string,
    });
    jest.spyOn(globalThis, 'fetch').mockRejectedValue(new TypeError('fetch failed'));
    await expect(ocr.read('x')).rejects.toMatchObject({ code: 'STORAGE_UNAVAILABLE' });
  });

  it('signs a private upload that ends after ten minutes', () => {
    const upload = cloudinaryStorage(cloudinary).signUpload('receipts/a/b');
    expect(upload.fields).toMatchObject({
      public_id: 'receipts/a/b',
      type: 'authenticated',
      overwrite: 'false',
      allowed_formats: 'jpg,png,webp',
      api_key: '1234',
      signature: expect.stringMatching(/^[0-9a-f]{64}$/) as string,
    });
    expect(JSON.stringify(upload)).not.toContain('top-secret-value');
    // Cloudinary counts one hour from the timestamp.
    const end = Number(upload.fields.timestamp) * 1000 + 60 * 60_000;
    expect(Math.abs(end - upload.expiresAt.getTime())).toBeLessThan(1000);
    expect(end - Date.now()).toBeLessThanOrEqual(10 * 60_000);
  });

  it('signs a private link that ends after five minutes', () => {
    const { url, expiresAt } = cloudinaryStorage(cloudinary).signRead('receipts/a/b');
    const query = new URL(url).searchParams;
    expect(query.get('type')).toBe('authenticated');
    expect(query.get('signature')).toMatch(/^[0-9a-f]{64}$/);
    expect(Number(query.get('expires_at'))).toBe(Math.floor(expiresAt.getTime() / 1000));
    expect(expiresAt.getTime() - Date.now()).toBeLessThanOrEqual(5 * 60_000);
    expect(url).not.toContain('top-secret-value');
  });

  it('deletes page after page', async () => {
    const pages = [true, false];
    const fetched = jest
      .spyOn(globalThis, 'fetch')
      .mockImplementation(() => Promise.resolve(Response.json({ partial: pages.shift() })));
    await cloudinaryStorage(cloudinary).removeAllOf('user-1');
    expect(fetched).toHaveBeenCalledTimes(2);
    expect(fetched.mock.calls[0]?.[0]).toContain('prefix=receipts%2Fuser-1%2F&');
  });
});
