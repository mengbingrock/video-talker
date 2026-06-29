#!/usr/bin/env bash
# Run the EchoMimicV3 *Flash* model on a single image + audio pair from the
# bundled demo assets. Requires:  bash scripts/download_weights.sh --flash
#   bash scripts/run_flash_demo.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="$ROOT/echomimic_v3"

if [ ! -d "$SRC_DIR" ]; then
  echo "echomimic_v3/ not found. Run scripts/setup.sh first."; exit 1
fi
# shellcheck disable=SC1091
[ -d "$SRC_DIR/.venv" ] && source "$SRC_DIR/.venv/bin/activate"

cd "$SRC_DIR"

DEMO="datasets/echomimicv3_demos"
IMAGE="${IMAGE:-$DEMO/imgs/guitar_woman_01.png}"
AUDIO="${AUDIO:-$DEMO/audios/guitar_woman_01.WAV}"
FLASH="flash"

# Fall back to whatever demo image/audio actually exist if the defaults moved.
[ -f "$IMAGE" ] || IMAGE="$(find "$DEMO/imgs" -type f \( -name '*.png' -o -name '*.jpg' \) | head -n1)"
[ -f "$AUDIO" ] || AUDIO="$(find "$DEMO/audios" -type f \( -name '*.WAV' -o -name '*.wav' \) | head -n1)"

echo "==> Flash inference"
echo "    image: $IMAGE"
echo "    audio: $AUDIO"

python infer_flash.py \
    --image_path "$IMAGE" \
    --audio_path "$AUDIO" \
    --prompt "A person is speaking." \
    --num_inference_steps 8 \
    --config_path "config/config.yaml" \
    --model_name "$FLASH/Wan2.1-Fun-V1.1-1.3B-InP" \
    --transformer_path "$FLASH/echomimicv3-flash-pro/transformer/diffusion_pytorch_model.safetensors" \
    --save_path "outputs" \
    --wav2vec_model_dir "$FLASH/chinese-wav2vec2-base" \
    --sampler_name "Flow_Unipc" \
    --video_length 81 \
    --guidance_scale 6.0 \
    --audio_guidance_scale 3.0 \
    --audio_scale 1.0 \
    --neg_scale 1.0 \
    --neg_steps 0 \
    --seed 43 \
    --enable_teacache \
    --teacache_threshold 0.1 \
    --num_skip_start_steps 5 \
    --riflex_k 6 \
    --ulysses_degree 1 \
    --ring_degree 1 \
    --weight_dtype "bfloat16" \
    --sample_size 768 768 \
    --fps 25 \
    --shift 5.0

echo "Done. See $SRC_DIR/outputs/"
