import test from 'node:test';
import assert from 'node:assert/strict';
import { PACKAGE, PRODUCT, DAY_MS, LEASE_MS, MAX_BODY_BYTES, classifyPurchase,
  PurchaseService, ledgerId, notificationToken, isFullVoid, parseRequest, createHttpHandler,
  createNotificationHandler } from '../src/core.mjs';
import { PlayError } from '../src/google-play.mjs';
import { TOKEN, purchase, MemoryStore, fakePlay, request, response, validBody } from './helpers.mjs';

function setup(play = fakePlay()) {
  const store = new MemoryStore();
  let now = 100_000;
  const logs = [];
  const service = new PurchaseService({ store, play, clock: () => now, log: (...args) => logs.push(args) });
  return { service, store, play, logs, advance: (by) => { now += by; } };
}

test('request allows only exact current Flutter contract and an opaque bounded token', () => {
  assert.equal(parseRequest(validBody()), TOKEN);
  for (const fields of [
    { productId: 'another_product' }, { source: 'app_store' }, { schemaVersion: 2 },
    { verificationData: '' }, { verificationData: 'x'.repeat(4097) },
    { verificationData: `${TOKEN}\n` }, { purchaseId: {} }, { packageName: PACKAGE },
  ]) assert.equal(parseRequest({ ...validBody(), ...fields }), null);
  assert.equal(parseRequest(null), null);
});

test('classification requires purchased single permanent unconsumed item and explicit ack state', () => {
  assert.equal(classifyPurchase(purchase()), 'purchased');
  const mutate = (change) => { const value = purchase(); change(value); return value; };
  for (const value of [
    purchase({ productLineItem: [null] }),
    mutate((p) => { p.productLineItem[0].productId = 'wrong'; }),
    mutate((p) => { p.productLineItem[0].productOfferDetails.quantity = 2; }),
    mutate((p) => { p.productLineItem[0].productOfferDetails.rentOfferDetails = {}; }),
    mutate((p) => { p.productLineItem[0].productOfferDetails.preorderOfferDetails = { preorderReleaseTime: '2099-01-01T00:00:00Z' }; }),
    mutate((p) => { p.productLineItem[0].productOfferDetails.consumptionState = 'CONSUMPTION_STATE_CONSUMED'; }),
    purchase({ testPurchaseContext: { fopType: 'TEST' } }),
  ]) assert.equal(classifyPurchase(value), 'rejected');
  assert.equal(classifyPurchase(purchase({ acknowledgementState: 'future_value' })), 'unavailable');
  assert.equal(classifyPurchase(mutate((p) => { delete p.productLineItem[0].productOfferDetails.refundableQuantity; })), 'unavailable');
  assert.equal(classifyPurchase(mutate((p) => { p.productLineItem[0].productOfferDetails.refundableQuantity = 0; })), 'revoked');
  assert.equal(classifyPurchase(purchase({ testPurchaseContext: { fopType: 'TEST' } }), { allowTest: true }), 'purchased');
});

test('durable grant precedes ack; duplicate restore rechecks store without acknowledging twice', async () => {
  const x = setup();
  const ack = x.play.acknowledge.bind(x.play);
  x.play.acknowledge = async () => {
    assert.equal(x.store.records.get(ledgerId(TOKEN)).state, 'ack_pending');
    assert.ok(x.store.records.get(ledgerId(TOKEN)).grantedAt);
    await ack();
  };
  assert.equal((await x.service.verify(TOKEN)).status, 'valid');
  assert.equal((await x.service.verify(TOKEN)).status, 'valid');
  assert.equal(x.play.gets, 2);
  assert.equal(x.play.acks, 1);
  assert.equal(x.store.records.size, 1);
  assert.equal(x.store.records.get(ledgerId(TOKEN)).ackPending, false);
});

test('pending payment never grants or acknowledges, and later completion recovers', async () => {
  const x = setup(fakePlay(purchase({ purchaseStateContext: { purchaseState: 'PENDING' } })));
  assert.equal((await x.service.verify(TOKEN)).status, 'pending');
  assert.equal(x.play.acks, 0);
  assert.equal(x.store.records.get(ledgerId(TOKEN)).grantedAt, null);
  x.play.value = purchase();
  assert.equal((await x.service.verify(TOKEN)).status, 'valid');
});

test('cancellation/refund clears entitlement, strips stored token and is terminal for the same token', async () => {
  const x = setup();
  await x.service.verify(TOKEN);
  x.play.value.purchaseStateContext.purchaseState = 'CANCELLED';
  assert.equal((await x.service.verify(TOKEN)).status, 'revoked');
  assert.equal(x.store.records.get(ledgerId(TOKEN)).token, null);
  x.play.value = purchase();
  assert.equal((await x.service.verify(TOKEN)).status, 'revoked');
  assert.equal(x.play.acks, 1);
});

test('lost acknowledgment response is recovered by querying acknowledged store state', async () => {
  const x = setup();
  x.play.acknowledge = async () => {
    x.play.value.acknowledgementState = 'ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED';
    throw new Error('synthetic lost response');
  };
  assert.equal((await x.service.verify(TOKEN)).status, 'valid');
  assert.equal(x.play.gets, 2);
});

test('authenticated full-void notification revokes a known purchase even if its API lookup expired', async () => {
  const x = setup();
  await x.service.verify(TOKEN);
  x.play.get = async () => { throw new PlayError('invalid_token'); };
  assert.equal((await x.service.verify(TOKEN, { trustedFullVoid: true })).status, 'revoked');
  assert.ok(x.store.records.get(ledgerId(TOKEN)).revokedAt);
  // Later outages cannot clear the durable authoritative revocation.
  assert.equal((await x.service.verify(TOKEN)).status, 'revoked');
  assert.equal(isFullVoid({ version: '1.0', packageName: PACKAGE,
    voidedPurchaseNotification: { purchaseToken: TOKEN, productType: 2, refundType: 1 } }), true);
  assert.equal(isFullVoid({ version: '1.0', packageName: PACKAGE,
    voidedPurchaseNotification: { purchaseToken: TOKEN, productType: 2, refundType: 2 } }), false);
  assert.equal(parseRequest({ ...validBody(), trustedFullVoid: true }), null);
});

test('full-void arriving before first verification never grants a stale PURCHASED response', async () => {
  const x = setup();
  assert.equal((await x.service.verify(TOKEN, { trustedFullVoid: true })).status, 'revoked');
  assert.equal(x.play.gets, 0);
  assert.equal(x.play.acks, 0);
  assert.equal(x.store.records.get(ledgerId(TOKEN)).grantedAt, null);
  // A later out-of-order PURCHASED notification/restore cannot resurrect it.
  assert.equal((await x.service.verify(TOKEN)).status, 'revoked');
  assert.equal(x.play.acks, 0);
});

test('failed ack stays durable and scheduled reconciliation eventually completes it', async () => {
  const x = setup();
  const ack = x.play.acknowledge.bind(x.play);
  x.play.acknowledge = async () => { throw new Error('temporary'); };
  assert.equal((await x.service.verify(TOKEN)).status, 'unavailable');
  assert.equal(x.store.records.get(ledgerId(TOKEN)).ackPending, true);
  x.play.acknowledge = ack;
  x.advance(61_000);
  assert.deepEqual(await x.service.reconcile(), { count: 1, unavailable: 0 });
  assert.equal(x.store.records.get(ledgerId(TOKEN)).state, 'valid');
});

test('acknowledgement work survives repeated lookup outages without six-hour backoff', async () => {
  const x = setup();
  const get = x.play.get.bind(x.play);
  const ack = x.play.acknowledge.bind(x.play);
  x.play.acknowledge = async () => { throw new Error('synthetic outage'); };
  assert.equal((await x.service.verify(TOKEN)).status, 'unavailable');
  x.play.get = async () => { throw new PlayError('unavailable'); };
  for (let attempt = 0; attempt < 4; attempt++) {
    const response = await x.service.verify(TOKEN);
    assert.equal(response.status, 'unavailable');
    assert.equal(response.retryAfterSeconds, 60);
    assert.equal(x.store.records.get(ledgerId(TOKEN)).ackPending, true);
  }
  x.play.get = get; x.play.acknowledge = ack;
  x.advance(60_000);
  assert.deepEqual(await x.service.reconcile(), { count: 1, unavailable: 0 });
  assert.equal(x.store.records.get(ledgerId(TOKEN)).state, 'valid');
  assert.equal(x.store.records.get(ledgerId(TOKEN)).ackPending, false);
});

test('disabled RTDN processing retries a recognized refund instead of discarding it', async () => {
  const x = setup();
  const data = { version: '1.0', packageName: PACKAGE,
    voidedPurchaseNotification: { purchaseToken: TOKEN, productType: 2, refundType: 1 } };
  const message = { data: Buffer.from(JSON.stringify(data)).toString('base64'), json: data };
  let enabled = false;
  const handle = createNotificationHandler({ service: x.service, enabled: () => enabled });
  await assert.rejects(handle(message), { message: 'purchase_processing_disabled' });
  assert.equal(x.store.records.size, 0);
  enabled = true;
  await handle(message);
  assert.equal(x.store.records.get(ledgerId(TOKEN)).state, 'revoked');
  assert.equal(x.play.acks, 0);
});

test('incomplete Play response after ack failure retains the newly persisted acknowledgement work', async () => {
  const x = setup();
  const ack = x.play.acknowledge.bind(x.play);
  x.play.acknowledge = async () => {
    x.play.value.acknowledgementState = 'ACKNOWLEDGEMENT_STATE_UNSPECIFIED';
    throw new Error('synthetic acknowledgement outage');
  };
  const response = await x.service.verify(TOKEN);
  assert.equal(response.status, 'unavailable');
  assert.equal(response.retryAfterSeconds, 60);
  assert.equal(x.store.records.get(ledgerId(TOKEN)).ackPending, true);
  assert.ok(x.store.records.get(ledgerId(TOKEN)).grantedAt);
  x.play.value.acknowledgementState = 'ACKNOWLEDGEMENT_STATE_PENDING';
  x.play.acknowledge = ack;
  x.advance(60_000);
  assert.deepEqual(await x.service.reconcile(), { count: 1, unavailable: 0 });
  assert.equal(x.store.records.get(ledgerId(TOKEN)).ackPending, false);
});

test('RTDN retries transient failures with sanitized errors and ignores unrelated messages', async () => {
  const data = { version: '1.0', packageName: PACKAGE,
    oneTimeProductNotification: { notificationType: 1, sku: PRODUCT, purchaseToken: TOKEN } };
  const message = { data: Buffer.from(JSON.stringify(data)).toString('base64'), json: data };
  for (const status of ['pending', 'unavailable']) {
    const handle = createNotificationHandler({ enabled: () => true,
      service: { verify: async () => ({ status }) } });
    await assert.rejects(handle(message), { message: 'purchase_recheck_required' });
  }
  const handle = createNotificationHandler({ enabled: () => true,
    service: { verify: async () => { throw new Error(TOKEN); } } });
  await assert.rejects(handle(message), (error) => {
    assert.equal(error.message, 'purchase_recheck_required');
    assert.ok(!error.stack.includes(TOKEN)); return true;
  });
  const logs = [];
  const disabled = createNotificationHandler({ enabled: () => false, service: {}, log: (event) => logs.push(event) });
  await disabled({ data: 'e30=', json: { ...data, packageName: 'other.app' } });
  await disabled({ data: 'e30=', json: { version: '1.0', packageName: PACKAGE, testNotification: {} } });
  await disabled({ data: 'e30=', get json() { throw new Error(TOKEN); } });
  assert.deepEqual(logs, ['notification_malformed']);
});

test('a scoped Play Console test notification records only a delivery marker without touching purchases', async () => {
  const events = [];
  const handle = createNotificationHandler({
    enabled: () => false, service: {}, log: (...args) => events.push(args),
  });
  const sample = { version: '1.0', packageName: PACKAGE, testNotification: { version: '1.0' } };
  for (const json of [sample, { ...sample, packageName: 'other.app' },
    { ...sample, testNotification: {} }, { ...sample, voidedPurchaseNotification: { purchaseToken: TOKEN } }]) {
    await handle({ data: Buffer.from(JSON.stringify(json)).toString('base64'), json });
  }
  assert.deepEqual(events, [['play_test_notification_received']]);
});

test('store lookup failures never revoke a previously granted purchase', async () => {
  const x = setup();
  await x.service.verify(TOKEN);
  for (const kind of ['invalid_token', 'unavailable']) {
    x.play.get = async () => { throw new PlayError(kind); };
    assert.equal((await x.service.verify(TOKEN)).status, 'unavailable');
    assert.ok(x.store.records.get(ledgerId(TOKEN)).grantedAt);
  }
  const fresh = setup();
  fresh.play.get = async () => { throw new PlayError('invalid_token'); };
  assert.equal((await fresh.service.verify(TOKEN)).status, 'rejected');
  assert.equal(fresh.play.acks, 0);
});

test('overlapping verification has one lease owner and never reads stale cached valid as authority', async () => {
  const x = setup();
  let resume;
  const gate = new Promise((resolve) => { resume = resolve; });
  x.play.get = async () => { await gate; return purchase(); };
  const first = x.service.verify(TOKEN);
  await new Promise((resolve) => setImmediate(resolve));
  assert.equal((await x.service.verify(TOKEN)).status, 'unavailable');
  resume();
  assert.equal((await first).status, 'valid');
  assert.equal(x.play.acks, 1);
});

test('expired process lease recovers, and old writer cannot overwrite new authoritative revocation', async () => {
  const x = setup();
  const id = ledgerId(TOKEN);
  await x.store.claim(id, TOKEN, 'dead-process', 100_000, LEASE_MS);
  x.advance(LEASE_MS + 1);
  x.play.value.purchaseStateContext.purchaseState = 'CANCELLED';
  assert.equal((await x.service.verify(TOKEN)).status, 'revoked');
  assert.equal(await x.store.updateOwned(id, 'dead-process', { state: 'valid' }), false);
});

test('failure to durably record delivery prevents acknowledgment', async () => {
  const x = setup();
  x.store.updateOwned = async () => { throw new Error('db unavailable'); };
  assert.equal((await x.service.verify(TOKEN)).status, 'unavailable');
  assert.equal(x.play.acks, 0);
});

test('daily reconciliation detects refunds even without another app launch', async () => {
  const x = setup();
  await x.service.verify(TOKEN);
  x.play.value.productLineItem[0].productOfferDetails.refundableQuantity = 0;
  x.advance(DAY_MS);
  assert.equal((await x.service.reconcile()).count, 1);
  assert.equal(x.store.records.get(ledgerId(TOKEN)).state, 'revoked');
});

test('RTDN parsing restricts package, product and notification kind; never trusts RTDN grant state', () => {
  const event = { version: '1.0', packageName: PACKAGE,
    oneTimeProductNotification: { notificationType: 1, sku: PRODUCT, purchaseToken: TOKEN } };
  assert.equal(notificationToken(event), TOKEN);
  assert.equal(notificationToken({ ...event, packageName: 'another.app' }), null);
  // The abandoned draft package cannot deliver events to the new app's ledger.
  assert.equal(notificationToken({ ...event, packageName: 'com.mellowtock.pocketmayhem' }), null);
  assert.equal(notificationToken({ ...event, oneTimeProductNotification: { ...event.oneTimeProductNotification, sku: 'other' } }), null);
  assert.equal(notificationToken({ version: '1.0', packageName: PACKAGE, testNotification: {} }), null);
  assert.equal(notificationToken({ version: '1.0', packageName: PACKAGE,
    voidedPurchaseNotification: { productType: 2, purchaseToken: TOKEN } }), TOKEN);
});

test('HTTP disabled, invalid, oversized and unauthenticated App Check requests never call Play', async () => {
  let calls = 0;
  const make = (options = {}) => createHttpHandler({ service: { verify: async () => { calls++; } },
    limiter: async () => true, enabled: () => true, ...options });
  const cases = [
    [make({ enabled: () => false }), request(validBody()), 503],
    [make(), request(validBody(), { method: 'GET' }), 405],
    [make(), request(validBody(), { originalUrl: '/?token=bad' }), 400],
    [make(), request(validBody(), { is: () => false }), 415],
    [make(), request(validBody(), { rawBody: Buffer.alloc(MAX_BODY_BYTES + 1) }), 413],
    [make(), request({ ...validBody(), source: 'app_store' }), 400],
    [make({ requireAppCheck: () => true, checkApp: async () => false }), request(validBody()), 401],
    [make({ limiter: async () => false }), request(validBody()), 429],
    [make({ limiter: async () => { throw new Error('db'); } }), request(validBody()), 503],
  ];
  for (const [handler, req, code] of cases) {
    const res = response(); await handler(req, res);
    assert.equal(res.code, code); assert.notEqual(res.body.status, 'valid');
    assert.equal(res.headers['Cache-Control'], 'no-store');
  }
  assert.equal(calls, 0);
});

test('HTTP returns Flutter-compatible valid result; logs never contain purchase evidence', async () => {
  const x = setup();
  const handler = createHttpHandler({ service: x.service, limiter: async () => true, enabled: () => true });
  const res = response(); await handler(request(validBody()), res);
  assert.equal(res.code, 200);
  assert.deepEqual(res.body, { status: 'valid', productId: PRODUCT, entitlement: 'remove_ads' });
  assert.ok(!JSON.stringify(x.logs).includes(TOKEN));
});
