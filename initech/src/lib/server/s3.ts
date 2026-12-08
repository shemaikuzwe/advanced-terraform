import { env } from '$env/dynamic/private';
import {
  DeleteObjectCommand,
  GetObjectCommand,
  PutObjectCommand,
  S3Client
} from '@aws-sdk/client-s3';
import { getSignedUrl } from '@aws-sdk/s3-request-presigner';

const region = env.S3_REGION ?? 'us-east-1';
const bucketName = env.S3_BUCKET ?? 'receipts';

function createClient(endpoint?: string) {
  return new S3Client({
    region,
    endpoint,
    forcePathStyle: env.S3_FORCE_PATH_STYLE === 'true' || Boolean(endpoint),
    credentials:
      env.S3_ACCESS_KEY_ID && env.S3_SECRET_ACCESS_KEY
        ? { accessKeyId: env.S3_ACCESS_KEY_ID, secretAccessKey: env.S3_SECRET_ACCESS_KEY }
        : undefined
  });
}

// Server-side calls use the internal endpoint; presigned URLs must use the
// endpoint the browser can reach (localhost in docker-compose, S3 in AWS).
const internal = createClient(env.S3_ENDPOINT || undefined);
const signer = createClient(env.S3_PUBLIC_ENDPOINT || env.S3_ENDPOINT || undefined);

export function presignUpload(key: string, contentType: string) {
  const command = new PutObjectCommand({ Bucket: bucketName, Key: key, ContentType: contentType });
  return getSignedUrl(signer, command, { expiresIn: 300 });
}

export function presignDownload(key: string) {
  const command = new GetObjectCommand({ Bucket: bucketName, Key: key });
  return getSignedUrl(signer, command, { expiresIn: 3600 });
}

export async function deleteObject(key: string) {
  await internal.send(new DeleteObjectCommand({ Bucket: bucketName, Key: key }));
}
