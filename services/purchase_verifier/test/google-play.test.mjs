import test from 'node:test';
import assert from 'node:assert/strict';
import { GooglePlay, PlayError } from '../src/google-play.mjs';
import { PACKAGE, PRODUCT } from '../src/core.mjs';

test('adapter fixes package/product, encodes token, disables redirects/retries and bounds requests', async () => {
  const calls = [];
  const play = new GooglePlay({ getClient: async () => ({ request: async (options) => {
    calls.push(options); return { data: { synthetic: true } };
  } }) });
  await play.get('test/token?not-a-real-token');
  await play.acknowledge('test/token?not-a-real-token');
  assert.equal(calls[0].url, `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${PACKAGE}/purchases/productsv2/tokens/test%2Ftoken%3Fnot-a-real-token`);
  assert.ok(calls[1].url.includes(`/products/${PRODUCT}/tokens/`));
  assert.equal(calls[1].method, 'POST'); assert.deepEqual(calls[1].data, {});
  assert.equal(calls[0].timeout, 2500); assert.equal(calls[0].retry, false);
  assert.equal(calls[0].maxRedirects, 0);
});

test('adapter classifies API errors without leaking token URLs, response data or credentials', async () => {
  for (const code of [400, 401, 403, 404, 410, 429, 500, undefined]) {
    const play = new GooglePlay({ getClient: async () => ({ request: async () => {
      const error = new Error('private-purchase-token');
      error.response = { status: code, data: 'private-purchase-token' }; throw error;
    } }) });
    await assert.rejects(() => play.get('private-purchase-token'), (error) => {
      assert.ok(error instanceof PlayError);
      assert.equal(error.kind, [400, 404, 410].includes(code) ? 'invalid_token' : 'unavailable');
      assert.ok(!JSON.stringify(error).includes('private-purchase-token'));
      assert.ok(!error.stack.includes('private-purchase-token'));
      return true;
    });
  }
});
