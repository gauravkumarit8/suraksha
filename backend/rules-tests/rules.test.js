// Security-rules tests. Run with:  bash backend/scripts/test_rules.sh
import { readFileSync } from "node:fs";
import { after, before, beforeEach, describe, test } from "node:test";
import {
  assertFails, assertSucceeds, initializeTestEnvironment,
} from "@firebase/rules-unit-testing";
import {
  Timestamp, collection, deleteDoc, doc, getDoc, getDocs, query, serverTimestamp,
  setDoc, updateDoc, where,
} from "firebase/firestore";

let env;
const PARENT = "parent1"; // owns the data, approved the link
const CHILD = "child1"; // linked viewer
const STRANGER = "stranger1";

const db = (uid) => (uid ? env.authenticatedContext(uid).firestore() : env.unauthenticatedContext().firestore());
const admin = (fn) => env.withSecurityRulesDisabled((ctx) => fn(ctx.firestore()));
const ts = (msFromNow = 0) => Timestamp.fromMillis(Date.now() + msFromNow);
const MIN = 60_000, DAY = 24 * 60 * MIN;

const goodLoc = () => ({ lat: 22.5726, lng: 88.3639, accuracy: 12, battery: 42, batteryAt: ts(), timestamp: ts() });
const goodSos = (over = {}) => ({
  userId: PARENT, trigger: "longPress", active: true,
  startTime: ts(-MIN), createdAt: ts(-MIN), status: "composerOpened", contactCount: 1, ...over,
});

const setGrant = (flags) => admin((a) => setDoc(doc(a, `users/${PARENT}/sharing/${CHILD}`), {
  linkId: `${CHILD}__${PARENT}`, status: "active", locationConsent: false, sosAlerts: false, ...flags,
}));

before(async () => {
  env = await initializeTestEnvironment({
    projectId: "demo-suraksha",
    firestore: { rules: readFileSync(new URL("../firestore.rules", import.meta.url), "utf8") },
  });
});
after(async () => { await env.cleanup(); });

beforeEach(async () => {
  await env.clearFirestore();
  await admin(async (a) => {
    await setDoc(doc(a, `users/${PARENT}`), { name: "Maa", role: "parent", language: "en", createdAt: ts() });
    await setDoc(doc(a, `users/${CHILD}`), { name: "Riya", role: "child", createdAt: ts() });
    await setDoc(doc(a, `users/${STRANGER}`), { name: "Eve", role: "self", createdAt: ts() });
    await setDoc(doc(a, `links/${CHILD}__${PARENT}`), { childId: CHILD, parentId: PARENT, status: "active" });
    await setDoc(doc(a, `locations/${PARENT}/latest/current`), { lat: 22.5, lng: 88.3, timestamp: ts() });
    await setDoc(doc(a, `locations/${PARENT}/history/h1`), { lat: 22.5, lng: 88.3, timestamp: ts() });
    await setDoc(doc(a, `sos/sosP`), goodSos());
    await setDoc(doc(a, `alerts/a1`), { userId: CHILD, fromUserId: PARENT, type: "sos", message: "Maa needs help", status: "new" });
  });
  await setGrant({}); // linked, but nothing switched on
});

describe("users", () => {
  test("a person can create only their own profile, with a valid role", async () => {
    await assertSucceeds(setDoc(doc(db("newbie"), "users/newbie"), { role: "parent", name: "A", createdAt: serverTimestamp() }));
    await assertFails(setDoc(doc(db("n2"), "users/n2"), { role: "admin", createdAt: serverTimestamp() }));
    await assertFails(setDoc(doc(db("n3"), "users/someoneElse"), { role: "parent", createdAt: serverTimestamp() }));
    await assertFails(setDoc(doc(db("n4"), "users/n4"), { role: "parent", createdAt: serverTimestamp(), isPremium: true }));
    await assertFails(setDoc(doc(db(), "users/anon"), { role: "parent", createdAt: serverTimestamp() }));
  });

  test("owner can edit name/language but never role or createdAt", async () => {
    await assertSucceeds(updateDoc(doc(db(PARENT), `users/${PARENT}`), { name: "Maa J", language: "hi" }));
    await assertFails(updateDoc(doc(db(PARENT), `users/${PARENT}`), { role: "child" }));
    await assertFails(updateDoc(doc(db(PARENT), `users/${PARENT}`), { createdAt: ts() }));
    await assertFails(updateDoc(doc(db(PARENT), `users/${PARENT}`), { language: "fr" }));
    await assertFails(updateDoc(doc(db(STRANGER), `users/${PARENT}`), { name: "Hacked" }));
  });

  test("profiles are private; an active viewer may read one, nobody can list or delete", async () => {
    await assertSucceeds(getDoc(doc(db(PARENT), `users/${PARENT}`)));
    await assertSucceeds(getDoc(doc(db(CHILD), `users/${PARENT}`)));
    await assertFails(getDoc(doc(db(STRANGER), `users/${PARENT}`)));
    await assertFails(getDoc(doc(db(), `users/${PARENT}`)));
    await assertFails(getDocs(collection(db(PARENT), "users")));
    await assertFails(deleteDoc(doc(db(PARENT), `users/${PARENT}`)));
  });

  test("a revoked link stops profile access", async () => {
    await admin((a) => deleteDoc(doc(a, `users/${PARENT}/sharing/${CHILD}`)));
    await assertFails(getDoc(doc(db(CHILD), `users/${PARENT}`)));
  });
});

describe("links and sharing grants cannot be forged by clients", () => {
  test("clients cannot create or edit links", async () => {
    await assertFails(setDoc(doc(db(CHILD), "links/fake"), { childId: CHILD, parentId: STRANGER, status: "active" }));
    await assertFails(updateDoc(doc(db(PARENT), `links/${CHILD}__${PARENT}`), { status: "revoked" }));
    await assertFails(deleteDoc(doc(db(PARENT), `links/${CHILD}__${PARENT}`)));
  });

  test("only the two people in a link can read it", async () => {
    await assertSucceeds(getDoc(doc(db(CHILD), `links/${CHILD}__${PARENT}`)));
    await assertSucceeds(getDoc(doc(db(PARENT), `links/${CHILD}__${PARENT}`)));
    await assertFails(getDoc(doc(db(STRANGER), `links/${CHILD}__${PARENT}`)));
    await assertSucceeds(getDocs(query(collection(db(CHILD), "links"), where("childId", "==", CHILD))));
    await assertFails(getDocs(collection(db(STRANGER), "links")));
  });

  test("nobody can create a grant for themselves", async () => {
    await assertFails(setDoc(doc(db(STRANGER), `users/${PARENT}/sharing/${STRANGER}`), { status: "active", locationConsent: true, sosAlerts: true }));
    await assertFails(setDoc(doc(db(PARENT), `users/${PARENT}/sharing/${STRANGER}`), { status: "active", locationConsent: true, sosAlerts: true }));
    await assertFails(setDoc(doc(db(STRANGER), `users/${STRANGER}/sharing/${CHILD}`), { status: "active", locationConsent: true, sosAlerts: true }));
  });

  test("the owner controls the two switches and nothing else", async () => {
    const ref = doc(db(PARENT), `users/${PARENT}/sharing/${CHILD}`);
    await assertSucceeds(updateDoc(ref, { locationConsent: true, updatedAt: serverTimestamp() }));
    await assertSucceeds(updateDoc(ref, { sosAlerts: true, updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(ref, { locationConsent: "yes", updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(ref, { status: "revoked", updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(ref, { linkId: "other", updatedAt: serverTimestamp() }));
  });

  test("the viewer can see their grant but cannot change it", async () => {
    const asChild = doc(db(CHILD), `users/${PARENT}/sharing/${CHILD}`);
    await assertSucceeds(getDoc(asChild));
    await assertFails(updateDoc(asChild, { locationConsent: true, sosAlerts: true, updatedAt: serverTimestamp() }));
    await assertFails(getDoc(doc(db(STRANGER), `users/${PARENT}/sharing/${CHILD}`)));
    await assertFails(getDocs(collection(db(CHILD), `users/${PARENT}/sharing`)));
  });

  test("the owner can revoke by deleting the grant; the viewer cannot", async () => {
    await assertFails(deleteDoc(doc(db(CHILD), `users/${PARENT}/sharing/${CHILD}`)));
    await assertSucceeds(deleteDoc(doc(db(PARENT), `users/${PARENT}/sharing/${CHILD}`)));
  });
});

describe("location: consent gates everything", () => {
  const latest = `locations/${PARENT}/latest/current`;
  const hist = `locations/${PARENT}/history/h1`;

  test("linked but no consent: family sees nothing", async () => {
    await assertFails(getDoc(doc(db(CHILD), latest)));
    await assertFails(getDoc(doc(db(CHILD), hist)));
    await assertFails(getDocs(collection(db(CHILD), `locations/${PARENT}/history`)));
  });

  test("with consent the viewer can read; strangers and anonymous still cannot", async () => {
    await setGrant({ locationConsent: true });
    await assertSucceeds(getDoc(doc(db(CHILD), latest)));
    await assertSucceeds(getDoc(doc(db(CHILD), hist)));
    await assertFails(getDoc(doc(db(STRANGER), latest)));
    await assertFails(getDoc(doc(db(), latest)));
  });

  test("consent for SOS alone does not reveal location", async () => {
    await setGrant({ sosAlerts: true });
    await assertFails(getDoc(doc(db(CHILD), latest)));
  });

  test("owner switching consent off takes effect at once", async () => {
    await setGrant({ locationConsent: true });
    await assertSucceeds(getDoc(doc(db(CHILD), latest)));
    await assertSucceeds(updateDoc(doc(db(PARENT), `users/${PARENT}/sharing/${CHILD}`), { locationConsent: false, updatedAt: serverTimestamp() }));
    await assertFails(getDoc(doc(db(CHILD), latest)));
  });

  test("a revoked (deleted) grant ends access even if it once had consent", async () => {
    await setGrant({ locationConsent: true });
    await admin((a) => deleteDoc(doc(a, `users/${PARENT}/sharing/${CHILD}`)));
    await assertFails(getDoc(doc(db(CHILD), latest)));
  });

  test("a grant marked inactive gives no access", async () => {
    await setGrant({ locationConsent: true, status: "revoked" });
    await assertFails(getDoc(doc(db(CHILD), latest)));
  });

  test("only the owner can write their location, and only valid data", async () => {
    const mine = doc(db(PARENT), latest);
    await assertSucceeds(setDoc(mine, goodLoc()));
    await assertFails(setDoc(mine, { ...goodLoc(), lat: 123 }));
    await assertFails(setDoc(mine, { ...goodLoc(), lng: -181 }));
    await assertFails(setDoc(mine, { ...goodLoc(), accuracy: -1 }));
    await assertFails(setDoc(mine, { ...goodLoc(), battery: 150 }));
    await assertFails(setDoc(mine, { ...goodLoc(), timestamp: ts(10 * MIN) })); // future
    await assertFails(setDoc(mine, { ...goodLoc(), timestamp: ts(-8 * DAY) })); // too old
    await assertFails(setDoc(mine, { ...goodLoc(), extra: "x" }));
    await assertFails(setDoc(mine, { lat: 1, lng: 2 })); // no timestamp
    await assertFails(setDoc(doc(db(PARENT), `locations/${PARENT}/latest/other`), goodLoc()));
  });

  test("nobody can forge someone else's location, even a consented viewer", async () => {
    await setGrant({ locationConsent: true, sosAlerts: true });
    await assertFails(setDoc(doc(db(CHILD), latest), goodLoc()));
    await assertFails(setDoc(doc(db(CHILD), `locations/${PARENT}/history/forged`), goodLoc()));
    await assertFails(setDoc(doc(db(STRANGER), latest), goodLoc()));
    await assertFails(deleteDoc(doc(db(CHILD), latest)));
  });

  test("history is append-only for the owner; viewers cannot erase it", async () => {
    await assertSucceeds(setDoc(doc(db(PARENT), `locations/${PARENT}/history/h2`), goodLoc()));
    await assertFails(updateDoc(doc(db(PARENT), hist), { lat: 1 }));
    await setGrant({ locationConsent: true });
    await assertFails(deleteDoc(doc(db(CHILD), hist)));
    await assertSucceeds(deleteDoc(doc(db(PARENT), hist)));
  });
});

describe("SOS events", () => {
  test("owner creates a valid SOS; invalid ones are refused", async () => {
    const sos = (id) => doc(db(PARENT), `sos/${id}`);
    await assertSucceeds(setDoc(sos("s1"), goodSos()));
    await assertFails(setDoc(sos("s2"), goodSos({ userId: CHILD }))); // for someone else
    await assertFails(setDoc(sos("s3"), goodSos({ trigger: "magic" })));
    await assertFails(setDoc(sos("s4"), goodSos({ startTime: ts(30 * MIN) })));
    await assertFails(setDoc(sos("s5"), goodSos({ extraField: 1 })));
    await assertFails(setDoc(sos("s6"), goodSos({ batteryPercent: 500 })));
    await assertFails(setDoc(sos("s7"), goodSos({ lastLocation: { lat: 999, lng: 0, timestamp: ts() } })));
    await assertSucceeds(setDoc(sos("s8"), goodSos({ lastLocation: { lat: 22.5, lng: 88.3, accuracy: 20, timestamp: ts(-5 * MIN), isLastKnown: true } })));
    await assertFails(setDoc(doc(db(), "sos/anon"), goodSos()));
  });

  test("an identical retry (e.g. after a network timeout) is accepted, not duplicated", async () => {
    const data = goodSos();
    const ref = doc(db(PARENT), "sos/retry");
    await assertSucceeds(setDoc(ref, data));
    await assertSucceeds(setDoc(ref, data));
  });

  test("owner can mark safe but cannot rewrite history of the event", async () => {
    const ref = doc(db(PARENT), "sos/sosP");
    await assertSucceeds(updateDoc(ref, { status: "safe", active: false, updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(ref, { startTime: ts() }));
    await assertFails(updateDoc(ref, { trigger: "safeWalkTimeout" }));
    await assertFails(updateDoc(ref, { userId: CHILD }));
    await assertFails(updateDoc(doc(db(CHILD), "sos/sosP"), { status: "safe" }));
    await assertFails(deleteDoc(ref));
  });

  test("family reads an SOS only with the SOS switch on; never lists", async () => {
    const ref = (uid) => doc(db(uid), "sos/sosP");
    await assertFails(getDoc(ref(CHILD))); // linked, switch off
    await setGrant({ sosAlerts: true });
    await assertSucceeds(getDoc(ref(CHILD)));
    await assertSucceeds(getDoc(ref(PARENT)));
    await assertFails(getDoc(ref(STRANGER)));
    await assertFails(getDoc(ref(undefined)));
    await assertFails(getDocs(query(collection(db(CHILD), "sos"), where("userId", "==", PARENT))));
  });

  test("location consent alone does not expose SOS events", async () => {
    await setGrant({ locationConsent: true });
    await assertFails(getDoc(doc(db(CHILD), "sos/sosP")));
  });
});

describe("emergency contacts, devices, alerts", () => {
  const goodContact = (over = {}) => ({ userId: PARENT, name: "Rahul", phone: "+919876543210", priority: 0, ...over });

  test("contacts: owner only, valid E.164 phone", async () => {
    await assertSucceeds(setDoc(doc(db(PARENT), "emergencyContacts/c1"), goodContact()));
    await assertFails(setDoc(doc(db(PARENT), "emergencyContacts/c2"), goodContact({ phone: "98765" })));
    await assertFails(setDoc(doc(db(PARENT), "emergencyContacts/c3"), goodContact({ phone: "9876543210" })));
    await assertFails(setDoc(doc(db(PARENT), "emergencyContacts/c4"), goodContact({ userId: CHILD })));
    await assertSucceeds(getDoc(doc(db(PARENT), "emergencyContacts/c1")));
    await assertFails(getDoc(doc(db(CHILD), "emergencyContacts/c1")));
    await assertFails(updateDoc(doc(db(CHILD), "emergencyContacts/c1"), { name: "x" }));
  });

  test("push tokens: owner only, bounded size", async () => {
    await assertSucceeds(setDoc(doc(db(PARENT), `users/${PARENT}/devices/d1`), { fcmToken: "tok", platform: "android", updatedAt: serverTimestamp() }));
    await assertFails(setDoc(doc(db(PARENT), `users/${PARENT}/devices/d2`), { fcmToken: "x".repeat(5000), updatedAt: serverTimestamp() }));
    await assertFails(setDoc(doc(db(CHILD), `users/${PARENT}/devices/d3`), { fcmToken: "tok", updatedAt: serverTimestamp() }));
    await assertFails(getDoc(doc(db(CHILD), `users/${PARENT}/devices/d1`)));
  });

  test("alerts: recipient may read and mark seen, nobody can create or alter text", async () => {
    await assertSucceeds(getDoc(doc(db(CHILD), "alerts/a1")));
    await assertFails(getDoc(doc(db(PARENT), "alerts/a1")));
    await assertSucceeds(updateDoc(doc(db(CHILD), "alerts/a1"), { status: "seen" }));
    await assertFails(updateDoc(doc(db(CHILD), "alerts/a1"), { message: "changed" }));
    await assertFails(setDoc(doc(db(CHILD), "alerts/forged"), { userId: CHILD, type: "sos", message: "x", status: "new" }));
    await assertFails(deleteDoc(doc(db(CHILD), "alerts/a1")));
  });
});

describe("server-only and default-deny areas", () => {
  test("invites, rate limits and device commands are closed to clients", async () => {
    for (const path of ["linkInvites/abc", "rateLimits/x__y", "deviceCommands/c1"]) {
      await assertFails(getDoc(doc(db(PARENT), path)));
      await assertFails(setDoc(doc(db(PARENT), path), { a: 1 }));
    }
  });

  test("clients cannot grant themselves premium", async () => {
    await assertFails(setDoc(doc(db(PARENT), `subscriptions/${PARENT}`), { plan: "lifetime", status: "active" }));
    await admin((a) => setDoc(doc(a, `subscriptions/${PARENT}`), { plan: "lifetime", status: "active" }));
    await assertSucceeds(getDoc(doc(db(PARENT), `subscriptions/${PARENT}`)));
    await assertFails(getDoc(doc(db(CHILD), `subscriptions/${PARENT}`)));
    await assertFails(updateDoc(doc(db(PARENT), `subscriptions/${PARENT}`), { plan: "x" }));
  });

  test("news is read-only for signed-in users", async () => {
    await admin((a) => setDoc(doc(a, "safetyNews/n1"), { title: "t" }));
    await assertSucceeds(getDoc(doc(db(PARENT), "safetyNews/n1")));
    await assertFails(getDoc(doc(db(), "safetyNews/n1")));
    await assertFails(setDoc(doc(db(PARENT), "safetyNews/n2"), { title: "x" }));
  });

  test("device settings are private to the owner", async () => {
    await assertSucceeds(setDoc(doc(db(PARENT), `deviceSettings/${PARENT}`), { preferences: { siren: true }, updatedAt: serverTimestamp() }));
    await assertFails(setDoc(doc(db(PARENT), `deviceSettings/${PARENT}`), { preferences: "bad" }));
    await assertFails(getDoc(doc(db(CHILD), `deviceSettings/${PARENT}`)));
  });

  test("unknown collections are closed", async () => {
    await assertFails(setDoc(doc(db(PARENT), "mystery/x"), { a: 1 }));
    await assertFails(getDoc(doc(db(PARENT), "mystery/x")));
  });
});
