# Upscale and smoothing: Real-ESRGAN, RTX VSR, H3 re-detail, RIFE, FILM, FSR 3

> ▶ **Video:** [Video Upscaling & Frame Interpolation Tested | 29 Full Cuts](https://youtu.be/oXzkA0g30U0) (13:53): Lanczos, Real-ESRGAN,
> RIFE and FILM compared on full clips.

The upscale and frame-interpolation steps behind our videos, made locally on an **RTX 3080 10 GB**. These are the
exact graphs our ComfyUI app runs for these jobs (built from its own code), each with a **Read me** note listing its
models, download links, settings and measured times.

| Folder | What's in it |
| --- | --- |
| [`workflows/`](workflows/) | The six ComfyUI workflows; drag a file onto the ComfyUI canvas |
| [`workflows/api/`](workflows/api/) | The same graphs in API format (for scripts / the `/prompt` endpoint) |
| [`inputs/`](inputs/) | Shot D1 of [Alien Delivery](../02-alien-delivery-h3-pika-short-film/): the 1632×928 24 fps original and a 1920×1080 upscale; copy them into `ComfyUI/input` |

## Setup used

- RTX 3080 10 GB, 64 GB RAM, Windows 10
- ComfyUI **0.44** (also checked on 0.45), PyTorch 2.11, CUDA 13.0, Python 3.12
- Launch flags: `python main.py --reserve-vram 0.9 --enable-dynamic-vram --async-offload 2`

## The order that works

1. **Make the clip at 24 fps** (H3 renders 24 fps).
2. **Upscale the 24 fps original**: RTX Video Super Resolution (fastest, most natural) or Real-ESRGAN x2. Upscalers
   are never run on smoothed clips.
3. **Optional: re-detail** the 1920×1080 upscale with a short second H3 pass (H3 + Pika clips).
4. **Smooth last, per shot**: RIFE (or FILM / FSR 3) to 48, 60 or 120 fps. Across a hard cut every interpolator draws
   a ghost frame, so smooth each shot before joining them.

## The workflows

Every workflow was run on the test clips on the RTX 3080 (ComfyUI 0.45) before publishing; the times are those runs.
Each keeps the clip's own sound and saves H.264 at CRF 12. The app calls the re-detail step **H3 detail**.

| Workflow | What it does | Input | Time on the test clip (158 frames) |
| --- | --- | --- | --- |
| `Upscale_RealESRGAN_x2_to_2560` | Real-ESRGAN x2plus, then Lanczos with a center crop to 2560×1440 | `alien_delivery_D1_24fps.mp4` | 303 s, 4.5 GB |
| `Upscale_Lanczos_to_2560` | Plain Lanczos resize to 2560×1440, the fast baseline | `alien_delivery_D1_24fps.mp4` | 38 s, 0.8 GB |
| `Detail_H3_Pika_redetail_1920` | A short second H3 + Pika pass that redraws real detail on a 1920×1080 upscale, with the clip's own prompt | `alien_delivery_D1_1920_24fps.mp4` | 428 s, 9.6 GB |
| `Smooth_RIFE_x2_48fps` | RIFE 4.26 doubles the frames (24 → 48 fps) | `alien_delivery_D1_24fps.mp4` | 22 s, 1.5 GB |
| `Smooth_RIFE_x5_120fps` | RIFE 4.26 x5 (24 → 120 fps); for 60 fps keep every second frame (below) | `alien_delivery_D1_24fps.mp4` | 48 s, 3.2 GB |
| `Smooth_FILM_x2_48fps` | FILM doubles the frames; slower than RIFE | `alien_delivery_D1_24fps.mp4` | 98 s, 6.6 GB |

### Model files

| File | Size | Put it in | Download |
| --- | --- | --- | --- |
| `RealESRGAN_x2plus.pth` | 64 MB | `models/upscale_models` | [xinntao/Real-ESRGAN release v0.2.1](https://github.com/xinntao/Real-ESRGAN/releases/tag/v0.2.1) |
| `rife_v4.26.safetensors` | 22 MB | `models/frame_interpolation` | [Comfy-Org/Frame-Interpolation](https://huggingface.co/Comfy-Org/Frame-Interpolation/blob/main/frame_interpolation/rife_v4.26.safetensors) |
| `film_net_fp16.safetensors` | 69 MB | `models/frame_interpolation` | [Comfy-Org/Frame-Interpolation](https://huggingface.co/Comfy-Org/Frame-Interpolation/blob/main/frame_interpolation/film_net_fp16.safetensors) |

The re-detail workflow also needs the H3 + Pika models of [tutorial 02](../02-alien-delivery-h3-pika-short-film/#model-files)
(H3 FL2VA int8, Pika H3 Flex FL2VA LoRA, Qwen3-VL 32B text encoder, the H3 video and audio VAEs).

**Custom nodes:** none, except the re-detail workflow:
[Comfyui-MMH3-UltimateUpscale](https://github.com/bbaudio-2025/Comfyui-MMH3-UltimateUpscale) by bbaudio-2025.
Frame Interpolation, Load Upscale Model and Load Video are built into recent ComfyUI.

### Limits we tested (a 10 GB card)

- **Real-ESRGAN:** sources up to 1920×1080. **Lanczos:** up to 300 frames in one run.
- **RIFE:** sources up to 2560×1456 and 30 fps. **RIFE 60/120 fps:** 24 fps clips up to 1632×928 and 5.2 s.
- **FILM:** up to 1632×928. At 1920×1080 it peaked at 9.8 GB, the edge of a 10 GB card; at 2560×1456 it spilled into
  system RAM (12+ minutes per window). Use RIFE above 1632×928.
- **Re-detail:** 1920×1080 or 1080×1920 at 24 fps, 107-362 frames (17n+5), on clips made with H3 + Pika from an opening
  frame. Strength via the sigmas: light `0.3, 0.15, 0.0`, medium `0.45, 0.2, 0.0`, strong `0.6, 0.3, 0.0`.
- Longer clips: our app cuts them into windows of up to about 150 frames and joins the results; one 432-frame
  736×1280 clip still worked in a single run for every method.

### 60 fps from the 120 fps RIFE output

24 → 60 fps has no whole multiplier, so make 120 fps and keep every second frame (CPU only, the sound is copied):

```bash
ffmpeg -i smooth_rife_120fps.mp4 -vf "select='not(mod(n,2))',setpts=N/(60*TB)" -r 60 -fps_mode cfr \
  -c:v libx264 -crf 12 -preset medium -pix_fmt yuv420p -c:a copy smooth_rife_60fps.mp4
```

## RTX Video Super Resolution and FSR 3 (outside ComfyUI)

The two fastest steps are not ComfyUI nodes: we run them with the command-line tool `VE_CLI.exe` of NVIDIA Visual
Enhancer v22.0 (its license forbids redistributing it, so get your own copy). Both took seconds per shot:

| Step | Command | Time (1632×928, 124 frames) |
| --- | --- | --- |
| RTX VSR upscale | `VE_CLI.exe upscale in.mp4 --engine rtx --size 2560x1456 -o out.mp4 --codec h264 --container mp4 --quality best` | 11-13 s, ~1.5 GB |
| FSR 3 frame generation x2 | `VE_CLI.exe interpolate in.mp4 --interpolator fsr3 --multiplier 2 -o out.mp4 --codec h264 --container mp4 --quality best` | 5-7.5 s, <1 GB |

- `--size` stretches to exactly what you give it: pass a size with the clip's own shape (2560×1456 for 1632×928) and
  center-crop afterwards, e.g. `-vf "crop=2560:1440"`.
- VE re-encodes the sound at a lower bitrate: map the original clip's audio back in when you crop.
- RTX VSR runs on the 24/30 fps original, never on a smoothed clip.
- FSR 3 is fast but breaks on fast action (smeared limbs); RIFE is the safe default.

The clip and the film are AI-generated. The characters are fictional.
