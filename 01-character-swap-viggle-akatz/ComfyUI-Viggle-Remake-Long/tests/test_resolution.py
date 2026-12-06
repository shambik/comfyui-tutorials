"""Offline check of the `resolution` option (2026-12-02): 736 gives 1280x736, 480 gives 832x480 (turned for portrait),
a workflow saved before the option existed keeps 736, and the option is the LAST field on both nodes so the values of
old saved UI workflows (stored by position) do not shift.

    <ComfyUI python> tests/test_resolution.py <ComfyUI dir>
"""
import importlib.util
import sys
from fractions import Fraction
from pathlib import Path

comfy = Path(sys.argv[1])
sys.path.insert(0, str(comfy))
pack = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("vrl", pack / "__init__.py", submodule_search_locations=[str(pack)])
vrl = importlib.util.module_from_spec(spec)
sys.modules["vrl"] = vrl
spec.loader.exec_module(vrl)
N = vrl.nodes


class Video:
    def __init__(s, w, h): s.w, s.h = w, h
    def get_frame_rate(s): return Fraction(24)
    def get_frame_count(s): return 124
    def get_dimensions(s): return (s.w, s.h)


class Dyn:
    def __init__(s, g): s.g = g
    def get_node(s, i): return s.g[i]


def expand(w, h, **kw):
    g = {"vid": {"inputs": {}}, "char0": {"inputs": {}}, "kf1": {"inputs": {}},
         "swap": {"inputs": {"video": ["vid", 0], "keyframe_1": ["kf1", 0]}}}
    chars = N.ViggleCharacter().run("Anna", "a woman in a red coat", "the woman", 0, -1, picture=None, more=None,
                                    dynprompt=Dyn(g), unique_id="char0")[0]
    out = N.ViggleLongSwap().run(Video(w, h), chars, 1, "m", "t", "v", "a", keyframe_1=object(), keyframe_1_frame=60,
                                 dynprompt=Dyn(g), unique_id="swap", **kw)
    nodes = out["expand"]
    cond = [n["inputs"] for n in nodes.values() if n["class_type"] == "RemakeConditioning"]
    scale = [n["inputs"] for n in nodes.values() if n["class_type"] == "ImageScale"]
    return cond[0]["short_edge"], (scale[0]["width"], scale[0]["height"])


checks = {
    "736 landscape": (expand(1664, 928, resolution="736 (1280x736)"), (736, (1280, 736))),
    "480 landscape": (expand(1664, 928, resolution="480 (832x480)"), (480, (832, 480))),
    "480 portrait": (expand(928, 1664, resolution="480 (832x480)"), (480, (480, 832))),
    "old workflow (no field)": (expand(1664, 928), (736, (1280, 736))),
}
failed = [name for name, (got, want) in checks.items() if got != want]
for name, (got, want) in checks.items():
    print(f"{'ok ' if got == want else 'BAD'} {name}: {got}")
for node in (N.ViggleLongSwap, N.ViggleLongEdit):
    optional = list(node.INPUT_TYPES()["optional"])
    # resolution comes right after the older fields; Long Edit's newer edit_what field comes after it (also last-added)
    tail = optional[-2:] if node is N.ViggleLongEdit else optional[-1:]
    last = (tail[0] if node is N.ViggleLongEdit else tail[-1]) == "resolution" and node.INPUT_TYPES()["optional"]["resolution"][1]["default"] == "736 (1280x736)"
    print(f"{'ok ' if last else 'BAD'} {node.__name__}: resolution is the last field before newer ones, default 736")
    failed += [] if last else [node.__name__]
sys.exit(1 if failed else 0)
