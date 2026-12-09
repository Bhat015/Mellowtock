import { PRODUCT } from '../src/core.mjs';

export const TOKEN = 'synthetic-test-token-0000000001';

export function purchase(overrides = {}) {
  return {
    productLineItem: [{
      productId: PRODUCT,
      productOfferDetails: {
        quantity: 1, refundableQuantity: 1,
        consumptionState: 'CONSUMPTION_STATE_YET_TO_BE_CONSUMED',
      },
    }],
    purchaseStateContext: { purchaseState: 'PURCHASED' },
    acknowledgementState: 'ACKNOWLEDGEMENT_STATE_PENDING',
    ...overrides,
  };
}

// Test-only deterministic persistence adapter. Production always uses Firestore.
export class MemoryStore {
  records = new Map();
  events = [];
  async claim(id, token, leaseId, now, leaseMs) {
    const previous = this.records.get(id) || {};
    if ((previous.leaseUntil || 0) > now) return null;
    this.records.set(id, { ...previous, token, leaseId, leaseUntil: now + leaseMs, nextCheckAt: now + leaseMs });
    return structuredClone(previous);
  }
  async updateOwned(id, leaseId, update) {
    const previous = this.records.get(id);
    if (!previous || previous.leaseId !== leaseId) return false;
    this.events.push(structuredClone(update));
    this.records.set(id, { ...previous, ...update });
    return true;
  }
  async due(now, limit) {
    return [...this.records.values()].filter((item) => item.nextCheckAt > 0 && item.nextCheckAt <= now)
      .sort((a, b) => a.nextCheckAt - b.nextCheckAt).slice(0, limit);
  }
}

export function fakePlay(initial = purchase()) {
  return {
    value: initial, gets: 0, acks: 0,
    async get() { this.gets++; return structuredClone(this.value); },
    async acknowledge() { this.acks++; this.value.acknowledgementState = 'ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED'; },
  };
}

export function request(body, overrides = {}) {
  return {
    method: 'POST', originalUrl: '/', ip: '192.0.2.1', body,
    rawBody: Buffer.from(JSON.stringify(body)),
    is: (type) => type === 'application/json', get: () => undefined,
    ...overrides,
  };
}

export function response() {
  return {
    code: 200, headers: {}, body: null,
    status(code) { this.code = code; return this; },
    set(name, value) { this.headers[name] = value; return this; },
    json(body) { this.body = body; return this; },
  };
}

export const validBody = () => ({
  schemaVersion: 1, source: 'google_play', productId: PRODUCT,
  purchaseId: null, verificationData: TOKEN,
});
