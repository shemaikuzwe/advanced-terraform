import { describe, expect, it } from 'vitest';
import { formatCents, parseAmountToCents } from './money';

describe('parseAmountToCents', () => {
  it('parses whole and fractional amounts', () => {
    expect(parseAmountToCents('12')).toBe(1200);
    expect(parseAmountToCents('12.3')).toBe(1230);
    expect(parseAmountToCents('12.34')).toBe(1234);
    expect(parseAmountToCents(' 0.05 ')).toBe(5);
  });

  it('rejects malformed input', () => {
    for (const value of ['', '-1', '1.234', 'abc', '1,00']) {
      expect(() => parseAmountToCents(value)).toThrow();
    }
  });
});

describe('formatCents', () => {
  it('formats cents as USD', () => {
    expect(formatCents(1234)).toBe('$12.34');
  });
});
