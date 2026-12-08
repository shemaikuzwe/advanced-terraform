import { error, fail, redirect } from '@sveltejs/kit';
import { desc, eq } from 'drizzle-orm';
import { getDb } from '$lib/server/db';
import { expenses, receipts } from '$lib/server/db/schema';
import { readExpenseForm } from '$lib/server/expense-form';
import { deleteObject, presignDownload } from '$lib/server/s3';

function expenseId(params: { id: string }): number {
  const id = Number(params.id);
  if (!Number.isInteger(id) || id <= 0) error(404, 'Expense not found');
  return id;
}

export const load = async ({ params }) => {
  const db = await getDb();
  const id = expenseId(params);
  const [expense] = await db.select().from(expenses).where(eq(expenses.id, id));
  if (!expense) error(404, 'Expense not found');

  const files = await db
    .select()
    .from(receipts)
    .where(eq(receipts.expenseId, id))
    .orderBy(desc(receipts.id));

  return {
    expense,
    receipts: await Promise.all(
      files.map(async (file) => ({ ...file, url: await presignDownload(file.s3Key) }))
    )
  };
};

export const actions = {
  update: async ({ request, params }) => {
    const id = expenseId(params);
    const result = readExpenseForm(await request.formData());
    if (!result.ok) {
      return fail(400, { errors: result.errors, values: result.values });
    }

    const db = await getDb();
    await db.update(expenses).set(result.values).where(eq(expenses.id, id));
    return { saved: true };
  },

  delete: async ({ params }) => {
    const db = await getDb();
    const id = expenseId(params);
    const files = await db
      .select({ key: receipts.s3Key })
      .from(receipts)
      .where(eq(receipts.expenseId, id));

    await Promise.allSettled(files.map((file) => deleteObject(file.key)));
    await db.delete(expenses).where(eq(expenses.id, id));

    redirect(303, '/');
  }
};
