"""Build and verify underground state-variant vector art (CAR-ART-011).

Covers all 7 environmental state objects across 12 rooms (13 variant scenes)
using Direction C (Linea solar) via underground_vector_common.py:
  - FISSURE: LOC_EASTBANK_BRIDGED, LOC_WESTBANK_BRIDGED
  - DOOR: LOC_IMMENSE_OPEN
  - PLANT: LOC_WESTPIT_BELLOWING, LOC_WESTPIT_GROWN, LOC_WESTEND_GROWN, LOC_EASTEND_GROWN
  - RESER: LOC_RESERVOIR_PARTED
  - MIRROR: LOC_MIRRORCANYON_BROKEN, LOC_NE_BROKEN
  - CHASM: LOC_SWCHASM_BRIDGED, LOC_NECHASM_BRIDGED
  - VEND: LOC_DEADEND13_UNBLOCKED

Usage:
    python 07_godot_open_adventure/tools/build_art_variants.py
    python 07_godot_open_adventure/tools/build_art_variants.py --check
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import underground_vector_common as uvc

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "godot" / "data" / "vector_variants"

PROVENANCE = (
    "CAR-ART-011 Direction C (Linea solar) State Variants — "
    "FISSURE, DOOR, PLANT, RESER, MIRROR, CHASM, VEND"
)

NUDGES: dict[str, list[int]] = {}


def _cave_frame(
    d: uvc.UndergroundDrawing,
    ceiling_y: int = 86,
    floor_y: int = 324,
    wall_color: str = "rock_mid",
    floor_color: str = "rock_light",
    ceil_color: str = "rock_dark",
) -> None:
    d.poly(
        [
            (0, 0),
            (736, 0),
            (736, ceiling_y + 18),
            (560, ceiling_y),
            (370, ceiling_y - 12),
            (180, ceiling_y + 6),
            (0, ceiling_y + 22),
        ],
        ceil_color,
        seed=(180, 36),
    )
    d.poly(
        [
            (0, ceiling_y + 20),
            (116, ceiling_y + 34),
            (126, floor_y - 10),
            (0, floor_y + 10),
        ],
        wall_color,
        seed=(54, 190),
    )
    d.poly(
        [
            (736, ceiling_y + 16),
            (620, ceiling_y + 32),
            (610, floor_y - 12),
            (736, floor_y + 8),
        ],
        wall_color,
        seed=(680, 190),
    )
    d.poly(
        [
            (0, floor_y + 8),
            (180, floor_y - 8),
            (380, floor_y + 4),
            (570, floor_y - 10),
            (736, floor_y + 6),
            (736, 400),
            (0, 400),
        ],
        floor_color,
        seed=(360, 368),
    )


# ---------------------------------------------------------------------------
# FISSURE (BRIDGED)
# ---------------------------------------------------------------------------


def draw_loc_eastbank_bridged() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="void_deep")
    d.poly([(0, 0), (736, 0), (736, 92), (368, 70), (0, 92)], "rock_dark", seed=(368, 42))
    # Far west bank + foreground east bank
    d.poly([(0, 224), (218, 224), (192, 326), (0, 326)], "rock_mid", seed=(102, 275))
    d.poly([(468, 276), (736, 266), (736, 400), (434, 400)], "rock_light", seed=(596, 336))
    uvc.mist_band(d, 356, amp=12, color="mist_light")
    # Shimmering crystal bridge arching across the fissure
    d.poly(
        [(182, 232), (344, 212), (504, 278), (476, 304), (338, 240), (176, 258)],
        "crystal_mid",
        seed=(340, 252),
    )
    d.poly(
        [(196, 236), (344, 218), (488, 280), (478, 290), (342, 230), (190, 246)],
        "crystal_light",
        seed=(340, 244),
    )
    return d


def draw_loc_westbank_bridged() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="void_deep")
    d.poly([(0, 0), (736, 0), (736, 92), (368, 70), (0, 92)], "rock_dark", seed=(368, 42))
    # Far east bank + foreground west bank
    d.poly([(518, 224), (736, 224), (736, 326), (544, 326)], "rock_mid", seed=(634, 275))
    d.poly([(0, 266), (268, 276), (302, 400), (0, 400)], "rock_light", seed=(140, 336))
    uvc.mist_band(d, 356, amp=12, color="mist_light")
    # Shimmering crystal bridge arching across the fissure
    d.poly(
        [(232, 278), (392, 212), (554, 232), (560, 258), (398, 240), (260, 304)],
        "crystal_mid",
        seed=(396, 252),
    )
    d.poly(
        [(248, 280), (392, 218), (540, 236), (546, 246), (394, 230), (258, 290)],
        "crystal_light",
        seed=(396, 244),
    )
    return d


# ---------------------------------------------------------------------------
# DOOR (DOOR_UNRUSTED)
# ---------------------------------------------------------------------------


def draw_loc_immense_open() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=76, floor_y=326)
    # Stone portal frame + dark open passage beyond
    d.poly([(246, 126), (490, 126), (490, 324), (246, 324)], "rock_deep", seed=(368, 225))
    d.poly([(276, 148), (460, 148), (460, 324), (276, 324)], "void_deep", seed=(368, 236))
    # Oiled iron door swung wide open on left hinge
    d.poly([(276, 148), (334, 174), (334, 344), (276, 324)], "iron", seed=(305, 246))
    d.poly([(288, 168), (324, 184), (324, 324), (288, 308)], "steel", seed=(306, 246))
    return d


# ---------------------------------------------------------------------------
# PLANT (BELLOWING / GROWN)
# ---------------------------------------------------------------------------


def draw_loc_westpit_bellowing() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_deep")
    _cave_frame(d, ceiling_y=58, floor_y=328, wall_color="rock_dark", floor_color="rock_mid")
    # Overhead shaft opening
    d.poly([(274, 0), (462, 0), (448, 66), (288, 66)], "void_deep", seed=(368, 33))
    # 12-foot vigorous beanstalk rising halfway up the shaft
    d.poly([(344, 178), (392, 178), (402, 332), (334, 332)], "plover_dark", seed=(368, 255))
    d.poly([(276, 224), (346, 206), (346, 244), (276, 252)], "leaf", seed=(311, 231))
    d.poly([(390, 192), (462, 174), (462, 212), (390, 224)], "leaf", seed=(426, 200))
    d.poly([(292, 162), (368, 140), (444, 162), (392, 186), (344, 186)], "plover_light", seed=(368, 164))
    return d


def draw_loc_westpit_grown() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_deep")
    _cave_frame(d, ceiling_y=58, floor_y=328, wall_color="rock_dark", floor_color="rock_mid")
    # Overhead shaft opening with gigantic beanstalk surging all the way up and out
    d.poly([(274, 0), (462, 0), (448, 66), (288, 66)], "void_deep", seed=(368, 33))
    d.poly([(334, 0), (402, 0), (412, 332), (324, 332)], "plover_dark", seed=(368, 166))
    d.poly([(248, 236), (330, 214), (330, 254), (248, 266)], "leaf", seed=(289, 242))
    d.poly([(406, 178), (492, 154), (492, 196), (406, 212)], "leaf", seed=(449, 185))
    d.poly([(256, 108), (336, 86), (336, 126), (256, 138)], "plover_light", seed=(296, 114))
    return d


def draw_loc_westend_grown() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=74, floor_y=318)
    # Ceiling hole above west pit
    d.poly([(264, 0), (472, 0), (458, 82), (278, 82)], "void_deep", seed=(368, 41))
    # West pit brink + gigantic beanstalk emerging cleanly up through ceiling hole
    d.poly([(254, 316), (482, 316), (504, 400), (232, 400)], "void_deep", seed=(368, 358))
    d.poly([(332, 0), (404, 0), (414, 344), (322, 344)], "plover_dark", seed=(368, 172))
    d.poly([(256, 198), (326, 178), (326, 216), (256, 228)], "leaf", seed=(291, 205))
    d.poly([(410, 138), (484, 118), (484, 156), (410, 170)], "plover_light", seed=(447, 145))
    return d


def draw_loc_eastend_grown() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=76, floor_y=318)
    # Distant west pit across chasm with gigantic beanstalk towering up
    d.poly([(148, 0), (294, 0), (284, 84), (158, 84)], "void_deep", seed=(221, 42))
    d.poly([(188, 0), (254, 0), (262, 316), (180, 316)], "plover_dark", seed=(221, 158))
    d.poly([(124, 154), (184, 138), (184, 172), (124, 182)], "leaf", seed=(154, 161))
    d.poly([(258, 196), (318, 178), (318, 212), (258, 222)], "plover_light", seed=(288, 202))
    # Foreground east pit brink
    d.poly([(448, 316), (620, 316), (636, 400), (432, 400)], "void_deep", seed=(534, 358))
    return d


# ---------------------------------------------------------------------------
# RESER (WATERS_PARTED)
# ---------------------------------------------------------------------------


def draw_loc_reservoir_parted() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    d.poly([(0, 0), (736, 0), (736, 94), (0, 94)], "rock_deep", seed=(368, 47))
    # Parted walls of water held back on left and right sides
    d.poly([(0, 94), (236, 108), (208, 344), (0, 354)], "water_dark", seed=(114, 224))
    d.poly([(188, 110), (244, 114), (218, 340), (168, 342)], "water_mid", seed=(206, 226))
    d.poly([(736, 94), (500, 108), (528, 344), (736, 354)], "water_dark", seed=(622, 224))
    d.poly([(492, 114), (548, 110), (568, 342), (518, 340)], "water_mid", seed=(530, 226))
    # Dry walkable stone path heading north through the middle
    d.poly([(218, 336), (518, 336), (558, 400), (178, 400)], "rock_light", seed=(368, 368))
    uvc.arch_opening(d, 368, 336, 138, 178, color="void_deep")
    return d


# ---------------------------------------------------------------------------
# MIRROR (MIRROR_BROKEN)
# ---------------------------------------------------------------------------


def draw_loc_mirrorcanyon_broken() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    d.poly([(0, 0), (736, 0), (736, 76), (0, 76)], "rock_deep", seed=(368, 38))
    d.poly([(0, 76), (168, 96), (168, 320), (0, 320)], "rock_mid", seed=(84, 198))
    d.poly([(736, 76), (568, 96), (568, 320), (736, 320)], "rock_mid", seed=(652, 198))
    # Shattered suspended mirror frame: dark void interior + jagged glass shards
    d.poly([(244, 92), (492, 92), (492, 276), (244, 276)], "steel", seed=(368, 184))
    d.poly([(260, 108), (476, 108), (476, 260), (260, 260)], "void_deep", seed=(368, 184))
    d.poly([(260, 108), (336, 108), (288, 184), (260, 206)], "crystal_light", seed=(284, 146))
    d.poly([(414, 108), (476, 108), (476, 212), (434, 166)], "crystal_light", seed=(456, 152))
    d.poly([(260, 224), (318, 260), (260, 260)], "crystal_mid", seed=(278, 248))
    d.poly([(418, 260), (476, 222), (476, 260)], "crystal_mid", seed=(456, 248))
    # Mist on floor
    d.poly([(0, 300), (736, 300), (736, 400), (0, 400)], "mist_mid", seed=(368, 350))
    uvc.mist_band(d, 318, amp=12, color="mist_light")
    return d


def draw_loc_ne_broken() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_deep")
    d.poly([(0, 0), (736, 0), (736, 76), (368, 48), (0, 76)], "rock_dark", seed=(368, 34))
    d.poly([(0, 76), (132, 92), (132, 324), (0, 336)], "orange_dark", seed=(66, 204))
    d.poly([(736, 76), (604, 92), (604, 324), (736, 336)], "orange_mid", seed=(670, 204))
    d.poly([(0, 324), (736, 324), (736, 400), (0, 400)], "orange_light", seed=(368, 362))
    # Overhead torches
    d.poly([(224, 62), (258, 62), (252, 114), (230, 114)], "wood", seed=(241, 88))
    d.poly([(218, 36), (264, 36), (258, 66), (224, 66)], "sulfur", seed=(241, 51))
    d.poly([(478, 62), (512, 62), (506, 114), (484, 114)], "wood", seed=(495, 88))
    d.poly([(472, 36), (518, 36), (512, 66), (478, 66)], "sulfur", seed=(495, 51))
    # Shattered immense wall mirror
    d.poly([(164, 128), (572, 114), (572, 276), (164, 266)], "steel", seed=(368, 196))
    d.poly([(178, 140), (558, 128), (558, 264), (178, 254)], "void_deep", seed=(368, 196))
    d.poly([(178, 140), (268, 138), (222, 208), (178, 214)], "crystal_light", seed=(208, 174))
    d.poly([(468, 130), (558, 128), (558, 224), (502, 186)], "crystal_light", seed=(526, 166))
    return d


# ---------------------------------------------------------------------------
# CHASM (TROLL_BRIDGE)
# ---------------------------------------------------------------------------


def draw_loc_swchasm_bridged() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="void_deep")
    d.poly([(0, 0), (736, 0), (736, 86), (0, 86)], "rock_dark", seed=(368, 42))
    d.poly([(0, 86), (176, 108), (156, 304), (0, 316)], "rock_mid", seed=(84, 196))
    d.poly([(176, 198), (736, 178), (736, 400), (176, 400)], "mist_light", seed=(460, 290))
    uvc.mist_band(d, 256, amp=14, color="mist_mid")
    # Rickety wooden plank bridge spanning across the mist
    d.poly([(226, 310), (546, 216), (602, 226), (294, 336)], "wood", seed=(414, 272))
    d.poly([(246, 274), (262, 274), (262, 318), (246, 318)], "orange_dark", seed=(254, 296))
    d.poly([(414, 224), (430, 224), (430, 268), (414, 268)], "orange_dark", seed=(422, 246))
    d.line("M 254 274 L 422 224", detail=True)
    # Foreground southwest rim
    d.poly([(0, 296), (288, 296), (320, 400), (0, 400)], "rock_light", seed=(150, 348))
    uvc.arch_opening(d, 96, 296, 82, 134, color="void_deep")
    return d


def draw_loc_nechasm_bridged() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="void_deep")
    d.poly([(0, 0), (736, 0), (736, 86), (0, 86)], "rock_dark", seed=(368, 42))
    d.poly([(560, 108), (736, 86), (736, 316), (580, 304)], "rock_mid", seed=(652, 196))
    d.poly([(0, 178), (560, 198), (560, 400), (0, 400)], "mist_light", seed=(276, 290))
    uvc.mist_band(d, 256, amp=14, color="mist_mid")
    # Rickety wooden plank bridge stretching back across the mist
    d.poly([(134, 226), (190, 216), (510, 310), (442, 336)], "wood", seed=(322, 272))
    d.poly([(306, 224), (322, 224), (322, 268), (306, 268)], "orange_dark", seed=(314, 246))
    d.poly([(474, 274), (490, 274), (490, 318), (474, 318)], "orange_dark", seed=(482, 296))
    d.line("M 314 224 L 482 274", detail=True)
    # Foreground northeast rim
    d.poly([(448, 296), (736, 296), (736, 400), (416, 400)], "rock_light", seed=(584, 348))
    uvc.arch_opening(d, 640, 296, 82, 134, color="void_deep")
    return d


# ---------------------------------------------------------------------------
# VEND (VEND_UNBLOCKS)
# ---------------------------------------------------------------------------


def draw_loc_deadend13_unblocked() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=92, floor_y=320)
    # Opened passage behind the unblocked niche
    d.poly([(154, 112), (582, 112), (574, 316), (162, 316)], "rock_deep", seed=(368, 214))
    uvc.arch_opening(d, 368, 314, 134, 174, color="void_deep")
    uvc.cracks(d, ["M 208 156 L 246 218", "M 528 156 L 490 218"])
    return d


SCENES: dict[str, callable] = {
    "LOC_EASTBANK_BRIDGED": draw_loc_eastbank_bridged,
    "LOC_WESTBANK_BRIDGED": draw_loc_westbank_bridged,
    "LOC_IMMENSE_OPEN": draw_loc_immense_open,
    "LOC_WESTPIT_BELLOWING": draw_loc_westpit_bellowing,
    "LOC_WESTPIT_GROWN": draw_loc_westpit_grown,
    "LOC_WESTEND_GROWN": draw_loc_westend_grown,
    "LOC_EASTEND_GROWN": draw_loc_eastend_grown,
    "LOC_RESERVOIR_PARTED": draw_loc_reservoir_parted,
    "LOC_MIRRORCANYON_BROKEN": draw_loc_mirrorcanyon_broken,
    "LOC_NE_BROKEN": draw_loc_ne_broken,
    "LOC_SWCHASM_BRIDGED": draw_loc_swchasm_bridged,
    "LOC_NECHASM_BRIDGED": draw_loc_nechasm_bridged,
    "LOC_DEADEND13_UNBLOCKED": draw_loc_deadend13_unblocked,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Verify existing JSONs match compiler output")
    args = parser.parse_args()

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    mismatches: list[str] = []

    for scene_id, builder in SCENES.items():
        drawing = builder()
        payload = uvc.compile_scene(
            scene_id,
            drawing,
            PROVENANCE,
            nudges=NUDGES.get(scene_id),
        )
        encoded = json.dumps(payload, indent=2, ensure_ascii=False) + "\n"
        out_path = OUT_DIR / f"{scene_id.lower()}.json"
        if args.check:
            if not out_path.exists():
                mismatches.append(f"{out_path.name}: missing")
            elif out_path.read_text(encoding="utf-8") != encoded:
                mismatches.append(f"{out_path.name}: differs from compiler output")
        else:
            out_path.write_text(encoded, encoding="utf-8")

    if mismatches:
        for item in mismatches:
            print(f"FAIL {item}", file=sys.stderr)
        return 1

    action = "verified" if args.check else "built"
    print(f"CAR-ART-011: {action} {len(SCENES)} state-variant vector scenes in {OUT_DIR}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
