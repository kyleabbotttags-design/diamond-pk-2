// pm2 ecosystem for poker44_diverse_ensemble. Reads .env in this folder (no dotenv dependency).
// Usage:  pm2 start ecosystem.config.js
const fs = require('fs');
const path = require('path');

function loadEnv(p) {
  const env = {};
  if (!fs.existsSync(p)) return env;
  for (const raw of fs.readFileSync(p, 'utf8').split('\n')) {
    const line = raw.trim();
    if (!line || line.startsWith('#')) continue;
    const i = line.indexOf('=');
    if (i < 0) continue;
    let k = line.slice(0, i).trim();
    let v = line.slice(i + 1).trim().replace(/^["']|["']$/g, '');
    env[k] = v;
  }
  return env;
}

const dir = __dirname;
const e = loadEnv(path.join(dir, '.env'));
const port = e.AXON_PORT || '8092';
const allow = (e.ALLOWED_VALIDATOR_HOTKEYS || '').trim();

const args = ['--netuid', e.NETUID || '126',
  '--wallet.name', e.COLDKEY || 'default',
  '--wallet.hotkey', e.HOTKEY || 'default',
  '--subtensor.network', e.NETWORK || 'finney',
  '--axon.port', port, '--logging.debug'];
if (allow) args.push('--blacklist.allowed_validator_hotkeys', ...allow.split(/\s+/));
else args.push('--blacklist.force_validator_permit');

module.exports = { apps: [{
  name: e.PM2_NAME || 'poker44_diverse_ensemble',
  script: 'neurons/miner.py',
  interpreter: 'python3',
  cwd: dir,
  args,
  env: Object.assign({
    PYTHONPATH: dir,
    POKER44_MODEL_PATH: e.POKER44_MODEL_PATH || 'models/poker44_diverse_ensemble_v3.joblib',
    POKER44_CAPTURE: e.POKER44_CAPTURE || '1',
    POKER44_CAPTURE_BATCH: e.POKER44_CAPTURE_BATCH || '1',
    POKER44_CAPTURE_DIR: path.join(dir, e.POKER44_CAPTURE_DIR || 'live-data'),
  }, e),
}]};
