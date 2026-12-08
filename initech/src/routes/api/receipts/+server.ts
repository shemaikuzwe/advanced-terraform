import { error, json } from '@sveltejs/kit';
import { eq } from 'drizzle-orm';
import { getDb } from '$lib/server/db';
import { expenses, receipts } from '$lib/server/db/schema';
import { receiptCreate } from '$lib/schemas';

export async function POST({ request }) {
  const parsed = receiptCreate.safeParse(await request.json().catch(() => null));
  if (!parsed.success) error(400, 'Invalid receipt');

  const db = await getDb();
  const [expense] = await db
    .select({ id: expenses.id })
    .from(expenses)
    .where(eq(expenses.id, parsed.data.expenseId));
  if (!expense) error(404, 'Expense not found');

  const [created] = await db
    .insert(receipts)
    .values({
      s3Key: parsed.data.key,
      expenseId: parsed.data.expenseId,
      contentType: parsed.data.contentType,
      sizeBytes: parsed.data.sizeBytes
    })
    .returning({ id: receipts.id });

  return json({ id: created.id }, { status: 201 });
}
