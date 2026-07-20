#!/bin/bash
# Train the wide diverse ensemble (LightGBM + XGBoost + ExtraTrees + RandomForest).
set -euo pipefail
cd "$(dirname "$0")"
export PYTHONPATH="$(pwd)"
SEED=202
python3 training/generate_synth_benchmark.py --out-dir data/synth_benchmark --seed $SEED --dates 6 --chunks-per-date 130
python3 -m training.train_model_v2 \
  --output models/poker44_diverse_ensemble_v3.joblib \
  --benchmark-path data/synth_benchmark --use-released-split \
  --disable-catboost \
  --robust-features-only \
  --calibration-objective ap_first --stack-calibrator isotonic \
  --isotonic-calibration-blend 0.5 --human-weight-multiplier 1.5 --meta-c 1.0 \
  --score-remap-temperature-grid "0.08,0.10,0.12,0.18,0.25,0.35,0.50,0.65,0.85,1.0" \
  --n-folds 5 --seed $SEED
echo "OK diverse-ensemble"
