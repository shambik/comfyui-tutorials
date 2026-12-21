# Speed up MiniMax H3 and LTX 2.5 in ComfyUI: 37 minutes down to 18

[![Speeding Up MiniMax H3 & LTX 2.5 in ComfyUI on an RTX 3080, video thumbnail](https://i.ytimg.com/vi/b404TPkGt_s/maxresdefault.jpg)](https://youtu.be/b404TPkGt_s)

> ▶ **Video:** [Speeding Up MiniMax H3 & LTX 2.5 in ComfyUI on an RTX 3080 (17 Tests)](https://youtu.be/b404TPkGt_s) (8:14):
> 17 full test clips, so you can compare the quality yourself.

We changed one thing at a time and timed every render, on an **RTX 3080 10 GB**, with the same scenes and seeds. The
winner is one node that is already in ComfyUI: **INT8 attention**. It needs no install and no launch flag, and it cut
MiniMax H3 render times about in half.

## The speed-up, in your own workflow

You need **ComfyUI 0.44 or newer**.

1. Double-click the canvas and add **Model Attention Backend**.
2. Put it after your model loader, or after the last LoRA loader if you use LoRAs: `model` in, `model` out to whatever
   the loader was connected to.
3. Set `attention` to **comfy kitchen attention**.
4. For MiniMax H3, also decode the video with the INT8 video VAE, `minimax_h3_video_vae_int8_convrot.safetensors`. Keep
   the fp16 VAE for encoding your pictures, as in the `turbo_v4_int8_*` workflows.

Run your old workflow and the new one with the **same seed** and compare them.

## Results

Time for one 15-second scene (3 shots of 5 s; H3 at 1.5 MP, LTX at 2 MP). A dash means we didn't time that setup on this scene:

| Setup | Standard attention | Sage attention | INT8 attention | INT8 saves |
| --- | --- | --- | --- | --- |
| MiniMax H3 + Turbo v4 (with the INT8 video VAE) | 36 min 48 s | – | **18 min 06 s** | 51% |
| Singularity realism, reference to video | 44 min 08 s | 26 min 52 s | **22 min 28 s** | 49% |
| MiniMax H3 + Pika flow (one 5 s shot) | 11 min 06 s | 6 min 53 s | **5 min 48 s** | 48% |
| LTX 2.5 at 2 MP | 15 min 10 s | – | **11 min 07 s** | 27% |

**Quality:** with the same seed, INT8 gives a slightly different take, not a worse one. To our eyes it looked like the
standard version, with the same amount of motion. Judge it yourself in the video.

**Not included: "INT8 + skip 6 blocks"** from the video. It was a lab-only patch that saved about 10% more, but fine
detail in motion got softer.

## The workflows

| Folder | What's in it |
| --- | --- |
| [`workflows/`](workflows/) | The 13 ComfyUI workflows with a layout and a **READ ME** note; drag a file onto the canvas |
| [`workflows/api/`](workflows/api/) | The original graphs in API format (for scripts / the `/prompt` endpoint) |

These are the graphs from the tests. Your own pictures are needed: pick them in the **Load Image** nodes, which show red
until you do. Then rewrite the prompt for your scene. Times are for one 5 s shot on the RTX 3080.

| Workflow | What it is | Size | Time |
| --- | --- | --- | --- |
| `turbo_v4_standard_opening_frame`<br>`turbo_v4_standard_first_last_frame` | H3 + Turbo v4, standard attention (the baseline) | 928×1632 | 712-789 s |
| `turbo_v4_int8_opening_frame`<br>`turbo_v4_int8_first_last_frame` | The same with **INT8 attention + INT8 video VAE** | 928×1632 | **346-383 s** |
| `pika_flow_sage_opening_frame` | H3 + Pika H3 Flex, Sage attention | 928×1632 | 409-419 s |
| `pika_flow_sage_first_last_frame` | The same with a first and last frame | 928×1632 | 450-454 s |
| `ref2v_realism_standard` | Singularity v1.3 + realism LoRA + Turbo v4, 3 reference pictures, standard attention | 928×1632 | 880-884 s |
| `ref2v_realism_sage` | The same with Sage attention | 928×1632 | 534-539 s |
| `ref2v_realism_int8` | The same with **INT8 attention** | 928×1632 | **448-453 s** |
| `ltx25_2mp_standard_opening_frame`<br>`ltx25_2mp_standard_first_last_frame` | LTX 2.5 distilled, 8 steps, standard attention | 1056×1888 | 296-308 s |
| `ltx25_2mp_int8_opening_frame`<br>`ltx25_2mp_int8_first_last_frame` | The same with **INT8 attention** | 1056×1888 | **219-229 s** |

## Setup used

- RTX 3080 10 GB, 64 GB RAM, Windows 10
- ComfyUI **0.44**, PyTorch 2.11, CUDA 13.0, Python 3.12
- Launch flags: `python main.py --reserve-vram 0.9 --enable-dynamic-vram --async-offload 2`
- **Close games, launchers and browsers before a run.** On a 10 GB card they can push H3 past about 9.7 GB. Then it
  spills into system RAM and runs 2-4× slower, which costs more than any speed-up here saves.

## Custom nodes

INT8 attention itself needs none. These are for the test workflows:

| Pack | Used by |
| --- | --- |
| [ComfyUI-MiniMax-H3-Turbo](https://github.com/Larryvrh/ComfyUI-MiniMax-H3-Turbo) | `turbo_*`, `ref2v_*` |
| [comfyui-minimax-h3-audio-T8](https://github.com/T8mars/comfyui-minimax-h3-audio-T8) | `ref2v_*` |
| [ComfyUI-KJNodes](https://github.com/kijai/ComfyUI-KJNodes), plus the SageAttention package | the Sage workflows |
| [ComfyUI-LTXVideo](https://github.com/Lightricks/ComfyUI-LTXVideo) | `ltx25_*` |

## Model files

| File | Put it in | Used by | Download |
| --- | --- | --- | --- |
| `minimax_h3_fl2va_pruned_int8_convrot.safetensors` | `models/diffusion_models` | `turbo_*`, `pika_*` | [Comfy-Org/MiniMax-H3](https://huggingface.co/Comfy-Org/MiniMax-H3) |
| `Minimax-h3_Singularity_ref2va_Pruned_v1.3_int8.safetensors` | `models/diffusion_models` | `ref2v_*` | [WarmBloodAban/Minimax-h3_Singularity](https://huggingface.co/WarmBloodAban/Minimax-h3_Singularity) |
| `ltx-2.5-22b-distilled-transformer-comfy-int8-convrot.safetensors` | `models/diffusion_models` | `ltx25_*` | [Lightricks/LTX-2.5](https://huggingface.co/Lightricks/LTX-2.5) |
| `minimax_h3_turbo_v4_step600_ema.safetensors` | `models/loras` | `turbo_*`, `ref2v_*` | [larryvrh/MiniMax-H3-Turbo-Lora](https://huggingface.co/larryvrh/MiniMax-H3-Turbo-Lora) |
| `pika_h3_flex_fl2va_comfy_bf16.safetensors` | `models/loras` | `pika_*` | [Pika-Labs/Pika-H3-Flex](https://huggingface.co/Pika-Labs/Pika-H3-Flex) |
| `h3-realism-people-t2v-i2v-r2v.safetensors` | `models/loras` | `ref2v_*` | [fal/MiniMax-H3-Realism-People-LoRA](https://huggingface.co/fal/MiniMax-H3-Realism-People-LoRA) |
| `qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors` | `models/text_encoders` | all H3 workflows | [Comfy-Org/MiniMax-H3](https://huggingface.co/Comfy-Org/MiniMax-H3) |
| `gemma4-12b-with-proj-ltx-2.5-comfy-int8-convrot.safetensors` | `models/text_encoders` | `ltx25_*` | [Lightricks/LTX-2.5](https://huggingface.co/Lightricks/LTX-2.5) |
| `minimax_h3_video_vae_int8_convrot.safetensors` | `models/vae` | `turbo_v4_int8_*`, `pika_*`, `ref2v_*` | [Kijai/MiniMax-H3-experimental](https://huggingface.co/Kijai/MiniMax-H3-experimental) |
| `minimax_h3_video_vae_fp16.safetensors`, `minimax_h3_audio_vae_fp32.safetensors` | `models/vae` | H3 workflows | [Comfy-Org/MiniMax-H3](https://huggingface.co/Comfy-Org/MiniMax-H3) |
| `ltx-2.5-video-vae-bf16.safetensors`, `ltx-2.5-audio-vae-bf16.safetensors` | `models/vae` | `ltx25_*` | [Lightricks/LTX-2.5](https://huggingface.co/Lightricks/LTX-2.5) |

## Test it on your own GPU

The [full test report](https://github.com/shambik/comfy-mobile-bridge/blob/main/docs/H3_PERFORMANCE_TESTS_RTX3080.md) has
every measurement, what didn't help, and a checklist for other cards. You can give it to a coding agent and ask it to
repeat the tests on your machine.

Models keep their own licenses.
