import { createHash, randomUUID } from 'node:crypto';

export const PACKAGE = 'com.mellowtock.games.pocketmayhem';
export const PRODUCT = 'pocket_mayhem_remove_ads';
export const MAX_BODY_BYTES = 16 * 1024;
export const LEASE_MS = 60_000;
export const DAY_MS = 86_400_000;

export function result(status, retryAfterSeconds) {
  return {
    status, productId: PRODUCT, entitlement: 'remove_ads',
    ...(retryAfterSeconds ? { retryAfterSeconds } : {}),
  };
}

export function tokenAllowed(token) {
  return typeof token === 'string' && token.length >= 16 && token.length <= 4096 &&
    !/[\s\x00-\x1f\x7f]/u.test(token);
}

export function parseRequest(body) {
  if (!body || Array.isArray(body) || typeof body !== 'object' ||
      body.schemaVersion !== 1 || body.source !== 'google_play' ||
      body.productId !== PRODUCT || !tokenAllowed(body.verificationData)) return null;
  // Client order IDs and package claims are not evidence. Reject extra fields,
  // but permit the existing Flutter client's optional purchaseId for compatibility.
  if (Object.keys(body).some((key) => ![
    'schemaVersion', 'source', 'productId', 'verificationData', 'purchaseId',
  ].includes(key))) return null;
  if (body.purchaseId != null &&
      (typeof body.purchaseId !== 'string' || body.purchaseId.length > 256)) return null;
  return body.verificationData;
}

export function ledgerId(token) {
  return createHash('sha256').update(`${PACKAGE}\n${PRODUCT}\n${token}`).digest('hex');
}

/** Fail closed on missing/new/unknown store fields. Never accept client state. */
export function classifyPurchase(purchase, { allowTest = false } = {}) {
  if (!purchase || typeof purchase !== 'object') return 'unavailable';
  const items = purchase.productLineItem;
  if (!Array.isArray(items) || items.length !== 1 || items[0]?.productId !== PRODUCT) {
    return 'rejected';
  }
  if (purchase.testPurchaseContext && !allowTest) return 'rejected';
  const state = purchase.purchaseStateContext?.purchaseState;
  if (state === 'CANCELLED') return 'revoked';
  if (state === 'PENDING') return 'pending';
  if (state !== 'PURCHASED') return 'unavailable';
  const offer = items[0].productOfferDetails;
  if (!offer || offer.quantity !== 1 || offer.rentOfferDetails || offer.preorderOfferDetails) return 'rejected';
  if (offer.refundableQuantity === 0) return 'revoked';
  if (offer.refundableQuantity !== 1) return 'unavailable';
  if (offer.consumptionState === 'CONSUMPTION_STATE_CONSUMED') return 'rejected';
  if (offer.consumptionState !== 'CONSUMPTION_STATE_YET_TO_BE_CONSUMED') return 'unavailable';
  if (!['ACKNOWLEDGEMENT_STATE_PENDING', 'ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED']
    .includes(purchase.acknowledgementState)) return 'unavailable';
  return 'purchased';
}

/** Durable token leases serialize HTTP, RTDN and reconciliation work. */
export class PurchaseService {
  constructor({ store, play, allowTest = false, clock = Date.now, log = () => {} }) {
    Object.assign(this, { store, play, allowTest, clock, log });
  }

  async verify(token, { trustedFullVoid = false } = {}) {
    const id = ledgerId(token);
    const leaseId = randomUUID();
    const now = this.clock();
    const previous = await this.store.claim(id, token, leaseId, now, LEASE_MS);
    if (!previous) return result('unavailable', 5);
    try {
      // Store-confirmed refund is final for this single-use purchase token.
      // An IAM-authenticated full-void notification must win even when it
      // arrives BEFORE the first client/RTDN purchase grant. The lookup may
      // briefly lag the refund; record a tombstone instead of acknowledging it.
      // This signal only denies entitlement; it can never validate a product.
      if (trustedFullVoid || previous.revokedAt || previous.state === 'revoked') {
        return await this.finish(id, leaseId, previous, 'revoked', now);
      }
      let purchase;
      try {
        purchase = await this.play.get(token);
      } catch (error) {
        // A missing/expired token is not affirmative evidence that a previously
        // verified owner was refunded. Preserve uncertainty until store evidence.
        const status = error?.kind === 'invalid_token' && !previous.grantedAt
          ? 'rejected' : 'unavailable';
        return await this.finish(id, leaseId, previous, status, now);
      }
      let status = classifyPurchase(purchase, { allowTest: this.allowTest });
      // A refunded token cannot be reactivated by a delayed/stale store response.
      if (previous.state === 'revoked') status = 'revoked';
      if (status !== 'purchased') return await this.finish(id, leaseId, previous, status, now);

      // Persist delivery and unfinished ack BEFORE the non-idempotent boundary.
      // A crash here is recovered by the scheduler or the next restore/RTDN.
      const grantedAt = previous.grantedAt || now;
      const granted = await this.store.updateOwned(id, leaseId, {
        state: 'ack_pending', grantedAt, nextCheckAt: now,
        updatedAt: now, ackPending: true,
      });
      if (!granted) return result('unavailable', 5);
      if (purchase.acknowledgementState !== 'ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED') {
        try {
          await this.play.acknowledge(token);
        } catch {
          // The response may have been lost, or another client may have acked.
          // Requery the authority; an ack HTTP error never means success.
          try {
            purchase = await this.play.get(token);
            status = classifyPurchase(purchase, { allowTest: this.allowTest });
            if (status !== 'purchased') {
              // This attempt already persisted ackPending. An incomplete
              // recheck must preserve that work just like a lookup outage.
              return await this.finish(id, leaseId,
                { ...previous, grantedAt, ackPending: true }, status, now);
            }
            if (purchase.acknowledgementState !== 'ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED') {
              return await this.finish(id, leaseId, { ...previous, grantedAt }, 'unavailable', now, true);
            }
          } catch {
            return await this.finish(id, leaseId, { ...previous, grantedAt }, 'unavailable', now, true);
          }
        }
      }
      return await this.finish(id, leaseId, { ...previous, grantedAt }, 'valid', now);
    } catch {
      // No exception payload: HTTP library errors can contain tokens in URLs.
      this.log('verification_failed');
      // Leave the durable lease/nextCheckAt work recoverable after a DB outage.
      return result('unavailable', 60);
    }
  }

  async finish(id, leaseId, previous, status, now, ackPending) {
    // A failed lookup cannot prove an earlier acknowledgement succeeded.
    // Preserve this work across outages and expired process leases.
    const outstandingAck = status === 'unavailable' &&
      (ackPending ?? previous.ackPending === true);
    const failures = status === 'unavailable' ? (previous.failures || 0) + 1 : 0;
    const delay = status === 'unavailable'
      ? outstandingAck ? 60_000
        : Math.min(6 * 60 * 60_000, 60_000 * 2 ** Math.min(failures - 1, 9))
      : status === 'pending' ? 5 * 60_000
      : status === 'valid' ? DAY_MS : null;
    const updated = await this.store.updateOwned(id, leaseId, {
      state: status, ackPending: outstandingAck, failures, checkedAt: now, updatedAt: now,
      grantedAt: previous.grantedAt || null,
      revokedAt: status === 'revoked' ? (previous.revokedAt || now) : (previous.revokedAt || null),
      nextCheckAt: delay === null ? null : now + delay,
      ...(status === 'rejected' || status === 'revoked' ? { token: null } : {}),
      leaseId: null, leaseUntil: 0,
    });
    if (!updated) return result('unavailable', 5);
    this.log(`verification_${status}`);
    return result(status === 'pending' ? 'pending' : status,
      status === 'unavailable' || status === 'pending' ? Math.ceil(delay / 1000) : undefined);
  }

  async reconcile(limit = 100, maxDurationMs = 240_000) {
    const deadline = this.clock() + maxDurationMs;
    const due = await this.store.due(this.clock(), limit);
    let unavailable = 0;
    let count = 0;
    // Bounded sequential work protects Play quota and avoids stampeding retries.
    for (const item of due) {
      if (this.clock() >= deadline) break;
      const response = await this.verify(item.token);
      count++;
      if (response.status === 'unavailable') unavailable++;
    }
    this.log('reconciliation_complete', { count, unavailable, fetched: due.length });
    return { count, unavailable };
  }
}

/** Pub/Sub is authenticated by the managed trigger; RTDN itself never grants. */
export function notificationToken(data) {
  if (!data || data.packageName !== PACKAGE || data.version !== '1.0') return null;
  const oneTime = data.oneTimeProductNotification;
  const voided = data.voidedPurchaseNotification;
  if (oneTime && voided) return null;
  if (oneTime && oneTime.sku === PRODUCT && [1, 2].includes(oneTime.notificationType) &&
      tokenAllowed(oneTime.purchaseToken)) return oneTime.purchaseToken;
  if (voided && voided.productType === 2 && tokenAllowed(voided.purchaseToken)) {
    return voided.purchaseToken;
  }
  return null;
}

export function isFullVoid(data) {
  return notificationToken(data) !== null &&
    data.voidedPurchaseNotification?.productType === 2 &&
    data.voidedPurchaseNotification?.refundType === 1;
}

/** Only used by the IAM-authenticated Pub/Sub trigger, never a public route. */
export function createNotificationHandler({ service, enabled, log = () => {} }) {
  return async (message) => {
    const raw = message?.data;
    if (typeof raw !== 'string') { log('notification_malformed'); return; }
    if (Buffer.byteLength(raw, 'base64') > MAX_BODY_BYTES) {
      log('notification_oversized'); return;
    }
    let data;
    try { data = message.json; } catch { log('notification_malformed'); return; }
    if (data?.testNotification) {
      if (data.packageName === PACKAGE && data.version === '1.0' &&
          data.testNotification.version === '1.0' && !data.oneTimeProductNotification &&
          !data.voidedPurchaseNotification && !data.subscriptionNotification) {
        log('play_test_notification_received');
      }
      return;
    }
    const token = notificationToken(data);
    if (!token) return;
    // Returning success while disabled would permanently discard a refund.
    // Retain recognized events through managed retries, subject to Pub/Sub's
    // finite retention window; unrelated/test notifications need no retry.
    if (!enabled()) throw new Error('purchase_processing_disabled');
    let response;
    try { response = await service.verify(token, { trustedFullVoid: isFullVoid(data) }); }
    catch { throw new Error('purchase_recheck_required'); }
    if (['unavailable', 'pending'].includes(response.status)) {
      throw new Error('purchase_recheck_required');
    }
  };
}

export function createHttpHandler({ service, limiter, enabled, requireAppCheck = () => false,
  checkApp = async () => false, log = () => {} }) {
  return async (req, res) => {
    res.set('Cache-Control', 'no-store');
    res.set('X-Content-Type-Options', 'nosniff');
    if (req.method !== 'POST') return res.status(405).set('Allow', 'POST').json(result('rejected'));
    if (req.originalUrl && req.originalUrl.includes('?')) return res.status(400).json(result('rejected'));
    if (!enabled()) return res.status(503).json(result('unavailable', 60));
    if (!req.is('application/json')) return res.status(415).json(result('rejected'));
    if (!req.rawBody || req.rawBody.length > MAX_BODY_BYTES) return res.status(413).json(result('rejected'));
    const token = parseRequest(req.body);
    if (!token) return res.status(400).json(result('rejected'));
    try {
      if (requireAppCheck() && !(await checkApp(req.get('X-Firebase-AppCheck')))) {
        return res.status(401).json(result('unavailable'));
      }
      if (!(await limiter(req.ip || 'unknown', ledgerId(token)))) {
        return res.status(429).set('Retry-After', '60').json(result('unavailable', 60));
      }
      const response = await service.verify(token);
      return res.status(200).json(response);
    } catch {
      log('request_failed');
      return res.status(503).json(result('unavailable', 60));
    }
  };
}
