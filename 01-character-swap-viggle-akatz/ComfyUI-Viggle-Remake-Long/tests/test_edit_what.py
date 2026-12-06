"""Offline check of Viggle Long Edit's `edit_what` option (2026-12-06): "background" keeps the people and changes the place
(the original prompt), "person, clothes or objects" replaces the person in the source by the one in the keyframe, and a
workflow saved before the option existed behaves as "background". The option is the LAST field, so the values of old
saved UI workflows (stored by position) do not shift.

    <ComfyUI python> tests/test_edit_what.py <ComfyUI dir>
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
    def get_frame_rate(s): return Fraction(24)
    def get_frame_count(s): return 124
    def get_dimensions(s): return (1664, 928)


class Dyn:
    def __init__(s, g): s.g = g
    def get_node(s, i): return s.g[i]


def prompt(**kw):
    g = {"vid": {"inputs": {}}, "kf1": {"inputs": {}}, "edit": {"inputs": {"video": ["vid", 0], "keyframe_1": ["kf1", 0]}}}
    out = N.ViggleLongEdit().run(Video(), 1, "m", "t", "v", "a", keep="his walking and the sunlight",
                                 setting_from="a man with grey hair on a seaside promenade",
                                 setting_to="a bald man in a grey t-shirt on a cobblestone street", camera="",
                                 pin_keyframe=True, keyframe_1=object(), keyframe_1_frame=60,
                                 dynprompt=Dyn(g), unique_id="edit", **kw)
    cond = [n["inputs"] for n in out["expand"].values() if n["class_type"] == "RemakeConditioning"]
    return cond[0]["prompt"]


bg, old, person = prompt(edit_what="background"), prompt(), prompt(edit_what="person, clothes or objects")
checks = {
    "no field = background": old == bg,
    "background keeps the people": "everything around <Subject 1> is <Subject 3>" in bg,
    "person mode differs": person != bg,
    "person mode replaces the person": "is replaced by <Subject 3> (the new person in the new place)" in person,
    "person mode names the new look": "a bald man in a grey t-shirt on a cobblestone street" in person,
    "person mode keeps the source motion": "exactly as <Subject 2> does in <Video 1>" in person,
    "edit_what is the last field": list(N.ViggleLongEdit.INPUT_TYPES()["optional"])[-1] == "edit_what",
    "edit_what is not on Long Swap": "edit_what" not in N.ViggleLongSwap.INPUT_TYPES()["optional"],
}
for name, ok in checks.items():
    print(f"{'ok ' if ok else 'BAD'} {name}")
sys.exit(0 if all(checks.values()) else 1)
