import { error, json } from '@sveltejs/kit';
import { randomUUID } from 'node:crypto';
import { uploadRequest } from '$lib/schemas';
import { presignUpload } from '$lib/server/s3';

const EXTENSIONS = new Map([
  ['image/jpeg', 'jpg'],
  ['image/png', 'png'],
  ['image/webp', 'webp'],
  ['image/heic', 'heic'],
  ['application/pdf', 'pdf']
]);

export async function POST({ request }) {
  const parsed = uploadRequest.safeParse(await request.json().catch(() => null));
  if (!parsed.success) error(400, 'Invalid upload request');

  const extension = EXTENSIONS.get(parsed.data.contentType);
  if (!extension) error(415, 'Only JPEG, PNG, WebP, HEIC or PDF receipts are allowed');

  const key = `receipts/${new Date().toISOString().slice(0, 7)}/${randomUUID()}.${extension}`;

  return json({
    key,
    url: await presignUpload(key, parsed.data.contentType),
    contentType: parsed.data.contentType
  });
}
