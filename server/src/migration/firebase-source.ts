/**
 * Reads a Firebase project with firebase-admin (read-only: nothing is
 * changed in Firebase).
 */
import { cert, deleteApp, initializeApp, type App } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore } from 'firebase-admin/firestore';
import { getStorage } from 'firebase-admin/storage';
import { readFileSync } from 'node:fs';
import type { FirebaseSource, SourceDoc, SourceFile, SourceUser } from './source.ts';

export function openFirebase(
  serviceAccountPath: string,
  bucketOverride?: string,
): FirebaseSource & { close(): Promise<void> } {
  const account = JSON.parse(readFileSync(serviceAccountPath, 'utf8')) as {
    project_id: string;
  };
  const bucketName = bucketOverride ?? `${account.project_id}.firebasestorage.app`;
  const app: App = initializeApp(
    { credential: cert(serviceAccountPath), storageBucket: bucketName },
    `melodio-migration-${Date.now()}`,
  );
  const firestore = getFirestore(app);

  return {
    projectId: account.project_id,
    bucket: bucketName,

    async listCollections() {
      return (await firestore.listCollections()).map((c) => c.id);
    },

    async getDocuments(collectionId, group) {
      const query = group ? firestore.collectionGroup(collectionId) : firestore.collection(collectionId);
      const snap = await query.get();
      return snap.docs.map(
        (d): SourceDoc => ({
          path: d.ref.path,
          data: d.data(),
          createTime: d.createTime?.toDate(),
          updateTime: d.updateTime?.toDate(),
        }),
      );
    },

    async listUsers() {
      const out: SourceUser[] = [];
      let pageToken: string | undefined;
      do {
        const page = await getAuth(app).listUsers(1000, pageToken);
        for (const u of page.users) {
          out.push({
            uid: u.uid,
            email: u.email,
            emailVerified: u.emailVerified,
            disabled: u.disabled,
            passwordHash: u.passwordHash,
            passwordSalt: u.passwordSalt,
            creationTime: u.metadata.creationTime,
            lastSignInTime: u.metadata.lastSignInTime,
            providerIds: u.providerData.map((p) => p.providerId),
          });
        }
        pageToken = page.pageToken;
      } while (pageToken);
      return out;
    },

    async listFiles() {
      const [files] = await getStorage(app).bucket(bucketName).getFiles({ autoPaginate: true });
      return files.map(
        (f): SourceFile => ({
          path: f.name,
          size: Number(f.metadata.size ?? 0),
          contentType: f.metadata.contentType,
          download: async () => (await f.download())[0],
        }),
      );
    },

    close: () => deleteApp(app),
  };
}
