# Book trailer: realistic people with Singularity (MiniMax H3)

[![A Slightly Better World by Gregor Simson, book trailer thumbnail](thumbnail.jpg)](https://youtu.be/JyHE4LXol2A)

> ▶ **Watch the official trailer:** [A Slightly Better World | Cinematic Sci-Fi Book Trailer (by Gregor Simson)](https://youtu.be/JyHE4LXol2A) (1:54).
> This is the finished trailer, not a guide.

The workflows behind the reference shots of our trailer for *A Slightly Better World* by Gregor Simson, made locally on
an **RTX 3080 10 GB**. You give them character sheets and a prompt, and they make realistic shots of those people, with
speech and sound.

> **The detailed guide will be uploaded soon.** For now this folder has the two workflows. Each one has a **READ ME**
> note and a list of its models and custom nodes on the canvas.

| Workflow | What it does | Result | Time on the RTX 3080 |
| --- | --- | --- | --- |
| [`Singularity_Ref2V`](workflows/Singularity_Ref2V.json) | One shot from one or two character sheets. Used for most of the trailer's reference shots | 1632×928, 24 fps, about 5 s | about 7.5 min |
| [`Singularity_Ref2V_long_take`](workflows/Singularity_Ref2V_long_take.json) | The same recipe in two parts that join into one continuous take, with a prompt for each part | 1632×928, 24 fps, about 10 s | about 19 min |

The graphs and settings are the trailer's own. The prompts are a neutral example, and the character sheets are not
included: load your own in the two **Character sheet** nodes (they show red until you do). For one person, bypass the
second one.

## The recipe

- **Singularity v1.3** (reference version, pruned int8)
- **Realism People LoRA** at 1.0; keep `r34l1sm` as the first word of the prompt, it triggers the LoRA
- **Turbo v4 EMA-600 LoRA** at 1.0
- T8 dual-clock sampler: 8 steps, `beta`, shift 12 (video) and 3 (audio)
- Reference image size `max`

## Model files

| File | Size | Put it in | Download |
| --- | --- | --- | --- |
| `Minimax-h3_Singularity_ref2va_Pruned_v1.3_int8.safetensors` | 19.5 GB | `models/diffusion_models` | [WarmBloodAban/Minimax-h3_Singularity](https://huggingface.co/WarmBloodAban/Minimax-h3_Singularity) |
| `h3-realism-people-t2v-i2v-r2v.safetensors` | 125 MB | `models/loras` | [fal/MiniMax-H3-Realism-People-LoRA](https://huggingface.co/fal/MiniMax-H3-Realism-People-LoRA) |
| `minimax_h3_turbo_v4_step600_ema.safetensors` | 744 MB | `models/loras` | [larryvrh/MiniMax-H3-Turbo-Lora](https://huggingface.co/larryvrh/MiniMax-H3-Turbo-Lora) |
| `qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors` | 14.6 GB | `models/text_encoders` | [Comfy-Org/MiniMax-H3](https://huggingface.co/Comfy-Org/MiniMax-H3) |
| `minimax_h3_video_vae_int8_convrot.safetensors` | 3.0 GB | `models/vae` | [Kijai/MiniMax-H3-experimental](https://huggingface.co/Kijai/MiniMax-H3-experimental) |
| `minimax_h3_audio_vae_fp32.safetensors` | 577 MB | `models/vae` | [Comfy-Org/MiniMax-H3](https://huggingface.co/Comfy-Org/MiniMax-H3) |

## Custom nodes

| Pack | Needed for |
| --- | --- |
| [comfyui-minimax-h3-audio-T8](https://github.com/T8mars/comfyui-minimax-h3-audio-T8) | Both workflows |
| [ComfyUI-MiniMax-H3-Turbo](https://github.com/Larryvrh/ComfyUI-MiniMax-H3-Turbo) | Both workflows |
| [ComfyUI-MiniMaxH3-Context-Loop](https://github.com/ethanfel/ComfyUI-MiniMaxH3-Context-Loop) | The long take |
| [ComfyUI-VideoHelperSuite](https://github.com/Kosinkadink/ComfyUI-VideoHelperSuite) | The long take |

## Setup used

- RTX 3080 10 GB, 64 GB RAM, Windows 10
- ComfyUI **0.45**
- Close other GPU apps before a run: these graphs use almost all of a 10 GB card.

The trailer's 2K upscale and 48 fps smoothing were separate steps, see [tutorial 03](../03-upscale-and-smoothing/).

Models keep their own licenses. MiniMax H3's community license has territory and commercial limits, so read it before you
use the results. The thumbnail and the book belong to their owners and are not covered by this repository's license.
