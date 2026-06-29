#!/usr/bin/env bash
# Run the EchoMimicV3 *preview* model over the bundled demo assets.
# infer_preview.py reads its config (model paths, demo list, CFG values) from the
# Config class at the top of the file and writes videos to outputs/.
#   bash scripts/run_preview.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="$ROOT/echomimic_v3"

if [ ! -d "$SRC_DIR" ]; then
  echo "echomimic_v3/ not found. Run scripts/setup.sh first."; exit 1
fi
# shellcheck disable=SC1091
[ -d "$SRC_DIR/.venv" ] && source "$SRC_DIR/.venv/bin/activate"

cd "$SRC_DIR"
echo "==> Running infer_preview.py (output -> $SRC_DIR/outputs)"
python infer_preview.py
echo "Done. See $SRC_DIR/outputs/"
