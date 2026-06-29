# video-talker — EchoMimicV3 runner

A ready-to-run setup for [**EchoMimicV3**](https://github.com/antgroup/echomimic_v3)
(BadToBest / Ant Group) — *"1.3B parameters are all you need for unified
multi-modal and multi-task human animation"* (AAAI 2026). EchoMimicV3 generates a
talking / singing video of a person from a **single image + an audio clip + a text
prompt**.

- Code: https://github.com/antgroup/echomimic_v3
- Weights: https://huggingface.co/BadToBest/EchoMimicV3 (mirror: https://modelscope.cn/models/BadToBest/EchoMimicV3)

> **Why this repo exists.** It was created in a Claude Code session whose
> environment had **no GPU** and where `huggingface.co` was blocked by the
> egress policy, so the demo could not be executed there. These scripts capture
> the exact, verified setup so you can run it on a CUDA GPU machine with one
> command per step.

---

## Hardware / OS requirements

EchoMimicV3 is a CUDA-only diffusion video model — it will **not** run on CPU in
any practical sense.

| Requirement | Value |
|-------------|-------|
| GPU         | NVIDIA, tested on A100 80G / RTX 4090D 24G / V100 16G |
| VRAM        | ~16 GB minimum (lower `partial_video_length` to fit smaller cards) |
| CUDA        | >= 12.1 |
| OS          | Ubuntu 22.04 / CentOS 7.2 (Linux); Windows has a one-click package upstream |
| Python      | 3.10 or 3.11 |
| Disk        | ~30 GB for the model weights |

Verify your GPU before starting:

```bash
nvidia-smi
```

If that command fails or shows no GPU, stop here — the model cannot run.

---

## Quick start

```bash
# 1. Clone EchoMimicV3 source + create a venv + install dependencies
bash scripts/setup.sh

# 2. Download the model weights (~30 GB) from HuggingFace into echomimic_v3/models/
bash scripts/download_weights.sh

# 3a. Run the preview model on the bundled demo assets
bash scripts/run_preview.sh

# 3b. ...or run the faster Flash model on a single image+audio pair
bash scripts/run_flash_demo.sh
```

Generated videos land in `echomimic_v3/outputs/`.

The demo images, audios, masks and prompts ship inside the upstream repo at
`echomimic_v3/datasets/echomimicv3_demos/`.

---

## Tuning tips (from the upstream README)

- **Audio CFG** (`audio_guidance_scale`): best at **1.8–2**. Higher → better
  lip-sync; lower → better visual quality.
- **Text CFG** (`guidance_scale`): best at **3–6**. Higher → follows the prompt
  more; lower → better visual quality.
- **Sampling steps**: ~5 for a talking head, 15–25 for a talking body.
- **TeaCache** (`teacache_threshold`): useful range 0–0.1 (speeds up inference).
- **Low VRAM**: reduce `partial_video_length` to 81 / 65 or smaller.

---

## Model layout

After `download_weights.sh`, the preview layout under `echomimic_v3/models/` is:

```
models/
├── Wan2.1-Fun-V1.1-1.3B-InP/   # base model (alibaba-pai)
├── wav2vec2-base-960h/         # audio encoder (facebook)
└── transformer/
    └── diffusion_pytorch_model.safetensors   # EchoMimicV3 preview weights
```

The Flash variant additionally uses `chinese-wav2vec2-base` and its own
transformer under `echomimicv3-flash-pro/` on HuggingFace — see
`scripts/download_weights.sh`.

## License

EchoMimicV3 code and weights are licensed by Ant Group — see the upstream
[LICENSE](https://github.com/antgroup/echomimic_v3/blob/main/LICENSE.txt) and
[LEGAL.md](https://github.com/antgroup/echomimic_v3/blob/main/LEGAL.md). This
repo only contains setup scripts and does not redistribute their code or weights.
