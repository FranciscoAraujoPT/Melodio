/**
 * What the migration reads from Firebase. The real implementation uses
 * firebase-admin (firebase-source.ts); tests use an in-memory fake.
 */

export interface SourceDoc {
  /** Firestore document path, e.g. 'User/abc' or 'User/abc/Artist/xyz'. */
  path: string;
  /** Raw Firestore data (Timestamp / DocumentReference / GeoPoint objects inside). */
  data: Record<string, unknown>;
  createTime?: Date;
  updateTime?: Date;
}

export interface SourceUser {
  uid: string;
  email?: string;
  emailVerified: boolean;
  disabled: boolean;
  /** base64, only present for email/password accounts. */
  passwordHash?: string;
  passwordSalt?: string;
  creationTime?: string;
  lastSignInTime?: string;
  providerIds: string[];
}

export interface SourceFile {
  /** Object path in the bucket, e.g. 'users/abc/uploads/123.png'. */
  path: string;
  size: number;
  contentType?: string;
  download(): Promise<Buffer>;
}

export interface FirebaseSource {
  projectId: string;
  bucket: string;
  /** Ids of the top-level collections. */
  listCollections(): Promise<string[]>;
  /** Documents of a top-level collection, or of every sub-collection with this id. */
  getDocuments(collectionId: string, group: boolean): Promise<SourceDoc[]>;
  listUsers(): Promise<SourceUser[]>;
  listFiles(): Promise<SourceFile[]>;
}
