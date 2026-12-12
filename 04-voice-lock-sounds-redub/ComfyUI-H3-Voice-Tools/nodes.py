"""H3 Voice Tools: the steps of the voice tutorial that were done by hand outside ComfyUI, as nodes.

H3 Place Voice      put a voice line at a time inside a clip of a given length (was an ffmpeg delay + pad)
H3 Reference Crop   cut a face or a place out of a sheet and make it small (~0.3 MP), as the realism recipe uses
H3 Lock Picture     keep every frame of a finished clip and let H3 make new audio for it (5 core nodes in one)
H3 Voice Mix        a voice over background sounds; optionally the clip's old voice until a switch time
H3 Face Frames      three face photos from a face-track crop batch, for "change what they say"
H3 Voice Window     let H3 make sound only inside a time window (one speaker per face pass when redubbing)

Audio here is ComfyUI's AUDIO: {"waveform": [batch, channels, samples], "sample_rate": int}.
"""
from __future__ import annotations

import math

import torch
import torch.nn.functional as F

import comfy.utils
import nodes as comfy_nodes

SAMPLE_RATE = 48000      # what the H3 audio VAE works at; every output here is 48 kHz stereo
ROLE_AREA = {"face": 300_000, "place": 335_000}   # px; the sizes the tested recipe used (768x436 for a place)
MIN_CROP_PX = 32


# ---- audio helpers -------------------------------------------------------------------------------------------------
def _resample(wave: torch.Tensor, rate: int, target: int = SAMPLE_RATE) -> torch.Tensor:
    if rate == target:
        return wave
    try:
        import torchaudio.functional as AF
        return AF.resample(wave, rate, target)
    except Exception:   # no torchaudio: linear interpolation is fine for speech and effects
        length = max(1, round(wave.shape[-1] * target / rate))
        flat = wave.reshape(-1, 1, wave.shape[-1])
        return F.interpolate(flat, size=length, mode="linear", align_corners=False).reshape(*wave.shape[:-1], length)


def _stereo(wave: torch.Tensor) -> torch.Tensor:
    if wave.shape[1] == 1:
        return wave.repeat(1, 2, 1)
    return wave[:, :2]


def _norm(audio: dict) -> torch.Tensor:
    """48 kHz stereo float waveform, batch 1."""
    wave = audio["waveform"].float()
    if wave.ndim == 2:
        wave = wave.unsqueeze(0)
    return _stereo(_resample(wave[:1], int(audio["sample_rate"])))


def _fit(wave: torch.Tensor, samples: int) -> torch.Tensor:
    if wave.shape[-1] >= samples:
        return wave[..., :samples]
    return F.pad(wave, (0, samples - wave.shape[-1]))


def _db(gain_db: float) -> float:
    return 10 ** (gain_db / 20)


def _audio(wave: torch.Tensor) -> dict:
    return {"waveform": wave.contiguous(), "sample_rate": SAMPLE_RATE}


# ---- nodes ---------------------------------------------------------------------------------------------------------
class H3PlaceVoice:
    """A voice line placed at `start_seconds` inside a clip of `clip_seconds`, silence around it.

    Feed it to MiniMaxH3TimedAudioBedLockT8 (background_audio) to lock the voice. The recipe adds `tail_pad_seconds`
    of silence after the clip (0.5 s), as the tested jobs did."""

    @classmethod
    def INPUT_TYPES(cls):
        return {"required": {
            "voice": ("AUDIO", {"tooltip": "The line, e.g. a TTS file. Leading/trailing silence is kept as it is."}),
            "start_seconds": ("FLOAT", {"default": 1.5, "min": 0.0, "max": 60.0, "step": 0.05,
                                        "tooltip": "When the line starts in the clip"}),
            "clip_seconds": ("FLOAT", {"default": 5.0, "min": 1.0, "max": 60.0, "step": 0.01,
                                       "tooltip": "The clip's length: frames / 24 for H3 (124 frames = 5.17 s)"}),
            "tail_pad_seconds": ("FLOAT", {"default": 0.5, "min": 0.0, "max": 5.0, "step": 0.05}),
        }}

    RETURN_TYPES = ("AUDIO",)
    RETURN_NAMES = ("placed_voice",)
    FUNCTION = "place"
    CATEGORY = "H3 Voice Tools"
    DESCRIPTION = "Put a voice line at a start time inside a clip-length silent track (48 kHz stereo)."

    def place(self, voice, start_seconds, clip_seconds, tail_pad_seconds):
        wave = _norm(voice)
        total = round((clip_seconds + tail_pad_seconds) * SAMPLE_RATE)
        wave = F.pad(wave, (round(start_seconds * SAMPLE_RATE), 0))
        if wave.shape[-1] > total:
            print(f"[H3 Place Voice] the line runs past the clip: cut at {clip_seconds + tail_pad_seconds:.2f} s")
        return (_audio(_fit(wave, total)),)


class H3ReferenceCrop:
    """Cut a part out of a picture (normalized x, y, w, h) and scale it down to the recipe's size.

    face = about 0.3 MP (a face from a character sheet), place = about 0.33 MP (768x436 for 16:9), full = no scaling.
    Small references fit more pictures on 10 GB, make each step faster, and held faces as well as full sheets."""

    @classmethod
    def INPUT_TYPES(cls):
        return {"required": {
            "image": ("IMAGE",),
            "role": (["face", "place", "full"], {"default": "face"}),
            "x": ("FLOAT", {"default": 0.0, "min": 0.0, "max": 1.0, "step": 0.005}),
            "y": ("FLOAT", {"default": 0.0, "min": 0.0, "max": 1.0, "step": 0.005}),
            "width": ("FLOAT", {"default": 1.0, "min": 0.01, "max": 1.0, "step": 0.005}),
            "height": ("FLOAT", {"default": 1.0, "min": 0.01, "max": 1.0, "step": 0.005}),
        }}

    RETURN_TYPES = ("IMAGE",)
    RETURN_NAMES = ("reference",)
    FUNCTION = "crop"
    CATEGORY = "H3 Voice Tools"
    DESCRIPTION = "Crop a face or a place out of a picture and make it small (0.3 MP face, 0.33 MP place)."

    def crop(self, image, role, x, y, width, height):
        _, h, w, _ = image.shape
        left, top = round(x * w), round(y * h)
        right, bottom = min(w, round((x + width) * w)), min(h, round((y + height) * h))
        if right - left < MIN_CROP_PX or bottom - top < MIN_CROP_PX:
            raise ValueError(f"The crop must be at least {MIN_CROP_PX} pixels on each side")
        part = image[:1, top:bottom, left:right, :]
        area = ROLE_AREA.get(role)
        ph, pw = part.shape[1], part.shape[2]
        if area and pw * ph > area:
            k = math.sqrt(area / (pw * ph))
            nw, nh = max(2, int(pw * k) // 2 * 2), max(2, int(ph * k) // 2 * 2)
            part = comfy.utils.common_upscale(part.movedim(-1, 1), nw, nh, "lanczos", "disabled").movedim(1, -1)
        return (part.clamp(0, 1),)


class H3LockPicture:
    """Keep every frame of a finished clip and free the audio: the sound pass.

    The clip's frames are encoded with the video VAE and masked so the sampler never changes them; the audio part of
    the empty AV latent stays free, so H3 makes new sound that matches the picture. Same as VAE Encode + Solid Mask 0
    + Set Latent Noise Mask + Separate AV Latent + Concat AV Latent."""

    @classmethod
    def INPUT_TYPES(cls):
        return {"required": {
            "images": ("IMAGE", {"tooltip": "The finished clip's frames (Get Video Components)"}),
            "vae": ("VAE", {"tooltip": "The H3 video VAE"}),
            "av_latent": ("LATENT", {"tooltip": "The empty AV latent from MiniMax H3 Image To Video (same size/length)"}),
        }}

    RETURN_TYPES = ("LATENT",)
    RETURN_NAMES = ("av_latent",)
    FUNCTION = "lock"
    CATEGORY = "H3 Voice Tools"
    DESCRIPTION = "Lock a clip's picture frame for frame; only the audio is generated."

    def lock(self, images, vae, av_latent):
        from comfy_extras.nodes_lt import LTXVConcatAVLatent, LTXVSeparateAVLatent

        def run(node, **kwargs):
            out = node.execute(**kwargs)
            return out.result if hasattr(out, "result") else out

        video = comfy_nodes.VAEEncode().encode(vae, images)[0].copy()
        video["noise_mask"] = torch.zeros((1, 1, 512, 512))
        audio = run(LTXVSeparateAVLatent, av_latent=av_latent)[1]
        return (run(LTXVConcatAVLatent, video_latent=video, audio_latent=audio)[0],)


class H3VoiceMix:
    """A voice over background sounds, both 48 kHz stereo, at the background's length.

    Sound pass: background = the sounds H3 made (MelBand "instruments", its own voice removed), voice = the voice file.
    Change what they say: background = the clip's own sounds without voices, voice = the new voice, voice_before = the
    clip's old voices, switch_seconds = where the new line starts (the old voices play until then). The new voice
    already plays overlap_seconds before the switch: H3 sometimes starts the first word a little before the time in
    the prompt, and a hard cut at the switch lost that word ("So" in a test); in a quiet moment both are silent there."""

    @classmethod
    def INPUT_TYPES(cls):
        return {"required": {
            "background": ("AUDIO",),
            "voice": ("AUDIO",),
            "voice_gain_db": ("FLOAT", {"default": 0.0, "min": -24.0, "max": 12.0, "step": 0.5}),
            "background_gain_db": ("FLOAT", {"default": 0.0, "min": -24.0, "max": 12.0, "step": 0.5}),
        }, "optional": {
            "voice_before": ("AUDIO", {"tooltip": "Played until switch_seconds, then `voice` takes over"}),
            "switch_seconds": ("FLOAT", {"default": 0.0, "min": 0.0, "max": 60.0, "step": 0.05}),
            "overlap_seconds": ("FLOAT", {"default": 0.25, "min": 0.0, "max": 2.0, "step": 0.05,
                                          "tooltip": "The new voice starts this long before the switch"}),
        }}

    RETURN_TYPES = ("AUDIO",)
    RETURN_NAMES = ("mix",)
    FUNCTION = "mix"
    CATEGORY = "H3 Voice Tools"
    DESCRIPTION = "Voice over background sounds; optionally switch from the old voice to a new one at a time."

    def mix(self, background, voice, voice_gain_db, background_gain_db, voice_before=None, switch_seconds=0.0,
            overlap_seconds=0.25):
        bed = _norm(background)
        n = bed.shape[-1]
        talk = _fit(_norm(voice), n)
        if voice_before is not None and switch_seconds > 0:
            cut = min(n, round(switch_seconds * SAMPLE_RATE))
            begin = max(0, cut - round(overlap_seconds * SAMPLE_RATE))
            old = _fit(_norm(voice_before), n).clone()
            old[..., cut:] = 0
            talk = talk.clone()
            talk[..., :begin] = 0
            talk = old + talk
        out = bed * _db(background_gain_db) + talk * _db(voice_gain_db)
        peak = out.abs().max()
        if peak > 1.0:   # never clip: scale the whole mix down a little
            out = out / peak * 0.98
        return (_audio(out),)


AUDIO_LATENT_FPS = 40    # the H3 audio latent has 40 steps per second


class H3VoiceWindow:
    """Let H3 make sound only between start_seconds and end_seconds; the rest of the audio latent stays as it is.

    For redubbing a scene with two speakers, one face pass per speaker: each pass may only speak inside its own
    window, and the encoded silence around it is kept, so a line cannot drift into the other speaker's time (a test
    without it put half of the first line on top of the second). The picture's mask is not touched. Put it between
    Concat AV Latent and the sampler."""

    @classmethod
    def INPUT_TYPES(cls):
        return {"required": {
            "av_latent": ("LATENT", {"tooltip": "The joint video + audio latent (Concat AV Latent)"}),
            "start_seconds": ("FLOAT", {"default": 0.0, "min": 0.0, "max": 3600.0, "step": 0.05,
                                        "tooltip": "Sound may start here"}),
            "end_seconds": ("FLOAT", {"default": 5.0, "min": 0.05, "max": 3600.0, "step": 0.05,
                                      "tooltip": "Sound must end here; after it the audio latent is kept as it is"}),
        }}

    RETURN_TYPES = ("LATENT",)
    RETURN_NAMES = ("av_latent",)
    FUNCTION = "window"
    CATEGORY = "H3 Voice Tools"
    DESCRIPTION = "Generate sound only inside a time window; keep the audio latent as it is outside it."

    def window(self, av_latent, start_seconds, end_seconds):
        import comfy.nested_tensor
        samples = av_latent["samples"]
        if not getattr(samples, "is_nested", False):
            raise ValueError("Expected the joint H3 video + audio latent (connect Concat AV Latent)")
        video, audio = samples.unbind()
        masks = av_latent.get("noise_mask")
        if masks is not None and getattr(masks, "is_nested", False):
            video_mask, audio_mask = masks.unbind()
        else:
            video_mask, audio_mask = masks, None
        video_mask = torch.ones_like(video) if video_mask is None else video_mask

        def like(mask, target):
            if mask is None:
                return torch.ones_like(target)
            mask = mask.to(device=target.device, dtype=target.dtype)
            if tuple(mask.shape) != tuple(target.shape):
                mask = comfy.utils.reshape_mask(mask, target.shape)
            return mask.clamp(0.0, 1.0)

        steps = audio.shape[-1]
        start = max(0, min(steps, round(start_seconds * AUDIO_LATENT_FPS)))
        end = max(start, min(steps, round(end_seconds * AUDIO_LATENT_FPS)))
        if end == start:
            raise ValueError(f"The window {start_seconds}-{end_seconds} s is empty on this {steps / 40:.2f} s latent")
        window = torch.zeros(steps, device=audio.device, dtype=audio.dtype)
        window[start:end] = 1.0
        audio_mask = like(audio_mask, audio) * window.reshape(1, 1, 1, -1)
        out = dict(av_latent)
        out["noise_mask"] = comfy.nested_tensor.NestedTensor((video_mask, audio_mask))
        return (out,)


class H3FaceFrames:
    """Three face photos from a face-track crop batch (H3 Face Track Crop at 512 px, crop factor 1.5).

    "Change what they say" gives H3 three looks at the person from the clip itself (different eye poses), so the
    redrawn face keeps the identity without copying one still. Each photo is cropped to a multiple of 32 (core Resize Image/Mask, scale to multiple)."""

    @classmethod
    def INPUT_TYPES(cls):
        return {"required": {
            "face_crops": ("IMAGE",),
            "frames": ("STRING", {"default": "6, 62, 118", "tooltip": "Three frame numbers, comma separated"}),
        }}

    RETURN_TYPES = ("IMAGE", "IMAGE", "IMAGE")
    RETURN_NAMES = ("face_1", "face_2", "face_3")
    FUNCTION = "pick"
    CATEGORY = "H3 Voice Tools"
    DESCRIPTION = "Pick three face photos from the clip's face crops (for Change what they say)."

    def pick(self, face_crops, frames):
        picks = [int(p) for p in frames.replace(";", ",").split(",") if p.strip()]
        if len(picks) != 3:
            raise ValueError("Give three frame numbers, e.g. 6, 62, 118")
        out = []
        for index in picks:
            index = max(0, min(face_crops.shape[0] - 1, index))
            image = face_crops[index:index + 1]
            from comfy_extras.nodes_post_processing import scale_to_multiple_cover
            out.append(scale_to_multiple_cover(image, 32, "area"))   # as Resize Image/Mask "scale to multiple" 32
        return tuple(out)


NODE_CLASS_MAPPINGS = {
    "H3PlaceVoice": H3PlaceVoice,
    "H3ReferenceCrop": H3ReferenceCrop,
    "H3LockPicture": H3LockPicture,
    "H3VoiceMix": H3VoiceMix,
    "H3FaceFrames": H3FaceFrames,
    "H3VoiceWindow": H3VoiceWindow,
}
NODE_DISPLAY_NAME_MAPPINGS = {
    "H3PlaceVoice": "H3 Place Voice",
    "H3ReferenceCrop": "H3 Reference Crop",
    "H3LockPicture": "H3 Lock Picture",
    "H3VoiceMix": "H3 Voice Mix",
    "H3FaceFrames": "H3 Face Frames",
    "H3VoiceWindow": "H3 Voice Window",
}
