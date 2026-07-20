#!/bin/bash
# Poker44 miner launcher (poker44_diverse_ensemble). Sources .env, then starts under pm2.
set -euo pipefail
cd "$(dirname "$0")/../../.."

if [ -f .env ]; then set -a; . ./.env; set +a; fi

NETUID="${NETUID:-126}"
NETWORK="${NETWORK:-finney}"
COLDKEY="${COLDKEY:?set COLDKEY in .env}"
HOTKEY="${HOTKEY:?set HOTKEY in .env}"
AXON_PORT="${AXON_PORT:-8092}"
PM2_NAME="${PM2_NAME:-poker44_diverse_ensemble}"
ALLOWED_VALIDATOR_HOTKEYS="${ALLOWED_VALIDATOR_HOTKEYS:-}"

# Capture real validator synapses into this project's live-data/ folder.
export POKER44_CAPTURE="${POKER44_CAPTURE:-1}"
export POKER44_CAPTURE_BATCH="${POKER44_CAPTURE_BATCH:-1}"
export POKER44_CAPTURE_DIR="$(pwd)/${POKER44_CAPTURE_DIR:-live-data}"
mkdir -p "$POKER44_CAPTURE_DIR"
export POKER44_MODEL_PATH="${POKER44_MODEL_PATH:-models/poker44_diverse_ensemble_v3.joblib}"
export PYTHONPATH="$(pwd)"

if ! command -v pm2 >/dev/null 2>&1; then echo "pm2 not installed"; exit 1; fi
pm2 delete "$PM2_NAME" 2>/dev/null || true

ARGS=(--netuid "$NETUID" --wallet.name "$COLDKEY" --wallet.hotkey "$HOTKEY"
      --subtensor.network "$NETWORK" --axon.port "$AXON_PORT" --logging.debug)
if [ -n "$ALLOWED_VALIDATOR_HOTKEYS" ]; then
  read -r -a VH <<< "$ALLOWED_VALIDATOR_HOTKEYS"
  ARGS+=(--blacklist.allowed_validator_hotkeys "${VH[@]}")
else
  ARGS+=(--blacklist.force_validator_permit)
fi

pm2 start neurons/miner.py --name "$PM2_NAME" --interpreter python3 -- "${ARGS[@]}"
pm2 save
echo "Started $PM2_NAME on port $AXON_PORT (model=$POKER44_MODEL_PATH)"
echo "Capturing live synapses to $POKER44_CAPTURE_DIR"
