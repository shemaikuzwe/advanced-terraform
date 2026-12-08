import { date, index, integer, pgTable, serial, text, timestamp } from 'drizzle-orm/pg-core';

export const expenses = pgTable(
  'expenses',
  {
    id: serial('id').primaryKey(),
    merchant: text('merchant').notNull(),
    amountCents: integer('amount_cents').notNull(),
    category: text('category').notNull().default('Other'),
    spentOn: date('spent_on', { mode: 'string' }).notNull(),
    notes: text('notes'),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow()
  },
  (table) => [index('expenses_spent_on_idx').on(table.spentOn)]
);

export const receipts = pgTable(
  'receipts',
  {
    id: serial('id').primaryKey(),
    expenseId: integer('expense_id')
      .notNull()
      .references(() => expenses.id, { onDelete: 'cascade' }),
    s3Key: text('s3_key').notNull(),
    contentType: text('content_type').notNull(),
    sizeBytes: integer('size_bytes').notNull(),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow()
  },
  (table) => [index('receipts_expense_id_idx').on(table.expenseId)]
);
