export interface Word {
  text: string;
  left: number;
  right: number;
  top: number;
  bottom: number;
}

const ARABIC = /[\u0600-\u06ff]/;
const ARABIC_LETTER = /[\u0621-\u064a]/;
const height = (word: Word) => word.bottom - word.top;
const middle = (word: Word) => (word.top + word.bottom) / 2;

/** Puts numbers and Latin words inside an Arabic line back in their own reading order. */
function readingOrder(row: Word[]): Word[] {
  const leftToRight = row.toSorted((a, b) => a.left - b.left);
  if (!row.some((word) => ARABIC.test(word.text))) return leftToRight;

  const result: Word[] = [];
  let latin: Word[] = [];
  for (const word of leftToRight.reverse()) {
    if (ARABIC_LETTER.test(word.text)) {
      result.push(...latin, word);
      latin = [];
    } else {
      latin.unshift(word);
    }
  }
  return [...result, ...latin];
}

function join(row: Word[]): string {
  return readingOrder(row).reduce((text, word, index, words) => {
    const previous = words[index - 1];
    if (!previous) return word.text;
    const gap = Math.max(word.left - previous.right, previous.left - word.right);
    // OCR cuts "S/N:" and "485.500" into pieces that touch each other.
    return text + (gap > height(word) * 0.2 ? ' ' : '') + word.text;
  }, '');
}

/**
 * Rebuilds the printed lines. OCR groups text by columns, which would separate a label from
 * the amount on the other side of the receipt.
 */
export function toLines(words: Word[]): string[] {
  const rows: Word[][] = [];
  for (const word of words.toSorted((a, b) => middle(a) - middle(b))) {
    const row = rows.at(-1);
    const last = row?.at(-1);
    if (row && last && middle(word) - middle(last) < Math.min(height(word), height(last)) * 0.5) {
      row.push(word);
    } else {
      rows.push([word]);
    }
  }
  return rows.map(join);
}
