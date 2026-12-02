export class HttpError extends Error {
  constructor(
    public statusCode: number,
    public code: string,
    message: string,
  ) {
    super(message);
  }
}

export const badRequest = (msg: string) => new HttpError(400, 'invalid-argument', msg);
export const unauthenticated = (msg = 'Authentication required.') =>
  new HttpError(401, 'unauthenticated', msg);
export const forbidden = (msg = 'Missing or insufficient permissions.') =>
  new HttpError(403, 'permission-denied', msg);
export const notFound = (msg = 'Document not found.') => new HttpError(404, 'not-found', msg);
export const conflict = (msg: string) => new HttpError(409, 'already-exists', msg);
