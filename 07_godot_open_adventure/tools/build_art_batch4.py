"""Build and verify Batch 4 underground vector art (CAR-ART-010).

Covers all 30 standing rooms of CH_WITT_DIFFERENT (17) and CH_REPOSITORY (13)
using Direction C (Linea solar) via underground_vector_common.py, completing
100% standing-room progressive vector art coverage across all 11 chapters.

Usage:
    python 07_godot_open_adventure/tools/build_art_batch4.py
    python 07_godot_open_adventure/tools/build_art_batch4.py --check
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import underground_vector_common as uvc

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "godot" / "data" / "vector_batch4"

PROVENANCE = (
    "CAR-ART-010 Direction C (Linea solar) Batch 4 — "
    "CH_WITT_DIFFERENT, CH_REPOSITORY"
)

NUDGES: dict[str, list[int]] = {
    "LOC_DIFFERENT7": [8],
}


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
# CH_WITT_DIFFERENT (17)
# ---------------------------------------------------------------------------


def draw_loc_anteroom() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=80, floor_y=322)
    # Wide east passage, small west and upper passages
    uvc.arch_opening(d, 558, 320, 118, 166, color="void_deep")
    uvc.arch_opening(d, 152, 316, 68, 96, color="rock_deep")
    d.poly([(244, 62), (326, 62), (318, 154), (252, 154)], "void_deep", seed=(285, 108))
    # Digging rubble boulders
    uvc.boulder(d, 178, 286, 84, 54, "orange_mid")
    uvc.boulder(d, 256, 294, 72, 46, "rock_mid")
    # Midair Witt Construction Company warning sign
    d.poly([(338, 156), (484, 156), (484, 214), (338, 214)], "wood", seed=(411, 185))
    d.line("M 356 174 L 466 174 M 356 190 L 452 190 M 372 204 L 448 204", detail=True)
    return d


def draw_loc_wittsend() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=76, floor_y=328, wall_color="rock_deep")
    # Radial hub of passages fanning in all directions
    uvc.arch_opening(d, 148, 324, 64, 118, color="void_deep")
    uvc.arch_opening(d, 258, 318, 72, 134, color="void_deep")
    uvc.arch_opening(d, 368, 316, 82, 150, color="void_deep")
    uvc.arch_opening(d, 478, 318, 72, 134, color="void_deep")
    uvc.arch_opening(d, 588, 324, 64, 118, color="void_deep")
    uvc.cracks(d, ["M 196 146 L 222 196", "M 540 146 L 514 196"])
    return d


def draw_loc_different1() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=84, floor_y=320)
    uvc.arch_opening(d, 210, 318, 86, 136, color="void_deep")
    uvc.arch_opening(d, 520, 318, 74, 112, color="rock_deep")
    uvc.stalactite(d, 368, 76, 36, 98, "rock_mid")
    uvc.boulder(d, 336, 286, 92, 54, "rock_mid")
    return d


def draw_loc_different2() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=88, floor_y=318, wall_color="orange_dark", floor_color="orange_light")
    # S-curving twisty corridor with central dividing rock fin
    d.poly([(330, 84), (406, 84), (418, 318), (318, 318)], "rock_mid", seed=(368, 200))
    uvc.arch_opening(d, 218, 316, 92, 146, color="void_deep")
    uvc.arch_opening(d, 518, 316, 92, 146, color="rock_deep")
    uvc.cracks(d, ["M 352 142 L 384 194", "M 348 232 L 386 278"])
    return d


def draw_loc_different3() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_deep")
    _cave_frame(d, ceiling_y=74, floor_y=326)
    uvc.arch_opening(d, 368, 322, 112, 158, color="void_deep")
    # Twin stalagmites flanking central arch
    uvc.stalagmite(d, 232, 324, 38, 108, "rock_mid")
    uvc.stalagmite(d, 504, 324, 38, 114, "rock_mid")
    uvc.stalactite(d, 232, 74, 28, 76, "rock_light")
    uvc.stalactite(d, 504, 74, 28, 82, "rock_light")
    return d


def draw_loc_different4() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    # Low-ceilinged passage descending left to right with stepped shelf
    d.poly([(0, 0), (736, 0), (736, 128), (0, 96)], "rock_deep", seed=(368, 56))
    d.poly([(0, 304), (736, 336), (736, 400), (0, 400)], "rock_light", seed=(368, 360))
    uvc.arch_opening(d, 186, 308, 94, 132, color="void_deep")
    uvc.arch_opening(d, 444, 322, 82, 118, color="rock_deep")
    uvc.arch_opening(d, 608, 330, 72, 102, color="void_deep")
    uvc.stone_steps(d, 260, 290, 380, 320, 4, color="rock_mid")
    return d


def draw_loc_different5() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=84, floor_y=320, wall_color="rock_mid", floor_color="rock_mid")
    uvc.arch_opening(d, 268, 318, 96, 144, color="void_deep")
    # Diagonal crystal vein + right-side cairn
    d.poly([(436, 148), (476, 122), (512, 166), (464, 198)], "crystal_mid", seed=(472, 160))
    d.poly([(486, 182), (528, 160), (548, 206), (500, 224)], "crystal_light", seed=(516, 192))
    uvc.boulder(d, 464, 274, 104, 68, "rock_light")
    uvc.boulder(d, 514, 240, 74, 48, "rock_mid")
    return d


def draw_loc_different6() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=90, floor_y=320)
    # Three staggered arches with narrow upper gallery window
    uvc.arch_opening(d, 194, 318, 76, 118, color="rock_deep")
    uvc.arch_opening(d, 368, 318, 86, 140, color="void_deep")
    uvc.arch_opening(d, 542, 318, 76, 118, color="rock_deep")
    d.poly([(330, 104), (406, 104), (398, 152), (338, 152)], "void_deep", seed=(368, 128))
    return d


def draw_loc_different7() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=78, floor_y=326, floor_color="orange_mid")
    # Jagged ceiling teeth + deep left bend
    uvc.stalactite(d, 178, 76, 40, 96, "rock_mid")
    uvc.stalactite(d, 296, 72, 36, 112, "rock_light")
    uvc.stalactite(d, 440, 72, 34, 92, "rock_mid")
    uvc.stalactite(d, 558, 76, 42, 102, "rock_light")
    uvc.arch_opening(d, 232, 322, 104, 138, color="void_deep")
    uvc.boulder(d, 434, 282, 118, 66, "rock_mid")
    return d


def draw_loc_different8() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=86, floor_y=316)
    # Offset arched crawlway + tall narrow vertical fissure
    uvc.arch_opening(d, 238, 314, 72, 76, color="void_deep")
    d.poly([(466, 94), (528, 94), (514, 316), (480, 316)], "void_deep", seed=(497, 205))
    uvc.cracks(d, ["M 176 140 L 234 190", "M 342 150 L 392 224", "M 358 242 L 414 282"])
    return d


def draw_loc_different9() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_deep")
    _cave_frame(d, ceiling_y=82, floor_y=322, wall_color="rock_light", floor_color="rock_mid")
    # Asymmetric twin pillars supporting a low lintel
    d.poly([(228, 82), (274, 82), (264, 322), (238, 322)], "rock_mid", seed=(251, 202))
    d.poly([(462, 82), (508, 82), (498, 322), (472, 322)], "rock_mid", seed=(485, 202))
    uvc.arch_opening(d, 368, 320, 114, 152, color="void_deep")
    uvc.stalagmite(d, 168, 322, 30, 74, "rock_light")
    return d


def draw_loc_different10() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=80, floor_y=324, wall_color="orange_mid", floor_color="rock_light")
    # Rising ramp to the right + undercut left alcove
    uvc.arch_opening(d, 192, 320, 88, 128, color="void_deep")
    d.poly([(366, 324), (608, 250), (608, 324)], "rock_mid", seed=(518, 298))
    uvc.arch_opening(d, 518, 266, 78, 110, color="rock_deep")
    uvc.stone_steps(d, 376, 314, 476, 276, 4, color="orange_light")
    return d


def draw_loc_different11() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=88, floor_y=322)
    # Mist-tinged low sinkhole floor + twin side exits
    uvc.arch_opening(d, 178, 316, 78, 134, color="void_deep")
    uvc.arch_opening(d, 558, 316, 78, 134, color="void_deep")
    d.poly([(264, 306), (472, 306), (490, 356), (246, 356)], "mist_mid", seed=(368, 331))
    uvc.stalactite(d, 368, 82, 42, 110, "rock_light")
    uvc.cracks(d, ["M 296 154 L 336 210", "M 440 154 L 400 210"])
    return d


def draw_loc_deadend13() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=92, floor_y=320)
    # Compact flat-backed rock alcove (no vending machine baked in)
    d.poly([(154, 112), (582, 112), (574, 316), (162, 316)], "rock_deep", seed=(368, 214))
    d.poly([(238, 148), (498, 148), (492, 308), (244, 308)], "rock_mid", seed=(368, 228))
    uvc.cracks(d, ["M 284 180 L 330 242", "M 442 174 L 398 254"])
    return d


def draw_loc_roughhewn() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    # Long, tall, rough-hewn north/south jagged stone corridor
    d.poly([(0, 0), (736, 0), (736, 72), (370, 52), (0, 76)], "rock_deep", seed=(368, 34))
    d.poly([(0, 76), (196, 108), (186, 326), (0, 342)], "rock_mid", seed=(94, 204))
    d.poly([(736, 72), (540, 108), (550, 326), (736, 342)], "rock_mid", seed=(642, 204))
    d.poly([(0, 342), (186, 326), (550, 326), (736, 342), (736, 400), (0, 400)], "rock_light", seed=(368, 364))
    uvc.arch_opening(d, 368, 326, 146, 204, color="void_deep")
    uvc.cracks(d, ["M 116 146 L 166 220", "M 620 146 L 570 220"])
    return d


def draw_loc_large() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=66, floor_y=328, wall_color="rock_mid", floor_color="rock_light")
    # Large vaulted chamber with wide west and north arched openings
    uvc.arch_opening(d, 206, 324, 126, 178, color="void_deep")
    uvc.arch_opening(d, 496, 324, 134, 186, color="void_deep")
    uvc.stalactite(d, 352, 62, 34, 86, "rock_light")
    uvc.boulder(d, 320, 294, 96, 56, "rock_mid")
    return d


def draw_loc_storeroom() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=86, floor_y=318, wall_color="orange_dark", floor_color="rock_mid")
    # Stone storeroom alcove with rough wall ledges and single south exit (no ogre baked in)
    uvc.arch_opening(d, 368, 316, 108, 148, color="void_deep")
    d.poly([(136, 188), (256, 188), (256, 220), (136, 220)], "rock_light", seed=(196, 204))
    d.poly([(480, 176), (600, 176), (600, 208), (480, 208)], "rock_light", seed=(540, 192))
    uvc.boulder(d, 152, 274, 88, 54, "rock_light")
    uvc.boulder(d, 504, 276, 94, 52, "rock_light")
    return d


# ---------------------------------------------------------------------------
# CH_REPOSITORY (13)
# ---------------------------------------------------------------------------


def draw_loc_ne() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_deep")
    # Immense vaulted repository hall bathed in smoky yellow torchlight
    d.poly([(0, 0), (736, 0), (736, 76), (368, 48), (0, 76)], "rock_dark", seed=(368, 34))
    d.poly([(0, 76), (132, 92), (132, 324), (0, 336)], "orange_dark", seed=(66, 204))
    d.poly([(736, 76), (604, 92), (604, 324), (736, 336)], "orange_mid", seed=(670, 204))
    d.poly([(0, 324), (736, 324), (736, 400), (0, 400)], "orange_light", seed=(368, 362))
    # Massive torches far overhead
    d.poly([(224, 62), (258, 62), (252, 114), (230, 114)], "wood", seed=(241, 88))
    d.poly([(218, 36), (264, 36), (258, 66), (224, 66)], "sulfur", seed=(241, 51))
    d.poly([(478, 62), (512, 62), (506, 114), (484, 114)], "wood", seed=(495, 88))
    d.poly([(472, 36), (518, 36), (512, 66), (478, 66)], "sulfur", seed=(495, 51))
    # Immense mirror hanging along far wall stretching across hall
    d.poly([(164, 128), (572, 114), (572, 276), (164, 266)], "steel", seed=(368, 196))
    d.poly([(178, 140), (558, 128), (558, 264), (178, 254)], "crystal_light", seed=(368, 196))
    return d


def draw_loc_sw() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_deep")
    d.poly([(0, 0), (736, 0), (736, 76), (368, 52), (0, 76)], "rock_dark", seed=(368, 34))
    d.poly([(0, 76), (126, 94), (126, 320), (0, 332)], "rock_mid", seed=(63, 202))
    d.poly([(736, 76), (610, 94), (610, 320), (736, 332)], "rock_mid", seed=(673, 202))
    d.poly([(0, 318), (736, 318), (736, 400), (0, 400)], "rock_light", seed=(368, 358))
    # Deep pit recess on left, small cage-shelf nooks on right, vast mirror at center-back
    d.poly([(146, 262), (254, 262), (268, 320), (134, 320)], "void_deep", seed=(200, 290))
    d.poly([(290, 118), (470, 110), (470, 264), (290, 264)], "crystal_light", seed=(380, 188))
    d.poly([(500, 168), (584, 168), (584, 248), (500, 248)], "wood", seed=(542, 208))
    # Heavy steel floor grate + small plaque in foreground
    d.poly([(296, 334), (440, 334), (452, 382), (284, 382)], "steel", seed=(368, 358))
    d.line("M 322 336 L 316 380 M 368 336 L 368 380 M 414 336 L 420 380 M 292 358 L 444 358", detail=True)
    d.poly([(466, 340), (528, 340), (528, 372), (466, 372)], "wood", seed=(497, 356))
    return d


def draw_loc_swchasm() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="void_deep")
    # Steep rocky ledge overlooking huge mist-filled chasm obscuring far side
    d.poly([(0, 0), (736, 0), (736, 86), (0, 86)], "rock_dark", seed=(368, 42))
    d.poly([(0, 86), (176, 108), (156, 304), (0, 316)], "rock_mid", seed=(84, 196))
    # Heavy white mist rising from below
    d.poly([(176, 198), (736, 178), (736, 400), (176, 400)], "mist_light", seed=(460, 290))
    uvc.mist_band(d, 256, amp=14, color="mist_mid")
    # Foreground southwest rim
    d.poly([(0, 296), (288, 296), (320, 400), (0, 400)], "rock_light", seed=(150, 348))
    uvc.arch_opening(d, 96, 296, 82, 134, color="void_deep")
    return d


def draw_loc_winding() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    # Long S-curved sloping corridor winding out of sight in both directions
    d.poly([(0, 0), (736, 0), (736, 106), (370, 68), (0, 56)], "rock_deep", seed=(368, 42))
    d.poly([(0, 56), (206, 118), (192, 274), (0, 256)], "rock_mid", seed=(96, 176))
    d.poly([(736, 106), (520, 148), (534, 318), (736, 336)], "rock_mid", seed=(630, 224))
    d.poly([(0, 256), (350, 298), (736, 336), (736, 400), (0, 400)], "rock_light", seed=(368, 344))
    uvc.arch_opening(d, 368, 292, 134, 168, color="void_deep")
    return d


def draw_loc_nechasm() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="void_deep")
    # Northeast rim overlooking the deep misty chasm
    d.poly([(0, 0), (736, 0), (736, 86), (0, 86)], "rock_dark", seed=(368, 42))
    d.poly([(560, 108), (736, 86), (736, 316), (580, 304)], "rock_mid", seed=(652, 196))
    d.poly([(0, 178), (560, 198), (560, 400), (0, 400)], "mist_light", seed=(276, 290))
    uvc.mist_band(d, 256, amp=14, color="mist_mid")
    d.poly([(448, 296), (736, 296), (736, 400), (416, 400)], "rock_light", seed=(584, 348))
    uvc.arch_opening(d, 640, 296, 82, 134, color="void_deep")
    return d


def draw_loc_corridor() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=78, floor_y=326, wall_color="rock_mid", floor_color="rock_light")
    # Long receding east/west perspective arches
    uvc.arch_opening(d, 368, 324, 240, 214, color="rock_deep")
    uvc.arch_opening(d, 368, 324, 152, 156, color="void_deep")
    uvc.cracks(d, ["M 150 130 L 188 186", "M 586 130 L 548 186"])
    return d


def draw_loc_fork() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=76, floor_y=324)
    # Central dividing rock wedge separating NE warm fork and SE sloping fork
    d.poly([(316, 76), (420, 76), (446, 324), (290, 324)], "rock_mid", seed=(368, 200))
    uvc.arch_opening(d, 206, 320, 108, 162, color="lava_dark")
    uvc.arch_opening(d, 530, 324, 108, 154, color="void_deep")
    uvc.stone_steps(d, 486, 322, 574, 356, 4, color="rock_light")
    return d


def draw_loc_warmwalls() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="lava_dark")
    _cave_frame(
        d,
        ceiling_y=80,
        floor_y=322,
        wall_color="orange_dark",
        floor_color="orange_mid",
        ceil_color="rock_deep",
    )
    # Glowing north roar passage + south exit + low east crawlway
    uvc.arch_opening(d, 368, 320, 118, 168, color="lava_mid")
    uvc.arch_opening(d, 164, 318, 74, 112, color="rock_deep")
    uvc.arch_opening(d, 562, 320, 78, 76, color="void_deep")
    return d


def draw_loc_breathtaking() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_deep")
    # Jagged ceiling with pure white alabaster formations
    d.poly([(0, 0), (736, 0), (736, 86), (368, 62), (0, 86)], "rock_deep", seed=(368, 36))
    uvc.stalactite(d, 146, 68, 32, 92, "paper")
    uvc.stalactite(d, 268, 62, 36, 106, "paper")
    uvc.stalactite(d, 444, 64, 34, 98, "paper")
    uvc.stalactite(d, 588, 70, 32, 88, "paper")
    # Far right incandescent glowing wall
    d.poly([(622, 86), (736, 86), (736, 268), (622, 268)], "lava_light", seed=(680, 176))
    # Erupting volcano cone center-left + lava river plunging left
    d.poly([(132, 286), (254, 152), (356, 152), (464, 286)], "rock_dark", seed=(300, 220))
    d.poly([(244, 126), (366, 126), (344, 168), (266, 168)], "lava_light", seed=(305, 147))
    uvc.water_ribbon(
        d,
        "M 272 168 Q 214 236 118 296 L 166 322 Q 258 256 326 168 Z",
        seed=(226, 240),
        color="lava_mid",
    )
    # Sulfurous lake + tall blistering steam geyser on right
    d.poly([(414, 258), (736, 258), (736, 340), (390, 340)], "sulfur", seed=(566, 298))
    d.poly([(518, 102), (576, 102), (596, 276), (498, 276)], "mist_light", seed=(547, 190))
    # Dark foreboding rim ledge in foreground
    d.poly([(0, 318), (434, 330), (736, 338), (736, 400), (0, 400)], "rock_deep", seed=(368, 366))
    return d


def draw_loc_boulders2() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="orange_dark")
    _cave_frame(
        d,
        ceiling_y=82,
        floor_y=328,
        wall_color="orange_dark",
        floor_color="orange_mid",
        ceil_color="rock_deep",
    )
    # Low west crawlway + large boulders filling stifling warm chamber
    uvc.arch_opening(d, 158, 322, 74, 72, color="lava_dark")
    uvc.boulder(d, 254, 276, 132, 82, "orange_light")
    uvc.boulder(d, 396, 266, 146, 92, "orange_mid")
    uvc.boulder(d, 534, 286, 118, 74, "orange_light")
    uvc.boulder(d, 336, 206, 126, 76, "orange_light")
    return d


def draw_loc_limestone() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(
        d,
        ceiling_y=84,
        floor_y=322,
        wall_color="rock_light",
        floor_color="rock_mid",
    )
    uvc.arch_opening(d, 368, 320, 128, 174, color="void_deep")
    # Oddly shaped pale limestone stalagmites & stalactites
    uvc.stalactite(d, 192, 78, 34, 116, "paper")
    uvc.stalactite(d, 544, 78, 38, 124, "paper")
    uvc.stalagmite(d, 224, 322, 42, 126, "paper")
    uvc.stalagmite(d, 512, 322, 44, 118, "paper")
    return d


def draw_loc_barrenfront() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=78, floor_y=324)
    # Large arched entrance to Barren Room
    uvc.arch_opening(d, 368, 324, 184, 178, color="void_deep")
    # Notice placard above the entrance ("Caution! Bear in room!")
    d.poly([(284, 96), (452, 96), (452, 138), (284, 138)], "wood", seed=(368, 117))
    d.line("M 304 110 L 432 110 M 316 124 L 420 124", detail=True)
    return d


def draw_loc_barrenroom() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=76, floor_y=320, wall_color="rock_mid", floor_color="orange_light")
    # Wide empty barren room with far dark recess and faint dust tracks (no bear/chain baked in)
    uvc.arch_opening(d, 368, 318, 108, 146, color="void_deep")
    d.line("M 320 388 L 352 332 M 416 388 L 384 332", detail=True)
    uvc.cracks(d, ["M 176 154 L 234 214", "M 560 154 L 502 214"])
    return d


SCENES: dict[str, callable] = {
    # CH_WITT_DIFFERENT (17)
    "LOC_ANTEROOM": draw_loc_anteroom,
    "LOC_WITTSEND": draw_loc_wittsend,
    "LOC_DIFFERENT1": draw_loc_different1,
    "LOC_DIFFERENT2": draw_loc_different2,
    "LOC_DIFFERENT3": draw_loc_different3,
    "LOC_DIFFERENT4": draw_loc_different4,
    "LOC_DIFFERENT5": draw_loc_different5,
    "LOC_DIFFERENT6": draw_loc_different6,
    "LOC_DIFFERENT7": draw_loc_different7,
    "LOC_DIFFERENT8": draw_loc_different8,
    "LOC_DIFFERENT9": draw_loc_different9,
    "LOC_DIFFERENT10": draw_loc_different10,
    "LOC_DIFFERENT11": draw_loc_different11,
    "LOC_DEADEND13": draw_loc_deadend13,
    "LOC_ROUGHHEWN": draw_loc_roughhewn,
    "LOC_LARGE": draw_loc_large,
    "LOC_STOREROOM": draw_loc_storeroom,
    # CH_REPOSITORY (13)
    "LOC_NE": draw_loc_ne,
    "LOC_SW": draw_loc_sw,
    "LOC_SWCHASM": draw_loc_swchasm,
    "LOC_WINDING": draw_loc_winding,
    "LOC_NECHASM": draw_loc_nechasm,
    "LOC_CORRIDOR": draw_loc_corridor,
    "LOC_FORK": draw_loc_fork,
    "LOC_WARMWALLS": draw_loc_warmwalls,
    "LOC_BREATHTAKING": draw_loc_breathtaking,
    "LOC_BOULDERS2": draw_loc_boulders2,
    "LOC_LIMESTONE": draw_loc_limestone,
    "LOC_BARRENFRONT": draw_loc_barrenfront,
    "LOC_BARRENROOM": draw_loc_barrenroom,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Verify existing JSONs match compiler output")
    args = parser.parse_args()

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    mismatches: list[str] = []

    for room_id, builder in SCENES.items():
        drawing = builder()
        payload = uvc.compile_scene(
            room_id,
            drawing,
            PROVENANCE,
            nudges=NUDGES.get(room_id),
        )
        encoded = json.dumps(payload, indent=2, ensure_ascii=False) + "\n"
        out_path = OUT_DIR / f"{room_id.lower()}.json"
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
    print(f"CAR-ART-010: {action} {len(SCENES)} Batch 4 vector scenes in {OUT_DIR}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
