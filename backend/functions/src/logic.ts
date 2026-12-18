// Pure logic, no Firebase imports: easy to unit test.
import { createHash, randomBytes } from "node:crypto";

export const INVITE_TTL_MS = 15 * 60 * 1000; // QR codes live 15 minutes
const TOKEN_SHAPE = /^[A-Za-z0-9_-]{43}$/; // 32 random bytes, base64url

/** 256 bits of randomness. Only its hash is ever stored. */
export function generateToken(): string {
  return randomBytes(32).toString("base64url");
}

export function isValidTokenShape(token: unknown): token is string {
  return typeof token === "string" && TOKEN_SHAPE.test(token);
}

export function hashToken(token: string): string {
  return createHash("sha256").update(token).digest("hex");
}

export type InviteRecord = {
  createdBy: string;
  expiresAtMs: number;
  usedAt: unknown | null;
};

export type InviteVerdict = "ok" | "expired" | "used" | "self";

export function inviteVerdict(
  invite: InviteRecord,
  callerUid: string,
  nowMs: number,
): InviteVerdict {
  if (invite.usedAt != null) return "used";
  if (nowMs >= invite.expiresAtMs) return "expired";
  if (invite.createdBy === callerUid) return "self";
  return "ok";
}

/** One link per pair, so approving twice cannot create duplicates. */
export function linkIdFor(viewerUid: string, ownerUid: string): string {
  return `${viewerUid}__${ownerUid}`;
}

export type RateState = { count: number; windowStartMs: number };

/** Fixed-window rate limit. Returns the new state to store. */
export function nextRateState(
  prev: RateState | undefined,
  nowMs: number,
  max: number,
  windowMs: number,
): { allowed: boolean; state: RateState } {
  if (!prev || nowMs - prev.windowStartMs >= windowMs) {
    return { allowed: max > 0, state: { count: 1, windowStartMs: nowMs } };
  }
  if (prev.count >= max) return { allowed: false, state: prev };
  return { allowed: true, state: { count: prev.count + 1, windowStartMs: prev.windowStartMs } };
}

export function chunk<T>(items: T[], size: number): T[][] {
  const out: T[][] = [];
  for (let i = 0; i < items.length; i += size) out.push(items.slice(i, i + size));
  return out;
}
