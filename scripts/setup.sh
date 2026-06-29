#!/usr/bin/env bash
# Clone EchoMimicV3, create a Python venv, and install dependencies.
# Run from the repo root:  bash scripts/setup.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="$ROOT/echomimic_v3"
REPO_URL="https://github.com/antgroup/echomimic_v3.git"

echo "==> Checking for a GPU"
if ! command -v nvidia-smi >/dev/null 2>&1 || ! nvidia-smi >/dev/null 2>&1; then
  echo "WARNING: no NVIDIA GPU detected. EchoMimicV3 requires a CUDA GPU (>=12.1)."
  echo "         Setup will continue, but inference will not run without a GPU."
fi

echo "==> Cloning EchoMimicV3 into $SRC_DIR"
if [ -d "$SRC_DIR/.git" ]; then
  echo "    already present, pulling latest"
  git -C "$SRC_DIR" pull --ff-only || true
else
  git clone --depth 1 "$REPO_URL" "$SRC_DIR"
fi

echo "==> Creating Python venv at $SRC_DIR/.venv"
PY="${PYTHON:-python3}"
"$PY" -m venv "$SRC_DIR/.venv"
# shellcheck disable=SC1091
source "$SRC_DIR/.venv/bin/activate"

echo "==> Upgrading pip and installing PyTorch (CUDA 12.1 build)"
pip install --upgrade pip wheel setuptools
# Install a CUDA-enabled torch first so the requirements resolve against it.
pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121

echo "==> Installing EchoMimicV3 requirements"
pip install -r "$SRC_DIR/requirements.txt"

# Tooling used by download_weights.sh
pip install "huggingface_hub[cli]" modelscope

echo
echo "Setup complete."
echo "Next: bash scripts/download_weights.sh"
