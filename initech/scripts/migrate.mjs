import { drizzle } from 'drizzle-orm/postgres-js';
import { migrate } from 'drizzle-orm/postgres-js/migrator';
import postgres from 'postgres';
import { resolveDatabaseUrl } from '../src/lib/server/db-url.js';

const url = await resolveDatabaseUrl(process.env);

for (let attempt = 1; ; attempt++) {
  const client = postgres(url, { max: 1 });
  try {
    await migrate(drizzle(client), { migrationsFolder: './drizzle' });
    console.log('migrations applied');
    await client.end();
    break;
  } catch (error) {
    await client.end().catch(() => {});
    if (attempt >= 10) throw error;
    console.warn(`migrate attempt ${attempt} failed, retrying in 2s`);
    await new Promise((resolve) => setTimeout(resolve, 2000));
  }
}
