import { env } from '$env/dynamic/private';
import { drizzle, type PostgresJsDatabase } from 'drizzle-orm/postgres-js';
import postgres from 'postgres';
import { resolveDatabaseUrl } from '../db-url.js';
import * as schema from './schema';

type Database = PostgresJsDatabase<typeof schema>;

let database: Database | undefined;

// Lazy so `vite build` can analyse route modules without a database connection.
export async function getDb(): Promise<Database> {
  if (!database) {
    const client = postgres(await resolveDatabaseUrl(env), { max: 10 });
    database = drizzle(client, { schema });
  }
  return database;
}
