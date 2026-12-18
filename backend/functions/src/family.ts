import { FieldValue, Timestamp } from "firebase-admin/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { db, enforceAppCheck, enforceRateLimit, requireUid } from "./common";
import {
  INVITE_TTL_MS, generateToken, hashToken, inviteVerdict, isValidTokenShape, linkIdFor,
} from "./logic";

const HOUR = 60 * 60 * 1000;
const opts = { enforceAppCheck };

/** Same answer for every failure so an attacker learns nothing about tokens. */
const invalid = () => new HttpsError("not-found", "This code is invalid or has expired.");

/**
 * Step 1 (the person who wants to SEE a family member's safety info, e.g. the
 * adult child): make a single-use code to show as a QR.
 */
export const createInvite = onCall(opts, async (req) => {
  const uid = requireUid(req);
  await enforceRateLimit(uid, "createInvite", 10, HOUR);

  const token = generateToken();
  const expiresAtMs = Date.now() + INVITE_TTL_MS;
  await db().collection("linkInvites").doc(hashToken(token)).set({
    createdBy: uid,
    createdAt: FieldValue.serverTimestamp(),
    expiresAt: Timestamp.fromMillis(expiresAtMs),
    usedAt: null,
  });
  return { token, expiresAtMs };
});

type TokenData = { token?: unknown };

/** Step 2a: the receiver scans the QR and sees WHO is asking. Consumes nothing. */
export const previewInvite = onCall(opts, async (req) => {
  const uid = requireUid(req);
  const token = (req.data as TokenData)?.token;
  if (!isValidTokenShape(token)) throw invalid();
  await enforceRateLimit(uid, "previewInvite", 20, HOUR);

  const snap = await db().collection("linkInvites").doc(hashToken(token)).get();
  if (!snap.exists) throw invalid();
  const inv = snap.data() as { createdBy: string; expiresAt: Timestamp; usedAt: unknown };
  const verdict = inviteVerdict(
    { createdBy: inv.createdBy, expiresAtMs: inv.expiresAt.toMillis(), usedAt: inv.usedAt },
    uid,
    Date.now(),
  );
  if (verdict !== "ok") throw invalid();

  const creator = await db().collection("users").doc(inv.createdBy).get();
  const name = (creator.data()?.name as string | undefined) ?? "";
  return { requesterName: name };
});

/**
 * Step 2b: the receiver explicitly approves. Creates the link and a sharing
 * grant with BOTH switches off: being linked does not turn on location or SOS
 * sharing. The owner switches those on separately (PRD 5.2).
 */
export const approveInvite = onCall(opts, async (req) => {
  const ownerUid = requireUid(req);
  const token = (req.data as TokenData)?.token;
  if (!isValidTokenShape(token)) throw invalid();
  await enforceRateLimit(ownerUid, "approveInvite", 10, HOUR);

  const inviteRef = db().collection("linkInvites").doc(hashToken(token));

  const linkId = await db().runTransaction(async (tx) => {
    const inviteSnap = await tx.get(inviteRef);
    if (!inviteSnap.exists) throw invalid();
    const inv = inviteSnap.data() as { createdBy: string; expiresAt: Timestamp; usedAt: unknown };
    const verdict = inviteVerdict(
      { createdBy: inv.createdBy, expiresAtMs: inv.expiresAt.toMillis(), usedAt: inv.usedAt },
      ownerUid,
      Date.now(),
    );
    if (verdict !== "ok") throw invalid();

    const viewerUid = inv.createdBy;
    const id = linkIdFor(viewerUid, ownerUid);
    const linkRef = db().collection("links").doc(id);
    const sharingRef = db().collection("users").doc(ownerUid).collection("sharing").doc(viewerUid);

    tx.update(inviteRef, { usedAt: FieldValue.serverTimestamp(), usedBy: ownerUid });
    tx.set(linkRef, {
      childId: viewerUid, // the person who can view
      parentId: ownerUid, // the person who owns the data and approved
      status: "active",
      createdAt: FieldValue.serverTimestamp(),
      consentAt: FieldValue.serverTimestamp(),
    });
    tx.set(sharingRef, {
      linkId: id,
      status: "active",
      locationConsent: false,
      sosAlerts: false,
      createdAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
    });
    return id;
  });

  return { linkId };
});

/** Either person can end the link. Sharing stops immediately. */
export const unlink = onCall(opts, async (req) => {
  const uid = requireUid(req);
  const linkId = (req.data as { linkId?: unknown })?.linkId;
  if (typeof linkId !== "string" || !/^[A-Za-z0-9_-]{1,200}$/.test(linkId)) {
    throw new HttpsError("invalid-argument", "Bad link.");
  }
  await enforceRateLimit(uid, "unlink", 30, HOUR);

  const linkRef = db().collection("links").doc(linkId);
  await db().runTransaction(async (tx) => {
    const snap = await tx.get(linkRef);
    if (!snap.exists) throw new HttpsError("not-found", "Link not found.");
    const link = snap.data() as { childId: string; parentId: string; status: string };
    if (uid !== link.childId && uid !== link.parentId) {
      throw new HttpsError("permission-denied", "Not your link.");
    }
    if (link.status === "revoked") return;
    tx.update(linkRef, {
      status: "revoked",
      revokedAt: FieldValue.serverTimestamp(),
      revokedBy: uid,
    });
    tx.delete(
      db().collection("users").doc(link.parentId).collection("sharing").doc(link.childId),
    );
  });
  return { ok: true };
});
