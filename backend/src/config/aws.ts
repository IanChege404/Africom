import { S3Client, CreateBucketCommand, ListBucketsCommand } from '@aws-sdk/client-s3';

const s3Client = new S3Client({
  region: process.env.AWS_S3_REGION || 'us-east-1',
  endpoint: process.env.AWS_S3_ENDPOINT || 'http://localhost:4566',
  credentials: {
    accessKeyId: process.env.AWS_ACCESS_KEY_ID || 'test',
    secretAccessKey: process.env.AWS_SECRET_ACCESS_KEY || 'test',
  },
  forcePathStyle: true,
});

const initializeS3 = async () => {
  try {
    const bucketName = process.env.AWS_S3_BUCKET || 'afri-commerce-local';

    // List existing buckets
    const listCommand = new ListBucketsCommand({});
    const listResponse = await s3Client.send(listCommand);
    const bucketExists = listResponse.Buckets?.some((b) => b.Name === bucketName);

    if (!bucketExists) {
      // Create bucket
      const createCommand = new CreateBucketCommand({
        Bucket: bucketName,
      });
      await s3Client.send(createCommand);
      console.log(`✓ S3 bucket '${bucketName}' created on LocalStack`);
    } else {
      console.log(`✓ S3 bucket '${bucketName}' already exists on LocalStack`);
    }
  } catch (error) {
    console.error('✗ Error initializing S3:', error);
    throw error;
  }
};

export { s3Client, initializeS3 };
