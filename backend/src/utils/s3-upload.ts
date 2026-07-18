import { s3Client } from '../config/aws';
import { PutObjectCommand } from '@aws-sdk/client-s3';

export const uploadToS3 = async (file: Express.Multer.File, folder: string): Promise<string> => {
  if (!file) {
    throw new Error('No file provided');
  }

  const bucketName = process.env.AWS_S3_BUCKET || 'afri-commerce-local';
  const key = `${folder}/${Date.now()}-${file.originalname}`;

  try {
    const uploadCommand = new PutObjectCommand({
      Bucket: bucketName,
      Key: key,
      Body: file.buffer,
      ContentType: file.mimetype,
    });

    await s3Client.send(uploadCommand);
    const fileUrl = `${process.env.AWS_S3_ENDPOINT}/${bucketName}/${key}`;
    return fileUrl;
  } catch (error) {
    throw new Error(`Failed to upload file to S3: ${error instanceof Error ? error.message : 'Unknown error'}`);
  }
};
