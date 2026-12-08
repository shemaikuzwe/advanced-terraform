import { fail, redirect } from '@sveltejs/kit';
import { getDb } from '$lib/server/db';
import { expenses } from '$lib/server/db/schema';
import { readExpenseForm } from '$lib/server/expense-form';

export const load = () => ({
  today: new Date().toISOString().slice(0, 10)
});

export const actions = {
  default: async ({ request }) => {
    const result = readExpenseForm(await request.formData());
    if (!result.ok) {
      return fail(400, { errors: result.errors, values: result.values });
    }

    const db = await getDb();
    const [created] = await db
      .insert(expenses)
      .values(result.values)
      .returning({ id: expenses.id });

    redirect(303, `/expenses/${created.id}`);
  }
};
