import { json } from '@sveltejs/kit';
import { sql } from 'drizzle-orm';
import { getDb } from '$lib/server/db';

export async function GET() {
  try {
    await (await getDb()).execute(sql`select 1`);
    return json({ ok: true });
  } catch (cause) {
    console.error('Health check failed', cause);
    return json({ ok: false }, { status: 503 });
  }
}
