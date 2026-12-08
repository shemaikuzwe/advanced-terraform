import { desc, eq, sql } from 'drizzle-orm';
import { getDb } from '$lib/server/db';
import { expenses, receipts } from '$lib/server/db/schema';

export const load = async () => {
  const db = await getDb();
  const rows = await db
    .select({
      id: expenses.id,
      merchant: expenses.merchant,
      amountCents: expenses.amountCents,
      category: expenses.category,
      spentOn: expenses.spentOn,
      receiptCount: sql<number>`count(${receipts.id})`.mapWith(Number)
    })
    .from(expenses)
    .leftJoin(receipts, eq(receipts.expenseId, expenses.id))
    .groupBy(expenses.id)
    .orderBy(desc(expenses.spentOn), desc(expenses.id));

  const totalCents = rows.reduce((sum, row) => sum + row.amountCents, 0);
  const thisMonth = new Date().toISOString().slice(0, 7);
  const monthCents = rows
    .filter((row) => row.spentOn.startsWith(thisMonth))
    .reduce((sum, row) => sum + row.amountCents, 0);

  const byCategory = new Map<string, number>();
  for (const row of rows) {
    byCategory.set(row.category, (byCategory.get(row.category) ?? 0) + row.amountCents);
  }

  return {
    expenses: rows,
    totalCents,
    monthCents,
    byCategory: [...byCategory.entries()].sort((a, b) => b[1] - a[1])
  };
};
