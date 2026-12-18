import { FieldValue, getFirestore } from "firebase-admin/firestore";
import { getMessaging } from "firebase-admin/messaging";
import { logger } from "firebase-functions/v2";
import { onDocumentCreated } from "firebase-functions/v2/firestore";
import { chunk } from "./logic";

const ALREADY_EXISTS = 6; // gRPC code

/**
 * When an SOS is saved, push a notification to linked family members who the
 * owner switched "SOS alerts" on for. No location is put in the push; the
 * app reads it from Firestore, where the security rules apply.
 *
 * Firestore triggers can run more than once, so each (SOS, viewer) pair gets
 * a deterministic alert document that is created at most once.
 */
export const onSosCreated = onDocumentCreated("sos/{sosId}", async (event) => {
  const sosId = event.params.sosId;
  const data = event.data?.data();
  const ownerUid = data?.userId as string | undefined;
  if (!ownerUid) return;
  if (data?.trigger === "longPress" && data?.status === "cancelled") return;

  const db = getFirestore();
  const owner = await db.collection("users").doc(ownerUid).get();
  const name = (owner.data()?.name as string | undefined)?.trim() || "A family member";

  const grants = await db
    .collection("users").doc(ownerUid).collection("sharing")
    .where("status", "==", "active")
    .where("sosAlerts", "==", true)
    .get();

  for (const grant of grants.docs) {
    const viewerUid = grant.id;

    try {
      await db.collection("alerts").doc(`${sosId}_${viewerUid}`).create({
        userId: viewerUid,
        fromUserId: ownerUid,
        type: "sos",
        sosId,
        message: `${name} needs help`,
        status: "new",
        createdAt: FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if ((e as { code?: number }).code === ALREADY_EXISTS) continue; // already notified
      throw e;
    }

    const devices = await db.collection("users").doc(viewerUid).collection("devices").get();
    const tokens = devices.docs.map((d) => d.get("fcmToken") as string).filter(Boolean);

    for (const batch of chunk(tokens, 500)) {
      const res = await getMessaging().sendEachForMulticast({
        tokens: batch,
        notification: { title: "SOS alert", body: `${name} needs help. Open Suraksha.` },
        data: { type: "sos", sosId },
        android: { priority: "high" },
      });
      // Remove tokens Android says no longer exist.
      await Promise.all(
        res.responses.map(async (r, i) => {
          const code = r.error?.code;
          if (code === "messaging/registration-token-not-registered") {
            const stale = devices.docs.find((d) => d.get("fcmToken") === batch[i]);
            if (stale) await stale.ref.delete();
          }
        }),
      );
      logger.info("sos push", { sosId, viewerUid, sent: res.successCount, failed: res.failureCount });
    }
  }
});
