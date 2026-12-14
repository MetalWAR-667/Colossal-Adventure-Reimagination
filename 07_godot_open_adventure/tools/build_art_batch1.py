"""Batch 1 underground vector art (CAR-ART-007): 24 CH_ENTRY/CH_CENTRAL rooms + PITCH_DARK.

Deterministic Python builder using Direction C (Línea solar) and underground subpalettes.
Never modifies LOC_START, vector_ch01, or legacy art_ch01.json.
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
OUT = ROOT / "07_godot_open_adventure/godot/data/vector_batch1"
PROVENANCE = "Original CAR-ART-007 / C — Línea solar (subsuelo Lote 1); environmental background, human review pending."

# Nudges for exact half-pixel tie avoidance between Python and Godot rasterizers.
NUDGES = {"LOC_IMMENSE": [7]}


def _cave_shell(backdrop="rock_dark", floor="rock_mid", ceiling="rock_deep", floor_y=285, ceil_y=85):
    d = uvc.UndergroundDrawing(backdrop)
    d.region(
        f"M0,0 H736 V{ceil_y} Q550,{ceil_y+28} 368,{ceil_y-8} Q180,{ceil_y+26} 0,{ceil_y+5} Z",
        ceiling,
        (368, 30),
    )
    d.region(
        f"M0,{floor_y} Q190,{floor_y-18} 380,{floor_y+10} Q560,{floor_y-14} 736,{floor_y+4} V400 H0 Z",
        floor,
        (368, 355),
    )
    return d


def pitch_dark():
    d = uvc.UndergroundDrawing("void_deep", background_key="void_deep", ink_key="void_edge")
    d.region("M0,0 H736 V130 Q520,165 360,120 Q180,155 0,115 Z", "void_mid", (320, 60))
    d.region("M0,295 Q210,275 390,305 Q570,278 736,300 V400 H0 Z", "void_soft", (368, 355))
    uvc.arch_opening(d, 368, 295, 190, 150, "void_deep")
    uvc.cracks(
        d,
        [
            "M56,190 Q120,175 180,210",
            "M540,185 Q615,170 680,205",
            "M140,350 Q260,342 340,356",
            "M440,348 Q540,338 640,352",
        ],
    )
    return d


def loc_belowgrate():
    d = _cave_shell("rock_dark", "rock_mid", "rock_deep", floor_y=275, ceil_y=78)
    # 3x3 steel grate opening above casting soft sky light on cobbles
    d.region("M240,0 H496 L460,82 H276 Z", "sky", (368, 40))
    for x in range(290, 455, 38):
        d.line(f"M{x},4 L{x-4},78")
    for y in (26, 52):
        d.line(f"M264,{y} H472")
    uvc.arch_opening(d, 145, 282, 140, 130, "rock_deep")
    for cx, cy, w, h in [(210, 325, 48, 22), (295, 345, 58, 25), (410, 338, 54, 24), (520, 320, 60, 26)]:
        uvc.boulder(d, cx, cy, w, h, "rock_light")
    return d


def loc_cobble():
    d = _cave_shell("rock_deep", "rock_mid", "rock_dark", floor_y=268, ceil_y=102)
    # Dim light from east end (right)
    d.region("M610,125 Q685,130 736,150 V268 H605 Q585,195 610,125 Z", "sky", (680, 200))
    for x in range(85, 620, 74):
        uvc.boulder(d, x, 315 + (x % 3) * 14, 58, 24, "rock_light")
    uvc.stalactite(d, 180, 98, 34, 48, "rock_mid")
    uvc.stalactite(d, 430, 100, 28, 42, "rock_mid")
    uvc.cracks(d, ["M52,180 L130,195 L165,220", "M320,165 Q395,180 460,170"])
    return d


def loc_debris():
    d = _cave_shell("rock_dark", "rock_mid", "rock_deep", floor_y=278, ceil_y=84)
    # Debris mounds and mud patch with XYZZY hint lines (abstracted scrawl)
    uvc.arch_opening(d, 125, 280, 130, 125, "rock_deep")
    uvc.boulder(d, 560, 286, 135, 78, "rock_light")
    uvc.boulder(d, 635, 305, 110, 62, "rock_dark")
    d.region("M245,328 Q355,302 475,326 Q495,368 365,382 Q230,374 245,328 Z", "wood", (360, 348))
    uvc.cracks(
        d,
        [
            "M290,342 L315,358 M315,342 L290,358",
            "M332,344 L344,358 M352,344 L340,364",
            "M366,344 H392 L366,360 H392",
            "M404,344 H430 L404,360 H430",
        ],
    )
    return d


def loc_awkward():
    d = uvc.UndergroundDrawing("rock_dark")
    # Diagonal sloping east/west canyon walls
    d.poly([(0, 0), (736, 0), (736, 155), (0, 65)], "rock_deep", (368, 45))
    d.poly([(0, 240), (736, 330), (736, 400), (0, 400)], "rock_mid", (300, 345))
    d.poly([(0, 65), (210, 125), (195, 265), (0, 240)], "rock_light", (95, 175))
    d.poly([(530, 125), (736, 155), (736, 330), (545, 308)], "rock_light", (640, 225))
    uvc.cracks(d, ["M250,150 L360,210 L470,245", "M280,295 L410,320"])
    return d


def loc_birdchamber():
    # Splendid 30-ft chamber with frozen rivers of orange stone
    d = _cave_shell("orange_dark", "orange_mid", "orange_dark", floor_y=295, ceil_y=72)
    d.region("M95,70 Q155,180 120,295 H215 Q245,185 190,72 Z", "orange_light", (160, 185))
    d.region("M495,75 Q540,185 510,298 H615 Q635,185 585,72 Z", "orange_light", (560, 185))
    uvc.arch_opening(d, 368, 296, 150, 145, "rock_deep")
    uvc.stalactite(d, 285, 70, 38, 65, "orange_light")
    uvc.stalactite(d, 445, 70, 34, 58, "orange_light")
    uvc.cracks(d, ["M145,120 Q175,185 160,260", "M545,115 Q575,185 560,265"])
    return d


def loc_pittop():
    d = _cave_shell("rock_dark", "rock_mid", "rock_deep", floor_y=260, ceil_y=80)
    # Small pit breathing white mist + narrow crack on the right
    d.region("M195,295 Q335,255 480,295 Q445,382 335,390 Q215,380 195,295 Z", "void_deep", (335, 332))
    uvc.mist_band(d, 275, 12, "mist_light")
    d.poly([(625, 110), (655, 110), (642, 265), (618, 265)], "void_deep", (636, 188))
    uvc.boulder(d, 105, 290, 95, 50, "rock_light")
    return d


def loc_misthall():
    d = _cave_shell("mist_dark", "rock_dark", "rock_deep", floor_y=295, ceil_y=68)
    # Vast misty hall with wide stone staircase descending on the right
    uvc.arch_opening(d, 130, 295, 135, 155, "void_deep")
    uvc.arch_opening(d, 345, 285, 165, 175, "mist_mid")
    uvc.stone_steps(d, 470, 275, 680, 385, 6, "rock_light")
    uvc.mist_band(d, 215, 18, "mist_light")
    uvc.mist_band(d, 265, 14, "mist_mid")
    return d


def loc_eastbank():
    d = _cave_shell("mist_dark", "rock_mid", "rock_deep", floor_y=275, ceil_y=75)
    # East bank on right; wide chasm/fissure slicing clear across left/center
    d.region("M0,255 L340,268 L275,400 H0 Z", "void_deep", (140, 330))
    uvc.mist_band(d, 295, 16, "mist_light")
    uvc.stalactite(d, 520, 74, 42, 70, "rock_mid")
    uvc.boulder(d, 595, 310, 115, 55, "rock_light")
    return d


def loc_westbank():
    d = _cave_shell("mist_dark", "rock_mid", "rock_deep", floor_y=275, ceil_y=75)
    # Mirror of eastbank: west bank on left, fissure on right
    d.region("M396,268 L736,255 V400 H460 Z", "void_deep", (590, 330))
    uvc.mist_band(d, 295, 16, "mist_light")
    uvc.stalactite(d, 215, 74, 42, 70, "rock_mid")
    uvc.boulder(d, 140, 310, 115, 55, "rock_light")
    return d


def loc_nugget():
    d = _cave_shell("rock_dark", "rock_mid", "rock_deep", floor_y=272, ceil_y=120)
    # Low room with crude note plaque on the wall (no gold nugget painted!)
    uvc.arch_opening(d, 130, 272, 115, 115, "rock_deep")
    d.poly([(360, 155), (560, 150), (555, 228), (365, 232)], "rock_light", (460, 190))
    uvc.cracks(d, ["M385,178 H530", "M385,198 H510", "M385,214 H480"])
    uvc.boulder(d, 635, 308, 95, 48, "rock_dark")
    return d


def loc_kinghall():
    # Grand Hall of the Mountain King with arches in all directions
    d = _cave_shell("rock_dark", "rock_mid", "rock_deep", floor_y=292, ceil_y=70)
    for cx in (110, 280, 455, 625):
        uvc.arch_opening(d, cx, 292, 110, 145, "void_deep")
    uvc.stalactite(d, 195, 70, 32, 62, "rock_light")
    uvc.stalactite(d, 368, 68, 38, 72, "rock_light")
    uvc.stalactite(d, 540, 70, 32, 62, "rock_light")
    return d


def loc_westend():
    d = _cave_shell("rock_dark", "rock_mid", "rock_deep", floor_y=278, ceil_y=76)
    # Large hole in the wall high up + pit at bottom left
    d.region("M140,105 Q225,85 250,150 Q230,210 155,195 Q110,165 140,105 Z", "void_deep", (185, 148))
    d.region("M120,300 Q260,275 390,305 L360,400 H140 Z", "void_deep", (255, 345))
    uvc.arch_opening(d, 590, 280, 130, 140, "rock_deep")
    return d


def loc_eastend():
    d = _cave_shell("rock_dark", "rock_mid", "rock_deep", floor_y=278, ceil_y=76)
    # Thin rock slabs littering floor + bypass path + two pits hinted
    d.region("M110,305 Q210,285 280,310 L260,400 H130 Z", "void_deep", (195, 345))
    d.region("M460,305 Q555,285 630,310 L610,400 H480 Z", "void_deep", (545, 345))
    for x, y, w in [(315, 320, 95), (345, 355, 105), (45, 330, 68)]:
        d.poly([(x, y), (x + w, y - 6), (x + w + 8, y + 8), (x + 6, y + 12)], "rock_light", (x + 35, y + 3))
    return d


def loc_eastpit():
    d = _cave_shell("rock_deep", "rock_dark", "rock_deep", floor_y=295, ceil_y=60)
    # Vertical pit walls + small pool of oil in one corner
    d.poly([(0, 0), (145, 0), (120, 300), (0, 320)], "rock_mid", (65, 160))
    d.poly([(595, 0), (736, 0), (736, 320), (615, 300)], "rock_mid", (670, 160))
    d.region("M455,332 Q550,312 625,338 Q610,375 520,378 Q435,368 455,332 Z", "void_deep", (535, 348))
    uvc.cracks(d, ["M220,85 V250", "M490,75 V240"])
    return d


def loc_westpit():
    d = _cave_shell("rock_deep", "rock_dark", "rock_deep", floor_y=295, ceil_y=60)
    # Large hole in the wall 25 feet above (top center-left)
    d.region("M210,48 Q315,28 355,95 Q330,155 230,142 Q175,105 210,48 Z", "void_deep", (275, 92))
    d.poly([(0, 0), (125, 0), (105, 305), (0, 325)], "rock_mid", (55, 165))
    d.poly([(615, 0), (736, 0), (736, 325), (630, 305)], "rock_mid", (680, 165))
    uvc.boulder(d, 495, 320, 95, 45, "rock_light")
    return d


def loc_floorhole():
    d = _cave_shell("rock_dark", "rock_mid", "rock_deep", floor_y=265, ceil_y=92)
    # Hole in the floor dropping to e/w passage below
    d.region("M235,300 Q368,268 500,300 Q485,372 368,382 Q248,372 235,300 Z", "void_deep", (368, 332))
    uvc.cracks(d, ["M260,315 Q368,295 476,315", "M95,165 L195,175"])
    return d


def loc_southside():
    d = _cave_shell("rock_dark", "rock_mid", "rock_deep", floor_y=282, ceil_y=85)
    uvc.arch_opening(d, 368, 282, 160, 140, "rock_deep")
    uvc.stalactite(d, 155, 84, 34, 60, "rock_light")
    uvc.stalactite(d, 585, 84, 34, 60, "rock_light")
    uvc.boulder(d, 195, 322, 85, 42, "rock_dark")
    return d


def loc_westside():
    d = _cave_shell("rock_dark", "rock_mid", "rock_deep", floor_y=282, ceil_y=85)
    uvc.arch_opening(d, 165, 282, 130, 130, "void_deep")
    uvc.stone_steps(d, 450, 282, 660, 175, 5, "rock_light")
    uvc.cracks(d, ["M290,145 L385,180", "M330,320 H440"])
    return d


def loc_crossover():
    d = _cave_shell("rock_dark", "rock_mid", "rock_deep", floor_y=276, ceil_y=55)
    # Tall n/s passage crossed by low e/w tunnel
    d.poly([(290, 55), (446, 55), (465, 280), (271, 280)], "void_deep", (368, 165))
    d.region("M0,185 Q130,170 278,195 V275 H0 Z", "rock_deep", (120, 232))
    d.region("M458,195 Q600,170 736,185 V275 H458 Z", "rock_deep", (600, 232))
    return d


def loc_narrow():
    d = _cave_shell("rock_deep", "rock_mid", "rock_dark", floor_y=278, ceil_y=95)
    # Narrow corridor with eastern hole showing green leaves
    d.poly([(0, 95), (210, 130), (210, 275), (0, 315)], "rock_light", (95, 200))
    d.poly([(736, 95), (526, 130), (526, 275), (736, 315)], "rock_light", (640, 200))
    d.region("M310,145 Q370,120 430,150 Q440,225 368,235 Q298,225 310,145 Z", "leaf", (368, 180))
    uvc.cracks(d, ["M335,165 Q368,145 405,175", "M340,198 Q372,182 398,205"])
    return d


def loc_giantroom():
    # Immense Giant Room; high ceiling; FEE FIE FOE FOO scrawled on west wall
    d = _cave_shell("rock_dark", "rock_mid", "void_deep", floor_y=302, ceil_y=45)
    for cx in (155, 368, 585):
        uvc.arch_opening(d, cx, 302, 130, 175, "void_deep")
    d.poly([(225, 135), (320, 128), (318, 240), (228, 245)], "rock_light", (272, 185))
    uvc.cracks(
        d,
        [
            "M245,152 H295 M245,152 V170 M245,161 H280",
            "M245,178 H295 M245,178 V196 M245,187 H280",
            "M245,204 H295 M245,204 V222 M245,213 H280",
        ],
    )
    return d


def loc_cavein():
    d = _cave_shell("rock_dark", "rock_mid", "rock_deep", floor_y=288, ceil_y=85)
    # Blocked by recent mass of fallen boulders
    for x, y, w, h, c in [
        (240, 295, 165, 145, "rock_light"),
        (395, 298, 175, 165, "rock_mid"),
        (525, 295, 155, 130, "rock_light"),
        (330, 205, 135, 95, "rock_dark"),
    ]:
        uvc.boulder(d, x, y, w, h, c)
    return d


def loc_immense():
    d = _cave_shell("rock_dark", "rock_mid", "rock_deep", floor_y=298, ceil_y=56)
    uvc.arch_opening(d, 368, 298, 270, 220, "void_deep")
    uvc.stalactite(d, 110, 56, 46, 95, "rock_mid")
    uvc.stalactite(d, 625, 56, 46, 95, "rock_mid")
    uvc.stalagmite(d, 165, 345, 45, 78, "rock_light")
    uvc.stalagmite(d, 575, 345, 45, 78, "rock_light")
    return d


def loc_waterfall():
    d = _cave_shell("water_dark", "rock_dark", "rock_deep", floor_y=292, ceil_y=70)
    # Sparkling waterfall cascading into roaring whirlpool
    uvc.water_ribbon(
        d,
        "M275,70 Q345,70 390,72 Q415,175 405,295 H255 Q275,180 275,70 Z",
        (335, 185),
        "water_light",
    )
    d.region("M170,320 Q335,282 505,320 Q485,378 335,388 Q185,378 170,320 Z", "water_mid", (335, 340))
    uvc.cracks(
        d,
        [
            "M305,110 V260 M345,105 V268 M378,125 V255",
            "M235,342 Q335,322 435,342 M265,358 Q335,344 405,358",
        ],
    )
    uvc.arch_opening(d, 105, 292, 110, 125, "rock_deep")
    uvc.arch_opening(d, 625, 292, 110, 125, "rock_deep")
    return d


SCENES = {
    "PITCH_DARK": pitch_dark,
    "LOC_BELOWGRATE": loc_belowgrate,
    "LOC_COBBLE": loc_cobble,
    "LOC_DEBRIS": loc_debris,
    "LOC_AWKWARD": loc_awkward,
    "LOC_BIRDCHAMBER": loc_birdchamber,
    "LOC_PITTOP": loc_pittop,
    "LOC_MISTHALL": loc_misthall,
    "LOC_EASTBANK": loc_eastbank,
    "LOC_WESTBANK": loc_westbank,
    "LOC_NUGGET": loc_nugget,
    "LOC_KINGHALL": loc_kinghall,
    "LOC_WESTEND": loc_westend,
    "LOC_EASTEND": loc_eastend,
    "LOC_EASTPIT": loc_eastpit,
    "LOC_WESTPIT": loc_westpit,
    "LOC_FLOORHOLE": loc_floorhole,
    "LOC_SOUTHSIDE": loc_southside,
    "LOC_WESTSIDE": loc_westside,
    "LOC_CROSSOVER": loc_crossover,
    "LOC_NARROW": loc_narrow,
    "LOC_GIANTROOM": loc_giantroom,
    "LOC_CAVEIN": loc_cavein,
    "LOC_IMMENSE": loc_immense,
    "LOC_WATERFALL": loc_waterfall,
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
        f"PASS: {len(SCENES)} Batch 1 drawings"
        + (" deterministic" if args.check else " compiled")
    )


if __name__ == "__main__":
    main()
