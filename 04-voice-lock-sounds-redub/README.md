# Voices in ComfyUI with MiniMax H3: lock a line, add the sounds, change the words

[![Voices on MiniMax H3 thumbnail](thumbnail.jpg)](https://youtu.be/tLFT8EVA9iU)

> ▶ **Video tutorial:** [Voices on MiniMax H3 in ComfyUI: Lock a Line, Add Sounds, Change the Words, Redub](https://youtu.be/tLFT8EVA9iU) (18:18)

Four ways to work with voices in MiniMax H3, made locally on an **RTX 3080 10 GB**. In the video every graph is built
from an empty canvas; these are the same workflows, and each one was run on the GPU from a fresh ComfyUI start before
publishing.

| Lesson | Workflow | What it does |
| --- | --- | --- |
| 1 | `1b_market_h3_blue_voice` | One line is a recording that stays exact; H3 plays the other character's line, and an H3 crowd plays under both |
| 1, part 2 | `1a_market_two_locked_voices` | Both lines are recordings; H3 animates both mouths to them, with the same H3 crowd |
| 2 | `2_juno_voice_and_sounds` | One workflow: H3 makes the picture to a locked recorded line, then makes the sounds against that picture, with an H3 outpost ambience under them |
| 3 | `3_change_what_they_say` | Redraws only a person's face so they say a new line in their own voice, with an H3 crowd under the clip |
| 4 | `4_redub_two_people_spanish` | Lesson 3 for two people in one clip: an English scene whose voices H3 made, redubbed to Spanish in the same two voices with lip-sync |

| Folder | What's in it |
| --- | --- |
| [`install.bat`](install.bat) | **One-click setup**: node packs, the models (~43.6 GB) and the inputs after you answer Y, and any missing Python packages after a second Y, into their own folder (see [Install](#install)) |
| [`GUIDE.md`](GUIDE.md) | **Node-by-node guide**: every node of every workflow, in the order the video builds it, with what it does, its exact settings and its wires |
| [`workflows/`](workflows/) | The five ComfyUI workflows; drag a file onto the canvas |
| [`api/`](api/) | The same graphs in API format (for scripts / the `/prompt` endpoint) |
| [`ComfyUI-H3-Voice-Tools/`](ComfyUI-H3-Voice-Tools/) | Custom nodes made for this tutorial; copy the folder into `ComfyUI/custom_nodes` |
| [`ComfyUI-H3-NativeAudioLock/`](ComfyUI-H3-NativeAudioLock/) | The whole-track voice lock used by lesson 1, part 2; copy it into `ComfyUI/custom_nodes` |
| [`examples/`](examples/) | What each workflow gives, straight out of ComfyUI (1632×928, no upscale): fresh runs of these exact files, only the random seed differs, so your result will differ in detail but not in kind |
| [`inputs/`](inputs/) | Every file the workflows load; copy them into `ComfyUI/input`. All made by us: pictures with an image model, voices with text-to-speech, the lesson 3 and 4 clips with MiniMax H3 |

## Setup used

- RTX 3080 10 GB, 64 GB RAM, Windows 10
- ComfyUI **0.45**, PyTorch 2.11, CUDA 13.0, Python 3.12
- Launch flags: `python main.py --reserve-vram 0.9 --enable-dynamic-vram --async-offload 2`
- Close other GPU apps (games, launchers, browsers) before a run: these graphs peak at 9.3-9.7 GB.

## Install

> **THIS TUTORIAL INSTALLS NEW CUSTOM NODES AND NEW PYTHON PACKAGES. SO NOTHING CAN BREAK IN THE COMFYUI YOU USE
> EVERY DAY, INSTALL IT INTO A NEW, SEPARATE COMFYUI WITH ITS OWN VENV. `install.bat` OFFERS TO MAKE THAT COPY FOR YOU
> (ANSWER Y TO ITS FIRST QUESTION), OR MAKE ONE BY HAND WITH THE STEPS BELOW.**

### A separate ComfyUI for this tutorial, by hand

`install.bat` can make it for you (next section). By hand: a new ComfyUI in its own folder, with its own Python environment (venv). Your other ComfyUI installs are not touched.
You need [Python 3.12](https://www.python.org/downloads/) and [Git](https://git-scm.com/download/win). In a Command
Prompt, in the folder where you want it:

```bat
git clone --branch v0.45.6 --depth 1 https://github.com/Comfy-Org/ComfyUI ComfyUI-voice
cd ComfyUI-voice
py -3.12 -m venv venv
venv\Scripts\python -m pip install torch==2.11.0 torchvision==0.26.0 torchaudio==2.11.0 --index-url https://download.pytorch.org/whl/cu130
venv\Scripts\python -m pip install -r requirements.txt
```

That is the ComfyUI version and PyTorch build these workflows were made with (CUDA 13.0 needs a recent NVIDIA driver).
Then run `install.bat` (below) and give it the `ComfyUI-voice` folder; it finds the `venv` by itself. If you already
have the models in another ComfyUI, copy them into the same folders under `ComfyUI-voice\models` first and the
installer skips them. Start this ComfyUI with:

```bat
venv\Scripts\python main.py --reserve-vram 0.9 --enable-dynamic-vram --async-offload 2
```

### One click

Double-click **`install.bat`**. It asks for your ComfyUI folder (drag it into the window), then:

- **First question: "Make the separate copy and install the tutorial into it? [Y/N]"** (recommended: Y). It copies
  ComfyUI's program files, not your models, custom nodes, inputs, outputs or settings, to a new folder next to it
  (`ComfyUI-h3voice`), makes a new `venv` there with the same Python version, installs the same PyTorch build you
  already have (about 3 GB of downloads) and ComfyUI's own requirements, and writes `run_comfyui_h3voice.bat` to start
  it on port 8189. The copy reads its models from your existing `models` folder, so nothing large is copied, and
  everything below goes into the copy: **the ComfyUI you have is not changed at all.** Run the installer again later
  and it finds the copy. (Not offered for the ComfyUI desktop app or a portable build without a full Python; use the
  steps by hand.)
- It lists everything it will install with the download size and your free space, and asks **Y/N** before it
  downloads anything. Then it:

1. downloads the 6 custom node packs below from GitHub, at the exact versions the tutorial was made with, and copies
   the 2 packs from this folder into `ComfyUI/custom_nodes` (a pack you already have is left as it is);
2. checks which Python packages the node packs need that ComfyUI's Python does not have yet. If any are missing, it
   lists them and asks **another Y/N**. In the separate copy they go into its own venv. Without the copy, on Y it
   installs only those, into their own folder `h3_voice_python_packages`
   next to your ComfyUI folder, and adds one small file, `h3_voice_python_packages.pth`, to ComfyUI's `site-packages`
   so ComfyUI finds them. Packages already installed are kept at their versions and never replaced. To undo it, delete
   that folder and that file. It finds ComfyUI's Python in a `venv`/`.venv`, portable `python_embeded`, or the
   `python.exe` you point it to, and uses its pip, or `uv` if it has none;
3. downloads the 9 model files into the right `ComfyUI/models` folders (a file that is already there with the right size
   is skipped; a stopped download resumes when you run it again);
4. copies `inputs/` into `ComfyUI/input` and the 5 workflows into the Workflows panel (folder `voice-lock-sounds-redub`).

It needs Windows 10/11 (it uses the built-in `curl` and PowerShell) and ComfyUI **0.45 or newer**, whose built-in
MiniMax H3 and SAM 3.1 nodes these workflows use. Everything it does is written to `install.log`. Restart ComfyUI after.

### By hand

**Custom node packs** (into `ComfyUI/custom_nodes`; the versions the workflows were made and tested with):

| Pack | Version | Used for |
| --- | --- | --- |
| [Larryvrh/ComfyUI-MiniMax-H3-Turbo](https://github.com/Larryvrh/ComfyUI-MiniMax-H3-Turbo) | `4274783` | Turbo v4 LoRA loader (all lessons) |
| [T8mars/comfyui-minimax-h3-audio-T8](https://github.com/T8mars/comfyui-minimax-h3-audio-T8) | `3a23f33` | Dual-Clock sampler, Timed Audio Bed Lock (all lessons) |
| [Carasibana/ComfyUI-H3-FaceRefine](https://github.com/Carasibana/ComfyUI-H3-FaceRefine) | `d8521d1` | H3 Face Track Crop, H3 Face Stitch (lessons 3, 4) |
| [kijai/ComfyUI-MelBandRoFormer](https://github.com/kijai/ComfyUI-MelBandRoFormer) | `92c8685` (1.0.2) | Mel-Band RoFormer voice / background split (lessons 2, 3, 4) |
| [Kosinkadink/ComfyUI-VideoHelperSuite](https://github.com/Kosinkadink/ComfyUI-VideoHelperSuite) | `4d907be` | Load Video (lessons 3, 4) |
| [drozbay/MaskVidExperiments](https://github.com/drozbay/MaskVidExperiments) | `c32ed8c` | Mask Cleanup, Mask To Latent Space (lessons 3, 4) |
| [`ComfyUI-H3-Voice-Tools/`](ComfyUI-H3-Voice-Tools/) (this folder) | | Place Voice, Voice Mix, Reference Crop, Lock Picture, Face Frames, Voice Window |
| [`ComfyUI-H3-NativeAudioLock/`](ComfyUI-H3-NativeAudioLock/) (this folder) | | MiniMax H3 Native Exact-Audio Lock (lesson 1, part 2) |

Then the Python packages in the `requirements.txt` of `ComfyUI-H3-FaceRefine`, `ComfyUI-MelBandRoFormer` and
`ComfyUI-VideoHelperSuite` (ultralytics, insightface, scipy, scenedetect, einops, rotary_embedding_torch, opencv-python,
imageio-ffmpeg) must be importable by ComfyUI's Python. Installing them with `python -m pip install -r requirements.txt`
changes that ComfyUI's environment (it can upgrade packages such as numpy): use the separate ComfyUI above. The other
packs need nothing extra.

**Models** (9 files, 43.6 GB):

| File | Folder | Size | Download |
| --- | --- | --- | --- |
| `Minimax-h3_Singularity_ref2va_Pruned_v1.3_int8.safetensors` | `models/diffusion_models` | 20.97 GB | [WarmBloodAban/Minimax-h3_Singularity](https://huggingface.co/WarmBloodAban/Minimax-h3_Singularity/resolve/main/Minimax-h3_Singularity_ref2va_Pruned_v1.3_int8.safetensors) |
| `qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors` | `models/text_encoders` | 15.69 GB | [Comfy-Org/MiniMax-H3](https://huggingface.co/Comfy-Org/MiniMax-H3/resolve/main/text_encoders/qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors) |
| `minimax_h3_video_vae_int8_convrot.safetensors` | `models/vae` | 3.17 GB | [Kijai/MiniMax-H3-experimental](https://huggingface.co/Kijai/MiniMax-H3-experimental/resolve/main/minimax_h3_video_vae_int8_convrot.safetensors) |
| `sam3.1_multiplex_fp16.safetensors` | `models/checkpoints` | 1.75 GB | [Comfy-Org/sam3.1](https://huggingface.co/Comfy-Org/sam3.1/resolve/main/checkpoints/sam3.1_multiplex_fp16.safetensors) |
| `minimax_h3_turbo_v4_step600_ema.safetensors` | `models/loras` | 0.78 GB | [larryvrh/MiniMax-H3-Turbo-Lora](https://huggingface.co/larryvrh/MiniMax-H3-Turbo-Lora/resolve/main/minimax_h3_turbo_v4_step600_ema.safetensors) |
| `minimax_h3_audio_vae_fp32.safetensors` | `models/vae` | 0.61 GB | [Comfy-Org/MiniMax-H3](https://huggingface.co/Comfy-Org/MiniMax-H3/resolve/main/vae/minimax_h3_audio_vae_fp32.safetensors) |
| `MelBandRoformer_fp16.safetensors` | `models/diffusion_models` | 0.46 GB | [Kijai/MelBandRoFormer_comfy](https://huggingface.co/Kijai/MelBandRoFormer_comfy/resolve/main/MelBandRoformer_fp16.safetensors) |
| `h3-realism-people-t2v-i2v-r2v.safetensors` | `models/loras` | 0.13 GB | [fal/MiniMax-H3-Realism-People-LoRA](https://huggingface.co/fal/MiniMax-H3-Realism-People-LoRA/resolve/main/h3-realism-people-t2v-i2v-r2v.safetensors) |
| `face_yolov8m.pt` | `models/ultralytics/bbox` | 0.05 GB | [Bingsu/adetailer](https://huggingface.co/Bingsu/adetailer/resolve/main/face_yolov8m.pt) |

Lesson 1 uses six of them (Singularity, the text encoder, both VAEs and both LoRAs), lesson 2 adds Mel-Band
RoFormer, and lessons 3 and 4 use all 9. On the first run of
lesson 3 or 4, the face tracker downloads InsightFace's `buffalo_l` face pack (~290 MB) into `models/insightface` by
itself. Last, copy everything in `inputs/` into `ComfyUI/input`.

## The workflows

Times are fresh runs on the RTX 3080: ComfyUI started just before each one, so they include loading the models and
nothing came from the cache. Output 1632×928 at 24 fps with sound.

| Workflow | Length | Time | Peak VRAM | Key settings |
| --- | --- | --- | --- | --- |
| `1b_market_h3_blue_voice` | 124 frames, 5.2 s | 8 min 44 s | 9.3 GB | Stone line placed at 2.2 s, locked from 2.1 s; Voice Mix switch 2.1 s; crowd −7 dB |
| `1a_market_two_locked_voices` | 124 frames, 5.2 s | 8 min 55 s | 9.3 GB | Blue line at 0.3 s + stone line at 2.2 s, whole track locked; crowd −7 dB |
| `2_juno_voice_and_sounds` | 124 frames, 5.2 s | 16 min 32 s | 9.3 GB | One shot, Juno talks to Bolt (not the camera); line at 0.9 s, locked from 0 s; stage 2 locks the picture and makes the sound; H3's voice removed; effects + ambience +8 dB under her line |
| `3_change_what_they_say` | 124 frames, 5.2 s | 7 min 03 s | 9.3 GB | Face only, strength 0.7; 3 face photos; his voice as Audio 1; switch 0.3 s with 0.25 s overlap; crowd −7 dB |
| `4_redub_two_people_spanish` | 158 frames, 6.6 s | 16 min 05 s | 9.3 GB | Two face passes at 0.7; each alien's English speech as his Audio 1; Voice Windows 0.15–3.5 s and 3.25–6.58 s; crowd −7 dB |

All five use MiniMax H3 Singularity int8 with the realism-people LoRA (1.0) and the Turbo v4 LoRA (1.0, low VRAM on),
int8 attention, T8 Dual-Clock (8 steps, `dual_clock_euler`, beta, shift 12 video / 3 audio), the int8 video VAE and
tiled VAE decode (512 px tiles, 64 frames, overlap 16). The scene seed is random; the crowd branch (seed `7293831554`),
Juno's sound stage (seed `170302054753551`) and her ambience branch (seed `63514318744071`) keep fixed seeds so the
same sound comes back while you change the picture.

### Lesson 1 · Night market

**1b.** `H3 Place Voice` puts the stone alien's recording at 2.2 s in a silent, clip-long track. A `Float` node (2.1)
feeds `Timed Background Bed Lock`'s `tail_lock_start_seconds`, an input that only takes a wire: before 2.1 s the sound
is free (`head_denoise_strength` 1.0), so H3 makes the blue alien's line; after it the recording is locked
(`tail_denoise_strength` 0.0) and H3 animates the stone alien's lips to it. `H3 Voice Mix` plays H3's decoded sound
until 2.1 s, then the original recording, over the crowd.

**1a.** Both recordings are placed (blue at 0.3 s, stone at 2.2 s), added with `Audio Merge` and locked for the whole
clip by `MiniMax H3 Native Exact-Audio Lock`. The final mix adds the lock node's original dialogue output to the crowd.

**The crowd.** A second branch in the same graph: `MiniMax H3 Image To Video` with a prompt that describes only a
distant talking crowd (864×480, 124 frames: only its sound is used), its own Dual-Clock sampler and guider, decoded with
the audio VAE and lowered 7 dB.

**Reference crops are optional.** A whole character sheet works as a reference by itself (lesson 2 uses one).
`H3 Reference Crop` cuts one view out of a sheet (`x`/`y` = where the crop starts as a fraction of the picture,
`width`/`height` = how much it keeps; `full` keeps the pixels, `face` caps at ~0.3 MP, `place` at ~0.33 MP). Smaller
references save memory and time on every step, and can keep a heavy workflow from spilling into system RAM.

### Lesson 2 · Juno at the rover

One queue, two stages. Stage 1: the whole Juno sheet is `<Picture 1>` (face, suit and boots), the opening frame through
`H3 Reference Crop` (place preset) is `<Picture 2>`, her line is placed at 0.9 s and locked from 0 s, so H3 makes only the
picture. The prompt is one continuous shot: Juno speaks to Bolt beside the wheel and never looks into the lens. `VAE Decode Tiled`'s frames go to `Create Video` and to `H3 Lock Picture`. Stage 2: a sound prompt in
`MiniMax H3 Image To Video`, the picture locked frame for frame, a second sampler makes the sound against it,
Mel-Band RoFormer removes the voice H3 makes too (it sees her lips move), and `H3 Voice Mix` puts her original recording
at 0 dB over the effects and ambience at +8 dB (at 0 dB they sat about 18 dB under her voice and vanished while she
talked; at +8 dB they sit about 8–10 dB under it). A `Save Audio` node keeps the effects by themselves.

**The outpost ambience.** The split that removes H3's voice also removes the background that was under it, so on its own
the outpost goes quiet while Juno talks. A third H3 pass, built like lesson 1's crowd branch, fixes that: `MiniMax H3
Image To Video` with a prompt that describes only the outpost ambience (breeze, grit on metal, a far machinery hum,
distant yard knocks, no voices), 864×480, 124 frames, its own sampler and fixed seed, decoded with the audio VAE and
added under the effects with `Audio Merge` at 0 dB, the level where the bed under her words matches the quiet moments.

### Lesson 3 · Change what he says

`H3 Face Track Crop` follows the face nearest (1110, 316) in the first frame (detector `face_yolov8m.pt`, confidence
0.35): crop factor 2.5 → a 1024² canvas to redraw, and 1.5 → 512² face photos; smoothing 21 frames (position) / 51
(size); identity tracking at 0.28. `H3 Face Frames` takes photos from frames 6, 62 and 118. SAM 3.1 masks "man's face"
(cleanup threshold 0.3, edge +16 px; latent mask +36 px). The clip's speech (0.3 s for 4.87 s, voice only) is
`<Audio 1>`; the new line is in the prompt's `<d>` tag. Strength 0.7 (`Split Sigmas Denoise`) with Differential
Diffusion; `H3 Face Stitch` pastes only the face (mask +24 px, feather 24, colour match 1, blend 1).

Sound: the clip's background goes through Mel-Band RoFormer **twice** (one pass leaves the old words faintly audible on
headphones), an H3 crowd branch (same as lesson 1) is added under it, and `H3 Voice Mix` plays the old voice until 0.3 s,
then the new line, which starts 0.25 s early (`overlap_seconds`) so a first word H3 starts a little early is never cut.

### Lesson 4 · Redub two people to Spanish

The clip (`alien_scene_english.mp4`) is an English scene where H3 made both voices: lesson 1b's graph without the lock.
Lesson 4 is lesson 3's face redraw twice in one graph, so each alien says a Spanish line in his own voice.

**Pass 1, the blue alien (left).** Same settings as lesson 3, with the tracker on (420, 225), face photos from frames
10, 80 and 150 and SAM on "alien's face". His English speech (1.0 s for 2.2 s, voice only) is `<Audio 1>`; the prompt
has him say the Spanish line at 0.4 s and finish by 3.1 s.

**Pass 2, the stone alien (right).** `Image Crop` takes the right side of pass 1's frames (x 840, 792 px wide), so the
tracker can only find him: on the full frame `face_yolov8m` loses his stone face when he turns, and a person in the
background scores higher. On that side: point (220, 225), confidence 0.6, identity tracking off, size `max_of_clip`;
`H3 Face Stitch` with `composite_anyway` (frames where the detector misses him still get the new face), then `Image
Composite Masked` puts the side back at x 840. His English speech (3.3 s for 3.1 s) is his `<Audio 1>`; his line starts
at 3.4 s and ends by 6.4 s.

**H3 Voice Window.** Each pass makes a whole soundtrack, and an alien whose prompt only says "he listens" can still
talk over his friend. `H3 Voice Window` keeps the sound free only between its start and end and holds the rest silent,
so each alien speaks only in his turn (blue 0.15–3.5 s, stone 3.25–6.58 s). Keep the window a bit wider than the line:
in our first try a window that ended at 3.2 s cut off the end of the blue alien's last word.

**Sound.** Both Spanish voices play whole (`Audio Merge`), over the clip's background split twice by Mel-Band RoFormer
plus the H3 crowd branch (−7 dB), through `H3 Voice Mix`. `Save Audio` nodes keep each alien's English voice reference
and his new Spanish voice, so you can listen to them on their own.

### Model files

| File | Size | Put it in | Download |
| --- | --- | --- | --- |
| `Minimax-h3_Singularity_ref2va_Pruned_v1.3_int8.safetensors` | 19.5 GB | `models/diffusion_models` | [WarmBloodAban/Minimax-h3_Singularity](https://huggingface.co/WarmBloodAban/Minimax-h3_Singularity) |
| `h3-realism-people-t2v-i2v-r2v.safetensors` | 125 MB | `models/loras` | [fal/MiniMax-H3-Realism-People-LoRA](https://huggingface.co/fal/MiniMax-H3-Realism-People-LoRA) |
| `minimax_h3_turbo_v4_step600_ema.safetensors` | 744 MB | `models/loras` | [larryvrh/MiniMax-H3-Turbo-Lora](https://huggingface.co/larryvrh/MiniMax-H3-Turbo-Lora) |
| `qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors` | 14.6 GB | `models/text_encoders` | [Comfy-Org/MiniMax-H3](https://huggingface.co/Comfy-Org/MiniMax-H3) |
| `minimax_h3_video_vae_int8_convrot.safetensors` | 3.0 GB | `models/vae` | [Kijai/MiniMax-H3-experimental](https://huggingface.co/Kijai/MiniMax-H3-experimental) |
| `minimax_h3_audio_vae_fp32.safetensors` | 577 MB | `models/vae` | [Comfy-Org/MiniMax-H3](https://huggingface.co/Comfy-Org/MiniMax-H3) |
| `MelBandRoformer_fp16.safetensors` (2, 3, 4) | 435 MB | `models/diffusion_models` | [Kijai/MelBandRoFormer_comfy](https://huggingface.co/Kijai/MelBandRoFormer_comfy) |
| `sam3.1_multiplex_fp16.safetensors` (3, 4) | 1.6 GB | `models/checkpoints` | [Comfy-Org/sam3.1](https://huggingface.co/Comfy-Org/sam3.1) |
| `face_yolov8m.pt` (3, 4) | 50 MB | `models/ultralytics/bbox` | [Bingsu/adetailer](https://huggingface.co/Bingsu/adetailer) |

### Custom nodes

| Pack | Used for |
| --- | --- |
| [H3 Voice Tools](ComfyUI-H3-Voice-Tools/) (this folder) | H3 Reference Crop, H3 Place Voice, H3 Lock Picture, H3 Voice Mix, H3 Face Frames, H3 Voice Window |
| [H3 Native Audio Lock](ComfyUI-H3-NativeAudioLock/) (this folder) | MiniMax H3 Native Exact-Audio Lock (lesson 1, part 2) |
| [comfyui-minimax-h3-audio-T8](https://github.com/T8mars/comfyui-minimax-h3-audio-T8) by T8mars | Timed Background Bed Lock, Dual-Clock sampler |
| [ComfyUI-MiniMax-H3-Turbo](https://github.com/Larryvrh/ComfyUI-MiniMax-H3-Turbo) by Larryvrh | MiniMax H3 Turbo LoRA loader |
| [ComfyUI-H3-FaceRefine](https://github.com/Carasibana/ComfyUI-H3-FaceRefine) by Carasibana | H3 Face Track Crop, H3 Face Stitch (lessons 3, 4) |
| [ComfyUI-MelBandRoFormer](https://github.com/kijai/ComfyUI-MelBandRoFormer) by kijai | Voice / sound split (lessons 2, 3, 4) |
| [ComfyUI-VideoHelperSuite](https://github.com/Kosinkadink/ComfyUI-VideoHelperSuite) by Kosinkadink | Load Video (lessons 3, 4) |
| [MaskVidExperiments](https://github.com/drozbay/MaskVidExperiments) by drozbay | Mask cleanup, mask to latent space (lessons 3, 4) |

MiniMax H3 Reference To Video / Image To Video, SAM 3, Audio Merge, Audio Adjust Volume, Save Audio, Image Crop, Image Composite Masked, Create Video and
Save Video are built into recent ComfyUI.

### H3 Voice Tools

| Node | What it does |
| --- | --- |
| H3 Reference Crop | Cuts part of a picture (fractions x, y, width, height) and optionally shrinks it: `face` ~0.3 MP, `place` ~0.33 MP, `full` keeps the size. Optional: it saves memory |
| H3 Place Voice | Puts a voice line at a start time inside a clip-length silent track (48 kHz stereo) |
| H3 Lock Picture | Locks a clip's picture frame for frame, so only the sound is generated |
| H3 Voice Mix | A voice over background sounds; optionally switches from an old voice to a new one at a time, with an overlap |
| H3 Face Frames | Picks three face photos from a clip's face crops (for lessons 3, 4) |
| H3 Voice Window | Lets H3 make sound only between a start and an end time; the rest stays silent (for lesson 4, one speaker per pass) |

### Limits we tested (a 10 GB card)

- 1632×928 at 24 fps: 124 frames (lessons 1, 2 and 3) and 158 frames (lesson 4). Longer clips were not tested here.
- Time grows faster than length: lesson 2 took 23 min 45 s at 158 frames (6.6 s) and 16 min 32 s at 124 frames (5.2 s).
  It costs about twice lesson 1 because H3 runs at full size twice (the picture, then the sound against it).
- Lesson 3 was tested on a single-shot clip with one face; `H3 Face Track Crop` follows the face picked by the X/Y point.
- Lesson 4 was tested on one single-shot clip with two speakers who take turns; each pass redraws one face.
