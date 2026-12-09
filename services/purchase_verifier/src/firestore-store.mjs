import { createHmac } from 'node:crypto';
import { Timestamp } from 'firebase-admin/firestore';
import { PACKAGE, PRODUCT, DAY_MS } from './core.mjs';

export class FirestoreStore {
  constructor(db) { this.db = db; }

  async claim(id, token, leaseId, now, leaseMs) {
    const ref = this.db.collection('purchaseLedger').doc(id);
    return this.db.runTransaction(async (transaction) => {
      const snapshot = await transaction.get(ref);
      const previous = snapshot.exists ? snapshot.data() : {};
      if ((previous.leaseUntil || 0) > now) return null;
      if (snapshot.exists && (previous.packageName !== PACKAGE || previous.productId !== PRODUCT)) {
        throw new Error('ledger_identity_mismatch');
      }
      transaction.set(ref, {
        token, packageName: PACKAGE, productId: PRODUCT, entitlement: 'remove_ads',
        createdAt: previous.createdAt || now,
        expiresAt: previous.grantedAt ? null : Timestamp.fromMillis((previous.createdAt || now) + 30 * DAY_MS),
        leaseId, leaseUntil: now + leaseMs,
        // Every claimed token remains retryable if this process dies immediately.
        nextCheckAt: now + leaseMs, updatedAt: now,
      }, { merge: true });
      return previous;
    });
  }

  async updateOwned(id, leaseId, update) {
    const ref = this.db.collection('purchaseLedger').doc(id);
    return this.db.runTransaction(async (transaction) => {
      const snapshot = await transaction.get(ref);
      if (!snapshot.exists || snapshot.data().leaseId !== leaseId) return false;
      const expiry = ['rejected', 'revoked'].includes(update.state)
        ? Timestamp.fromMillis(update.updatedAt + 90 * DAY_MS)
        : update.grantedAt ? null : snapshot.data().expiresAt;
      transaction.update(ref, { ...update, ...(expiry !== undefined ? { expiresAt: expiry } : {}) });
      return true;
    });
  }

  async due(now, limit) {
    // Numeric range excludes terminal records with null nextCheckAt.
    const snapshot = await this.db.collection('purchaseLedger')
      .where('nextCheckAt', '>', 0).where('nextCheckAt', '<=', now)
      .orderBy('nextCheckAt').limit(limit).get();
    return snapshot.docs.map((doc) => doc.data());
  }

  async rateLimit(ip, tokenId, salt, now = Date.now()) {
    if (typeof salt !== 'string' || salt.length < 32) throw new Error('rate_salt_unconfigured');
    const bucket = Math.floor(now / 60_000);
    const day = Math.floor(now / DAY_MS);
    const ipHash = createHmac('sha256', salt).update(`${day}:${ip}`).digest('hex');
    const keys = [[`global-${bucket}`, 120], [`ip-${ipHash}-${bucket}`, 20], [`token-${tokenId}-${bucket}`, 10]];
    const refs = keys.map(([id]) => this.db.collection('verifierRateLimits').doc(id));
    return this.db.runTransaction(async (transaction) => {
      const snapshots = await transaction.getAll(...refs);
      if (snapshots.some((snapshot, i) => (snapshot.data()?.count || 0) >= keys[i][1])) return false;
      snapshots.forEach((snapshot, i) => transaction.set(refs[i], {
        count: (snapshot.data()?.count || 0) + 1,
        expiresAt: Timestamp.fromMillis(now + DAY_MS),
      }));
      return true;
    });
  }
}
