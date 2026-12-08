import { z } from 'zod';

export const CATEGORIES = [
  'Groceries',
  'Dining',
  'Transport',
  'Housing',
  'Utilities',
  'Health',
  'Entertainment',
  'Other'
] as const;

export type Category = (typeof CATEGORIES)[number];

export const expenseForm = z.object({
  merchant: z.string().trim().min(1, 'Merchant is required').max(120),
  amount: z.string().trim().regex(/^\d{1,9}(\.\d{1,2})?$/, 'Enter an amount like 12.34'),
  category: z.enum(CATEGORIES),
  spentOn: z.string().regex(/^\d{4}-\d{2}-\d{2}$/, 'Pick a date'),
  notes: z.string().trim().max(1000).optional().default('')
});

export const uploadRequest = z.object({
  filename: z.string().min(1).max(255),
  contentType: z.string().min(1).max(100)
});

export const receiptCreate = z.object({
  key: z.string().startsWith('receipts/'),
  expenseId: z.number().int().positive(),
  contentType: z.string().min(1).max(100),
  sizeBytes: z.number().int().positive().max(20 * 1024 * 1024)
});
