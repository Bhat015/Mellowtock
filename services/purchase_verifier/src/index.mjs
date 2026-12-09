import { initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { getAppCheck } from 'firebase-admin/app-check';
import { setGlobalOptions } from 'firebase-functions/v2';
import { onRequest } from 'firebase-functions/v2/https';
import { onMessagePublished } from 'firebase-functions/v2/pubsub';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { defineBoolean, defineSecret, defineString } from 'firebase-functions/params';
import { info, warn } from 'firebase-functions/logger';
import { createHttpHandler, isFullVoid, MAX_BODY_BYTES, notificationToken, PurchaseService } from './core.mjs';
import { GooglePlay } from './google-play.mjs';
import { FirestoreStore } from './firestore-store.mjs';

const enabled = defineBoolean('PURCHASE_SERVICE_ENABLED', { default: false });
const allowTest = defineBoolean('PURCHASE_ALLOW_TEST', { default: false });
const requireAppCheck = defineBoolean('PURCHASE_REQUIRE_APP_CHECK', { default: false });
const serviceAccount = defineString('PURCHASE_SERVICE_ACCOUNT', {
  default: 'purchase-verifier@mellowtock.iam.gserviceaccount.com',
});
const rateSalt = defineSecret('PURCHASE_RATE_LIMIT_SALT');

initializeApp();
setGlobalOptions({
  region: 'asia-south1', serviceAccount,
  memory: '256MiB', minInstances: 0, maxInstances: 1,
  concurrency: 10, timeoutSeconds: 30,
});
const store = new FirestoreStore(getFirestore());
const play = new GooglePlay();
// Only allow enumerated messages/counts. No requests, tokens, IDs or exception objects.
const log = (event, fields = {}) => info(event, fields);
const service = () => new PurchaseService({ store, play, allowTest: allowTest.value(), log });

export const verifyPurchase = onRequest({ invoker: 'public', secrets: [rateSalt], cors: false },
  (req, res) => createHttpHandler({
    service: service(), enabled: () => enabled.value(),
    requireAppCheck: () => requireAppCheck.value(), log,
    limiter: (ip, id) => store.rateLimit(ip, id, rateSalt.value()),
    checkApp: async (token) => {
      if (!token || token.length > 8192) return false;
      try { await getAppCheck().verifyToken(token); return true; } catch { return false; }
    },
  })(req, res));

// Managed Pub/Sub/Eventarc authentication: never expose a second public HTTP
// handler that accepts arbitrary RTDN JSON. Only Play may publish to this topic.
export const playPurchaseNotification = onMessagePublished({
  topic: 'pocket-mayhem-play-purchases', retry: true,
}, async (event) => {
  if (!enabled.value()) return;
  let data;
  if (Buffer.byteLength(event.data.message.data || '', 'base64') > MAX_BODY_BYTES) {
    warn('notification_oversized'); return;
  }
  try { data = event.data.message.json; } catch { warn('notification_malformed'); return; }
  const token = notificationToken(data);
  if (!token) return;
  let response;
  try {
    response = await service().verify(token, { trustedFullVoid: isFullVoid(data) });
  } catch { throw new Error('purchase_recheck_required'); }
  if (['unavailable', 'pending'].includes(response.status)) {
    // A sanitized exception requests managed retry; never attach the event.
    throw new Error('purchase_recheck_required');
  }
});

export const reconcilePurchases = onSchedule({
  schedule: 'every 15 minutes', timeZone: 'UTC',
  timeoutSeconds: 540, concurrency: 1, retryCount: 3,
}, async () => {
  if (!enabled.value()) return;
  try { await service().reconcile(100); } catch { throw new Error('purchase_reconciliation_failed'); }
});
