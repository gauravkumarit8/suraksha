import assert from "node:assert/strict";
import { test } from "node:test";
import {
  INVITE_TTL_MS, chunk, generateToken, hashToken, inviteVerdict,
  isValidTokenShape, linkIdFor, nextRateState,
} from "./logic";

test("tokens are random, well formed, and hashed one way", () => {
  const a = generateToken();
  const b = generateToken();
  assert.notEqual(a, b);
  assert.ok(isValidTokenShape(a));
  assert.equal(a.length, 43);
  assert.equal(hashToken(a).length, 64);
  assert.notEqual(hashToken(a), a);
  assert.equal(hashToken(a), hashToken(a));
});

test("malformed tokens are rejected before any database read", () => {
  for (const bad of ["", "short", "a".repeat(42), "a".repeat(44), "!".repeat(43), 5, null, undefined, {}]) {
    assert.equal(isValidTokenShape(bad), false);
  }
});

test("invite verdicts", () => {
  const now = 1_000_000;
  const base = { createdBy: "child", expiresAtMs: now + INVITE_TTL_MS, usedAt: null };
  assert.equal(inviteVerdict(base, "parent", now), "ok");
  assert.equal(inviteVerdict(base, "child", now), "self");
  assert.equal(inviteVerdict({ ...base, usedAt: {} }, "parent", now), "used");
  assert.equal(inviteVerdict(base, "parent", now + INVITE_TTL_MS), "expired");
  assert.equal(inviteVerdict(base, "parent", now + INVITE_TTL_MS + 1), "expired");
  // used beats expired, so a replay never looks merely "expired"
  assert.equal(inviteVerdict({ ...base, usedAt: {} }, "parent", now + INVITE_TTL_MS * 2), "used");
});

test("link id is deterministic per pair", () => {
  assert.equal(linkIdFor("c1", "p1"), linkIdFor("c1", "p1"));
  assert.notEqual(linkIdFor("c1", "p1"), linkIdFor("p1", "c1"));
});

test("rate limit: allows max per window, blocks, then resets", () => {
  const W = 60_000;
  let s = nextRateState(undefined, 0, 3, W);
  assert.ok(s.allowed);
  s = nextRateState(s.state, 1000, 3, W); assert.ok(s.allowed);
  s = nextRateState(s.state, 2000, 3, W); assert.ok(s.allowed);
  const blocked = nextRateState(s.state, 3000, 3, W);
  assert.equal(blocked.allowed, false);
  assert.equal(blocked.state.count, 3);
  const reset = nextRateState(blocked.state, W, 3, W);
  assert.ok(reset.allowed);
  assert.equal(reset.state.count, 1);
  assert.equal(nextRateState(undefined, 0, 0, W).allowed, false);
});

test("chunk splits for the 500-token FCM limit", () => {
  assert.deepEqual(chunk([1, 2, 3, 4, 5], 2), [[1, 2], [3, 4], [5]]);
  assert.deepEqual(chunk([], 2), []);
});
