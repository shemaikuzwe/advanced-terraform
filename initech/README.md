# Initech Expense Ledger

A small expense tracker with receipt photos. Expenses live in Postgres, receipts
live in S3. Built to exercise the same Postgres + S3 + Docker setup you will run
on AWS while learning Terraform.

## Stack

- SvelteKit 2 (`adapter-node`), TypeScript, pnpm
- Postgres 17 + Drizzle ORM (`postgres` driver)
- S3 via AWS SDK v3 (presigned PUT/GET, path-style for local storage)
- Docker multi-stage image, Docker Compose for local infra

## Run locally

```sh
pnpm install
cp .env.example .env
docker compose up -d db s3
pnpm db:migrate
pnpm dev
```

Open http://localhost:5173.

- Postgres is published on **5433** (host 5432 may already be taken).
- Local S3 is [s3mock](https://github.com/adobe/S3Mock) on http://localhost:9090.
  MinIO images are no longer publicly pullable, and s3mock is API-compatible for
  the operations this app uses. It creates the `receipts` bucket on boot.
- `pnpm db:push` is available for quick schema iteration; `db:generate` +
  `db:migrate` is the normal path.

Inspect stored objects:

```sh
AWS_ACCESS_KEY_ID=foo AWS_SECRET_ACCESS_KEY=bar \
  aws --endpoint-url http://localhost:9090 s3 ls s3://receipts --recursive
```

## Run the container

```sh
docker compose --profile app up --build
```

Open http://localhost:3000. The image runs migrations before `node build`, so a
fresh database is created automatically. `ORIGIN` is set in Compose because
adapter-node defaults the request protocol to `https` when no proxy headers are
present, which would break SvelteKit's form CSRF check.

## How receipts work

1. The browser asks `POST /api/uploads` for a key and a presigned PUT URL.
2. It uploads the file directly to S3 — the file never passes through the app.
3. It confirms with `POST /api/receipts`, which stores the metadata row.
4. The detail page presigns short-lived GET URLs for previews and downloads.
5. Deleting a receipt removes the S3 object, then the row. Deleting an expense
   removes its objects (best effort) and cascades the rows.

The upload key is `receipts/<yyyy-mm>/<uuid>.<ext>`. Only JPEG, PNG, WebP, HEIC
and PDF are accepted. Presigned PUT cannot enforce a maximum object size on its
own — the 20 MB check is client-side; add a POST policy if you need it enforced.

## Scripts

| Script           | What it does                              |
| ---------------- | ----------------------------------------- |
| `pnpm dev`       | Vite dev server on :5173                  |
| `pnpm build`     | Production build (adapter-node)           |
| `pnpm start`     | Run the production build on :3000         |
| `pnpm check`     | `svelte-check` + TypeScript               |
| `pnpm test`      | Vitest unit tests                         |
| `pnpm db:generate` | Generate SQL migrations from the schema |
| `pnpm db:migrate`  | Apply migrations                        |
| `pnpm db:push`     | Push schema directly (dev shortcut)     |
| `pnpm db:studio`   | Drizzle Studio                          |

## Configuration

| Variable | Purpose |
| --- | --- |
| `DATABASE_URL` | Postgres connection string (local dev) |
| `DB_SECRET_ARN` | RDS-managed Secrets Manager secret; used instead of `DATABASE_URL` |
| `S3_ENDPOINT` | Custom endpoint for local S3 (unset on AWS) |
| `S3_PUBLIC_ENDPOINT` | Endpoint used when signing browser URLs; defaults to `S3_ENDPOINT` |
| `S3_REGION` | Bucket region |
| `S3_BUCKET` | Bucket name |
| `S3_ACCESS_KEY_ID` / `S3_SECRET_ACCESS_KEY` | Local credentials only; on AWS the instance role is used |
| `S3_FORCE_PATH_STYLE` | `true` for s3mock/MinIO |
| `ORIGIN` | Public origin of the deployed app (needed by adapter-node) |

## Moving to AWS later

The app is ready for it; the Terraform is not written yet.

- Point `DB_SECRET_ARN` at the RDS module output `db_instance_master_user_secret_arn`
  (the module manages the password in Secrets Manager by default). Note the
  existing database uses port **4510**.
- Create a bucket (or reuse `web-first`) with a CORS rule allowing `PUT`, `GET`,
  `HEAD` from the app origin.
- Attach an instance role to the EC2 box with `s3:PutObject`, `s3:GetObject`,
  `s3:DeleteObject` on the bucket and `secretsmanager:GetSecretValue` on the
  secret ARN.
- Leave `S3_ENDPOINT` and `S3_PUBLIC_ENDPOINT` unset so the SDK uses real S3, and
  set `ORIGIN` to the public URL.
- Run the container on the existing box and proxy nginx (port 80) to `:3000`.

## Notes

- Single currency (USD), single user, no auth — this is a learning project.
- The schema is in `src/lib/server/db/schema.ts`; migrations are generated, never
  hand-written.
