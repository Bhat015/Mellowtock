import test from 'node:test';
import assert from 'node:assert/strict';
import { initializeApp, deleteApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { FirestoreStore } from '../src/firestore-store.mjs';
import { ledgerId, LEASE_MS, PurchaseService } from '../src/core.mjs';
import { TOKEN, fakePlay } from './helpers.mjs';

// This suite intentionally refuses to connect to real Firestore.
if (!/^127\.0\.0\.1:\d+$/.test(process.env.FIRESTORE_EMULATOR_HOST || '') &&
    !/^localhost:\d+$/.test(process.env.FIRESTORE_EMULATOR_HOST || '')) {
  throw new Error('Set FIRESTORE_EMULATOR_HOST to a local emulator before running this suite.');
}
const app = initializeApp({ projectId: 'demo-purchase-verifier' }, 'verifier-integration');
const db = getFirestore(app);
const store = new FirestoreStore(db);
test.after(async () => { await db.terminate(); await deleteApp(app); });

test('Firestore transactions allow one owner; stale updates cannot cross a reclaimed lease', async () => {
  const id = ledgerId(TOKEN);
  const now = 100_000;
  const claims = await Promise.all(Array.from({ length: 6 }, (_, i) => store.claim(id, TOKEN, `lease-${i}`, now, LEASE_MS)));
  assert.equal(claims.filter((claim) => claim !== null).length, 1);
  assert.ok(await store.claim(id, TOKEN, 'new-lease', now + LEASE_MS + 1, LEASE_MS));
  assert.equal(await store.updateOwned(id, 'lease-0', { state: 'valid', updatedAt: now }), false);
  assert.equal(await store.updateOwned(id, 'new-lease', {
    state: 'revoked', updatedAt: now + LEASE_MS + 1, token: null, nextCheckAt: null, leaseUntil: 0,
  }), true);
  assert.equal((await db.collection('purchaseLedger').doc(id).get()).data().token, null);
  assert.deepEqual(await store.due(now + 2 * LEASE_MS, 10), []);
});

test('Firestore shared token rate cap is atomic across concurrent requests', async () => {
  const salt = 'synthetic-rate-limit-salt-at-least-32-characters';
  const results = await Promise.all(Array.from({ length: 15 }, (_, i) =>
    store.rateLimit(`192.0.2.${i}`, 'one-token-id', salt, 500_000)));
  assert.equal(results.filter(Boolean).length, 10);
  assert.equal(await store.rateLimit('192.0.2.99', 'one-token-id', salt, 600_000), true);
});

test('acknowledgement recovery survives a new service instance and a failed Play lookup', async () => {
  const token = 'synthetic-restart-acknowledgement-token';
  const id = ledgerId(token);
  let now = 1_000_000;
  const play = fakePlay();
  play.acknowledge = async () => { throw new Error('synthetic acknowledgement outage'); };
  const initial = new PurchaseService({ store, play, clock: () => now });
  assert.equal((await initial.verify(token)).status, 'unavailable');
  const snapshot = async () => (await db.collection('purchaseLedger').doc(id).get()).data();
  assert.equal((await snapshot()).ackPending, true);
  assert.equal((await snapshot()).grantedAt, now);

  now += 60_001;
  const unavailable = { get: async () => { throw new Error('synthetic lookup outage'); } };
  const restarted = new PurchaseService({
    store: new FirestoreStore(db), play: unavailable, clock: () => now,
  });
  assert.deepEqual(await restarted.reconcile(), { count: 1, unavailable: 1 });
  assert.equal((await snapshot()).ackPending, true);
  assert.equal((await snapshot()).nextCheckAt, now + 60_000);

  now += 60_001;
  const restoredPlay = fakePlay();
  const recovered = new PurchaseService({
    store: new FirestoreStore(db), play: restoredPlay, clock: () => now,
  });
  assert.deepEqual(await recovered.reconcile(), { count: 1, unavailable: 0 });
  assert.equal(restoredPlay.acks, 1);
  assert.equal((await snapshot()).state, 'valid');
  assert.equal((await snapshot()).ackPending, false);
  assert.equal((await recovered.verify(token)).status, 'valid');
  assert.equal(restoredPlay.acks, 1);
});

test('deployed emulator rules deny unauthenticated reads and writes of the purchase ledger', async () => {
  const base = `http://${process.env.FIRESTORE_EMULATOR_HOST}/v1/projects/demo-purchase-verifier/databases/(default)/documents/purchaseLedger`;
  const read = await fetch(`${base}/${ledgerId(TOKEN)}`);
  assert.equal(read.status, 403);
  const write = await fetch(`${base}/attacker-created`, {
    method: 'PATCH', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ fields: { state: { stringValue: 'valid' } } }),
  });
  assert.equal(write.status, 403);
});
