import { pathToFileURL } from 'node:url';

// This probe never supplies a purchase token or a valid verification request.
// It checks HTTP deployment wiring, not Play permissions or purchase acceptance.
export async function probeEndpoint(endpoint, expectedState, transport = fetch) {
  let url;
  try { url = new URL(endpoint); } catch { throw new Error('A valid HTTPS verifier URL is required.'); }
  if (url.protocol !== 'https:' || url.username || url.password || url.search || url.hash) {
    throw new Error('Use an HTTPS URL without credentials, a query or a fragment.');
  }
  if (!['enabled', 'disabled'].includes(expectedState)) {
    throw new Error('Expected state must be enabled or disabled.');
  }
  for (const [method, expected] of [['GET', 405], ['POST', expectedState === 'enabled' ? 400 : 503]]) {
    let response;
    try {
      response = await transport(url, {
        method, redirect: 'manual', signal: AbortSignal.timeout(15_000),
        ...(method === 'POST' ? {
          headers: { 'Content-Type': 'application/json' }, body: '{}',
        } : {}),
      });
    } catch { throw new Error('Verifier request failed; check deployment and connectivity.'); }
    if (response.status !== expected || response.headers.get('cache-control') !== 'no-store') {
      // Do not echo error response bodies, URLs, tokens or provider diagnostics.
      throw new Error(`${method} did not match the expected verifier response.`);
    }
    await response.body?.cancel();
  }
  return { checks: 2, state: expectedState };
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  try {
    const result = await probeEndpoint(process.argv[2], process.argv[3]);
    console.log(`Passed ${result.checks} HTTP checks (${result.state}). Purchase acceptance remains untested.`);
  } catch (error) {
    console.error(error.message);
    process.exitCode = 1;
  }
}
