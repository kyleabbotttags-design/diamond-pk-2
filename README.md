
## Setup

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt && pip install -e .
pip install bittensor-cli
cp .env.example .env      # then edit: COLDKEY, HOTKEY, AXON_PORT, repo url
```

## Train the model (done once; artifact is gitignored)

```bash
./train.sh                # generates data/ + trains models/poker44_diverse_ensemble_v3.joblib
```

## Run under pm2

```bash
./scripts/miner/run/run_miner.sh      # sources .env, starts pm2 process poker44_diverse_ensemble
# or:  pm2 start ecosystem.config.js
pm2 logs poker44_diverse_ensemble
```
