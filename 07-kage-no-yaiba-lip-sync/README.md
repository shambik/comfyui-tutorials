# Lip-sync to a song: how we made Kage no Yaiba sing (MiniMax H3)

[![Kage no Yaiba, Blade of Shadow, thumbnail](thumbnail.jpg)](https://youtu.be/gabibsnrsoU)

> ▶ **Watch the official clip:** [Kage no Yaiba (影の刃) – Blade of Shadow | Official Music Video](https://youtu.be/gabibsnrsoU) (4:09).
> This is the finished music video, not a guide. A video tutorial will come later; the written guide is this page.

The ComfyUI workflow behind the singing shots of *Kage no Yaiba*, made locally on an **RTX 3080 10 GB**. You give it two
pictures of a singer and a song. It makes the singer perform the song, in your scene, with the lips on the vocal.
Verse 1 of the clip (1:00 to 1:11) is one run of this setup.

| Workflow | What it makes | Time on the RTX 3080 |
| --- | --- | --- |
| [`Lip_Sync_Song_Ref2V`](workflows/Lip_Sync_Song_Ref2V.json) | Three singing shots of about 5 s, cut together: 15.5 s, 1632×928, 24 fps, with your song as the sound | about 25 min |

Drag the file onto the ComfyUI canvas. The pictures and the song from the clip are not included, so the **Picture 1**,
**Picture 2** and **SONG** nodes show red until you load your own.

## How it works

This is *reference to video*: H3 builds the shot from your pictures and a prompt, so the singer can move, walk and
change angle. It does not animate the mouth of a finished video.

For lip-sync, the song itself is placed inside what H3 is generating and locked there. H3 has to make a picture that
fits that sound, so the mouth, the breathing and the body follow the voice. The finished video gets your original song
as its sound, not a copy made by the model.

A song is longer than one H3 shot, so the workflow makes several shots in a row. Each one automatically gets the next
piece of the song.

## Step by step

1. **Picture 1: the singer in the scene.** One 16:9 picture that shows the singer, the outfit and the place, about
   1672×941. It decides how the shot looks, so it is worth getting right.
2. **Picture 2: the face.** A tight crop of the same face, about 400×500 pixels. Crop out the background and most of the
   clothes: whatever is in this picture can leak into the video.
3. **SONG: load it here.** Load the full song, not only the vocals.
4. **SONG START.** `start_index` is the second where your line starts. Start just before the
   first word. Leave `duration` at 15.7: it has to cover all three shots (15.5 s).
5. **PROMPTS per shot.** Pick a shot in the list and change what happens in it. See below.
6. **Run.** The result is saved in `ComfyUI/output` as `lip_sync_song`.

For another take, open **Shots plan**, press **Show advanced**, and press **New random** at each scene seed.

### What to write in the prompts

Keep the layout of the example. Three parts matter most:

- `r34l1sm` stays the first word. It switches on the realism LoRA.
- Change only the first sentence after `[Shot 1]` for each shot: the framing, one camera move, one simple action, and
  that the singer **sings the line**.
- Keep the sentence about the lips matching every syllable and closing between phrases, and the two song lines at the
  end.

Describing the singer in `<Subject 1>` helps to hold the look (hair, eyes, beard, clothes). You don't need to write the
lyrics: Kage is sung in Japanese and the lyrics were never in the prompt.

## Which settings do the lip-sync

If you want to add this to your own Context-Loop workflow, these are the parts that matter:

| Node | Setting |
| --- | --- |
| **Join style + LIP-SYNC** (Generation Profile) | `audio_profile` = **Lip-sync to source audio** |
| **Song timeline** (Source Timeline) | gets the trimmed song in `source_audio` |
| **Check plan**, **Loop start**, **Join parts** | all three get the song timeline |
| **Carry over from last part** (Chain Context) | the H3 **audio VAE** must be connected, or the song can't be locked |

The rest is our usual realism recipe, the same as [tutorial 05](../05-book-trailer-singularity-realism/):

- Singularity v1.3 (reference version, pruned int8), Realism People LoRA 1.0, Turbo v4 EMA-600 LoRA 1.0
- T8 dual-clock sampler: 8 steps, `beta`, shift 12 (video) and 3 (audio)
- INT8 attention, reference image size `max`

## Cuts or one flowing take

The workflow cuts to a new shot every 5 s, like verse 1 of the clip. You can change that in **Shots plan**: press
**Show advanced** and scroll to the scenes.

- **One flowing take:** for scenes 2 and 3, set **Incoming transition** to *Inherit Chain Policy* and the length to
  **141** frames. The take is then 15.1 s. Start the prompts of shots 2 and 3 with what happens next instead of
  "Hard cut to". We used both kinds in the clip.
- **One 5 s shot:** delete scenes 2 and 3. This is also the quickest way to test your pictures and song: about 8 min.

## What we learned making the clip

- **End the shot where the words end.** When nobody sings, the mouth starts to follow the instruments. In verse 1 the
  words end at 1:11.4, so we cut to the band there.
- **Don't mute the parts without words.** We tried silence in those places: the lips still moved sometimes, and the clip
  goes quiet. Cutting away works better.
- **Lips closed on purpose:** for shots without singing, say in the prompt that the lips stay closed and relaxed the
  whole time. If there are vocals in that part of the song, load an instrumental version for that shot and put
  the full song back in the edit.
- **Tell the camera where to stop.** With only "pushes in slowly", one of my tests ended so close that the mouth left
  the picture. The shipped prompt now says to stop while the mouth and chin are still inside the picture.
- **Medium and close shots sing best.** When the singer walks far away, the face gets small, and H3 likes to jump to a
  close-up to show it.
- **Give the camera one slow move per shot.** Locked shots looked boring in the edit.
- **Never start from closed eyes or a frozen pose.** H3 can lose the eye colour, or keep the pose.
- **Check the joins of a flowing take.** The first half second after a join can show a frame you don't want. Cut around
  it.
- **Put the original song under your final edit** and line the shots up by their start time, so the sound stays
  continuous.

The clip's 2K upscale and 48 fps smoothing were separate steps, see [tutorial 03](../03-upscale-and-smoothing/).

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

- [comfyui-minimax-h3-audio-T8](https://github.com/T8mars/comfyui-minimax-h3-audio-T8): the sampler
- [ComfyUI-MiniMax-H3-Turbo](https://github.com/Larryvrh/ComfyUI-MiniMax-H3-Turbo): the Turbo LoRA loader
- [ComfyUI-MiniMaxH3-Context-Loop](https://github.com/ethanfel/ComfyUI-MiniMaxH3-Context-Loop): the shots, the song
  timeline and the join (tested with commit `43afeff`)
- [ComfyUI-VideoHelperSuite](https://github.com/Kosinkadink/ComfyUI-VideoHelperSuite): loads the joined video

## Setup used

- RTX 3080 10 GB, 64 GB RAM, Windows 10
- ComfyUI **0.45**
- Close other GPU apps before a run: this workflow uses almost all of a 10 GB card.

Only use faces, voices and songs you have the right to use. Models keep their own licenses. MiniMax H3's community
license has territory and commercial limits, so read it before you use the results. The clip, the song and the thumbnail
are not covered by this repository's license.
