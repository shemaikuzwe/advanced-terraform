/**
 * Resolve the Postgres connection string.
 *
 * Local dev: DATABASE_URL points at the docker-compose database.
 * AWS: DB_SECRET_ARN points at the RDS-managed Secrets Manager secret and the
 * instance role supplies credentials. No password is stored in env or state.
 *
 * @param {Record<string, string | undefined>} env
 * @returns {Promise<string>}
 */
export async function resolveDatabaseUrl(env) {
  if (env.DATABASE_URL) return env.DATABASE_URL;
  if (!env.DB_SECRET_ARN) {
    throw new Error('Set DATABASE_URL (local) or DB_SECRET_ARN (AWS)');
  }

  const { SecretsManagerClient, GetSecretValueCommand } = await import(
    '@aws-sdk/client-secrets-manager'
  );
  const client = new SecretsManagerClient({ region: env.AWS_REGION ?? 'us-east-1' });
  const result = await client.send(new GetSecretValueCommand({ SecretId: env.DB_SECRET_ARN }));
  const secret = JSON.parse(result.SecretString ?? '{}');
  const { username, password, host, port = 5432, dbname } = secret;

  if (!username || !password || !host || !dbname) {
    throw new Error('RDS secret is missing username, password, host or dbname');
  }

  return `postgres://${encodeURIComponent(username)}:${encodeURIComponent(password)}@${host}:${port}/${dbname}`;
}
