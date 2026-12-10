import test from 'node:test';
import assert from 'node:assert/strict';
import { probeEndpoint } from '../tools/probe_endpoint.mjs';

test('deployment probe sends no valid purchase or receipt and prevents redirects', async () => {
  for (const state of ['enabled', 'disabled']) {
    const requests = [];
    const result = await probeEndpoint('https://verifier.example/verifyPurchase', state, async (_, options) => {
      requests.push(options);
      return new Response(null, {
        status: options.method === 'GET' ? 405 : state === 'enabled' ? 400 : 503,
        headers: { 'cache-control': 'no-store' },
      });
    });
    assert.deepEqual(result, { checks: 2, state });
    assert.equal(requests[0].body, undefined);
    assert.equal(requests[1].body, '{}');
    assert.ok(requests.every((request) => request.redirect === 'manual'));
  }
});

test('probe rejects credential/query URLs before networking and sanitizes network failures', async () => {
  let calls = 0;
  const transport = async () => { calls++; throw new Error('private-provider-diagnostics'); };
  for (const url of [
    'http://verifier.example', 'https://user:secret@verifier.example',
    'https://verifier.example?token=private', 'https://verifier.example#private',
  ]) await assert.rejects(probeEndpoint(url, 'enabled', transport), /HTTPS URL/);
  assert.equal(calls, 0);
  await assert.rejects(probeEndpoint('https://verifier.example', 'enabled', transport),
    /^Error: Verifier request failed; check deployment and connectivity\.$/);
});

test('probe rejects redirect, unexpected status and missing cache protection', async () => {
  for (const response of [
    new Response(null, { status: 302, headers: { 'cache-control': 'no-store' } }),
    new Response(null, { status: 200, headers: { 'cache-control': 'no-store' } }),
    new Response(null, { status: 405 }),
  ]) await assert.rejects(probeEndpoint('https://verifier.example', 'enabled', async () => response),
    /expected verifier response/);
});
