import type { ZodError } from 'zod';
import { parseAmountToCents } from '$lib/money';
import { expenseForm } from '$lib/schemas';

export function readExpenseForm(formData: FormData) {
  const raw = Object.fromEntries(formData) as Record<string, string>;
  const parsed = expenseForm.safeParse(raw);

  if (!parsed.success) {
    return { ok: false as const, errors: fieldErrors(parsed.error), values: raw };
  }

  const { amount, notes, ...rest } = parsed.data;
  return {
    ok: true as const,
    values: { ...rest, notes: notes || null, amountCents: parseAmountToCents(amount) }
  };
}

function fieldErrors(error: ZodError): Record<string, string> {
  const errors: Record<string, string> = {};
  for (const issue of error.issues) {
    const key = issue.path[0];
    if (typeof key === 'string' && !errors[key]) errors[key] = issue.message;
  }
  return errors;
}
