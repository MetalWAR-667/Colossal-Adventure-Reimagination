"""Batch 2 underground vector art (CAR-ART-008): 22 unique scenes for CH_MAZE_ALIKE & CH_BEDQUILT.

Deterministic Python builder using Direction C (Línea solar) and underground subpalettes.
"""
from pathlib import Path
import argparse
import json
import sys

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import underground_vector_common as uvc  # noqa: E402

ROOT = HERE.parents[1]
OUT = ROOT / "07_godot_open_adventure/godot/data/vector_batch2"
PROVENANCE = "Original CAR-ART-008 / C — Línea solar (subsuelo Lote 2); environmental background, human review pending."

NUDGES = {
    "LOC_MISTWEST": [4],
    "LOC_BEDQUILT": [5, 6, 7],
    "LOC_SECRET2": [4],
    "LOC_THREEJUNCTION": [3, 5],
}


def _cave(backdrop="rock_dark", floor="rock_mid", ceiling="rock_deep", floor_y=282, ceil_y=82):
    d = uvc.UndergroundDrawing(backdrop)
    d.region(
        f"M0,0 H736 V{ceil_y} Q550,{ceil_y+26} 368,{ceil_y-8} Q180,{ceil_y+24} 0,{ceil_y+4} Z",
        ceiling,
        (368, 30),
    )
    d.region(
        f"M0,{floor_y} Q190,{floor_y-16} 380,{floor_y+10} Q560,{floor_y-12} 736,{floor_y+4} V400 H0 Z",
        floor,
        (368, 355),
    )
    return d


# --- CH_MAZE_ALIKE (7 unique scenes) ---


def loc_mistwest():
    d = _cave("mist_dark", "rock_mid", "rock_deep", floor_y=286, ceil_y=76)
    uvc.arch_opening(d, 130, 286, 125, 110, "void_deep")
    uvc.arch_opening(d, 368, 286, 115, 115, "mist_mid")
    # Small passage 6 ft off the floor on the right
    d.region("M545,148 Q605,120 660,152 L655,220 H550 Z", "void_deep", (605, 178))
    uvc.mist_band(d, 238, 12, "mist_light")
    return d


def loc_alike1():
    # Twisty little passages, all alike
    d = _cave("rock_dark", "rock_mid", "rock_deep", floor_y=282, ceil_y=86)
    uvc.arch_opening(d, 145, 282, 105, 120, "void_deep")
    uvc.arch_opening(d, 368, 282, 115, 130, "rock_deep")
    uvc.arch_opening(d, 590, 282, 105, 120, "void_deep")
    uvc.stalactite(d, 255, 84, 30, 52, "rock_light")
    uvc.stalactite(d, 480, 84, 28, 48, "rock_light")
    return d


def loc_mazeend1():
    # Dead end: solid curved rock wall closing the crawl
    d = _cave("rock_deep", "rock_dark", "rock_deep", floor_y=288, ceil_y=92)
    d.region("M165,92 Q368,68 575,92 L605,288 H135 Z", "rock_light", (368, 195))
    uvc.cracks(d, ["M230,145 L320,185 L285,235", "M455,135 L495,195 L440,248"])
    uvc.boulder(d, 240, 322, 95, 42, "rock_mid")
    return d


def loc_pitbrink():
    # Brink of 30-ft pit with massive orange column down one wall
    d = _cave("orange_dark", "rock_mid", "rock_deep", floor_y=278, ceil_y=72)
    d.region("M245,296 Q368,268 495,296 L465,400 H275 Z", "void_deep", (368, 345))
    d.region("M515,72 Q565,175 545,285 H645 Q665,175 615,72 Z", "orange_mid", (585, 180))
    uvc.cracks(d, ["M560,115 Q585,180 572,255", "M125,180 L215,195"])
    return d


def loc_longeast():
    d = _cave("rock_dark", "rock_mid", "rock_deep", floor_y=282, ceil_y=84)
    # Very long hall stretching left; round 2-ft hole slanting down on right
    d.poly([(0, 84), (310, 148), (310, 232), (0, 282)], "void_deep", (140, 185))
    d.region("M485,295 Q555,275 620,298 Q610,348 545,355 Q475,345 485,295 Z", "void_deep", (550, 318))
    uvc.cracks(d, ["M350,150 H485", "M380,225 H520"])
    return d


def loc_longwest():
    d = _cave("rock_dark", "rock_mid", "rock_deep", floor_y=282, ceil_y=84)
    # Mirror featureless long hall linking to narrow n/s passage
    d.poly([(736, 84), (425, 148), (425, 232), (736, 282)], "void_deep", (595, 185))
    uvc.arch_opening(d, 165, 282, 88, 135, "void_deep")
    uvc.cracks(d, ["M250,165 H380", "M265,240 H395"])
    return d


def loc_topstalactite():
    d = _cave("rock_dark", "rock_mid", "rock_deep", floor_y=325, ceil_y=56)
    # Giant hanging stalactite reaching almost to the floor below
    uvc.stalactite(d, 368, 56, 128, 255, "rock_light")
    d.region("M165,332 Q368,308 575,332 L550,400 H190 Z", "void_deep", (368, 368))
    uvc.stalactite(d, 135, 56, 38, 72, "rock_mid")
    uvc.stalactite(d, 605, 56, 38, 72, "rock_mid")
    return d


# --- CH_BEDQUILT (15 unique scenes) ---


def loc_complex():
    d = _cave("mist_dark", "rock_mid", "rock_deep", floor_y=286, ceil_y=76)
    # Complex junction: low crawl left, higher crawl right, walking passage & upper room
    uvc.arch_opening(d, 135, 286, 95, 85, "void_deep")
    uvc.arch_opening(d, 368, 286, 135, 155, "rock_deep")
    uvc.arch_opening(d, 605, 286, 110, 120, "void_deep")
    d.region("M310,55 Q368,32 426,55 L415,108 H321 Z", "void_deep", (368, 78))
    return d


def loc_bedquilt():
    d = _cave("rock_dark", "rock_mid", "rock_deep", floor_y=282, ceil_y=84)
    # Long e/w passage with holes everywhere
    for cx, cy, r in [(145, 165, 36), (275, 210, 32), (415, 145, 38), (565, 195, 34), (330, 328, 38)]:
        d.region(
            f"M{cx-r},{cy} Q{cx},{cy-r} {cx+r},{cy} Q{cx},{cy+r} {cx-r},{cy} Z",
            "void_deep",
            (cx, cy),
        )
    return d


def loc_swisscheese():
    d = _cave("rock_dark", "rock_mid", "rock_deep", floor_y=285, ceil_y=78)
    # Swiss cheese holes + large bedrock block occupying part of room
    for cx, cy, w, h in [(115, 285, 88, 125), (275, 285, 92, 135), (615, 285, 92, 125)]:
        uvc.arch_opening(d, cx, cy, w, h, "void_deep")
    d.poly([(395, 185), (535, 175), (545, 295), (385, 298)], "rock_light", (465, 238))
    uvc.cracks(d, ["M415,210 L495,225", "M425,255 H510"])
    return d


def loc_slab():
    # Large circular chamber whose floor is an immense slab fallen from ceiling
    d = _cave("rock_dark", "rock_deep", "rock_deep", floor_y=290, ceil_y=72)
    d.poly([(115, 282), (620, 272), (655, 345), (85, 355)], "rock_light", (368, 315))
    uvc.boulder(d, 105, 282, 120, 95, "rock_mid")
    uvc.boulder(d, 635, 280, 125, 98, "rock_mid")
    uvc.arch_opening(d, 368, 278, 95, 78, "void_deep")
    return d


def loc_secret1():
    d = _cave("rock_dark", "rock_mid", "rock_deep", floor_y=265, ceil_y=78)
    # Secret n/s canyon above a large room
    d.region("M185,292 Q368,262 550,292 L525,400 H210 Z", "void_deep", (368, 345))
    uvc.arch_opening(d, 368, 272, 115, 145, "rock_deep")
    return d


def loc_secret2():
    d = _cave("rock_dark", "rock_mid", "rock_deep", floor_y=268, ceil_y=76)
    # Secret n/s canyon above a sizable passage
    d.region("M240,295 Q368,268 496,295 L480,400 H256 Z", "void_deep", (368, 345))
    uvc.stalactite(d, 210, 76, 36, 68, "rock_light")
    uvc.stalactite(d, 525, 76, 36, 68, "rock_light")
    return d


def loc_threejunction():
    d = _cave("rock_dark", "rock_mid", "rock_deep", floor_y=288, ceil_y=52)
    # Three secret canyons: tall north (center) + two smaller (left & right)
    uvc.arch_opening(d, 145, 288, 105, 105, "void_deep")
    uvc.arch_opening(d, 368, 288, 145, 215, "void_deep")
    uvc.arch_opening(d, 595, 288, 105, 105, "void_deep")
    return d


def loc_lowroom():
    d = _cave("rock_dark", "rock_mid", "rock_deep", floor_y=278, ceil_y=128)
    # Large low room with crawls
    for cx in (145, 368, 595):
        uvc.arch_opening(d, cx, 278, 105, 72, "void_deep")
    uvc.boulder(d, 255, 320, 75, 32, "rock_light")
    return d


def loc_deadcrawl():
    d = _cave("rock_deep", "rock_dark", "rock_deep", floor_y=272, ceil_y=125)
    # Tight dead-end crawl
    d.region("M190,125 Q368,108 545,125 L565,272 H170 Z", "rock_light", (368, 198))
    uvc.cracks(d, ["M245,168 L355,205", "M465,162 L395,220"])
    return d


def loc_secret3():
    d = _cave("rock_dark", "rock_mid", "rock_deep", floor_y=270, ceil_y=76)
    # Secret e/w canyon crossing over a very tight canyon 15 ft below
    d.poly([(295, 270), (441, 270), (425, 400), (311, 400)], "void_deep", (368, 335))
    uvc.arch_opening(d, 125, 270, 115, 120, "rock_deep")
    uvc.arch_opening(d, 610, 270, 115, 120, "rock_deep")
    return d


def loc_wideplace():
    d = _cave("rock_dark", "rock_mid", "rock_deep", floor_y=282, ceil_y=76)
    # Wide place in a very tight n/s canyon
    d.poly([(0, 76), (175, 115), (165, 282), (0, 315)], "rock_light", (80, 195))
    d.poly([(736, 76), (560, 115), (570, 282), (736, 315)], "rock_light", (655, 195))
    uvc.arch_opening(d, 368, 282, 78, 165, "void_deep")
    return d


def loc_tightplace():
    d = _cave("rock_deep", "rock_dark", "rock_deep", floor_y=284, ceil_y=76)
    # Canyon narrowing too tight to go further
    d.poly([(0, 76), (315, 105), (328, 284), (0, 330)], "rock_light", (155, 200))
    d.poly([(736, 76), (421, 105), (408, 284), (736, 330)], "rock_light", (580, 200))
    d.poly([(325, 105), (411, 105), (404, 284), (332, 284)], "void_deep", (368, 195))
    return d


def loc_tall():
    d = _cave("rock_dark", "rock_mid", "void_deep", floor_y=295, ceil_y=42)
    # Tall e/w canyon with low tight crawl north
    d.poly([(0, 42), (165, 95), (155, 295), (0, 335)], "rock_light", (75, 195))
    d.poly([(736, 42), (570, 95), (580, 295), (736, 335)], "rock_light", (660, 195))
    uvc.arch_opening(d, 368, 295, 72, 68, "void_deep")
    return d


def loc_boulders1():
    d = _cave("rock_dark", "rock_mid", "rock_deep", floor_y=288, ceil_y=80)
    # Mass of boulders blocking dead end
    for x, y, w, h, c in [
        (215, 296, 155, 130, "rock_light"),
        (368, 300, 175, 155, "rock_mid"),
        (525, 296, 155, 128, "rock_light"),
        (295, 195, 130, 88, "rock_dark"),
        (445, 198, 125, 86, "rock_dark"),
    ]:
        uvc.boulder(d, x, y, w, h, c)
    return d


def loc_secret4():
    # Secret canyon exiting north & east (base scene without dragon/rug)
    d = _cave("rock_dark", "rock_mid", "rock_deep", floor_y=286, ceil_y=72)
    uvc.arch_opening(d, 265, 286, 135, 165, "void_deep")
    uvc.arch_opening(d, 565, 286, 130, 145, "void_deep")
    uvc.stalactite(d, 415, 72, 42, 78, "rock_light")
    return d


SCENES = {
    "LOC_MISTWEST": loc_mistwest,
    "LOC_ALIKE1": loc_alike1,
    "LOC_MAZEEND1": loc_mazeend1,
    "LOC_PITBRINK": loc_pitbrink,
    "LOC_LONGEAST": loc_longeast,
    "LOC_LONGWEST": loc_longwest,
    "LOC_TOPSTALACTITE": loc_topstalactite,
    "LOC_COMPLEX": loc_complex,
    "LOC_BEDQUILT": loc_bedquilt,
    "LOC_SWISSCHEESE": loc_swisscheese,
    "LOC_SLAB": loc_slab,
    "LOC_SECRET1": loc_secret1,
    "LOC_SECRET2": loc_secret2,
    "LOC_THREEJUNCTION": loc_threejunction,
    "LOC_LOWROOM": loc_lowroom,
    "LOC_DEADCRAWL": loc_deadcrawl,
    "LOC_SECRET3": loc_secret3,
    "LOC_WIDEPLACE": loc_wideplace,
    "LOC_TIGHTPLACE": loc_tightplace,
    "LOC_TALL": loc_tall,
    "LOC_BOULDERS1": loc_boulders1,
    "LOC_SECRET4": loc_secret4,
}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    if not args.check:
        OUT.mkdir(parents=True, exist_ok=True)
    for room, author in SCENES.items():
        data = uvc.compile_scene(room, author(), PROVENANCE, NUDGES.get(room))
        text = json.dumps(data, ensure_ascii=False, indent=2) + "\n"
        path = OUT / (room.lower() + ".json")
        if args.check:
            assert path.read_text(encoding="utf-8") == text, f"Generated art drift: {path}"
        else:
            path.write_text(text, encoding="utf-8")
        print(f"{room}: {len(data['lines'])} paths / {len(data['regions'])} regions")
    print(
        f"PASS: {len(SCENES)} Batch 2 drawings"
        + (" deterministic" if args.check else " compiled")
    )


if __name__ == "__main__":
    main()
