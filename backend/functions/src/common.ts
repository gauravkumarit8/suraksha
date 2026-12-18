import { getFirestore } from "firebase-admin/firestore";
import { HttpsError, type CallableRequest } from "firebase-functions/v2/https";
import { nextRateState, type RateState } from "./logic";

export const db = () => getFirestore();

/** Flip ENFORCE_APP_CHECK=true in functions/.env once the app sends App Check tokens. */
export const enforceAppCheck = process.env.ENFORCE_APP_CHECK === "true";

export function requireUid(req: CallableRequest<unknown>): string {
  const uid = req.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "Sign in first.");
  return uid;
}

/**
 * Fixed-window rate limit stored in Firestore (clients cannot touch
 * `rateLimits`: the security rules deny everything there).
 */
export async function enforceRateLimit(
  uid: string,
  key: string,
  max: number,
  windowMs: number,
): Promise<void> {
  const ref = db().collection("rateLimits").doc(`${uid}__${key}`);
  const allowed = await db().runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    const prev = snap.exists ? (snap.data() as RateState) : undefined;
    const result = nextRateState(prev, Date.now(), max, windowMs);
    tx.set(ref, result.state);
    return result.allowed;
  });
  if (!allowed) {
    throw new HttpsError("resource-exhausted", "Too many attempts. Try again later.");
  }
}
