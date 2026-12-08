import { error, json } from '@sveltejs/kit';
import { eq } from 'drizzle-orm';
import { getDb } from '$lib/server/db';
import { receipts } from '$lib/server/db/schema';
import { deleteObject } from '$lib/server/s3';

export async function DELETE({ params }) {
  const id = Number(params.id);
  if (!Number.isInteger(id) || id <= 0) error(400, 'Invalid receipt id');

  const db = await getDb();
  const [file] = await db.select().from(receipts).where(eq(receipts.id, id));
  if (!file) error(404, 'Receipt not found');

  await deleteObject(file.s3Key).catch((cause) => {
    console.error('Failed to delete object from storage', file.s3Key, cause);
  });
  await db.delete(receipts).where(eq(receipts.id, id));

  return json({ ok: true });
}
