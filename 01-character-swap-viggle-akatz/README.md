# Character swap in ComfyUI: Viggle Remake and akatz Character Swap V1.5

> ▶ **Video tutorial for this folder:** [ComfyUI Character Swap Tutorial: Viggle Remake, akatz V1.5, Long Clips & New Backgrounds](https://youtu.be/kO0g-Rd2Wdo) (24:42).
> It builds every workflow step by step, including the 25-second long clip (`06_long_clip_25s`).
>
> ▶ **Short overview first:** [Swap Anyone Locally Using AI (ComfyUI on 10GB VRAM)](https://youtu.be/9ouAOTWdbwM) (5:54). It compares
> the two methods and shows their limits; it doesn't build the workflows.

Everything you need to follow the video tutorial: the **Viggle Remake Long** node pack, Viggle's own nodes, one
ComfyUI workflow per lesson (Viggle and akatz), the source clips, and download links to every model file. Everything was tested on an **RTX 3080 10 GB** with 64 GB
of system RAM.

| Folder | What's in it |
| --- | --- |
| [`ComfyUI-Viggle-Remake-Long/`](ComfyUI-Viggle-Remake-Long/) | Our node pack: Viggle Long Swap, Viggle Character, Viggle Pick Frame, Viggle Align Keyframe, plus `install.bat` |
| [`ComfyUI-Viggle-Remake/`](ComfyUI-Viggle-Remake/) | Viggle's own Viggle Remake nodes (needed), unchanged from Viggle, Apache-2.0 |
| [`workflows/`](workflows/) | One Viggle workflow per lesson; drag a file onto the ComfyUI canvas |
| [`workflows/akatz/`](workflows/akatz/) | The akatz workflows from the video, ready to run (H3 Relay's workflow with our settings, GPL-3.0) |
| [`inputs/`](inputs/) | The AI-generated source clips used in the video (24 fps), the character sheet and the painted keyframe of workflow 10; copy them into `ComfyUI/input` |
| [`examples/`](examples/) | The result of workflow 10, to compare against |

Included: the character sheet `inputs/tut_suitman.png` and the painted keyframes of workflows 02, 05, 06, 09 and 10,
so those run as they are. The other workflows load character pictures that are **not** included: pick your own picture
in each Load Image node listed here before you queue.

| Workflow | Load Image / Load Video that needs your own file |
| --- | --- |
| `03_two_people_painted` | `tut_paint_cafe_061.png`: your painted cafe frame with both new people |
| `04_two_people_pictures` | `tut_recordstore.png`: a picture of the second new person |
| `07_selfie_render1_pictures_only` | `tut_char_fedora.png`, `tut_char_cap.png`, `tut_char_pilot_clean.png`: a picture of each new person |
| `08_selfie_render2_only_the_pilot` | the three pictures above, render 1's output as the video, and your two painted frames |
| `akatz/a1_one_person`, `akatz/a4b_two_people_pass2_right` | `tut_recordstore.png` (a4b also loads pass 1's output) |

## Setup used in the video

- RTX 3080 10 GB, 64 GB RAM, Windows 10, NVIDIA driver 610.88
- ComfyUI **0.44** (MiniMax H3 support), PyTorch 2.11, CUDA 13.0, Python 3.12
- Launch flags: `python main.py --reserve-vram 0.9 --enable-dynamic-vram --async-offload 2`
- Close other GPU programs before a run: H3 sits near 9.5 GB.

## Install the nodes

1. Download this repository (Code → Download ZIP) and unzip it.
2. Double-click `01-character-swap-viggle-akatz/ComfyUI-Viggle-Remake-Long/install.bat`. It finds your ComfyUI, or
   asks you to drag the ComfyUI folder into its window. It then copies our nodes and Viggle's own nodes into
   `custom_nodes`. It does not restart anything.
3. Restart ComfyUI, double-click the canvas and type `Viggle`.

To install by hand instead (any system), copy both `ComfyUI-Viggle-Remake-Long` and `ComfyUI-Viggle-Remake` into
`ComfyUI/custom_nodes`. No extra Python packages are needed.

For akatz, install **H3 Relay**: [github.com/akatz-ai/h3-relay](https://github.com/akatz-ai/h3-relay) (GPL-3.0).

## Model files

Download each file into the ComfyUI folder shown. The models have their own licenses: read them on each page.

### Viggle Remake

| File | Size | Put it in | Download |
| --- | --- | --- | --- |
| `viggle_remake_swap_pruned_int8_convrot.safetensors` | 21 GB | `models/diffusion_models` | [Viggle/Viggle-Remake → int8/](https://huggingface.co/Viggle/Viggle-Remake/blob/main/int8/viggle_remake_swap_pruned_int8_convrot.safetensors) |
| `viggle_remake_edit_pruned_int8_convrot.safetensors` (background change only) | 21 GB | `models/diffusion_models` | [Viggle/Viggle-Remake → int8/](https://huggingface.co/Viggle/Viggle-Remake/blob/main/int8/viggle_remake_edit_pruned_int8_convrot.safetensors) |
| `qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors` | 15.7 GB | `models/text_encoders` | [Comfy-Org/MiniMax-H3](https://huggingface.co/Comfy-Org/MiniMax-H3/blob/main/text_encoders/qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors) |
| `minimax_h3_video_vae_fp16.safetensors` | 5.2 GB | `models/vae` | [Comfy-Org/MiniMax-H3](https://huggingface.co/Comfy-Org/MiniMax-H3/blob/main/vae/minimax_h3_video_vae_fp16.safetensors) |
| `minimax_h3_audio_vae_fp32.safetensors` | 0.6 GB | `models/vae` | [Comfy-Org/MiniMax-H3](https://huggingface.co/Comfy-Org/MiniMax-H3/blob/main/vae/minimax_h3_audio_vae_fp32.safetensors) |

### akatz Character Swap V1.5 (plus the text encoder and VAEs above)

| File | Size | Put it in | Download |
| --- | --- | --- | --- |
| `minimax_h3_ref2va_pruned_int8_convrot.safetensors` | 21 GB | `models/diffusion_models` | [Comfy-Org/MiniMax-H3](https://huggingface.co/Comfy-Org/MiniMax-H3/blob/main/diffusion_models/minimax_h3_ref2va_pruned_int8_convrot.safetensors) |
| `h3_character_swap_v1.5.safetensors` | 0.16 GB | `models/loras/character_swap` | [akatz-ai/MiniMax-H3-Character-Swap-LoRA](https://huggingface.co/akatz-ai/MiniMax-H3-Character-Swap-LoRA/blob/main/h3_character_swap_v1.5.safetensors) |
| `minimax_h3_fl2v_turbo_8step_v1.0_768p_comfyui_bf16.safetensors` | 2 GB | `models/loras/character_swap` | [lightx2v/Minimax-h3-Turbo](https://huggingface.co/lightx2v/Minimax-h3-Turbo/blob/main/minimax_h3_fl2v_turbo_8step_v1.0_768p_comfyui_bf16.safetensors) |
| `sam3.1_multiplex_fp16.safetensors` | 1.75 GB | `models/checkpoints` | [Comfy-Org/sam3.1](https://huggingface.co/Comfy-Org/sam3.1/blob/main/checkpoints/sam3.1_multiplex_fp16.safetensors) |

## The workflows

Copy `inputs/*.mp4` into `ComfyUI/input`, drag a workflow onto the canvas, and pick your own pictures in the Load
Image nodes. Times are measured on the RTX 3080 and include model loading.

| Workflow | Lesson | Clip | Time |
| --- | --- | --- | --- |
| `00_last_frame_for_joining_clips` | Take a clip's exact last frame (Pick Frame, frame -1), to start the next generated clip on it | `tut_promenade_clip1.mp4` | ~1 s |
| `01_picture_mode` | One person from a plain picture | `tut_promenade_24fps.mp4` (9.6 s) | 16.7 min |
| `01b_picture_mode_480` | The same swap at **resolution 480** (832×480): about 3× faster | promenade | 5.5 min |
| `02_painted_keyframe` | One person from an edited keyframe | promenade | 16.9 min |
| `03_two_people_painted` | Two people, both edited into one keyframe | `tut_cafe_24fps.mp4` | 17.0 min |
| `04_two_people_pictures` | Two people from plain pictures | cafe | 17.0 min |
| `05_people_who_come_and_go` | Frame ranges per person, two keyframes | `tut_crossing_24fps.mp4` | 17.4 min |
| `06_long_clip_25s` | The same workflow on a 25 s clip (6 windows) | `tut_promenade25_24fps.mp4` | 47.6 min |
| `07_selfie_render1_pictures_only` | Busy selfie, render 1: three characters with plain pictures | `tut_selfie15_24fps.mp4` (15.4 s) | 33 min |
| `09_background_change` | New background with Viggle Long Edit (edit model); the background moves with the camera | promenade | 16.7 min |
| `10_person_clothes_background_change` | Change the person, their clothes and the place in one pass with Viggle Long Edit (`edit_what` = person, clothes or objects); the new look comes from one painted keyframe | promenade + `tut_edit_keyframe_oldtown.png` | 17.6 min |
| `08_selfie_render2_only_the_pilot` | Busy selfie, render 2: only the person render 1 missed | render 1's output (copy it into `ComfyUI/input` and pick it in Load Video) | 31 min |

Viggle Long Swap and Long Edit have a **resolution** field (last field on the node): `736 (1280x736)` is what the workflows use, `480 (832x480)` is about 3× faster. If you update the nodes and open an older workflow, the new field can hide below the node: drag its bottom-right corner down. Viggle outputs 1280×736 (0.94 MP) at the default. The source clips are 1664×928 (1.5 MP, MiniMax H3) or 1888×1056 (2 MP, LTX).

### Viggle Long Swap and the ~5 s windows

Viggle Remake takes up to 345 frames (14.4 s) per pass. On a 10 GB card about 124 frames (5.2 s) fit: 124 frames
use 9.5 GB, 141 frames 9.9 GB, and 175 frames stream weights from RAM at ~7.6 min per step. So the node's
window length defaults to 124 frames (5.17 s). Viggle Long Swap splits longer clips into windows. Each window starts on the
previous window's last 17 frames, and its last frame is pinned as the next window's keyframe, so the joins don't
show. On a card with more VRAM, raise **window_seconds** (or window_frames, they're linked; right under the model files)
up to 14.38 s to get fewer joins (not tested here). Every frame number has
a linked **seconds** field: type the time you see in the player and the frame number follows.

Plan for about 7 minutes per 5 seconds of video. On 64 GB of RAM, keep one run to about 25 s.

### Background change (workflow 09)

**Viggle Long Edit (background)** keeps the people and replaces the place around them, with Viggle Remake's edit
model. Fill in `keep` (who stays), `setting_from`, `setting_to` (the new place, in detail) and `camera` (how the camera
moves, so the background moves the same way). Connect one frame with the background edited to `keyframe_1`, and leave
`pin_keyframe` **off**: the edited frame is then a look reference and the background moves with the camera. With it
on, the background freezes on that picture.

### Person, clothes and place change (workflow 10)

Viggle Long Edit is not only for backgrounds. With **edit_what** set to `person, clothes or objects`, the person in
the source is replaced by the one in your painted keyframe: new face, new clothes, new objects and a new place, moving
exactly as in the source. In the test, a grey-bearded man in a denim jacket on a beach promenade became a bald man in
sunglasses, a plain grey t-shirt and jeans on an old-town cobblestone street. The movements (the handshake gesture, the
laugh, the pointing at the end) follow the source, and the new person and street hold across the join at 5.2 s.
Result: [`examples/10_edit_person_clothes_background.mp4`](examples/10_edit_person_clothes_background.mp4).

1. **Pick Frame** (frame 60, 2.5 s) and **Save Image**, as in "Painted keyframes" below.
2. Paint that frame with the new look: the new person (use a character sheet such as `inputs/tut_suitman.png`), their
   clothes, and the new place, in the same pose and framing. The keyframe of the test, `inputs/tut_edit_keyframe_oldtown.png`,
   was made with an image model and this instruction: *replace the man with the man from the character sheet, keeping his
   face, bald head, goatee and round dark-green sunglasses, but dress him in a plain heather-grey t-shirt, dark-blue jeans
   and white sneakers; same pose, position, size and framing; replace the whole background with a narrow sunny old-town
   cobblestone street with warm sandstone houses, wooden shutters and a cafe; same light and camera height.*
3. **Viggle Align Keyframe** (the video, your painted frame, the same time) into `keyframe_1`, with `keyframe_1_frame` 60.
4. On Viggle Long Edit: `edit_what` = `person, clothes or objects`, **pin_keyframe on** (the new person is pinned at
   that moment; in background mode it stays off). Fill in `setting_from` (the original person and place), `setting_to`
   (the new person, clothes and place, as the keyframe shows them), `keep` (what stays: the walking, the camera, the
   light) and `camera`.

Same limits as the background change: about 7 minutes per 5 seconds of video on the RTX 3080 (the 9.6 s test took
17.6 min at 1280×736). Paint only one frame, in the first window.

### Painted keyframes (edited frames)

A painted keyframe is one frame of your video, edited in an image editor or image model so the new person stands
where the old one stood, in the same pose.

1. **Viggle Pick Frame** at the moment you want (first ~4.5 s), with `editor_margin` 7 if your image model zooms in
   when it edits. Connect **Save Image**, select it, and press the **blue play button** above it ("Execute to
   selected output nodes"). Only that branch runs, and the frame is saved in about a second.
2. Edit it yourself, outside ComfyUI, in an image editor or an image model: the new person in the same pose, size and
   place. ComfyUI does not paint it: Pick Frame and Save Image only export the original frame.
3. Pick **your edited file** in the Load Image node that feeds Viggle Align Keyframe. If that node holds the unedited
   frame (or any frame where the old person still stands), Viggle pins the old person and the swap does not happen.
4. **Viggle Align Keyframe** (the video, your edited image, the same time) lines it up with the source frame and
   matches the colours. Connect it to `keyframe_1`, with the same time in `keyframe_1_seconds`.

### People who walk in later, and talking faces (workflows 07 and 08)

An edited keyframe makes the new face copy its expression, which holds a talking mouth still. A later window only
sees what the window before it showed. So the busy selfie uses two renders:

1. **Render 1, plain pictures only** (workflow 07): every character gets a picture, with no keyframe. The faces
   follow the talking. Viggle may miss someone who only walks in later.
2. **Render 2, only the missed person** (workflow 08): render 1 is the source video, and one Viggle Character
   remains, the missed person with their picture. `keyframe_1` is render 1's own frame (unedited). For each moment
   they walk in: Pick Frame on render 1, edit **only them** in, then **Viggle Align Keyframe** with
   **keep_unchanged** on. Every other pixel stays exactly as rendered, so nobody else can change.

Never give a later window a frame that redraws people who are already in the shot: they jump to that version.

## akatz Character Swap V1.5

The workflows in [`workflows/akatz/`](workflows/akatz/) are H3 Relay's `H3-Character-Swap.json` with the settings
from the video already set, and Create Video's `chroma_subsampling` already fixed. They are GPL-3.0, like H3 Relay.

| Workflow | Lesson | Clip |
| --- | --- | --- |
| `a1_one_person` | One person from a picture | promenade |
| `a2_talking_closeup` | Talking close-up | `tut_closeup_24fps.mp4` |
| `a3_crossing_limit` | The limit: the mask jumps to the man walking in | crossing |
| `a3c_crossing_trimmed_fix` | The fix: duration trimmed to 3.6 s | crossing |
| `a4_two_people_pass1_left` | Two people, pass 1: the man on the left | cafe |
| `a4b_two_people_pass2_right` | Pass 2: the man on the right; the source is pass 1's output (copy it into `ComfyUI/input` and pick it) | pass 1's output |

Settings used in the video:

- **Prepare Source:** resolution `480` on 10 GB (outputs 960×512); `duration_seconds` = your clip length.
- **SAM description:** the person to replace, by what you can see. **Select Mask:** `largest` / `leftmost` / `rightmost`.
- **LoRAs:** Turbo 8-step + Character Swap V1.5. **Sampling memory:** 6 GB.
- **On ComfyUI 0.44,** set Create Video's `chroma_subsampling` to `auto` before the first run. It loads as `none`,
  and ComfyUI then silently skips Save Video.
- One person per pass. For two people, run again with the first result as the source.
- If the person leaves the shot, the mask can jump to someone else. Trim the clip to the part with your person
  (`duration_seconds`).

Measured: 9.6 s, one person: 12.1 min · 10 s close-up: 13 min · 3.6 s trimmed: 4.2 min · two people (two passes): 24 min.

## Credits

[Viggle Remake](https://huggingface.co/Viggle/Viggle-Remake), [MiniMax H3 (Comfy-Org)](https://huggingface.co/Comfy-Org/MiniMax-H3),
[akatz Character Swap LoRA](https://huggingface.co/akatz-ai/MiniMax-H3-Character-Swap-LoRA),
[H3 Relay](https://github.com/akatz-ai/h3-relay), [lightx2v Turbo](https://huggingface.co/lightx2v/Minimax-h3-Turbo),
[SAM 3.1 (Comfy-Org)](https://huggingface.co/Comfy-Org/sam3.1). The source clips were generated with MiniMax H3 and
LTX.
