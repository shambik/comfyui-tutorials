# Node-by-node guide

The video explains the key nodes of each workflow. This guide explains **every** node, in the order the video
builds it, with its exact settings and wires. The workflows are in `workflows/` (drag one onto the ComfyUI canvas)
and `api/` (the same graphs in API format). Inputs are in `inputs/`. To set everything up, run `install.bat`:
it installs the node packs, the models and the inputs after you answer Y (Python packages: see below); the
[README](README.md#install) lists every node pack and model with its download link if you prefer to do it by hand.
Times are fresh runs (nothing cached) on an RTX 3080 with 10 GB.

> **ABOUT PYTHON PACKAGES: `install.bat` CAN INSTALL THE PYTHON PACKAGES THREE OF THE NODE PACKS NEED, BUT ONLY
> AFTER A SEPARATE Y/N QUESTION THAT LISTS THEM. THEY GO INTO THEIR OWN FOLDER (`h3_voice_python_packages`, NEXT
> TO YOUR COMFYUI FOLDER). NOTHING ALREADY INSTALLED IN COMFYUI'S PYTHON IS CHANGED, UPGRADED OR REMOVED, SO IT
> WON'T BREAK YOUR ENVIRONMENT. TO UNDO IT, DELETE THAT FOLDER AND `h3_voice_python_packages.pth` IN COMFYUI'S
> `site-packages`.**

Nodes marked ★ are the ones the video talks through.

## Contents

- [Lesson 1 · Night market: keep his line, H3 plays the other one](#lesson-1--night-market-keep-his-line-h3-plays-the-other-one)
- [Lesson 1, part 2 · Both lines recorded](#lesson-1-part-2--both-lines-recorded)
- [Lesson 2 · Juno at the rover: her line, H3 adds the sounds](#lesson-2--juno-at-the-rover-her-line-h3-adds-the-sounds)
- [Lesson 3 · Change what he says, in his own voice](#lesson-3--change-what-he-says-in-his-own-voice)
- [Lesson 4 · Redub two people to Spanish, in their own voices](#lesson-4--redub-two-people-to-spanish-in-their-own-voices)

## Lesson 1 · Night market: keep his line, H3 plays the other one

Workflow: `workflows/1b_market_h3_blue_voice.json` · fresh run: **8 min 44 s**

Lesson one. Two aliens in a night market. The stone alien's line is a recording, and it stays exactly as recorded. The blue alien's line is made by H3, together with the picture.

This is the only sound we bring in: the stone alien's line. Everything else you'll hear, the blue alien and the market, comes out of H3.

**At a glance:** 8 steps Dual-Clock · beta · 2.1 s lock starts H3 voice before it · int8 attention + int8 video VAE · -7 dB H3 crowd under the voices

### Models

**1. Load Singularity (int8)** ★ · `UNETLoader`

> MiniMax H3 Singularity int8: fits a 10 GB card.

Start with Load Diffusion Model and pick MiniMax H3 Singularity, the int8 version, which fits a ten gigabyte card.

Settings: `unet_name` = `Minimax-h3_Singularity_ref2va_Pruned_v1.3_int8.safetensors` · `weight_dtype` = `default`

**2. Realism people LoRA** · `LoraLoaderModelOnly`

> Realism people LoRA at 1.0: real skin and faces.

Connect its model output to Load LoRA, and choose the realism people LoRA at strength one. It gives skin and faces a real, filmed look.

Settings: `lora_name` = `h3-realism-people-t2v-i2v-r2v.safetensors` · `strength_model` = `1`

Wires in: `model` ← Load Singularity (int8)

**3. Turbo v4 LoRA** ★ · `MiniMaxH3TurboLoRA`

> Turbo v4 LoRA: 8 steps. Low VRAM on for 10 GB.

Wire that into the Turbo v4 LoRA. Turbo lets eight steps do the work of twenty. Switch low VRAM on for a ten gigabyte card.

Settings: `lora_name` = `minimax_h3_turbo_v4_step600_ema.safetensors` · `strength` = `1` · `low_vram` = `on`

Wires in: `model` ← Realism people LoRA

**4. int8 attention** · `ModelAttentionBackend`

> int8 attention (comfy kitchen). Every sampler uses this model.

Then Model Attention Backend, set to comfy kitchen attention. That's int8 attention: faster, and the picture looks the same. This node's output is the model every sampler uses.

Settings: `attention` = `comfy kitchen attention`

Wires in: `model` ← Turbo v4 LoRA

**5. H3 text encoder** · `CLIPLoader`

> Qwen3-VL 32B text encoder, type minimax.

Load CLIP with the Qwen three VL thirty two B text encoder, type minimax. It reads the prompt for H3.

Settings: `clip_name` = `qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors` · `type` = `minimax` · `device` = `default`

**6. Video VAE** · `VAELoader`

> Video VAE (int8): latents to frames.

The int8 video VAE turns latents into frames.

Settings: `vae_name` = `minimax_h3_video_vae_int8_convrot.safetensors`

**7. Audio VAE** · `VAELoader`

> Audio VAE: latents to sound. The lock needs it too.

And the audio VAE turns latents into sound. The voice lock needs it too.

Settings: `vae_name` = `minimax_h3_audio_vae_fp32.safetensors`

### Pictures

**8. Load Image** · `LoadImage`

> The stone alien's character sheet.

Now the pictures. Load the stone alien's character sheet.

Settings: `image` = `rock_alien_sheet.png`

**9. Picture 1 · stone alien (crop)** · `H3ReferenceCrop`

> Crop x 0.25 · width 0.36 · y 0 · height 1. Optional: saves memory.

H3 Reference Crop cuts one view out of the sheet. X is where the crop starts across the picture, and width is how much it keeps: here from twenty five percent, thirty six percent wide, at full height. Full keeps the pixels at their original size. You don't have to crop: a whole sheet works as a reference by itself. Cropping just makes each picture smaller, which saves memory and time on every step, and can keep a heavy workflow from spilling into system RAM.

Settings: `role` = `full` · `x` = `0.25` · `y` = `0` · `width` = `0.36` · `height` = `1`

Wires in: `image` ← Load Image

**10. Load Image** · `LoadImage`

> The blue alien's character sheet.

Load the blue alien's sheet.

Settings: `image` = `blue_alien_sheet.png`

**11. Picture 2 · blue alien (crop)** · `H3ReferenceCrop`

> Crop x 0.21 · width 0.41 · full height.

His crop starts at twenty one percent and keeps forty one percent of the width, at full height again.

Settings: `role` = `full` · `x` = `0.21` · `y` = `0` · `width` = `0.41` · `height` = `1`

Wires in: `image` ← Load Image

### Reference

**12. Reference to video** ★ · `MiniMaxH3ReferenceToVideo`

> Picture 1 stone, Picture 2 blue. 1632×928 · 124 frames.

MiniMax H3 Reference To Video. The stone alien goes into picture one, the blue alien into picture two, and the prompt calls them picture one and two. Connect the text encoder and both VAEs. It makes an empty video and sound latent, sixteen thirty two by nine twenty eight, a hundred and twenty four frames. Its conditioning goes to the guider, and its latent goes to the voice lock.

Settings: `width` = `1632` · `height` = `928` · `length` = `124` · `ref_image_size` = `match`

`prompt`:

```text
r34l1sm

subject_definitions:
<Subject 1> is the stone-bodied alien from <Picture 1>, preserving his facial identity: rough grey-brown stone plates with green moss in the cracks, a tall pointed stone head, deep-set brown eyes, a wide lipless mouth, round pink-tinted sunglasses with thin gold frames and a loose rainbow tie-dye tank top. His identity and appearance remain consistent throughout.
<Subject 2> is the blue-skinned alien from <Picture 2>, preserving his facial identity: smooth blue skin with faint darker blue stripes and fine gold flecks, a long face, high cheekbones, olive-green eyes, a knitted beanie with red, yellow, green and black zigzag stripes, thin dark braids with red beads, a small red tassel necklace and a bare chest. His identity and appearance remain consistent throughout.

summary:
[reference generation] A five-second cinematic dialogue in two shots with one hard cut, in a crowded, brightly lit night street-food market on an alien world: <Subject 2> swears his story is true, and <Subject 1> refuses to believe it, laughing.

retention_analysis:
<Subject 1>: fully_preserved - face, stone texture, pink sunglasses and tie-dye tank top remain consistent.
<Subject 2>: fully_preserved - face, blue striped skin, beanie, braids and tassel necklace remain consistent.
<Picture 1>, <Picture 2>: fully_preserved - facial identity references only; both men are always in the night market, never against a plain or studio background.

detailed_description:
[Shot 1] From 00:00.000, a medium close-up of <Subject 2> from the chest up, shot on a 65mm lens in the night street-food market, bright and well exposed: a strong warm key light from the stall lamps lights his face clearly, a soft cool fill from pink and green neon opens every shadow, colours rich and vivid, sharp detail in his eyes and skin; string lights glow soft behind him, steam rises from a grill at the left and shoppers drift past far behind. He is turned three-quarters toward his friend just off the left edge of the frame. His olive-green eyes are wide open and stay on his friend the whole time, with one quick blink. He leans in, his eyebrows lifting, and at 00:00.300 says with a sincere grin, his lips matching every word:
<d>[English] I swear on my beanie!</d>
As he says it, his hand comes up and taps the knitted beanie once. He holds his friend's eyes, tilts his head and breathes out through a hopeful smile.

[Shot 2] At 00:02.100, a hard cut to a medium close-up of <Subject 1> from the chest up, his rainbow tie-dye tank top clearly in frame, same 65mm lens, same market, bright and well exposed with the same strong warm key light and cool neon fill, colours rich and vivid, sharp detail in the stone, moss and glasses; neon and string lights soft behind him, steam drifting from a pot at the right. He is turned three-quarters toward his friend just off the right edge of the frame. His brow ridge rises behind the pink sunglasses and, from 00:02.200, he answers, laughing in disbelief, his stone lips matching every word, as he raises one hand beside his chin and points a thick stone finger sideways to the right at his friend, the hand staying close to his face, in focus, never reaching toward the camera:
<d>[English] You did NOT. You absolutely did not!</d>
On "NOT" he shakes his head once; on the second "did not" the finger jabs the air. At 00:04.600 he snorts a short laugh, lowers the finger, blinks and keeps shaking his head with a grin, his shoulders bouncing. Real practical creature-effects detail: textured blue skin with fine pores, rough stone with moss, true-to-life colour.



overall_soundscape:
The blue alien speaks in a close, clear voice followed by the stone alien. The foreground dialogue has a natural outdoor perspective. The market crowd continues at a distance across the cut.

non_diegetic_music:
N/A
```

Wires in: `clip` ← H3 text encoder · `vae` ← Video VAE · `audio_vae` ← Audio VAE · `ref_images.ref_image_0` ← Picture 1 · stone alien (crop) · `ref_images.ref_image_1` ← Picture 2 · blue alien (crop)

### Voice lock

**13. Stone alien line** · `LoadAudio`

> The stone alien's recorded line.

Now the voice. Load Audio, with the stone alien's line.

Settings: `audio` = `rock_alien_line.wav`

**14. Place the stone line** ★ · `H3PlaceVoice`

> Place it at 2.2 s in a silent, clip-long track.

H3 Place Voice puts the line at two point two seconds inside a silent track as long as the clip.

Settings: `start_seconds` = `2.2` · `clip_seconds` = `5` · `tail_pad_seconds` = `0.5`

Wires in: `voice` ← Stone alien line

**15. Lock from (s)** ★

> Float 2.1: where the lock starts. This input takes a wire.

Add a Float node set to two point one. That's where the lock starts, and this input only accepts a wire.

**16. Lock the stone line from 2.1 s** ★ · `MiniMaxH3TimedAudioBedLockT8`

> Free before 2.1 s (H3's blue line), locked after it.

Timed Audio Bed Lock takes the latent, the placed line, the audio VAE and the float. Before two point one seconds the sound is free, so H3 makes the blue alien's voice there. After it, the stone line is locked and H3 animates his lips to it.

Settings: `tail_lock_start_seconds` = `2.1` · `head_denoise_strength` = `1` · `tail_denoise_strength` = `0` · `transition_seconds` = `0` · `audio_latent_fit_policy` = `fit_reported`

Wires in: `av_latent` ← Reference to video (output 1) · `background_audio` ← Place the stone line · `audio_vae` ← Audio VAE

### Sampling

**17. T8 Dual-Clock sampler** ★ · `MiniMaxH3DualClockSamplerT8`

> Dual-Clock sampler: 8 steps, shift 12 video / 3 audio, beta.

The Dual Clock sampler node takes the model and the locked latent: eight steps, shift twelve for video and three for audio, beta scheduler.

Settings: `steps` = `8` · `shift_video` = `12` · `shift_audio` = `3` · `sampler_name` = `dual_clock_euler` · `scheduler` = `beta`

Wires in: `model` ← int8 attention · `av_latent` ← Lock the stone line from 2.1 s

**18. Seed** · `RandomNoise`

> Random Noise: a new seed every run.

Random Noise gives a new seed every run.

Settings: `noise_seed` = `0`

**19. Basic Guider** · `BasicGuider`

> Basic Guider: the model + the scene conditioning.

Basic Guider joins the model with the conditioning from Reference To Video.

Wires in: `model` ← T8 Dual-Clock sampler · `conditioning` ← Reference to video

**20. SamplerCustomAdvanced** · `SamplerCustomAdvanced`

> Noise, guider, sampler, sigmas and the locked latent go in.

SamplerCustomAdvanced gets the noise, the guider, the sampler and sigmas from the Dual Clock node, and the locked latent. This is where the scene is made.

Wires in: `noise` ← Seed · `guider` ← Basic Guider · `sampler` ← T8 Dual-Clock sampler (output 1) · `sigmas` ← T8 Dual-Clock sampler (output 2) · `latent_image` ← Lock the stone line from 2.1 s

### Decode

**21. Decode video** · `VAEDecodeTiled`

> VAE Decode Tiled: frames in tiles, inside 10 GB.

VAE Decode Tiled turns the video into frames in tiles, which keeps it inside ten gigabytes.

Settings: `tile_size` = `512` · `overlap` = `64` · `temporal_size` = `64` · `temporal_overlap` = `16`

Wires in: `samples` ← SamplerCustomAdvanced · `vae` ← Video VAE

**22. Decode audio** · `VAEDecodeAudio`

> Decode H3's sound: the blue line comes from here.

VAE Decode Audio decodes the sound H3 made. The final mix takes the blue alien's line from here.

Wires in: `samples` ← SamplerCustomAdvanced · `vae` ← Audio VAE

### H3 market crowd

**23. Distant market crowd** ★ · `MiniMaxH3ImageToVideo`

> A second prompt: only a distant crowd talking. 864×480, same frames.

Now the market. A second prompt, in H3 Image To Video, describes only a distant crowd talking. Same hundred and twenty four frames, but a small eight sixty four by four eighty picture, because we only keep its sound.

Settings: `width` = `864` · `height` = `480` · `length` = `124`

`prompt`:

```text
r34l1sm

integrated_multimodal_description:
A wide stationary view into a crowded outdoor food market under strings of warm lights. Many circles of shoppers are already talking to one another all across the middle ground, three or four people per group, while others walk naturally between stalls. The view takes in the crowd together at an even distance, with people talking at the same time in every part of the frame. The camera remains at the same spot alongside the lane for the entire shot.

overall_soundscape:
Only the collective walla of a busy market crowd, like a location ambience recording made with a stationary stereo microphone at the edge of a busy pedestrian lane. Several dozen overlapping ordinary murmured conversations rise and fall gently across the stereo field from the first frame through the last, blending into a continuous, warm layer of human babble with no intelligible sentence or foreground individual. The ambient level and perspective are steady. The market is pedestrian and the bed is made entirely of people talking in the distance.

non_diegetic_music:
N/A
```

Wires in: `clip` ← H3 text encoder · `vae` ← Video VAE

**24. H3 crowd sampler settings** · `MiniMaxH3DualClockSamplerT8`

> Its own Dual-Clock node, same settings.

A second Dual Clock node, same settings, for the crowd.

Settings: `steps` = `8` · `shift_video` = `12` · `shift_audio` = `3` · `sampler_name` = `dual_clock_euler` · `scheduler` = `beta`

Wires in: `model` ← int8 attention · `av_latent` ← Distant market crowd (output 1)

**25. Crowd seed** · `RandomNoise`

> A fixed crowd seed: the same market every run.

The crowd gets its own fixed seed, so the same market comes back every run.

Settings: `noise_seed` = `7293831554`

**26. Guide H3 toward a continuous crowd bed** · `BasicGuider`

> A guider for the crowd prompt.

A second guider for the crowd prompt.

Wires in: `model` ← H3 crowd sampler settings · `conditioning` ← Distant market crowd

**27. Generate market ambience with H3** · `SamplerCustomAdvanced`

> Sample the crowd. Only its sound is kept.

Sample the crowd.

Wires in: `noise` ← Crowd seed · `guider` ← Guide H3 toward a continuous crowd bed · `sampler` ← H3 crowd sampler settings (output 1) · `sigmas` ← H3 crowd sampler settings (output 2) · `latent_image` ← Distant market crowd (output 1)

**28. Decode the market crowd** · `VAEDecodeAudio`

> Decode the crowd's sound.

Decode its sound with the same audio VAE.

Wires in: `samples` ← Generate market ambience with H3 · `vae` ← Audio VAE

**29. Save the H3 crowd (to listen)** · `SaveAudio`

> Save the crowd by itself, to listen.

Save Audio keeps the crowd by itself, so you can listen to it.

Settings: `filename_prefix` = `voice_tutorial/1b_market_h3_blue_voice_crowd`

Wires in: `audio` ← Decode the market crowd

**30. Crowd level -7 dB** · `AudioAdjustVolume`

> Down 7 dB, so it sits behind the voices.

Audio Adjust Volume lowers the crowd by seven decibels, so it sits behind the voices.

Settings: `volume` = `-7`

Wires in: `audio` ← Decode the market crowd

### Final mix

**31. H3 blue line, then the stone line, over the crowd** ★ · `H3VoiceMix`

> Crowd under all. H3 blue line until 2.1 s, then the recording.

H3 Voice Mix puts it all together. The crowd goes into background, the stone recording into voice, and H3's decoded sound into voice before. It plays H3's blue alien until two point one seconds, then the stone recording, with the market under both.

Settings: `voice_gain_db` = `0` · `background_gain_db` = `0` · `switch_seconds` = `2.1` · `overlap_seconds` = `0`

Wires in: `background` ← Crowd level -7 dB · `voice` ← Place the stone line · `voice_before` ← Decode audio

**32. Save H3's own sound (to listen)** · `SaveAudio`

> Save H3's own sound, to check it.

This Save Audio keeps H3's own sound, to check what it made.

Settings: `filename_prefix` = `voice_tutorial/1b_market_h3_blue_voice_dialogue`

Wires in: `audio` ← Decode audio

**33. Create Video** · `CreateVideo`

> Frames + mix at 24 fps.

Create Video joins the decoded frames with the mix, at twenty four frames per second.

Settings: `fps` = `24`

Wires in: `images` ← Decode video · `audio` ← H3 blue line, then the stone line, over the crowd

**34. Save Video** · `SaveVideo`

> Save the video.

And Save Video.

Settings: `filename_prefix` = `voice_tutorial/1b_market_h3_blue_voice` · `format` = `mp4` · `codec` = `auto`

Wires in: `video` ← Create Video

**What it runs.** Eight steps with the Dual Clock sampler, the lock starting at two point one seconds, int8 attention, and the H3 crowd at minus seven decibels. This five second clip took 8 min 44 s on this card, from a fresh start. Here's the result: the stone alien's recording, and the blue alien's line made by H3.

## Lesson 1, part 2 · Both lines recorded

Workflow: `workflows/1a_market_two_locked_voices.json` · fresh run: **8 min 55 s**

Now the second version: both lines are recordings. Same graph, with a different voice lock.

This is the blue alien's recording. It goes in alongside the stone alien's line.

**At a glance:** 8 steps Dual-Clock · beta · 12/3 shift video / audio · int8 attention + int8 video VAE · -7 dB H3 crowd under the voices

### Models

**1. Load Singularity (int8)** ★ · `UNETLoader`

> Same models, pictures and Reference To Video as part 1.

The models, the two pictures and Reference To Video are the same as in part one, so let's move quickly to what changes.

Settings: `unet_name` = `Minimax-h3_Singularity_ref2va_Pruned_v1.3_int8.safetensors` · `weight_dtype` = `default`

**2. Realism people LoRA** · `LoraLoaderModelOnly`

> Realism people LoRA at 1.0: real skin and faces.

*Same node as in lesson 1.* Connect its model output to Load LoRA, and choose the realism people LoRA at strength one. It gives skin and faces a real, filmed look. The settings below are this workflow's.

Settings: `lora_name` = `h3-realism-people-t2v-i2v-r2v.safetensors` · `strength_model` = `1`

Wires in: `model` ← Load Singularity (int8)

**3. Turbo v4 LoRA** · `MiniMaxH3TurboLoRA`

> Turbo v4 LoRA: 8 steps. Low VRAM on for 10 GB.

*Same node as in lesson 1.* Wire that into the Turbo v4 LoRA. Turbo lets eight steps do the work of twenty. Switch low VRAM on for a ten gigabyte card. The settings below are this workflow's.

Settings: `lora_name` = `minimax_h3_turbo_v4_step600_ema.safetensors` · `strength` = `1` · `low_vram` = `on`

Wires in: `model` ← Realism people LoRA

**4. int8 attention** · `ModelAttentionBackend`

> int8 attention (comfy kitchen). Every sampler uses this model.

*Same node as in lesson 1.* Then Model Attention Backend, set to comfy kitchen attention. That's int8 attention: faster, and the picture looks the same. This node's output is the model every sampler uses. The settings below are this workflow's.

Settings: `attention` = `comfy kitchen attention`

Wires in: `model` ← Turbo v4 LoRA

**5. H3 text encoder** · `CLIPLoader`

> Qwen3-VL 32B text encoder, type minimax.

*Same node as in lesson 1.* Load CLIP with the Qwen three VL thirty two B text encoder, type minimax. It reads the prompt for H3. The settings below are this workflow's.

Settings: `clip_name` = `qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors` · `type` = `minimax` · `device` = `default`

**6. Video VAE** · `VAELoader`

> Video VAE (int8): latents to frames.

*Same node as in lesson 1.* The int8 video VAE turns latents into frames. The settings below are this workflow's.

Settings: `vae_name` = `minimax_h3_video_vae_int8_convrot.safetensors`

**7. Audio VAE** · `VAELoader`

> Audio VAE: latents to sound. The lock needs it too.

*Same node as in lesson 1.* And the audio VAE turns latents into sound. The voice lock needs it too. The settings below are this workflow's.

Settings: `vae_name` = `minimax_h3_audio_vae_fp32.safetensors`

### Pictures

**8. Load Image** · `LoadImage`

> The stone alien's character sheet.

*Same node as in lesson 1.* Now the pictures. Load the stone alien's character sheet. The settings below are this workflow's.

Settings: `image` = `rock_alien_sheet.png`

**9. Picture 1 · stone alien (crop)** · `H3ReferenceCrop`

> Crop x 0.25 · width 0.36 · y 0 · height 1. Optional: saves memory.

*Same node as in lesson 1.* H3 Reference Crop cuts one view out of the sheet. X is where the crop starts across the picture, and width is how much it keeps: here from twenty five percent, thirty six percent wide, at full height. Full keeps the pixels at their original size. You don't have to crop: a whole sheet works as a reference by itself. Cropping just makes each picture smaller, which saves memory and time on every step, and can keep a heavy workflow from spilling into system RAM. The settings below are this workflow's.

Settings: `role` = `full` · `x` = `0.25` · `y` = `0` · `width` = `0.36` · `height` = `1`

Wires in: `image` ← Load Image

**10. Load Image** · `LoadImage`

> The blue alien's character sheet.

*Same node as in lesson 1.* Load the blue alien's sheet. The settings below are this workflow's.

Settings: `image` = `blue_alien_sheet.png`

**11. Picture 2 · blue alien (crop)** · `H3ReferenceCrop`

> Crop x 0.21 · width 0.41 · full height.

*Same node as in lesson 1.* His crop starts at twenty one percent and keeps forty one percent of the width, at full height again. The settings below are this workflow's.

Settings: `role` = `full` · `x` = `0.21` · `y` = `0` · `width` = `0.41` · `height` = `1`

Wires in: `image` ← Load Image

### Reference

**12. Reference to video** · `MiniMaxH3ReferenceToVideo`

> Picture 1 stone, Picture 2 blue. 1632×928 · 124 frames.

*Same node as in lesson 1.* MiniMax H3 Reference To Video. The stone alien goes into picture one, the blue alien into picture two, and the prompt calls them picture one and two. Connect the text encoder and both VAEs. It makes an empty video and sound latent, sixteen thirty two by nine twenty eight, a hundred and twenty four frames. Its conditioning goes to the guider, and its latent goes to the voice lock. The settings below are this workflow's.

Settings: `width` = `1632` · `height` = `928` · `length` = `124` · `ref_image_size` = `match`

`prompt`:

```text
r34l1sm

subject_definitions:
<Subject 1> is the stone-bodied alien from <Picture 1>, preserving his facial identity: rough grey-brown stone plates with green moss in the cracks, a tall pointed stone head, deep-set brown eyes, a wide lipless mouth, round pink-tinted sunglasses with thin gold frames and a loose rainbow tie-dye tank top. His identity and appearance remain consistent throughout.
<Subject 2> is the blue-skinned alien from <Picture 2>, preserving his facial identity: smooth blue skin with faint darker blue stripes and fine gold flecks, a long face, high cheekbones, olive-green eyes, a knitted beanie with red, yellow, green and black zigzag stripes, thin dark braids with red beads, a small red tassel necklace and a bare chest. His identity and appearance remain consistent throughout.

summary:
[reference generation] A five-second cinematic dialogue in two shots with one hard cut, in a crowded, brightly lit night street-food market on an alien world: <Subject 2> swears his story is true, and <Subject 1> refuses to believe it, laughing.

retention_analysis:
<Subject 1>: fully_preserved - face, stone texture, pink sunglasses and tie-dye tank top remain consistent.
<Subject 2>: fully_preserved - face, blue striped skin, beanie, braids and tassel necklace remain consistent.
<Picture 1>, <Picture 2>: fully_preserved - facial identity references only; both men are always in the night market, never against a plain or studio background.

detailed_description:
[Shot 1] From 00:00.000, a medium close-up of <Subject 2> from the chest up, shot on a 65mm lens in the night street-food market, bright and well exposed: a strong warm key light from the stall lamps lights his face clearly, a soft cool fill from pink and green neon opens every shadow, colours rich and vivid, sharp detail in his eyes and skin; string lights glow soft behind him, steam rises from a grill at the left and shoppers drift past far behind. He is turned three-quarters toward his friend just off the left edge of the frame. His olive-green eyes are wide open and stay on his friend the whole time, with one quick blink. He leans in, his eyebrows lifting, and at 00:00.300 says with a sincere grin, his lips matching every word:
<d>[English] I swear on my beanie!</d>
As he says it, his hand comes up and taps the knitted beanie once. He holds his friend's eyes, tilts his head and breathes out through a hopeful smile.

[Shot 2] At 00:02.100, a hard cut to a medium close-up of <Subject 1> from the chest up, his rainbow tie-dye tank top clearly in frame, same 65mm lens, same market, bright and well exposed with the same strong warm key light and cool neon fill, colours rich and vivid, sharp detail in the stone, moss and glasses; neon and string lights soft behind him, steam drifting from a pot at the right. He is turned three-quarters toward his friend just off the right edge of the frame. His brow ridge rises behind the pink sunglasses and, from 00:02.200, he answers, laughing in disbelief, his stone lips matching every word, as he raises one hand beside his chin and points a thick stone finger sideways to the right at his friend, the hand staying close to his face, in focus, never reaching toward the camera:
<d>[English] You did NOT. You absolutely did not!</d>
On "NOT" he shakes his head once; on the second "did not" the finger jabs the air. At 00:04.600 he snorts a short laugh, lowers the finger, blinks and keeps shaking his head with a grin, his shoulders bouncing. Real practical creature-effects detail: textured blue skin with fine pores, rough stone with moss, true-to-life colour.



overall_soundscape:
The blue alien speaks in a close, clear voice followed by the stone alien. The foreground dialogue has a natural outdoor perspective. The market crowd continues at a distance across the cut.

non_diegetic_music:
N/A
```

Wires in: `clip` ← H3 text encoder · `vae` ← Video VAE · `audio_vae` ← Audio VAE · `ref_images.ref_image_0` ← Picture 1 · stone alien (crop) · `ref_images.ref_image_1` ← Picture 2 · blue alien (crop)

### Two recordings

**13. Stone alien line** · `LoadAudio`

> The stone alien's recorded line.

*Same node as in lesson 1.* Now the voice. Load Audio, with the stone alien's line. The settings below are this workflow's.

Settings: `audio` = `rock_alien_line.wav`

**14. Place the stone line** · `H3PlaceVoice`

> Place it at 2.2 s in a silent, clip-long track.

*Same node as in lesson 1.* H3 Place Voice puts the line at two point two seconds inside a silent track as long as the clip. The settings below are this workflow's.

Settings: `start_seconds` = `2.2` · `clip_seconds` = `5.16667` · `tail_pad_seconds` = `0`

Wires in: `voice` ← Stone alien line

**15. Blue alien line** · `LoadAudio`

> The blue alien's recorded line.

Load Audio with the blue alien's line.

Settings: `audio` = `blue_alien_line.wav`

**16. Place the blue line** · `H3PlaceVoice`

> Place it at 0.3 s.

Place it at zero point three seconds.

Settings: `start_seconds` = `0.3` · `clip_seconds` = `5.16667` · `tail_pad_seconds` = `0`

Wires in: `voice` ← Blue alien line

**17. Both lines on one timeline** ★ · `AudioMerge`

> Audio Merge: both placed lines on one track.

Audio Merge adds the two placed lines into one dialogue track.

Settings: `merge_method` = `add`

Wires in: `audio1` ← Place the blue line · `audio2` ← Place the stone line

**18. Lock both recordings** ★ · `MiniMaxH3NativeAudioLock`

> Native Audio Lock: the whole dialogue track locked.

MiniMax H3 Native Audio Lock locks that whole track, from the first frame to the last, so H3 animates both mouths to the recordings. It takes the model, the latent from Reference To Video, the audio VAE and the merged dialogue. Its model and latent go on to the Dual Clock node and the sampler.

Wires in: `model` ← int8 attention · `av_latent` ← Reference to video (output 1) · `audio_vae` ← Audio VAE · `audio` ← Both lines on one timeline

### Sampling

**19. T8 Dual-Clock sampler** · `MiniMaxH3DualClockSamplerT8`

> Dual-Clock sampler: 8 steps, shift 12 video / 3 audio, beta.

*Same node as in lesson 1.* The Dual Clock sampler node takes the model and the locked latent: eight steps, shift twelve for video and three for audio, beta scheduler. The settings below are this workflow's.

Settings: `steps` = `8` · `shift_video` = `12` · `shift_audio` = `3` · `sampler_name` = `dual_clock_euler` · `scheduler` = `beta`

Wires in: `model` ← Lock both recordings · `av_latent` ← Lock both recordings (output 1)

**20. Seed** · `RandomNoise`

> Random Noise: a new seed every run.

*Same node as in lesson 1.* Random Noise gives a new seed every run. The settings below are this workflow's.

Settings: `noise_seed` = `0`

**21. Basic Guider** · `BasicGuider`

> Basic Guider: the model + the scene conditioning.

*Same node as in lesson 1.* Basic Guider joins the model with the conditioning from Reference To Video. The settings below are this workflow's.

Wires in: `model` ← T8 Dual-Clock sampler · `conditioning` ← Reference to video

**22. SamplerCustomAdvanced** · `SamplerCustomAdvanced`

> Noise, guider, sampler, sigmas and the locked latent go in.

*Same node as in lesson 1.* SamplerCustomAdvanced gets the noise, the guider, the sampler and sigmas from the Dual Clock node, and the locked latent. This is where the scene is made. The settings below are this workflow's.

Wires in: `noise` ← Seed · `guider` ← Basic Guider · `sampler` ← T8 Dual-Clock sampler (output 1) · `sigmas` ← T8 Dual-Clock sampler (output 2) · `latent_image` ← Lock both recordings (output 1)

### Decode

**23. Decode video** · `VAEDecodeTiled`

> VAE Decode Tiled: frames in tiles, inside 10 GB.

*Same node as in lesson 1.* VAE Decode Tiled turns the video into frames in tiles, which keeps it inside ten gigabytes. The settings below are this workflow's.

Settings: `tile_size` = `512` · `overlap` = `64` · `temporal_size` = `64` · `temporal_overlap` = `16`

Wires in: `samples` ← SamplerCustomAdvanced · `vae` ← Video VAE

### H3 market crowd

**24. Distant market crowd** · `MiniMaxH3ImageToVideo`

> A second prompt: only a distant crowd talking. 864×480, same frames.

*Same node as in lesson 1.* Now the market. A second prompt, in H3 Image To Video, describes only a distant crowd talking. Same hundred and twenty four frames, but a small eight sixty four by four eighty picture, because we only keep its sound. The settings below are this workflow's.

Settings: `width` = `864` · `height` = `480` · `length` = `124`

`prompt`:

```text
r34l1sm

integrated_multimodal_description:
A wide stationary view into a crowded outdoor food market under strings of warm lights. Many circles of shoppers are already talking to one another all across the middle ground, three or four people per group, while others walk naturally between stalls. The view takes in the crowd together at an even distance, with people talking at the same time in every part of the frame. The camera remains at the same spot alongside the lane for the entire shot.

overall_soundscape:
Only the collective walla of a busy market crowd, like a location ambience recording made with a stationary stereo microphone at the edge of a busy pedestrian lane. Several dozen overlapping ordinary murmured conversations rise and fall gently across the stereo field from the first frame through the last, blending into a continuous, warm layer of human babble with no intelligible sentence or foreground individual. The ambient level and perspective are steady. The market is pedestrian and the bed is made entirely of people talking in the distance.

non_diegetic_music:
N/A
```

Wires in: `clip` ← H3 text encoder · `vae` ← Video VAE

**25. H3 crowd sampler settings** · `MiniMaxH3DualClockSamplerT8`

> Its own Dual-Clock node, same settings.

*Same node as in lesson 1.* A second Dual Clock node, same settings, for the crowd. The settings below are this workflow's.

Settings: `steps` = `8` · `shift_video` = `12` · `shift_audio` = `3` · `sampler_name` = `dual_clock_euler` · `scheduler` = `beta`

Wires in: `model` ← int8 attention · `av_latent` ← Distant market crowd (output 1)

**26. Crowd seed** · `RandomNoise`

> A fixed crowd seed: the same market every run.

*Same node as in lesson 1.* The crowd gets its own fixed seed, so the same market comes back every run. The settings below are this workflow's.

Settings: `noise_seed` = `7293831554`

**27. Guide H3 toward a continuous crowd bed** · `BasicGuider`

> A guider for the crowd prompt.

*Same node as in lesson 1.* A second guider for the crowd prompt. The settings below are this workflow's.

Wires in: `model` ← H3 crowd sampler settings · `conditioning` ← Distant market crowd

**28. Generate market ambience with H3** · `SamplerCustomAdvanced`

> Sample the crowd. Only its sound is kept.

*Same node as in lesson 1.* Sample the crowd. The settings below are this workflow's.

Wires in: `noise` ← Crowd seed · `guider` ← Guide H3 toward a continuous crowd bed · `sampler` ← H3 crowd sampler settings (output 1) · `sigmas` ← H3 crowd sampler settings (output 2) · `latent_image` ← Distant market crowd (output 1)

**29. Decode the market crowd** · `VAEDecodeAudio`

> Decode the crowd's sound.

*Same node as in lesson 1.* Decode its sound with the same audio VAE. The settings below are this workflow's.

Wires in: `samples` ← Generate market ambience with H3 · `vae` ← Audio VAE

**30. Save the H3 crowd (to listen)** · `SaveAudio`

> Save the crowd by itself, to listen.

*Same node as in lesson 1.* Save Audio keeps the crowd by itself, so you can listen to it. The settings below are this workflow's.

Settings: `filename_prefix` = `voice_tutorial/1a_market_two_locked_voices_crowd`

Wires in: `audio` ← Decode the market crowd

**31. Crowd level -7 dB** · `AudioAdjustVolume`

> Down 7 dB, so it sits behind the voices.

*Same node as in lesson 1.* Audio Adjust Volume lowers the crowd by seven decibels, so it sits behind the voices. The settings below are this workflow's.

Settings: `volume` = `-7`

Wires in: `audio` ← Decode the market crowd

### Final mix

**32. Dialogue + H3 crowd** ★ · `AudioMerge`

> The original dialogue + the H3 crowd.

At the end, Audio Merge adds the original dialogue from the lock node to the H3 crowd.

Settings: `merge_method` = `add`

Wires in: `audio1` ← Lock both recordings (output 2) · `audio2` ← Crowd level -7 dB

**33. Save the dialogue (to listen)** · `SaveAudio`

> Save the dialogue by itself.

And Save Audio keeps the dialogue by itself.

Settings: `filename_prefix` = `voice_tutorial/1a_market_two_locked_voices_dialogue`

Wires in: `audio` ← Lock both recordings (output 2)

**34. Create Video** · `CreateVideo`

> Frames + mix at 24 fps.

*Same node as in lesson 1.* Create Video joins the decoded frames with the mix, at twenty four frames per second. The settings below are this workflow's.

Settings: `fps` = `24`

Wires in: `images` ← Decode video · `audio` ← Dialogue + H3 crowd

**35. Save Video** · `SaveVideo`

> Save the video.

*Same node as in lesson 1.* And Save Video. The settings below are this workflow's.

Settings: `filename_prefix` = `voice_tutorial/1a_market_two_locked_voices` · `format` = `mp4` · `codec` = `auto`

Wires in: `video` ← Create Video

**What it runs.** Both versions use the same models and settings: eight steps, shift twelve and three, int8 attention, and the crowd at minus seven decibels. Both clips are five seconds long. On this card, the H3 voice version took 8 min 44 s from a fresh start, and the two recordings version took 8 min 55 s. First, H3 plays the blue alien. Then, both lines are recordings.

## Lesson 2 · Juno at the rover: her line, H3 adds the sounds

Workflow: `workflows/2_juno_voice_and_sounds.json` · fresh run: **16 min 32 s**

Lesson two. Juno is fixing a rover on Mars. Her line is a recording that stays exactly as it is. One workflow makes the picture to her line, then makes every other sound to match what happens in that picture.

This is the only sound we bring in: Juno's line. The wind, the drone, the tools, the steel and the whole outpost around her come from H3.

**At a glance:** 2 stages picture, then sound · 8+8 steps Dual-Clock · beta · 1 sheet face + suit · 3 H3 passes picture · sounds · ambience

### Models

**1. Load Singularity (int8)** · `UNETLoader`

> MiniMax H3 Singularity int8: fits a 10 GB card.

The same models as lesson one: H3 Singularity in int8.

Settings: `unet_name` = `Minimax-h3_Singularity_ref2va_Pruned_v1.3_int8.safetensors` · `weight_dtype` = `default`

**2. Realism people LoRA** · `LoraLoaderModelOnly`

> Realism people LoRA at 1.0: real skin and faces.

The realism people LoRA at one.

Settings: `lora_name` = `h3-realism-people-t2v-i2v-r2v.safetensors` · `strength_model` = `1`

Wires in: `model` ← Load Singularity (int8)

**3. Turbo v4 LoRA** · `MiniMaxH3TurboLoRA`

> Turbo v4 LoRA: 8 steps. Low VRAM on for 10 GB.

The Turbo v4 LoRA, with low VRAM on.

Settings: `lora_name` = `minimax_h3_turbo_v4_step600_ema.safetensors` · `strength` = `1` · `low_vram` = `on`

Wires in: `model` ← Realism people LoRA

**4. int8 attention** · `ModelAttentionBackend`

> int8 attention. Both samplers use this model.

And int8 attention. This model goes to both samplers in this graph.

Settings: `attention` = `comfy kitchen attention`

Wires in: `model` ← Turbo v4 LoRA

**5. H3 text encoder** · `CLIPLoader`

> Qwen3-VL 32B text encoder, type minimax.

The Qwen three VL text encoder.

Settings: `clip_name` = `qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors` · `type` = `minimax` · `device` = `default`

**6. Video VAE** · `VAELoader`

> Video VAE (int8): latents to frames.

The video VAE.

Settings: `vae_name` = `minimax_h3_video_vae_int8_convrot.safetensors`

**7. Audio VAE** · `VAELoader`

> Audio VAE: latents to sound. The lock needs it too.

And the audio VAE.

Settings: `vae_name` = `minimax_h3_audio_vae_fp32.safetensors`

### Pictures

**8. Juno sheet (Picture 1)** ★ · `LoadImage`

> Juno's whole sheet → Picture 1. No crop, no second loader.

Load Juno's character sheet and wire it straight into picture one. One sheet gives H3 her face, her suit and her boots, so there's no need to load it twice or crop it.

Settings: `image` = `juno_outpost_sheet.png`

**9. Load Image** · `LoadImage`

> The opening frame: rover, Bolt the drone, desert.

Load the opening frame: the rover, Bolt the drone, and the desert at sunrise.

Settings: `image` = `outpost_wheel_frame.png`

**10. Picture 2 · place** · `H3ReferenceCrop`

> Place preset: the whole frame, shrunk to ~0.33 MP.

This one goes through H3 Reference Crop with the place preset. It keeps the whole frame, from zero to one on both axes, but shrinks it to about a third of a megapixel. A smaller reference saves memory on every step, and this graph runs two samplers, so it helps it stay inside ten gigabytes.

Settings: `role` = `place` · `x` = `0` · `y` = `0` · `width` = `1` · `height` = `1`

Wires in: `image` ← Load Image

### Reference

**11. Reference to video** ★ · `MiniMaxH3ReferenceToVideo`

> Sheet = Picture 1, place = Picture 2. One shot, 124 frames, 5.2 s.

Reference To Video gets the sheet as picture one and the place as picture two, the text encoder and both VAEs. The prompt describes one continuous shot: Juno talks to Bolt, never to the camera, her line starts at zero point nine seconds, and then the bar breaks the nut loose. A hundred and twenty four frames, just over five seconds.

Settings: `width` = `1632` · `height` = `928` · `length` = `124` · `ref_image_size` = `match`

`prompt`:

```text
r34l1sm

subject_definitions:
<Subject 1> is Juno from <Picture 1>, preserving her facial identity: the silver buzz cut, grey eyes, light freckles, small earrings and chin scar, and the worn rust-red and grey canvas work suit, neck seal and scuffed boots. <Picture 1> is only for her face and clothes: she is always at the outpost from <Picture 2>, never against a plain or studio background.
<Subject 2> is Bolt, the basketball-sized white-and-orange repair drone beside the rover in <Picture 2>. It has a scuffed shell, one glass lens and small ducted fans.
<Picture 2> supplies the red-rock outpost, rover, wheel hub, straight steel breaker bar and warm low sunrise light.

summary:
[reference generation] A five-second live-action scene in one continuous closer shot. Juno steadies a breaker bar at the rover hub and speaks to Bolt beside the wheel, then leans just enough to loosen the nut.

retention_analysis:
<Subject 1>: fully_preserved - Juno's facial identity, hair, body and work suit.
<Subject 2>: fully_preserved - Bolt's size, single lens and dusty white-and-orange shell.
<Picture 1>: fully_preserved - facial identity, natural skin texture, build, clothes and boots.
<Picture 2>: partially_preserved - outpost, rover, wheel, breaker bar, drone and light used as setting and prop references.

detailed_description:
[Shot 1] From 00:00.00, one continuous 50mm medium three-quarter view, waist-high, from the front-left of Juno, framed from her knees up so her face, both gloves, the bar and the hub stay in frame the whole time. She is crouched on the left with her face in the upper left of the frame, both gloves on the same straight steel bar in the lower center, its socket already seated on a single hub nut, and the wheel hub on the right. Bolt hovers on the right just above the wheel at her eye height. Her right boot is planted. This is a film scene with an unseen camera: Juno never looks into the lens. The camera stays at the same distance and drifts a few inches to the left. Juno takes up the slack in the bar and turns her head to Bolt on the right, her face in a clear three-quarter view toward the right of the frame. At 00:00.90, <Subject 1> (S1) says quietly, <d>[English] Easy! One more turn and she's rolling again.</d> She speaks to Bolt, her eyes on the drone and never on the camera, and her lips, jaw and cheeks move clearly with every word; keep her mouth fully visible and the socket seated while she speaks. As the line ends around 00:04.20, she brings her eyes down to the hub. From 00:04.40 she leans her shoulders into the bar. It rotates a few degrees around the same nut, releases with a small give, and stops. Her boot and both hands stay planted, and she lets out a short breath with a brief, relieved half-smile.

Keep the sunrise direction and shadow pattern steady. Show the texture of dusty canvas, matte gloves and worn steel. Keep the wheel hub and bar readable while a distant technician crosses the far lane softly out of focus.

overall_soundscape:
Juno's placed recording is the foreground performance. A soft outpost ambience carries from the opening to the end, with a gentle breeze, distant work-yard movement and Bolt's low fan whir. The bar makes one small steel click when the nut gives.

non_diegetic_music:
N/A
```

Wires in: `clip` ← H3 text encoder · `vae` ← Video VAE · `audio_vae` ← Audio VAE · `ref_images.ref_image_0` ← Juno sheet (Picture 1) · `ref_images.ref_image_1` ← Picture 2 · place

### Voice lock

**12. Juno line** · `LoadAudio`

> Juno's recorded line.

Load Audio with Juno's line.

Settings: `audio` = `juno_line.wav`

**13. Place Juno's line** · `H3PlaceVoice`

> Placed at 0.9 s in a 5.2 s track.

H3 Place Voice puts it at zero point nine seconds in a silent track of just over five seconds.

Settings: `start_seconds` = `0.9` · `clip_seconds` = `4.67` · `tail_pad_seconds` = `0.5`

Wires in: `voice` ← Juno line

**14. Lock from (s)** ★

> Float 0: locked from the first frame.

The Float is zero this time: the lock starts at the very first frame.

**15. Lock the voice** ★ · `MiniMaxH3TimedAudioBedLockT8`

> The whole sound track locked: H3 makes only the picture.

Timed Audio Bed Lock locks the whole sound track: her line and the silence around it. So in this first stage H3 only makes the picture, and Juno acts to her own words.

Settings: `tail_lock_start_seconds` = `0` · `head_denoise_strength` = `1` · `tail_denoise_strength` = `0` · `transition_seconds` = `0` · `audio_latent_fit_policy` = `fit_reported`

Wires in: `av_latent` ← Reference to video (output 1) · `background_audio` ← Place Juno's line · `audio_vae` ← Audio VAE

### Picture

**16. T8 Dual-Clock sampler** · `MiniMaxH3DualClockSamplerT8`

> Dual-Clock sampler: 8 steps, shift 12 video / 3 audio, beta.

The Dual Clock node: eight steps, shift twelve and three, beta.

Settings: `steps` = `8` · `shift_video` = `12` · `shift_audio` = `3` · `sampler_name` = `dual_clock_euler` · `scheduler` = `beta`

Wires in: `model` ← int8 attention · `av_latent` ← Lock the voice

**17. Seed** · `RandomNoise`

> Random Noise: a new seed every run.

A random seed for the picture.

Settings: `noise_seed` = `0`

**18. Basic Guider** · `BasicGuider`

> Basic Guider: the model + the scene conditioning.

Basic Guider joins the model and the scene conditioning.

Wires in: `model` ← T8 Dual-Clock sampler · `conditioning` ← Reference to video

**19. SamplerCustomAdvanced** · `SamplerCustomAdvanced`

> Noise, guider, sampler, sigmas and the locked latent go in.

SamplerCustomAdvanced makes the picture around Juno's recorded performance.

Wires in: `noise` ← Seed · `guider` ← Basic Guider · `sampler` ← T8 Dual-Clock sampler (output 1) · `sigmas` ← T8 Dual-Clock sampler (output 2) · `latent_image` ← Lock the voice

### Decode

**20. Decode video** · `VAEDecodeTiled`

> Frames go to Create Video and into the sound stage.

VAE Decode Tiled turns it into frames. These frames go to two places: to Create Video at the end, and into the sound stage below.

Settings: `tile_size` = `512` · `overlap` = `64` · `temporal_size` = `64` · `temporal_overlap` = `16`

Wires in: `samples` ← SamplerCustomAdvanced · `vae` ← Video VAE

### Sound stage

**21. Sound prompt (empty video + sound latent)** ★ · `MiniMaxH3ImageToVideo`

> The sound prompt: breeze, crew, Bolt's fan, one click.

Now the sound stage, on the same canvas. H3 Image To Video holds the sound prompt: a dry breeze, distant crew, Bolt's fan, and one click when the nut gives. Same size and the same hundred and twenty four frames.

Settings: `width` = `1632` · `height` = `928` · `length` = `124`

`prompt`:

```text
r34l1sm

integrated_multimodal_description:
Follow the supplied one-shot picture at a working Mars outpost at sunrise. Juno is crouched at the rover hub with a straight steel breaker bar. A technician crosses the distant lane and a small drone hovers near the wheel. The camera holds one closer angle on Juno's performance as she leans into the bar and the nut gives. Generate environmental and practical sound for the visible action. Juno's original dialogue comes from its own recording.

overall_soundscape:
From the first frame to the last, keep a soft, textured outdoor bed of dry breeze and distant crew activity with quiet bootsteps and fabric, with the crew activity well back in the scene. The drone adds a distinct low, steady fan whir at its position. Let the outpost bed and fan carry smoothly across Juno's entire speaking interval, at the same level through the pauses and words. Give the bar one restrained metal click when the visible nut moves and keep the ambience going through the reaction.

non_diegetic_music:
N/A
```

Wires in: `clip` ← H3 text encoder · `vae` ← Video VAE

**22. Lock the picture** ★ · `H3LockPicture`

> Lock Picture: every frame kept, only the sound is new.

H3 Lock Picture takes the decoded frames, the video VAE and that empty latent. It locks every frame of the picture, so only the sound is new.

Wires in: `images` ← Decode video · `vae` ← Video VAE · `av_latent` ← Sound prompt (empty video + sound latent) (output 1)

**23. Sound sampler settings** · `MiniMaxH3DualClockSamplerT8`

> A second Dual-Clock node for the sound.

A second Dual Clock node, for the sound sampler.

Settings: `steps` = `8` · `shift_video` = `12` · `shift_audio` = `3` · `sampler_name` = `dual_clock_euler` · `scheduler` = `beta`

Wires in: `model` ← int8 attention · `av_latent` ← Lock the picture

**24. Sound seed** · `RandomNoise`

> Its own fixed seed: tune the sound alone.

The sound stage has its own fixed seed, so you can tune the sound without changing the picture.

Settings: `noise_seed` = `170302054753551`

**25. Sound guider** · `BasicGuider`

> A guider with the sound prompt.

A guider with the sound prompt.

Wires in: `model` ← Sound sampler settings · `conditioning` ← Sound prompt (empty video + sound latent)

**26. Generate the sound** ★ · `SamplerCustomAdvanced`

> Sound made against the picture: the bar, the drone.

SamplerCustomAdvanced now makes sound that follows the picture: the bar moving, the drone, the release.

Wires in: `noise` ← Sound seed · `guider` ← Sound guider · `sampler` ← Sound sampler settings (output 1) · `sigmas` ← Sound sampler settings (output 2) · `latent_image` ← Lock the picture

**27. Decode the sound** · `VAEDecodeAudio`

> Decode the sound.

Decode the sound with the audio VAE.

Wires in: `samples` ← Generate the sound · `vae` ← Audio VAE

**28. Mel-Band RoFormer loader** · `MelBandRoFormerModelLoader`

> Mel-Band RoFormer: splits voices from the rest.

Load Mel Band RoFormer, which splits voices from everything else.

Settings: `model_name` = `MelBandRoformer_fp16.safetensors`

**29. Split H3's voice from its sounds** ★ · `MelBandRoFormerSampler`

> H3's voice out. The background under it goes too.

H3 also made a voice of its own here, because it sees her lips move. The splitter takes that voice out, and the background that was under it goes with it. So we add one more thing.

Wires in: `model` ← Mel-Band RoFormer loader · `audio` ← Decode the sound

### H3 outpost ambience

**30. Outpost ambience (sound only)** ★ · `MiniMaxH3ImageToVideo`

> A third prompt: only the outpost ambience. 864×480, same frames.

A third prompt, in H3 Image To Video, describes only the outpost ambience: a steady dry breeze, grit ticking on metal, a far machinery hum, and distant knocks across the yard. No voices. Again eight sixty four by four eighty, because we only keep its sound.

Settings: `width` = `864` · `height` = `480` · `length` = `124`

`prompt`:

```text
r34l1sm

integrated_multimodal_description:
A wide stationary view across an empty working outpost yard on Mars at sunrise: red rock and dust, a parked rover, stacked crates and equipment racks, loose straps and a cable lifting a little in the thin wind. No people are close to the camera and nobody speaks. The camera stays fixed at the same spot for the entire shot.

overall_soundscape:
Only the location ambience of the outpost, like a recording made with a stationary stereo microphone in the open yard. A steady dry breeze moves across the regolith with soft gusts and fine grit ticking on metal, a loose strap flutters now and then, a low even hum of outpost machinery sits far back, and faint distant work-yard knocks and clanks come from across the yard. The bed is continuous and even from the first frame to the last, with no voices, no speech and no foreground event.

non_diegetic_music:
N/A

```

Wires in: `clip` ← H3 text encoder · `vae` ← Video VAE

**31. Ambience sampler settings** · `MiniMaxH3DualClockSamplerT8`

> Its own Dual-Clock node, same settings.

Its own Dual Clock node, same settings.

Settings: `steps` = `8` · `shift_video` = `12` · `shift_audio` = `3` · `sampler_name` = `dual_clock_euler` · `scheduler` = `beta`

Wires in: `model` ← int8 attention · `av_latent` ← Outpost ambience (sound only) (output 1)

**32. Ambience seed** · `RandomNoise`

> A fixed ambience seed: the same wind every run.

A fixed seed, so the same wind comes back every run.

Settings: `noise_seed` = `63514318744071`

**33. Ambience guider** · `BasicGuider`

> A guider for the ambience prompt.

A guider for the ambience prompt.

Wires in: `model` ← Ambience sampler settings · `conditioning` ← Outpost ambience (sound only)

**34. Generate the outpost ambience** · `SamplerCustomAdvanced`

> Sample the ambience. Only its sound is kept.

Sample the ambience.

Wires in: `noise` ← Ambience seed · `guider` ← Ambience guider · `sampler` ← Ambience sampler settings (output 1) · `sigmas` ← Ambience sampler settings (output 2) · `latent_image` ← Outpost ambience (sound only) (output 1)

**35. Decode the ambience** · `VAEDecodeAudio`

> Decode the ambience.

Decode it with the audio VAE.

Wires in: `samples` ← Generate the outpost ambience · `vae` ← Audio VAE

**36. Save the ambience (to listen)** · `SaveAudio`

> Save the ambience by itself, to listen.

Save Audio keeps the ambience by itself, so you can listen to it.

Settings: `filename_prefix` = `voice_tutorial/2_juno_voice_and_sounds_ambience`

Wires in: `audio` ← Decode the ambience

**37. Ambience level 0 dB** · `AudioAdjustVolume`

> Level 0 dB: it fills the gap under her line.

Audio Adjust Volume stays at zero decibels here. That's the level where the bed under her words matches the quiet moments around them.

Settings: `volume` = `0`

Wires in: `audio` ← Decode the ambience

### Final mix

**38. Effects + outpost ambience** · `AudioMerge`

> Audio Merge: effects + ambience, one even bed.

Audio Merge adds the ambience under the effects, so there's one even background from the first frame to the last, even while she talks.

Settings: `merge_method` = `add`

Wires in: `audio1` ← Split H3's voice from its sounds (output 1) · `audio2` ← Ambience level 0 dB

**39. Juno's line + H3 sounds** ★ · `H3VoiceMix`

> Her recording at 0 dB over the effects + ambience at +8 dB.

H3 Voice Mix puts Juno's placed recording on top at zero decibels, and raises the effects and the ambience by eight decibels, so you still hear the outpost under her words.

Settings: `voice_gain_db` = `0` · `background_gain_db` = `8`

Wires in: `background` ← Effects + outpost ambience · `voice` ← Place Juno's line

**40. Save the effects (to listen)** · `SaveAudio`

> Save the effects by themselves.

Save Audio keeps the effects by themselves, so you can hear what H3 added.

Settings: `filename_prefix` = `voice_tutorial/2_juno_voice_and_sounds_effects`

Wires in: `audio` ← Split H3's voice from its sounds (output 1)

**41. Create Video** · `CreateVideo`

> Stage 1 frames + stage 2 mix, 24 fps.

Create Video takes the frames from the first stage and the mix from the second, at twenty four frames per second.

Settings: `fps` = `24`

Wires in: `images` ← Decode video · `audio` ← Juno's line + H3 sounds

**42. Save Video** · `SaveVideo`

> One queue, one file.

And Save Video. One queue, one file: picture, line and sound.

Settings: `filename_prefix` = `voice_tutorial/2_juno_voice_and_sounds` · `format` = `mp4` · `codec` = `auto`

Wires in: `video` ← Create Video

**What it runs.** Two stages in one workflow: the picture with her line locked, then the sound against that picture, plus a small H3 ambience pass under it. The clip is five seconds, the same length as lesson one, but it took 16 min 32 s from a fresh start, about twice as long. That's because H3 runs at full size twice: once for the picture and once for the sound. At six and a half seconds this graph took almost twenty four minutes, so keep these clips short.

## Lesson 3 · Change what he says, in his own voice

Workflow: `workflows/3_change_what_they_say.json` · fresh run: **7 min 03 s**

Lesson three. We change what someone says in a finished clip, in his own voice. Only his face is redrawn, and H3 also lays a market crowd under the whole clip.

This is the original clip. Listen to what the blue alien says now. We'll replace his line with a new one.

**At a glance:** 0.7 strength only the face · 3 face photos frames 6 · 62 · 118 · Audio 1 his voice to copy · 0.25 s overlap into the new line

### Models

**1. Load Singularity (int8)** · `UNETLoader`

> MiniMax H3 Singularity int8: fits a 10 GB card.

The same models again: Singularity int8.

Settings: `unet_name` = `Minimax-h3_Singularity_ref2va_Pruned_v1.3_int8.safetensors` · `weight_dtype` = `default`

**2. Realism people LoRA** · `LoraLoaderModelOnly`

> Realism people LoRA at 1.0: real skin and faces.

The realism people LoRA.

Settings: `lora_name` = `h3-realism-people-t2v-i2v-r2v.safetensors` · `strength_model` = `1`

Wires in: `model` ← Load Singularity (int8)

**3. Turbo v4 LoRA** · `MiniMaxH3TurboLoRA`

> Turbo v4 LoRA: 8 steps. Low VRAM on for 10 GB.

Turbo v4, with low VRAM on.

Settings: `lora_name` = `minimax_h3_turbo_v4_step600_ema.safetensors` · `strength` = `1` · `low_vram` = `on`

Wires in: `model` ← Realism people LoRA

**4. int8 attention** · `ModelAttentionBackend`

> int8 attention (comfy kitchen). Every sampler uses this model.

int8 attention.

Settings: `attention` = `comfy kitchen attention`

Wires in: `model` ← Turbo v4 LoRA

**5. H3 text encoder** · `CLIPLoader`

> Qwen3-VL 32B text encoder, type minimax.

The text encoder.

Settings: `clip_name` = `qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors` · `type` = `minimax` · `device` = `default`

**6. Video VAE** · `VAELoader`

> Video VAE (int8): latents to frames.

The video VAE.

Settings: `vae_name` = `minimax_h3_video_vae_int8_convrot.safetensors`

**7. Audio VAE** · `VAELoader`

> Audio VAE: latents to sound. The lock needs it too.

And the audio VAE.

Settings: `vae_name` = `minimax_h3_audio_vae_fp32.safetensors`

### The clip

**8. The clip** ★ · `VHS_LoadVideo`

> Load Video (Video Helper Suite), with its sound.

Load Video from Video Helper Suite, with its sound.

Settings: `video` = `market_story.mp4` · `force_rate` = `0` · `custom_width` = `0` · `custom_height` = `0` · `frame_load_cap` = `0` · `skip_first_frames` = `0` · `select_every_nth` = `1` · `format` = `AnimateDiff`

### Face

**9. Face canvas 1024** ★ · `H3FaceTrackCrop`

> Face nearest (1110, 316) · conf 0.35 · crop ×2.5 → 1024².

H3 Face Track Crop follows his face. It picks the face nearest to pixel eleven ten, three sixteen in the first frame, and only trusts detections above thirty five percent. A crop factor of two point five leaves room around the face, scaled to a ten twenty four square. That square is what gets redrawn.

Settings: `crop_factor` = `2.5` · `canvas_width` = `1024` · `canvas_height` = `1024` · `detector` = `face_yolov8m.pt` · `confidence` = `0.35` · `canvas_mode` = `manual` · `smooth_window` = `21` · `size_smooth_window` = `51` · `smooth_method` = `gaussian` · `size_mode` = `per_frame` · `identity_track` = `on` · `identity_threshold` = `0.28` · `fallback_detector` = `none` · `fallback_head_frac` = `0.5` · `select_index` = `0` · `identity_model` = `insightface` · `cut_detection` = `none` · `cut_threshold` = `3` · `absent_shots` = `off` · `select` = `closest_to_xy` · `X` = `1110` · `Y` = `316` · `frame_index` = `0`

Wires in: `images` ← The clip

**10. Face photos 512** · `H3FaceTrackCrop`

> Tighter: ×1.5 → 512². Smooth 21 / 51 frames · identity 0.28.

A second tracker on the same face, tighter: crop factor one point five, on a five twelve square, for the face photos. On both, smoothing over twenty one frames for position and fifty one for size stops the crop from shaking, and identity tracking with a threshold of point two eight keeps it on the same person.

Settings: `crop_factor` = `1.5` · `canvas_width` = `512` · `canvas_height` = `512` · `detector` = `face_yolov8m.pt` · `confidence` = `0.35` · `canvas_mode` = `manual` · `smooth_window` = `21` · `size_smooth_window` = `51` · `smooth_method` = `gaussian` · `size_mode` = `per_frame` · `identity_track` = `on` · `identity_threshold` = `0.28` · `fallback_detector` = `none` · `fallback_head_frac` = `0.5` · `select_index` = `0` · `identity_model` = `insightface` · `cut_detection` = `none` · `cut_threshold` = `3` · `absent_shots` = `off` · `select` = `closest_to_xy` · `X` = `1110` · `Y` = `316` · `frame_index` = `0`

Wires in: `images` ← The clip

**11. Three face photos** · `H3FaceFrames`

> Face photos from frames 6, 62 and 118.

H3 Face Frames picks frames six, sixty two and a hundred and eighteen as three photos of his face: early, middle and late.

Settings: `frames` = `6, 62, 118`

Wires in: `face_crops` ← Face photos 512

### Mask

**12. SAM 3.1** ★ · `CheckpointLoaderSimple`

> SAM 3.1: finds and tracks things by name.

Load the SAM three point one checkpoint. SAM finds and tracks things by name.

Settings: `ckpt_name` = `sam3.1_multiplex_fp16.safetensors`

**13. What to mask** · `CLIPTextEncode`

> What to mask: "man's face".

What to mask: a man's face.

Settings: `text` = `man's face`

Wires in: `clip` ← SAM 3.1 (output 1)

**14. SAM 3 Video Track** · `SAM3_VideoTrack`

> Track his face through the canvas.

SAM three Video Track follows his face through the canvas.

Settings: `detection_threshold` = `0.5` · `max_objects` = `1` · `detect_interval` = `1`

Wires in: `images` ← Face canvas 1024 · `model` ← SAM 3.1 · `conditioning` ← What to mask

**15. SAM 3 Track To Mask** · `SAM3_TrackToMask`

> One mask per frame.

Track To Mask makes one mask per frame.

Settings: `object_indices` = `0`

Wires in: `track_data` ← SAM 3 Video Track

**16. Mask Cleanup** · `MVEx_MaskCleanup`

> Cleanup: threshold 0.3 · shrink specks · edge +16 px.

Mask Cleanup drops weak pixels below point three, shrinks away specks, and grows the edge by sixteen pixels.

Settings: `threshold` = `0.3` · `method` = `shrink_grow` · `method.shrink` = `12` · `method.min_frames` = `4` · `edge_grow` = `16`

Wires in: `masks` ← SAM 3 Track To Mask

**17. Mask To Latent Space** · `MVEx_MaskToLatentSpace`

> Fit the mask to the VAE grid, +36 px wider.

Mask To Latent Space fits the mask to the VAE's grid and widens it by thirty six pixels, so the edit covers the whole face.

Settings: `compression` = `auto` · `spatial_method` = `max` · `temporal_method` = `max` · `grow_spatial` = `36` · `grow_temporal` = `1` · `grow_temp_mode` = `both`

Wires in: `masks` ← Mask Cleanup · `vae` ← Video VAE

### Latents

**18. Encode the face canvas** · `VAEEncode`

> Encode the face canvas.

VAE Encode turns the face canvas into a latent.

Wires in: `pixels` ← Face canvas 1024 · `vae` ← Video VAE

**19. Redraw only the face** ★ · `SetLatentNoiseMask`

> Only the masked face gets redrawn.

Set Latent Noise Mask: only the masked face gets redrawn.

Wires in: `samples` ← Encode the face canvas · `mask` ← Mask To Latent Space

**20. Audio starts from silence** · `AudioAdjustVolume`

> Clip sound at -100: start from silence.

Audio Adjust Volume turns the clip's sound down to minus one hundred, so the new sound starts from silence.

Settings: `volume` = `-100`

Wires in: `audio` ← The clip (output 2)

**21. VAE Encode Audio** · `VAEEncodeAudio`

> Encode the silence.

Encode that silence.

Wires in: `audio` ← Audio starts from silence · `vae` ← Audio VAE

**22. Solid Mask** · `SolidMask`

> A solid mask of 1.0 …

A solid mask of one,

Settings: `value` = `1` · `width` = `32` · `height` = `32`

**23. Audio is free** · `SetLatentNoiseMask`

> … so the sound is completely free.

so the sound latent is completely free.

Wires in: `samples` ← VAE Encode Audio · `mask` ← Solid Mask

**24. Concat AV Latent** · `LTXVConcatAVLatent`

> Video + sound latents: the sampler's start.

Concat AV Latent joins the masked video and the free sound. This is where the sampler starts.

Wires in: `video_latent` ← Redraw only the face · `audio_latent` ← Audio is free

### Voice to copy

**25. Mel-Band RoFormer loader** · `MelBandRoFormerModelLoader`

> Mel-Band RoFormer for the voice split.

Now the voice to copy. Load Mel Band RoFormer.

Settings: `model_name` = `MelBandRoformer_fp16.safetensors`

**26. The voice to copy (after the switch)** · `TrimAudioDuration`

> His speech: from 0.3 s, for 4.87 s.

Trim Audio Duration takes his speech from zero point three seconds, for about four point nine.

Settings: `start_index` = `0.3` · `duration` = `4.8667`

Wires in: `audio` ← The clip (output 2)

**27. Their voice, no sounds** ★ · `MelBandRoFormerSampler`

> Only his voice: H3 copies it.

The splitter keeps only his voice. H3 will copy this voice.

Wires in: `model` ← Mel-Band RoFormer loader · `audio` ← The voice to copy (after the switch)

### Reference

**28. Reference to video** ★ · `MiniMaxH3ReferenceToVideo`

> 3 face photos + his voice (Audio 1) + the new line.

Reference To Video gets the three face photos, his voice as audio one, and the new line in the prompt. The size and length come from the face canvas.

Settings: `ref_image_size` = `match`

`prompt`:

```text
subject_definitions:
<Subject 1> is the man from <Picture 1>, <Picture 2> and <Picture 3> (the same man), preserving his facial identity: a tall blue-skinned alien man with faint darker blue stripes, pale yellow eyes, a wide mischievous grin, a knitted beanie with red, yellow, green and black zigzag stripes and two thin dark braids with red beads. His voice is exactly the voice from <Audio 1>: the same timbre, pitch, texture and accent; keep his voice identical to <Audio 1>, only the words are new. His identity and voice remain consistent throughout.

summary:
[reference generation] A five-second shot of <Subject 1> exactly as in the source video, saying a new line.

retention_analysis:
<Subject 1>: fully_preserved - facial identity, hair, expression style and clothing remain consistent.
<Picture 1>, <Picture 2>, <Picture 3>: fully_preserved - visual identity references of the same man; his eyes follow the source video, not the pictures.
<Audio 1>: fully_preserved - his exact voice timbre, pitch and accent; only the words are new.

detailed_description:
[Shot 1] From 00:00.000, <Subject 1> as in the source video, with the same framing, light, camera and expression. At 00:00.500 <Subject 1> says, in his own voice:
<d>[English] So I told the cook, that soup just winked at ME! Ha ha ha!</d>
Natural lip movement matched to the words. Natural skin with visible pores; true-to-life colour.

overall_soundscape:
The source video's own sound.

non_diegetic_music:
N/A
```

Wires in: `clip` ← H3 text encoder · `vae` ← Video VAE · `audio_vae` ← Audio VAE · `width` ← Face canvas 1024 (output 4) · `height` ← Face canvas 1024 (output 5) · `length` ← Face canvas 1024 (output 6) · `ref_images.ref_image_0` ← Three face photos · `ref_images.ref_image_1` ← Three face photos (output 1) · `ref_images.ref_image_2` ← Three face photos (output 2) · `ref_audios.ref_audio_0` ← Their voice, no sounds

### Sampling

**29. T8 Dual-Clock sampler** · `MiniMaxH3DualClockSamplerT8`

> Dual-Clock sampler: 8 steps.

The Dual Clock node: eight steps.

Settings: `steps` = `8` · `shift_video` = `12` · `shift_audio` = `3` · `sampler_name` = `dual_clock_euler` · `scheduler` = `beta`

Wires in: `model` ← int8 attention · `av_latent` ← Concat AV Latent

**30. Strength 0.7** ★ · `SplitSigmasDenoise`

> Strength 0.7: only mouth and expression change.

Split Sigmas Denoise at point seven skips the first steps, so the face keeps its look and only the mouth and expression change.

Settings: `denoise` = `0.7`

Wires in: `sigmas` ← T8 Dual-Clock sampler (output 2)

**31. Differential Diffusion** · `DifferentialDiffusion`

> Differential Diffusion: soft mask edges.

Differential Diffusion gives the mask soft edges, with no seams.

Settings: `strength` = `1`

Wires in: `model` ← T8 Dual-Clock sampler

**32. Seed** · `RandomNoise`

> Random Noise.

A random seed.

Settings: `noise_seed` = `0`

**33. Basic Guider** · `BasicGuider`

> Basic Guider.

Basic Guider.

Wires in: `model` ← Differential Diffusion · `conditioning` ← Reference to video

**34. SamplerCustomAdvanced** · `SamplerCustomAdvanced`

> Redraw the face saying the new line.

SamplerCustomAdvanced redraws his face saying the new line, with a new voice track.

Wires in: `noise` ← Seed · `guider` ← Basic Guider · `sampler` ← T8 Dual-Clock sampler (output 1) · `sigmas` ← Strength 0.7 (output 1) · `latent_image` ← Concat AV Latent

### Paste back

**35. Decode video** · `VAEDecodeTiled`

> Decode the new face canvas.

Decode the new face canvas.

Settings: `tile_size` = `512` · `overlap` = `64` · `temporal_size` = `64` · `temporal_overlap` = `16`

Wires in: `samples` ← SamplerCustomAdvanced · `vae` ← Video VAE

**36. Decode audio** · `VAEDecodeAudio`

> Decode the new sound.

Decode the new sound.

Wires in: `samples` ← SamplerCustomAdvanced · `vae` ← Audio VAE

**37. Paste the face back** ★ · `H3FaceStitch`

> Face only · mask +24 px · feather 24 · colour 1 · blend 1.

H3 Face Stitch puts the new face back into the full clip. Face only pastes just the face. The mask grows by twenty four pixels and is feathered by twenty four, colour match at one matches the original light, and blend at one uses the new face fully inside the mask.

Settings: `paste_region` = `face_only` · `mask_dilation` = `24` · `feather` = `24` · `colour_match` = `1` · `blend` = `1` · `undetected_frames` = `fade_out` · `feather_scales_with_crop` = `off`

Wires in: `base_images` ← The clip · `refined_crops` ← Decode video · `transform` ← Face canvas 1024 (output 1) · `masks` ← SAM 3 Track To Mask

### Voices

**38. The clip: voices / sounds** · `MelBandRoFormerSampler`

> The clip's sound: old voice / the rest.

Mel Band splits the clip's sound into his old voice and the rest.

Wires in: `model` ← Mel-Band RoFormer loader · `audio` ← The clip (output 2)

**39. Clip background, second pass** ★ · `MelBandRoFormerSampler`

> Second pass: removes the faint old words.

The rest still has a faint copy of the old words, so a second Mel Band pass cleans it.

Wires in: `model` ← Mel-Band RoFormer loader · `audio` ← The clip: voices / sounds (output 1)

**40. H3: new voice / sounds** · `MelBandRoFormerSampler`

> H3's sound: new line / the rest.

And it splits H3's sound into the new line and the rest.

Wires in: `model` ← Mel-Band RoFormer loader · `audio` ← Decode audio

### H3 market crowd

**41. Distant market crowd** · `MiniMaxH3ImageToVideo`

> A second prompt: only a distant crowd talking. 864×480, same frames.

Now the market. The same crowd prompt as lesson one, small picture, same hundred and twenty four frames.

Settings: `width` = `864` · `height` = `480` · `length` = `124`

`prompt`:

```text
r34l1sm

integrated_multimodal_description:
A wide stationary view into a crowded outdoor food market under strings of warm lights. Many circles of shoppers are already talking to one another all across the middle ground, three or four people per group, while others walk naturally between stalls. The view takes in the crowd together at an even distance, with people talking at the same time in every part of the frame. The camera remains at the same spot alongside the lane for the entire shot.

overall_soundscape:
Only the collective walla of a busy market crowd, like a location ambience recording made with a stationary stereo microphone at the edge of a busy pedestrian lane. Several dozen overlapping ordinary murmured conversations rise and fall gently across the stereo field from the first frame through the last, blending into a continuous, warm layer of human babble with no intelligible sentence or foreground individual. The ambient level and perspective are steady. The market is pedestrian and the bed is made entirely of people talking in the distance.

non_diegetic_music:
N/A
```

Wires in: `clip` ← H3 text encoder · `vae` ← Video VAE

**42. H3 crowd sampler settings** · `MiniMaxH3DualClockSamplerT8`

> Its own Dual-Clock node, same settings.

Its Dual Clock node.

Settings: `steps` = `8` · `shift_video` = `12` · `shift_audio` = `3` · `sampler_name` = `dual_clock_euler` · `scheduler` = `beta`

Wires in: `model` ← int8 attention · `av_latent` ← Distant market crowd (output 1)

**43. Crowd seed** · `RandomNoise`

> A fixed crowd seed: the same market every run.

The fixed crowd seed.

Settings: `noise_seed` = `7293831554`

**44. Guide H3 toward a continuous crowd bed** · `BasicGuider`

> A guider for the crowd prompt.

Its guider.

Wires in: `model` ← H3 crowd sampler settings · `conditioning` ← Distant market crowd

**45. Generate market ambience with H3** · `SamplerCustomAdvanced`

> Sample the crowd. Only its sound is kept.

Sample the crowd.

Wires in: `noise` ← Crowd seed · `guider` ← Guide H3 toward a continuous crowd bed · `sampler` ← H3 crowd sampler settings (output 1) · `sigmas` ← H3 crowd sampler settings (output 2) · `latent_image` ← Distant market crowd (output 1)

**46. Decode the market crowd** · `VAEDecodeAudio`

> Decode the crowd's sound.

Decode its sound.

Wires in: `samples` ← Generate market ambience with H3 · `vae` ← Audio VAE

**47. Save the H3 crowd (to listen)** · `SaveAudio`

> Save the crowd by itself, to listen.

Save it, to listen.

Settings: `filename_prefix` = `voice_tutorial/3_change_what_they_say_crowd`

Wires in: `audio` ← Decode the market crowd

**48. Crowd level -7 dB** · `AudioAdjustVolume`

> Down 7 dB, so it sits behind the voices.

Down seven decibels.

Settings: `volume` = `-7`

Wires in: `audio` ← Decode the market crowd

### Final mix

**49. Clip background + H3 crowd** · `AudioMerge`

> H3 crowd under the clip's clean background.

Audio Merge lays the H3 crowd under the clip's cleaned background.

Settings: `merge_method` = `add`

Wires in: `audio1` ← Clip background, second pass (output 1) · `audio2` ← Crowd level -7 dB

**50. Background, old voice, then the new line** ★ · `H3VoiceMix`

> Old voice until 0.3 s, then the new line (0.25 s overlap).

H3 Voice Mix: that background under everything, his old voice until zero point three seconds, then the new line. The new voice starts a quarter second early, so its first word is never cut.

Settings: `switch_seconds` = `0.3` · `overlap_seconds` = `0.25` · `voice_gain_db` = `0` · `background_gain_db` = `0`

Wires in: `background` ← Clip background + H3 crowd · `voice` ← H3: new voice / sounds · `voice_before` ← The clip: voices / sounds

### Save

**51. Create Video** · `CreateVideo`

> New face + new sound, 24 fps.

Create Video with the new face and the new sound.

Settings: `fps` = `24`

Wires in: `images` ← Paste the face back · `audio` ← Background, old voice, then the new line

**52. Save Video** · `SaveVideo`

> Save.

And save.

Settings: `filename_prefix` = `voice_tutorial/3_change_what_they_say` · `format` = `mp4` · `codec` = `auto`

Wires in: `video` ← Create Video

**What it runs.** Strength point seven, so only the face changes. Three face photos, his own voice as audio one, a quarter second overlap into the new line, and an H3 crowd made in the same workflow. This five second clip took 7 min 03 s from a fresh start, the fastest lesson, because H3 only redraws his face on a smaller canvas. First the original, then the new line.

## Lesson 4 · Redub two people to Spanish, in their own voices

Workflow: `workflows/4_redub_two_people_spanish.json` · fresh run: **16 min 05 s**

Lesson four. Two people, one clip, a new language. This scene is in English, and H3 made both voices. We redub it to Spanish in the same two voices, with real lip sync. It is lesson three's face redraw, done twice in one workflow.

This is the English scene. The blue alien asks where his skewer went, and the stone alien answers. Listen to both voices. They will say Spanish lines in these same voices.

**At a glance:** 2 face passes strength 0.7 · Audio 1 each alien's own voice · Window one speaker per pass · x 840 his side for the tracker

### Models

**1. Load Singularity (int8)** · `UNETLoader`

> MiniMax H3 Singularity int8: fits a 10 GB card.

The same models: Singularity int8.

Settings: `unet_name` = `Minimax-h3_Singularity_ref2va_Pruned_v1.3_int8.safetensors` · `weight_dtype` = `default`

**2. Realism people LoRA** · `LoraLoaderModelOnly`

> Realism people LoRA at 1.0: real skin and faces.

The realism people LoRA.

Settings: `lora_name` = `h3-realism-people-t2v-i2v-r2v.safetensors` · `strength_model` = `1`

Wires in: `model` ← Load Singularity (int8)

**3. Turbo v4 LoRA** · `MiniMaxH3TurboLoRA`

> Turbo v4 LoRA: 8 steps. Low VRAM on for 10 GB.

Turbo v4, with low VRAM on.

Settings: `lora_name` = `minimax_h3_turbo_v4_step600_ema.safetensors` · `strength` = `1` · `low_vram` = `on`

Wires in: `model` ← Realism people LoRA

**4. int8 attention** · `ModelAttentionBackend`

> int8 attention (comfy kitchen). Every sampler uses this model.

int8 attention.

Settings: `attention` = `comfy kitchen attention`

Wires in: `model` ← Turbo v4 LoRA

**5. H3 text encoder** · `CLIPLoader`

> Qwen3-VL 32B text encoder, type minimax.

The text encoder.

Settings: `clip_name` = `qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors` · `type` = `minimax` · `device` = `default`

**6. Video VAE** · `VAELoader`

> Video VAE (int8): latents to frames.

The video VAE.

Settings: `vae_name` = `minimax_h3_video_vae_int8_convrot.safetensors`

**7. Audio VAE** · `VAELoader`

> Audio VAE: latents to sound. The lock needs it too.

And the audio VAE.

Settings: `vae_name` = `minimax_h3_audio_vae_fp32.safetensors`

### The clip

**8. The clip** ★ · `VHS_LoadVideo`

> Load Video, with its sound. Both passes use it.

Load Video, with its sound. Both passes start from this clip.

Settings: `video` = `alien_scene_english.mp4` · `force_rate` = `0` · `custom_width` = `0` · `custom_height` = `0` · `frame_load_cap` = `0` · `skip_first_frames` = `0` · `select_every_nth` = `1` · `format` = `AnimateDiff`

### Blue alien · face

**9. Face canvas 1024** ★ · `H3FaceTrackCrop`

> Blue alien: face nearest (420, 225) · crop ×2.5 → 1024².

First the blue alien, on the left. H3 Face Track Crop picks the face nearest pixel four twenty, two twenty five. Crop factor two point five, on a ten twenty four square. This is what gets redrawn.

Settings: `crop_factor` = `2.5` · `canvas_width` = `1024` · `canvas_height` = `1024` · `detector` = `face_yolov8m.pt` · `confidence` = `0.35` · `canvas_mode` = `manual` · `smooth_window` = `21` · `size_smooth_window` = `51` · `smooth_method` = `gaussian` · `size_mode` = `per_frame` · `identity_track` = `on` · `identity_threshold` = `0.28` · `fallback_detector` = `none` · `fallback_head_frac` = `0.5` · `select_index` = `0` · `identity_model` = `insightface` · `cut_detection` = `none` · `cut_threshold` = `3` · `absent_shots` = `off` · `select` = `closest_to_xy` · `X` = `420` · `Y` = `225` · `frame_index` = `0`

Wires in: `images` ← The clip

**10. Face photos 512** · `H3FaceTrackCrop`

> Tighter: ×1.5 → 512², for his face photos.

A tighter crop of the same face, one point five on a five twelve square, for the face photos. Smoothing and identity tracking are the same as lesson three.

Settings: `crop_factor` = `1.5` · `canvas_width` = `512` · `canvas_height` = `512` · `detector` = `face_yolov8m.pt` · `confidence` = `0.35` · `canvas_mode` = `manual` · `smooth_window` = `21` · `size_smooth_window` = `51` · `smooth_method` = `gaussian` · `size_mode` = `per_frame` · `identity_track` = `on` · `identity_threshold` = `0.28` · `fallback_detector` = `none` · `fallback_head_frac` = `0.5` · `select_index` = `0` · `identity_model` = `insightface` · `cut_detection` = `none` · `cut_threshold` = `3` · `absent_shots` = `off` · `select` = `closest_to_xy` · `X` = `420` · `Y` = `225` · `frame_index` = `0`

Wires in: `images` ← The clip

**11. Three face photos** · `H3FaceFrames`

> Face photos from frames 10, 80 and 150.

Face photos from frames ten, eighty and a hundred and fifty.

Settings: `frames` = `10, 80, 150`

Wires in: `face_crops` ← Face photos 512

### Mask

**12. SAM 3.1** · `CheckpointLoaderSimple`

> SAM 3.1, shared by both passes.

The SAM three point one checkpoint. Both passes share it.

Settings: `ckpt_name` = `sam3.1_multiplex_fp16.safetensors`

**13. What to mask** · `CLIPTextEncode`

> What to mask: "alien's face".

What to mask: the alien's face.

Settings: `text` = `alien's face`

Wires in: `clip` ← SAM 3.1 (output 1)

**14. SAM 3 Video Track** · `SAM3_VideoTrack`

> Track his face through the canvas.

SAM tracks his face through the canvas.

Settings: `detection_threshold` = `0.5` · `max_objects` = `1` · `detect_interval` = `1`

Wires in: `images` ← Face canvas 1024 · `model` ← SAM 3.1 · `conditioning` ← What to mask

**15. SAM 3 Track To Mask** · `SAM3_TrackToMask`

> One mask per frame.

One mask per frame.

Settings: `object_indices` = `0`

Wires in: `track_data` ← SAM 3 Video Track

**16. Mask Cleanup** · `MVEx_MaskCleanup`

> Cleanup: threshold 0.3 · edge +16 px.

Mask Cleanup: threshold point three, specks shrunk away, the edge grown sixteen pixels.

Settings: `threshold` = `0.3` · `method` = `shrink_grow` · `method.shrink` = `12` · `method.min_frames` = `4` · `edge_grow` = `16`

Wires in: `masks` ← SAM 3 Track To Mask

**17. Mask To Latent Space** · `MVEx_MaskToLatentSpace`

> Fit the mask to the VAE grid, +36 px.

Fit the mask to the VAE grid, thirty six pixels wider.

Settings: `compression` = `auto` · `spatial_method` = `max` · `temporal_method` = `max` · `grow_spatial` = `36` · `grow_temporal` = `1` · `grow_temp_mode` = `both`

Wires in: `masks` ← Mask Cleanup · `vae` ← Video VAE

### Latents

**18. Encode the face canvas** · `VAEEncode`

> Encode the face canvas.

Encode the face canvas.

Wires in: `pixels` ← Face canvas 1024 · `vae` ← Video VAE

**19. Redraw only the face** · `SetLatentNoiseMask`

> Only the masked face gets redrawn.

Only the masked face gets redrawn.

Wires in: `samples` ← Encode the face canvas · `mask` ← Mask To Latent Space

**20. Audio starts from silence** · `AudioAdjustVolume`

> Clip sound at -100: start from silence.

The clip's sound at minus one hundred: the new sound starts from silence.

Settings: `volume` = `-100`

Wires in: `audio` ← The clip (output 2)

**21. VAE Encode Audio** · `VAEEncodeAudio`

> Encode the silence.

Encode the silence.

Wires in: `audio` ← Audio starts from silence · `vae` ← Audio VAE

**22. Solid Mask** · `SolidMask`

> A solid mask of 1.0 …

A solid mask of one,

Settings: `value` = `1` · `width` = `32` · `height` = `32`

**23. Audio is free** · `SetLatentNoiseMask`

> … so the sound is free (both passes).

so the sound is free. Both passes use this silent start.

Wires in: `samples` ← VAE Encode Audio · `mask` ← Solid Mask

**24. Concat AV Latent** · `LTXVConcatAVLatent`

> Face + sound latents.

Concat AV Latent joins the face and the sound.

Wires in: `video_latent` ← Redraw only the face · `audio_latent` ← Audio is free

**25. The blue alien speaks only 0.15-3.5 s** ★ · `H3VoiceWindow`

> NEW · H3 Voice Window 0.15–3.5 s: he speaks only here.

The new node in this lesson: H3 Voice Window. H3 makes a whole soundtrack in each pass, so the blue alien could talk over his friend. The window keeps the sound free only from zero point one five to three point five seconds and holds the rest silent. Keep it a bit wider than the line. In our first try it ended at three point two and cut off his last word.

Settings: `start_seconds` = `0.15` · `end_seconds` = `3.5`

Wires in: `av_latent` ← Concat AV Latent

### Voice to copy

**26. Mel-Band RoFormer loader** · `MelBandRoFormerModelLoader`

> Mel-Band RoFormer, shared.

Mel Band RoFormer, shared by both passes.

Settings: `model_name` = `MelBandRoformer_fp16.safetensors`

**27. The voice to copy (after the switch)** · `TrimAudioDuration`

> His English speech: from 1.0 s, for 2.2 s.

His English speech: from one second, for two point two.

Settings: `start_index` = `1` · `duration` = `2.2`

Wires in: `audio` ← The clip (output 2)

**28. Their voice, no sounds** ★ · `MelBandRoFormerSampler`

> Only his voice: H3 copies it.

Only his voice. H3 copies it.

Wires in: `model` ← Mel-Band RoFormer loader · `audio` ← The voice to copy (after the switch)

**29. Save the blue alien's English voice ref (to listen)** · `SaveAudio`

> Save the voice H3 copies, to listen.

Save that voice, to listen to what H3 copies.

Settings: `filename_prefix` = `voice_tutorial/4_english_voice_A`

Wires in: `audio` ← Their voice, no sounds

### Reference

**30. Reference to video** ★ · `MiniMaxH3ReferenceToVideo`

> 3 face photos + his voice (Audio 1) + the Spanish line at 0.4–3.1 s.

Reference To Video: three face photos, his voice as audio one, and the Spanish line in the prompt. He says it at zero point four seconds and finishes by three point one.

Settings: `ref_image_size` = `match`

`prompt`:

```text
subject_definitions:
<Subject 1> is the man from <Picture 1>, <Picture 2> and <Picture 3> (the same man), preserving his facial identity: a tall blue-skinned alien man with faint darker blue stripes and fine gold flecks, a long face, high cheekbones, olive-green eyes, a knitted beanie with red, yellow, green and black zigzag stripes and thin dark braids with red beads. His voice is exactly the voice from <Audio 1>: the same timbre, pitch, texture and accent; keep his voice identical to <Audio 1>, only the words are new and in Spanish. His identity and voice remain consistent throughout.

summary:
[reference generation] A six-and-a-half-second shot of <Subject 1> exactly as in the source video, saying a new line in Spanish.

retention_analysis:
<Subject 1>: fully_preserved - facial identity, expression style and clothing remain consistent.
<Picture 1>, <Picture 2>, <Picture 3>: fully_preserved - visual identity references of the same man; his eyes and head follow the source video, not the pictures.
<Audio 1>: fully_preserved - his exact voice timbre, pitch and accent; only the words are new.

detailed_description:
[Shot 1] From 00:00.000, <Subject 1> as in the source video, with the same framing, light, camera and head movement. After his line he listens to his friend with his mouth closed. At 00:00.400 <Subject 1> says, in his own voice:
<d>[Spanish] Espera. ¿Y mi brocheta? ¡La dejé aquí mismo!</d>
He finishes the line by 00:03.100.
Natural lip movement matched to the Spanish words; his mouth opens clearly on every syllable. Natural skin texture; true-to-life colour.

overall_soundscape:
Only his voice, close and clear.

non_diegetic_music:
N/A
```

Wires in: `clip` ← H3 text encoder · `vae` ← Video VAE · `audio_vae` ← Audio VAE · `width` ← Face canvas 1024 (output 4) · `height` ← Face canvas 1024 (output 5) · `length` ← Face canvas 1024 (output 6) · `ref_images.ref_image_0` ← Three face photos · `ref_images.ref_image_1` ← Three face photos (output 1) · `ref_images.ref_image_2` ← Three face photos (output 2) · `ref_audios.ref_audio_0` ← Their voice, no sounds

### Sampling

**31. T8 Dual-Clock sampler** · `MiniMaxH3DualClockSamplerT8`

> Dual-Clock sampler: 8 steps.

The Dual Clock node: eight steps.

Settings: `steps` = `8` · `shift_video` = `12` · `shift_audio` = `3` · `sampler_name` = `dual_clock_euler` · `scheduler` = `beta`

Wires in: `model` ← int8 attention · `av_latent` ← The blue alien speaks only 0.15-3.5 s

**32. Strength 0.7** · `SplitSigmasDenoise`

> Strength 0.7: only mouth and expression change.

Strength point seven: only the mouth and expression change.

Settings: `denoise` = `0.7`

Wires in: `sigmas` ← T8 Dual-Clock sampler (output 2)

**33. Differential Diffusion** · `DifferentialDiffusion`

> Differential Diffusion: soft mask edges.

Differential Diffusion: soft mask edges.

Settings: `strength` = `1`

Wires in: `model` ← T8 Dual-Clock sampler

**34. Seed** · `RandomNoise`

> Random Noise.

A random seed.

Settings: `noise_seed` = `0`

**35. Basic Guider** · `BasicGuider`

> Basic Guider.

Basic Guider.

Wires in: `model` ← Differential Diffusion · `conditioning` ← Reference to video

**36. SamplerCustomAdvanced** · `SamplerCustomAdvanced`

> Redraw his face saying the Spanish line.

Redraw his face saying the Spanish line.

Wires in: `noise` ← Seed · `guider` ← Basic Guider · `sampler` ← T8 Dual-Clock sampler (output 1) · `sigmas` ← Strength 0.7 (output 1) · `latent_image` ← The blue alien speaks only 0.15-3.5 s

### Paste back

**37. Decode video** · `VAEDecodeTiled`

> Decode the face canvas.

Decode the new face canvas.

Settings: `tile_size` = `512` · `overlap` = `64` · `temporal_size` = `64` · `temporal_overlap` = `16`

Wires in: `samples` ← SamplerCustomAdvanced · `vae` ← Video VAE

**38. Decode audio** · `VAEDecodeAudio`

> Decode the new sound.

Decode the new sound.

Wires in: `samples` ← SamplerCustomAdvanced · `vae` ← Audio VAE

**39. Stitch the blue alien's new face** ★ · `H3FaceStitch`

> Paste his face back · mask +24 · feather 24 · colour 1.

H3 Face Stitch puts his new face back: face only, mask plus twenty four, feather twenty four, colour match one.

Settings: `paste_region` = `face_only` · `mask_dilation` = `24` · `feather` = `24` · `colour_match` = `1` · `blend` = `1` · `undetected_frames` = `fade_out` · `feather_scales_with_crop` = `off`

Wires in: `base_images` ← The clip · `refined_crops` ← Decode video · `transform` ← Face canvas 1024 (output 1) · `masks` ← SAM 3 Track To Mask

### New voice

**40. H3: new voice / sounds** · `MelBandRoFormerSampler`

> H3's sound: his Spanish voice / the rest.

Split H3's sound: his new Spanish voice and the rest.

Wires in: `model` ← Mel-Band RoFormer loader · `audio` ← Decode audio

**41. Save the blue alien's Spanish voice (to listen)** · `SaveAudio`

> Save his Spanish voice.

Save his Spanish voice by itself.

Settings: `filename_prefix` = `voice_tutorial/4_spanish_voice_A`

Wires in: `audio` ← H3: new voice / sounds

### Stone alien · his side

**42. The stone alien's side of the frame** ★ · `ImageCrop`

> Stone alien: his side only (x 840, 792 px), so the tracker finds him.

Now the stone alien, on the right. Image Crop takes the right side of pass one's frames, from x eight forty. On the full frame, the face detector loses his stone face when he turns, and a person in the background scores higher. On his side alone, it can only find him.

Settings: `x` = `840` · `y` = `0` · `width` = `792` · `height` = `928`

Wires in: `image` ← Stitch the blue alien's new face

**43. Face canvas 1024** · `H3FaceTrackCrop`

> Point (220, 225) · conf 0.6 · identity off · size max of clip.

The same tracker on that side: point two twenty, two twenty five. Confidence point six, identity tracking off, and size max of clip, so the crop never jumps.

Settings: `crop_factor` = `2.5` · `canvas_width` = `1024` · `canvas_height` = `1024` · `detector` = `face_yolov8m.pt` · `confidence` = `0.6` · `canvas_mode` = `manual` · `smooth_window` = `21` · `size_smooth_window` = `51` · `smooth_method` = `gaussian` · `size_mode` = `max_of_clip` · `identity_track` = `off` · `identity_threshold` = `0.28` · `fallback_detector` = `none` · `fallback_head_frac` = `0.5` · `select_index` = `0` · `identity_model` = `insightface` · `cut_detection` = `none` · `cut_threshold` = `3` · `absent_shots` = `off` · `select` = `closest_to_xy` · `X` = `220` · `Y` = `225` · `frame_index` = `0`

Wires in: `images` ← The stone alien's side of the frame

**44. Face photos 512** · `H3FaceTrackCrop`

> Tighter crop, for his face photos.

The tighter crop, for his face photos.

Settings: `crop_factor` = `1.5` · `canvas_width` = `512` · `canvas_height` = `512` · `detector` = `face_yolov8m.pt` · `confidence` = `0.6` · `canvas_mode` = `manual` · `smooth_window` = `21` · `size_smooth_window` = `51` · `smooth_method` = `gaussian` · `size_mode` = `max_of_clip` · `identity_track` = `off` · `identity_threshold` = `0.28` · `fallback_detector` = `none` · `fallback_head_frac` = `0.5` · `select_index` = `0` · `identity_model` = `insightface` · `cut_detection` = `none` · `cut_threshold` = `3` · `absent_shots` = `off` · `select` = `closest_to_xy` · `X` = `220` · `Y` = `225` · `frame_index` = `0`

Wires in: `images` ← The stone alien's side of the frame

**45. Three face photos** · `H3FaceFrames`

> Frames 10, 80 and 150.

Frames ten, eighty and a hundred and fifty.

Settings: `frames` = `10, 80, 150`

Wires in: `face_crops` ← Face photos 512

### Mask

**46. What to mask** · `CLIPTextEncode`

> "alien's face".

The alien's face again.

Settings: `text` = `alien's face`

Wires in: `clip` ← SAM 3.1 (output 1)

**47. SAM 3 Video Track** · `SAM3_VideoTrack`

> Track it.

SAM tracks it.

Settings: `detection_threshold` = `0.5` · `max_objects` = `1` · `detect_interval` = `1`

Wires in: `images` ← Face canvas 1024 · `model` ← SAM 3.1 · `conditioning` ← What to mask

**48. SAM 3 Track To Mask** · `SAM3_TrackToMask`

> One mask per frame.

One mask per frame.

Settings: `object_indices` = `0`

Wires in: `track_data` ← SAM 3 Video Track

**49. Mask Cleanup** · `MVEx_MaskCleanup`

> Same cleanup.

The same cleanup.

Settings: `threshold` = `0.3` · `method` = `shrink_grow` · `method.shrink` = `12` · `method.min_frames` = `4` · `edge_grow` = `16`

Wires in: `masks` ← SAM 3 Track To Mask

**50. Mask To Latent Space** · `MVEx_MaskToLatentSpace`

> Same latent mask.

The same latent mask.

Settings: `compression` = `auto` · `spatial_method` = `max` · `temporal_method` = `max` · `grow_spatial` = `36` · `grow_temporal` = `1` · `grow_temp_mode` = `both`

Wires in: `masks` ← Mask Cleanup · `vae` ← Video VAE

### Latents

**51. Encode the face canvas** · `VAEEncode`

> Encode his face canvas.

Encode his face canvas.

Wires in: `pixels` ← Face canvas 1024 · `vae` ← Video VAE

**52. Redraw only the face** · `SetLatentNoiseMask`

> Only his face gets redrawn.

Only his face gets redrawn.

Wires in: `samples` ← Encode the face canvas · `mask` ← Mask To Latent Space

**53. Concat AV Latent** · `LTXVConcatAVLatent`

> Same silent start.

Join it with the same silent sound.

Wires in: `video_latent` ← Redraw only the face · `audio_latent` ← Audio is free

**54. The stone alien speaks only 3.25-6.58 s** ★ · `H3VoiceWindow`

> His Voice Window: 3.25 s to the end.

His Voice Window: from three point two five seconds to the end of the clip. Before that he only listens.

Settings: `start_seconds` = `3.25` · `end_seconds` = `6.58`

Wires in: `av_latent` ← Concat AV Latent

### Voice to copy

**55. The voice to copy (after the switch)** · `TrimAudioDuration`

> His English speech: from 3.3 s, for 3.1 s.

His English speech: from three point three seconds, for three point one.

Settings: `start_index` = `3.3` · `duration` = `3.1`

Wires in: `audio` ← The clip (output 2)

**56. Their voice, no sounds** · `MelBandRoFormerSampler`

> Only his voice.

Only his voice.

Wires in: `model` ← Mel-Band RoFormer loader · `audio` ← The voice to copy (after the switch)

**57. Save the stone alien's English voice ref (to listen)** · `SaveAudio`

> Save it, to listen.

Save it, to listen.

Settings: `filename_prefix` = `voice_tutorial/4_english_voice_B`

Wires in: `audio` ← Their voice, no sounds

### Reference

**58. Reference to video** · `MiniMaxH3ReferenceToVideo`

> His photos + his voice + his Spanish line at 3.4–6.4 s.

His photos, his voice as audio one, and his Spanish line. He starts at three point four seconds and finishes by six point four.

Settings: `ref_image_size` = `match`

`prompt`:

```text
subject_definitions:
<Subject 1> is the man from <Picture 1>, <Picture 2> and <Picture 3> (the same man), preserving his facial identity: a stone-bodied alien man with rough grey-brown stone plates and green moss in the cracks, a tall pointed stone head, deep-set brown eyes, a wide lipless mouth and round pink-tinted sunglasses with thin gold frames. His voice is exactly the voice from <Audio 1>: the same timbre, pitch, texture and accent; keep his voice identical to <Audio 1>, only the words are new and in Spanish. His identity and voice remain consistent throughout.

summary:
[reference generation] A six-and-a-half-second shot of <Subject 1> exactly as in the source video, saying a new line in Spanish.

retention_analysis:
<Subject 1>: fully_preserved - facial identity, expression style and clothing remain consistent.
<Picture 1>, <Picture 2>, <Picture 3>: fully_preserved - visual identity references of the same man; his eyes and head follow the source video, not the pictures.
<Audio 1>: fully_preserved - his exact voice timbre, pitch and accent; only the words are new.

detailed_description:
[Shot 1] From 00:00.000, <Subject 1> as in the source video, with the same framing, light, camera and head movement. Before his line he listens to his friend with his mouth closed. At 00:03.400 <Subject 1> says, in his own voice:
<d>[Spanish] Se veía solita. Le di un buen hogar.</d>
He finishes the line by 00:06.400.
Natural lip movement matched to the Spanish words; his mouth opens clearly on every syllable. Natural skin texture; true-to-life colour.

overall_soundscape:
Only his voice, close and clear.

non_diegetic_music:
N/A
```

Wires in: `clip` ← H3 text encoder · `vae` ← Video VAE · `audio_vae` ← Audio VAE · `width` ← Face canvas 1024 (output 4) · `height` ← Face canvas 1024 (output 5) · `length` ← Face canvas 1024 (output 6) · `ref_images.ref_image_0` ← Three face photos · `ref_images.ref_image_1` ← Three face photos (output 1) · `ref_images.ref_image_2` ← Three face photos (output 2) · `ref_audios.ref_audio_0` ← Their voice, no sounds

### Sampling

**59. T8 Dual-Clock sampler** · `MiniMaxH3DualClockSamplerT8`

> 8 steps.

Eight steps.

Settings: `steps` = `8` · `shift_video` = `12` · `shift_audio` = `3` · `sampler_name` = `dual_clock_euler` · `scheduler` = `beta`

Wires in: `model` ← int8 attention · `av_latent` ← The stone alien speaks only 3.25-6.58 s

**60. Strength 0.7** · `SplitSigmasDenoise`

> Strength 0.7.

Strength point seven.

Settings: `denoise` = `0.7`

Wires in: `sigmas` ← T8 Dual-Clock sampler (output 2)

**61. Differential Diffusion** · `DifferentialDiffusion`

> Soft edges.

Soft edges.

Settings: `strength` = `1`

Wires in: `model` ← T8 Dual-Clock sampler

**62. Seed** · `RandomNoise`

> His own random seed.

His own random seed.

Settings: `noise_seed` = `0`

**63. Basic Guider** · `BasicGuider`

> Guider.

Guider.

Wires in: `model` ← Differential Diffusion · `conditioning` ← Reference to video

**64. SamplerCustomAdvanced** · `SamplerCustomAdvanced`

> Redraw his face saying his line.

Redraw his face saying his line.

Wires in: `noise` ← Seed · `guider` ← Basic Guider · `sampler` ← T8 Dual-Clock sampler (output 1) · `sigmas` ← Strength 0.7 (output 1) · `latent_image` ← The stone alien speaks only 3.25-6.58 s

### Paste back

**65. Decode video** · `VAEDecodeTiled`

> Decode the face.

Decode the face.

Settings: `tile_size` = `512` · `overlap` = `64` · `temporal_size` = `64` · `temporal_overlap` = `16`

Wires in: `samples` ← SamplerCustomAdvanced · `vae` ← Video VAE

**66. Decode audio** · `VAEDecodeAudio`

> Decode the sound.

Decode the sound.

Wires in: `samples` ← SamplerCustomAdvanced · `vae` ← Audio VAE

**67. Stitch the stone alien's new face** · `H3FaceStitch`

> Stitch onto his side · composite anyway.

Stitch his new face onto his side. Composite anyway also covers the frames where the detector misses him.

Settings: `paste_region` = `face_only` · `mask_dilation` = `24` · `feather` = `24` · `colour_match` = `1` · `blend` = `1` · `undetected_frames` = `composite_anyway` · `feather_scales_with_crop` = `off`

Wires in: `base_images` ← The stone alien's side of the frame · `refined_crops` ← Decode video · `transform` ← Face canvas 1024 (output 1) · `masks` ← SAM 3 Track To Mask

### New voice

**68. H3: new voice / sounds** · `MelBandRoFormerSampler`

> His Spanish voice / the rest.

His new voice and the rest.

Wires in: `model` ← Mel-Band RoFormer loader · `audio` ← Decode audio

**69. Save the stone alien's Spanish voice (to listen)** · `SaveAudio`

> Save his Spanish voice.

Save his Spanish voice.

Settings: `filename_prefix` = `voice_tutorial/4_spanish_voice_B`

Wires in: `audio` ← H3: new voice / sounds

### Put his side back

**70. Put his side back over pass A's frames** ★ · `ImageCompositeMasked`

> Put his side back at x 840: both mouths are new.

Image Composite Masked puts his side back over pass one's frames, at x eight forty. Now both aliens have new mouths.

Settings: `x` = `840` · `y` = `0` · `resize_source` = `off`

Wires in: `destination` ← Stitch the blue alien's new face · `source` ← Stitch the stone alien's new face

### Background

**71. The clip: voices / sounds** · `MelBandRoFormerSampler`

> The clip's sound: old voices / the rest.

The background. Mel Band splits the clip's sound into the old voices and the rest.

Wires in: `model` ← Mel-Band RoFormer loader · `audio` ← The clip (output 2)

**72. Clip background, second pass** ★ · `MelBandRoFormerSampler`

> Second pass: no faint English left.

A second pass, so no faint English words are left.

Wires in: `model` ← Mel-Band RoFormer loader · `audio` ← The clip: voices / sounds (output 1)

### H3 market crowd

**73. Distant market crowd** · `MiniMaxH3ImageToVideo`

> The H3 crowd prompt. 864×480, 158 frames.

The H3 market crowd, the same as lesson one: a small picture, a hundred and fifty eight frames.

Settings: `width` = `864` · `height` = `480` · `length` = `158`

`prompt`:

```text
r34l1sm

integrated_multimodal_description:
A wide stationary view into a crowded outdoor food market under strings of warm lights. Many circles of shoppers are already talking to one another all across the middle ground, three or four people per group, while others walk naturally between stalls. The view takes in the crowd together at an even distance, with people talking at the same time in every part of the frame. The camera remains at the same spot alongside the lane for the entire shot.

overall_soundscape:
Only the collective walla of a busy market crowd, like a location ambience recording made with a stationary stereo microphone at the edge of a busy pedestrian lane. Several dozen overlapping ordinary murmured conversations rise and fall gently across the stereo field from the first frame through the last, blending into a continuous, warm layer of human babble with no intelligible sentence or foreground individual. The ambient level and perspective are steady. The market is pedestrian and the bed is made entirely of people talking in the distance.

non_diegetic_music:
N/A
```

Wires in: `clip` ← H3 text encoder · `vae` ← Video VAE

**74. H3 crowd sampler settings** · `MiniMaxH3DualClockSamplerT8`

> Its own Dual-Clock node, same settings.

Its Dual Clock node.

Settings: `steps` = `8` · `shift_video` = `12` · `shift_audio` = `3` · `sampler_name` = `dual_clock_euler` · `scheduler` = `beta`

Wires in: `model` ← int8 attention · `av_latent` ← Distant market crowd (output 1)

**75. Crowd seed** · `RandomNoise`

> A fixed crowd seed: the same market every run.

The fixed crowd seed.

Settings: `noise_seed` = `7293831554`

**76. Guide H3 toward a continuous crowd bed** · `BasicGuider`

> A guider for the crowd prompt.

Its guider.

Wires in: `model` ← H3 crowd sampler settings · `conditioning` ← Distant market crowd

**77. Generate market ambience with H3** · `SamplerCustomAdvanced`

> Sample the crowd. Only its sound is kept.

Sample the crowd.

Wires in: `noise` ← Crowd seed · `guider` ← Guide H3 toward a continuous crowd bed · `sampler` ← H3 crowd sampler settings (output 1) · `sigmas` ← H3 crowd sampler settings (output 2) · `latent_image` ← Distant market crowd (output 1)

**78. Decode the market crowd** · `VAEDecodeAudio`

> Decode the crowd's sound.

Decode its sound.

Wires in: `samples` ← Generate market ambience with H3 · `vae` ← Audio VAE

**79. Crowd level -7 dB** · `AudioAdjustVolume`

> Down 7 dB, so it sits behind the voices.

Down seven decibels.

Settings: `volume` = `-7`

Wires in: `audio` ← Decode the market crowd

### Final mix

**80. Clip background + H3 crowd** · `AudioMerge`

> H3 crowd under the clean background.

Audio Merge lays the crowd under the clean background.

Settings: `merge_method` = `add`

Wires in: `audio1` ← Clip background, second pass (output 1) · `audio2` ← Crowd level -7 dB

**81. Both Spanish voices, whole** ★ · `AudioMerge`

> Both Spanish voices, whole: each lives in its window.

A second Audio Merge adds both Spanish voices, whole. Each one only exists inside its window, so they never overlap.

Settings: `merge_method` = `add`

Wires in: `audio1` ← H3: new voice / sounds · `audio2` ← H3: new voice / sounds

**82. Spanish voices over the market** · `H3VoiceMix`

> The voices over the background.

H3 Voice Mix: the voices over the background.

Settings: `voice_gain_db` = `0` · `background_gain_db` = `0`

Wires in: `background` ← Clip background + H3 crowd · `voice` ← Both Spanish voices, whole

### Save

**83. Create Video** · `CreateVideo`

> Two new faces + new sound, 24 fps.

Create Video with both new faces and the new sound.

Settings: `fps` = `24`

Wires in: `images` ← Put his side back over pass A's frames · `audio` ← Spanish voices over the market

**84. Save Video** · `SaveVideo`

> Save.

And save.

Settings: `format` = `mp4` · `codec` = `auto` · `filename_prefix` = `voice_tutorial/4_alien_scene_spanish`

Wires in: `video` ← Create Video

**What it runs.** Two face passes at strength point seven, each alien's English voice as his audio one, a voice window per alien, and his side of the frame for the stone alien. This clip is six and a half seconds, because the stone alien talks almost to the end. It took 16 min 05 s from a fresh start, about twice lesson three, because the face redraw runs once for each alien, and a longer clip costs more than its extra length. First the English scene, then the Spanish redub.
