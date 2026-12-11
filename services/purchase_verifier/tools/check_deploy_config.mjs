import { readFile, readdir } from 'node:fs/promises';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { PACKAGE, PRODUCT } from '../src/core.mjs';

export const PROJECT = 'mellowtock';
export const RUNTIME_ACCOUNT = 'purchase-verifier@mellowtock.iam.gserviceaccount.com';
const ENV_FILE = `.env.${PROJECT}`;
const SETTINGS = new Set([
  'PURCHASE_SERVICE_ENABLED', 'PURCHASE_ALLOW_TEST', 'PURCHASE_REQUIRE_APP_CHECK',
  'PURCHASE_SERVICE_ACCOUNT',
]);
const MODES = {
  disabled: { enabled: 'false', allowTest: 'false' },
  'license-test': { enabled: 'true', allowTest: 'true' },
  production: { enabled: 'true', allowTest: 'false' },
};

// Deliberately smaller than general dotenv: no interpolation, shell commands,
// multiline values or duplicate/unknown settings. Never include input in errors.
export function parseDeploymentEnv(text) {
  if (typeof text !== 'string' || Buffer.byteLength(text) > 16 * 1024) {
    throw new Error('Deployment environment file is missing or oversized.');
  }
  const values = {};
  for (const [index, line] of text.split(/\r?\n/u).entries()) {
    const trimmed = line.trim();
    if (!trimmed || trimmed.startsWith('#')) continue;
    const match = /^([A-Z][A-Z0-9_]*)\s*=\s*(?:"([^"\r\n]*)"|'([^'\r\n]*)'|([^#\s]*))\s*(?:#.*)?$/u.exec(trimmed);
    if (!match || !SETTINGS.has(match[1]) || Object.hasOwn(values, match[1])) {
      throw new Error(`Unsupported or duplicate deployment setting at line ${index + 1}.`);
    }
    const value = match[2] ?? match[3] ?? match[4];
    if (/[\x00-\x1f\x7f$`]/u.test(value)) {
      throw new Error(`Unsupported deployment value at line ${index + 1}.`);
    }
    values[match[1]] = value;
  }
  return values;
}

export function validateDeployment({ project, mode, values, otherEnvFiles = [], inherited = {},
  packageName = PACKAGE, productId = PRODUCT }) {
  if (project !== PROJECT) throw new Error('Deployment project must be mellowtock.');
  if (!Object.hasOwn(MODES, mode ?? '')) {
    throw new Error('Set PURCHASE_DEPLOY_MODE to disabled, license-test or production explicitly.');
  }
  if (packageName !== 'com.mellowtock.games.pocketmayhem' || productId !== 'pocket_mayhem_remove_ads') {
    throw new Error('The purchase-service package/product allowlist does not match Pocket Mayhem.');
  }
  if (otherEnvFiles.length) {
    throw new Error('Use only .env.mellowtock; remove or relocate competing .env configuration files.');
  }
  if (Object.keys(inherited).some((key) => key.startsWith('PURCHASE_') && key !== 'PURCHASE_DEPLOY_MODE')) {
    throw new Error('Remove PURCHASE_* shell overrides; use the explicit environment file and Secret Manager.');
  }
  if (!values || Object.keys(values).length !== SETTINGS.size ||
      Object.keys(values).some((key) => !SETTINGS.has(key))) {
    throw new Error('The environment file must contain exactly the four documented nonsecret settings.');
  }
  if (values.PURCHASE_SERVICE_ACCOUNT !== RUNTIME_ACCOUNT) {
    throw new Error('Use the dedicated purchase-verifier runtime account, not a default or broad identity.');
  }
  if (values.PURCHASE_REQUIRE_APP_CHECK !== 'false') {
    throw new Error('App Check enforcement is unsupported until the client sends validated App Check tokens.');
  }
  const expected = MODES[mode];
  if (values.PURCHASE_SERVICE_ENABLED !== expected.enabled || values.PURCHASE_ALLOW_TEST !== expected.allowTest) {
    throw new Error('Service/test flags do not match the explicitly selected deployment mode.');
  }
  return { project: PROJECT, mode, package: packageName, product: productId, runtimeAccount: RUNTIME_ACCOUNT };
}

export async function inspectDeployment({ root, project, mode, inherited = process.env }) {
  let entries;
  let text;
  try {
    entries = await readdir(root);
    text = await readFile(resolve(root, ENV_FILE), 'utf8');
  } catch {
    throw new Error('Create the documented .env.mellowtock file before deployment; no cloud operation was performed.');
  }
  const otherEnvFiles = entries.filter((name) =>
    (name === '.env' || name.startsWith('.env.')) && ![ENV_FILE, '.env.example'].includes(name));
  return validateDeployment({ project, mode, values: parseDeploymentEnv(text), otherEnvFiles, inherited });
}

export async function main(argv = process.argv.slice(2), inherited = process.env) {
  const args = {};
  for (let i = 0; i < argv.length; i += 2) {
    if (!['--project', '--mode'].includes(argv[i]) || !argv[i + 1] || Object.hasOwn(args, argv[i])) {
      throw new Error('Usage: node tools/check_deploy_config.mjs --project mellowtock --mode disabled|license-test|production');
    }
    args[argv[i]] = argv[i + 1];
  }
  const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
  const result = await inspectDeployment({ root, project: args['--project'],
    mode: args['--mode'] ?? inherited.PURCHASE_DEPLOY_MODE, inherited });
  console.log(JSON.stringify({ ...result, localConfiguration: 'passed',
    cloudReadiness: 'not_checked', storeAcceptance: 'not_checked' }));
  return result;
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  main().catch((error) => {
    // Every exposed message above is fixed text/line number, never a value or path.
    console.error(error.message);
    process.exitCode = 1;
  });
}
