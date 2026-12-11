import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtemp, writeFile, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { parseDeploymentEnv, validateDeployment, inspectDeployment, RUNTIME_ACCOUNT } from '../tools/check_deploy_config.mjs';

const values = (enabled = 'false', allowTest = 'false') => ({
  PURCHASE_SERVICE_ENABLED: enabled,
  PURCHASE_ALLOW_TEST: allowTest,
  PURCHASE_REQUIRE_APP_CHECK: 'false',
  PURCHASE_SERVICE_ACCOUNT: RUNTIME_ACCOUNT,
});
const check = (extra = {}) => validateDeployment({ project: 'mellowtock', mode: 'disabled', values: values(), ...extra });
const encode = (value) => Object.entries(value).map(([key, value]) => `${key}=${value}`).join('\n');

test('deploy preflight accepts only explicit disabled, license-test and real-purchase modes', () => {
  for (const [mode, enabled, allowTest] of [
    ['disabled', 'false', 'false'], ['license-test', 'true', 'true'], ['production', 'true', 'false'],
  ]) assert.equal(check({ mode, values: values(enabled, allowTest) }).mode, mode);
  for (const extra of [
    { mode: undefined }, { mode: 'preview' }, { mode: 'toString' },
    { project: 'other-project' }, { packageName: 'com.mellowtock.games.tidytuck' },
    { productId: 'another_remove_ads' },
    { mode: 'production', values: values('true', 'true') },
    { mode: 'license-test', values: values('true', 'false') },
    { values: values('true', 'false') }, { values: values('false', 'true') },
  ]) assert.throws(() => check(extra));
});

test('deploy preflight prevents broad runtime accounts and unsupported client App Check enforcement', () => {
  for (const settings of [
    { ...values(), PURCHASE_SERVICE_ACCOUNT: '606932787459-compute@developer.gserviceaccount.com' },
    { ...values(), PURCHASE_REQUIRE_APP_CHECK: 'true' },
    { ...values(), PURCHASE_SERVICE_ENABLED: 'FALSE' },
    { ...values(), PURCHASE_ALLOW_TEST: '' },
    { PURCHASE_SERVICE_ACCOUNT: RUNTIME_ACCOUNT },
  ]) assert.throws(() => check({ values: settings }));
});

test('deploy parser rejects secret/unknown/duplicate/interpolated values without revealing them', () => {
  assert.deepEqual(parseDeploymentEnv(`# config\n${encode(values())}\n`), values());
  assert.deepEqual(parseDeploymentEnv(encode(values()).replace('=false', '="false" # allowed comment')), values());
  const privateText = 'private-value-must-not-be-printed';
  for (const input of [
    `${encode(values())}\nPURCHASE_RATE_LIMIT_SALT=${privateText}`,
    `${encode(values())}\nUNEXPECTED=${privateText}`,
    `${encode(values())}\nPURCHASE_ALLOW_TEST=${privateText}`,
    `PURCHASE_SERVICE_ACCOUNT="\n${privateText}"`,
    'PURCHASE_SERVICE_ACCOUNT=${PRIVATE_SECRET}',
    'PURCHASE_SERVICE_ACCOUNT=`read-private-file`',
    privateText.repeat(1000),
  ]) assert.throws(() => parseDeploymentEnv(input), (error) => !error.message.includes(privateText));
});

test('deploy preflight rejects competing files and inherited purchase overrides', () => {
  for (const extra of [
    { otherEnvFiles: ['.env'] }, { otherEnvFiles: ['.env.production'] },
    { inherited: { PURCHASE_ALLOW_TEST: 'true' } },
    { inherited: { PURCHASE_RATE_LIMIT_SALT: 'private-salt' } },
  ]) assert.throws(() => check(extra));
  assert.equal(check({ inherited: { PURCHASE_DEPLOY_MODE: 'disabled', PATH: '/usr/bin' } }).mode, 'disabled');
});

test('local inspection requires the exact file and rejects base-env overrides without networking', async () => {
  const root = await mkdtemp(join(tmpdir(), 'purchase-deploy-'));
  try {
    const options = { root, project: 'mellowtock', mode: 'disabled', inherited: {} };
    await assert.rejects(inspectDeployment(options), /Create the documented/);
    await writeFile(join(root, '.env.mellowtock'), encode(values()));
    await writeFile(join(root, '.env.example'), encode(values()));
    assert.equal((await inspectDeployment(options)).mode, 'disabled');
    await writeFile(join(root, '.env'), 'PURCHASE_ALLOW_TEST=true');
    await assert.rejects(inspectDeployment(options), /competing/);
  } finally { await rm(root, { recursive: true, force: true }); }
});
