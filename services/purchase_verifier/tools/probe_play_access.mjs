// Run on Google Cloud with the verifier's attached identity. Print no customer data.
const account = 'purchase-verifier@mellowtock.iam.gserviceaccount.com';
const product = 'pocket_mayhem_remove_ads';
const play = 'https://androidpublisher.googleapis.com/androidpublisher/v3/applications/com.mellowtock.games.pocketmayhem/';
const metadata = 'http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/';
const scope = 'https://www.googleapis.com/auth/androidpublisher';

function get(url, headers) {
  return fetch(url, { headers, redirect: 'error', signal: AbortSignal.timeout(10_000) });
}

try {
  const metadataHeaders = { 'Metadata-Flavor': 'Google' };
  const identity = await get(metadata + 'email', metadataHeaders);
  if (!identity.ok || (await identity.text()).trim() !== account) throw new Error();
  const token = await get(metadata + 'token?scopes=' + encodeURIComponent(scope), metadataHeaders);
  if (!token.ok) throw new Error();
  const { access_token: credential } = await token.json();
  if (typeof credential !== 'string' || !credential) throw new Error();
  const headers = { Authorization: 'Bearer ' + credential };
  const catalog = await get(play + 'oneTimeProducts/' + product, headers);
  const item = catalog.ok ? await catalog.json() : undefined;
  const option = item?.purchaseOptions?.find(entry => entry.purchaseOptionId === 'buy');
  const availableRegions = option?.regionalPricingAndAvailabilityConfigs?.filter(
    region => region.availability === 'AVAILABLE').length ?? 0;
  const productReady = item?.productId === product && option?.state === 'ACTIVE' &&
    option.buyOption?.legacyCompatible === true && !option.buyOption.multiQuantityEnabled &&
    availableRegions > 0;

  // The field mask excludes the order records themselves.
  const orders = await get(play + 'purchases/voidedpurchases?maxResults=1&fields=pageInfo', headers);
  await orders.body?.cancel();
  console.log(JSON.stringify({ event: 'play_billing_access', catalogHttp: catalog.status,
    productReady, availableRegions, orderReadHttp: orders.status }));
  if (!productReady || !orders.ok) process.exitCode = 1;
} catch {
  console.error('Play access probe could not finish with the expected runtime identity.');
  process.exitCode = 1;
}
