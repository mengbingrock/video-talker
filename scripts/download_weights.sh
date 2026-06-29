#!/usr/bin/env bash
# Download EchoMimicV3 model weights into echomimic_v3/models/.
# Run after setup.sh:  bash scripts/download_weights.sh
#
# Total download is ~30 GB. Set HF_ENDPOINT=https://hf-mirror.com if you need a
# HuggingFace mirror. Pass --flash to also fetch the Flash-pro weights.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="$ROOT/echomimic_v3"
MODELS="$SRC_DIR/models"

if [ -d "$SRC_DIR/.venv" ]; then
  # shellcheck disable=SC1091
  source "$SRC_DIR/.venv/bin/activate"
fi

if ! command -v huggingface-cli >/dev/null 2>&1; then
  echo "huggingface-cli not found. Run scripts/setup.sh first (it installs it)."
  exit 1
fi

mkdir -p "$MODELS"

echo "==> [1/3] Base model: Wan2.1-Fun-V1.1-1.3B-InP"
huggingface-cli download alibaba-pai/Wan2.1-Fun-V1.1-1.3B-InP \
  --local-dir "$MODELS/Wan2.1-Fun-V1.1-1.3B-InP"

echo "==> [2/3] Audio encoder (preview): wav2vec2-base-960h"
huggingface-cli download facebook/wav2vec2-base-960h \
  --local-dir "$MODELS/wav2vec2-base-960h"

echo "==> [3/3] EchoMimicV3 preview transformer weights"
# Pulls the preview transformer; it is published under the repo root on HF.
# If the layout on HF changes, inspect https://huggingface.co/BadToBest/EchoMimicV3/tree/main
# and adjust --include accordingly.
huggingface-cli download BadToBest/EchoMimicV3 \
  --include "transformer/*" \
  --local-dir "$MODELS"

if [ "${1:-}" = "--flash" ]; then
  echo "==> [flash] chinese-wav2vec2-base + flash transformer"
  FLASH="$SRC_DIR/flash"
  mkdir -p "$FLASH"
  # chinese-wav2vec2-base lives on ModelScope
  modelscope download --model TencentGameMate/chinese-wav2vec2-base \
    --local_dir "$FLASH/chinese-wav2vec2-base"
  huggingface-cli download BadToBest/EchoMimicV3 \
    --include "echomimicv3-flash-pro/*" \
    --local-dir "$FLASH"
  # Reuse the base model for flash too.
  ln -sfn "$MODELS/Wan2.1-Fun-V1.1-1.3B-InP" "$FLASH/Wan2.1-Fun-V1.1-1.3B-InP"
fi

echo
echo "Weights downloaded into $MODELS"
echo "Next: bash scripts/run_preview.sh   (or run_flash_demo.sh)"
