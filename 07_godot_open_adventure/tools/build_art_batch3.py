"""Build and verify Batch 3 underground vector art (CAR-ART-009).

Covers all 29 standing rooms of CH_Y2_WINDOWS (7), CH_ORIENTAL_PLOVER (11),
and CH_RESERVOIR (11) using Direction C (Linea solar) via
underground_vector_common.py.

Usage:
    python 07_godot_open_adventure/tools/build_art_batch3.py
    python 07_godot_open_adventure/tools/build_art_batch3.py --check
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import underground_vector_common as uvc

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "godot" / "data" / "vector_batch3"

PROVENANCE = (
    "CAR-ART-009 Direction C (Linea solar) Batch 3 — "
    "CH_Y2_WINDOWS, CH_ORIENTAL_PLOVER, CH_RESERVOIR"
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
# CH_Y2_WINDOWS (7)
# ---------------------------------------------------------------------------


def draw_loc_y2() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=78, floor_y=320)
    uvc.arch_opening(d, 178, 314, 92, 134, color="rock_deep")
    uvc.arch_opening(d, 566, 312, 88, 128, color="rock_deep")
    # Center rock bearing "Y2"
    d.poly(
        [(286, 326), (308, 172), (376, 152), (442, 178), (456, 324)],
        "rock_mid",
        seed=(370, 240),
    )
    d.poly(
        [(312, 194), (374, 176), (424, 196), (416, 268), (318, 270)],
        "rock_light",
        seed=(368, 224),
    )
    # "Y2" carved strokes
    d.line("M 340 202 L 356 226 L 372 202 M 356 226 L 356 254", detail=True)
    d.line("M 384 206 Q 406 196 404 214 Q 402 230 384 252 L 408 252", detail=True)
    uvc.stalactite(d, 250, 72, 26, 62)
    uvc.stalactite(d, 490, 74, 30, 68)
    uvc.cracks(d, ["M 300 290 L 336 304", "M 404 286 L 438 300"])
    return d


def draw_loc_jumble() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=74, floor_y=338)
    uvc.boulder(d, 190, 286, 130, 82, "rock_mid")
    uvc.boulder(d, 336, 274, 146, 94, "rock_light")
    uvc.boulder(d, 492, 290, 128, 78, "rock_mid")
    uvc.boulder(d, 248, 224, 118, 74, "rock_light")
    uvc.boulder(d, 404, 218, 126, 78, "rock_mid")
    uvc.boulder(d, 326, 168, 110, 68, "rock_light")
    uvc.cracks(
        d,
        [
            "M 224 264 L 274 302",
            "M 352 206 L 392 246",
            "M 432 248 L 476 286",
            "M 520 284 L 562 316",
        ],
    )
    return d


def draw_loc_window1() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="void_deep")
    # Pit and opposite lit window with shadowy figure; mist thicker on right
    d.poly([(0, 0), (736, 0), (736, 110), (0, 110)], "rock_dark", seed=(360, 44))
    d.poly([(0, 310), (736, 310), (736, 400), (0, 400)], "rock_mid", seed=(360, 360))
    # Opposite wall with glowing window
    d.poly([(510, 110), (736, 110), (736, 310), (510, 310)], "rock_deep", seed=(630, 210))
    d.poly([(560, 168), (642, 168), (642, 244), (560, 244)], "orange_light", seed=(600, 206))
    # Shadowy figure in opposite window
    d.poly(
        [(592, 244), (594, 208), (602, 192), (610, 208), (612, 244)],
        "ink",
        seed=(602, 222),
        outline=False,
    )
    # Mist thicker on the right side
    d.poly(
        [(390, 250), (540, 228), (736, 236), (736, 316), (370, 316)],
        "mist_light",
        seed=(570, 280),
    )
    uvc.mist_band(d, 274, amp=12, color="mist_mid")
    # Foreground low window frame
    d.poly([(0, 108), (156, 118), (156, 312), (0, 312)], "rock_mid", seed=(74, 210))
    d.poly([(156, 268), (332, 278), (332, 312), (156, 312)], "rock_light", seed=(240, 290))
    return d


def draw_loc_broken() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=92, floor_y=322)
    # Hole in ceiling
    d.poly([(310, 24), (434, 24), (452, 92), (294, 92)], "void_deep", seed=(372, 58))
    # Large west opening, low east crawlway
    uvc.arch_opening(d, 186, 316, 110, 152, color="rock_deep")
    uvc.arch_opening(d, 554, 318, 72, 74, color="void_deep")
    uvc.boulder(d, 310, 282, 96, 56, "rock_mid")
    uvc.boulder(d, 412, 292, 82, 50, "rock_light")
    uvc.cracks(d, ["M 260 140 L 308 178", "M 444 154 L 492 198"])
    return d


def draw_loc_smallpitbrink() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=84, floor_y=286)
    uvc.arch_opening(d, 152, 280, 68, 74, color="rock_deep")
    # Clean climbable pit brink
    d.poly([(298, 284), (566, 284), (588, 400), (276, 400)], "void_deep", seed=(430, 344))
    uvc.stone_steps(d, 332, 298, 408, 384, 4, color="rock_mid")
    return d


def draw_loc_smallpit() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_deep")
    _cave_frame(d, ceiling_y=58, floor_y=316, wall_color="rock_dark", floor_color="rock_mid")
    # Overhead shaft opening
    d.poly([(290, 0), (446, 0), (432, 66), (304, 66)], "void_mid", seed=(368, 32))
    # Slit on left & slit on right where stream enters/exits
    d.poly([(110, 260), (144, 256), (148, 316), (110, 316)], "void_deep", seed=(128, 288))
    d.poly([(592, 262), (624, 264), (624, 318), (590, 318)], "void_deep", seed=(608, 290))
    uvc.water_ribbon(
        d,
        "M 134 316 Q 270 342 380 330 Q 492 318 608 326 L 608 358 Q 492 350 380 362 Q 270 374 134 348 Z",
        seed=(370, 344),
        color="water_mid",
    )
    return d


def draw_loc_dusty() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=84, floor_y=292, floor_color="orange_light")
    # Big dusty hole in the floor
    d.poly([(264, 282), (484, 282), (514, 392), (234, 392)], "void_deep", seed=(374, 336))
    d.poly([(286, 282), (462, 282), (452, 316), (296, 316)], "rock_deep", seed=(374, 298))
    uvc.cracks(
        d,
        [
            "M 160 160 L 222 210",
            "M 210 128 L 248 174",
            "M 502 134 L 560 184",
            "M 482 206 L 546 242",
        ],
    )
    return d


# ---------------------------------------------------------------------------
# CH_ORIENTAL_PLOVER (11)
# ---------------------------------------------------------------------------


def draw_loc_incline() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    # Steep incline descending left-to-right above a large room
    d.poly([(0, 0), (736, 0), (736, 120), (380, 82), (0, 62)], "rock_deep", seed=(360, 40))
    d.poly([(0, 62), (168, 130), (168, 224), (0, 176)], "rock_mid", seed=(84, 144))
    # Steep sloped rock ramp
    d.poly(
        [(0, 176), (340, 272), (736, 356), (736, 400), (0, 400)],
        "rock_light",
        seed=(280, 326),
    )
    uvc.stone_steps(d, 80, 204, 520, 318, 7, color="rock_mid")
    uvc.stalactite(d, 520, 94, 32, 74)
    uvc.stalactite(d, 610, 108, 36, 86)
    return d


def draw_loc_softroom() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    # Mossy ceiling
    d.poly([(0, 0), (736, 0), (736, 98), (370, 76), (0, 96)], "leaf", seed=(368, 44))
    # Heavy curtain folds on left and right walls
    d.poly([(0, 88), (112, 92), (104, 336), (0, 344)], "plover_dark", seed=(54, 214))
    d.poly([(112, 92), (186, 96), (176, 330), (104, 336)], "plover_mid", seed=(146, 212))
    d.poly([(624, 92), (736, 88), (736, 344), (632, 336)], "plover_dark", seed=(682, 214))
    d.poly([(550, 96), (624, 92), (632, 336), (560, 330)], "plover_mid", seed=(590, 212))
    # Thick soft carpet floor
    d.poly([(0, 328), (736, 328), (736, 400), (0, 400)], "plover_light", seed=(368, 366))
    uvc.arch_opening(d, 368, 328, 120, 152, color="rock_deep")
    return d


def draw_loc_oriental() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=78, floor_y=326, wall_color="orange_light", floor_color="orange_mid")
    uvc.arch_opening(d, 560, 324, 88, 134, color="rock_deep")
    # Ancient cave drawing panels on back wall
    d.poly([(176, 132), (456, 132), (456, 286), (176, 286)], "rock_light", seed=(316, 208))
    d.line("M 218 258 Q 260 214 304 258", detail=True)
    d.line("M 278 258 Q 337 190 396 258", detail=True)
    d.line("M 240 176 L 266 176 L 254 156 Z", detail=True)
    d.line("M 390 176 Q 408 156 426 182 Q 408 194 390 176", detail=True)
    return d


def draw_loc_misty() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="void_deep")
    # Ceiling with open fissure
    d.poly([(0, 0), (318, 0), (308, 96), (0, 96)], "rock_dark", seed=(154, 48))
    d.poly([(418, 0), (736, 0), (736, 96), (428, 96)], "rock_dark", seed=(576, 48))
    # Rising mist column from chasm through ceiling fissure
    d.poly([(316, 0), (420, 0), (446, 316), (290, 316)], "mist_light", seed=(368, 160))
    uvc.mist_band(d, 278, amp=14, color="mist_mid")
    # Wide stone path curving around chasm
    d.poly([(0, 290), (220, 296), (250, 400), (0, 400)], "rock_mid", seed=(116, 344))
    d.poly([(494, 294), (736, 286), (736, 400), (470, 400)], "rock_mid", seed=(610, 344))
    return d


def draw_loc_alcove() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=84, floor_y=320)
    # Northwest path
    uvc.arch_opening(d, 198, 316, 98, 146, color="rock_deep")
    # Very tight east tunnel with eerie green glow
    d.poly([(498, 212), (558, 212), (558, 292), (498, 292)], "plover_dark", seed=(528, 252))
    d.poly([(512, 226), (546, 226), (546, 278), (512, 278)], "plover_light", seed=(529, 252))
    uvc.stalactite(d, 356, 78, 32, 74)
    return d


def draw_loc_plover() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="plover_dark")
    _cave_frame(
        d,
        ceiling_y=82,
        floor_y=320,
        wall_color="plover_mid",
        floor_color="plover_light",
        ceil_color="plover_dark",
    )
    # Narrow west tunnel
    d.poly([(146, 208), (206, 208), (206, 294), (146, 294)], "plover_dark", seed=(176, 250))
    # Dark northeast corridor
    uvc.arch_opening(d, 558, 316, 96, 144, color="void_deep")
    uvc.stalactite(d, 312, 78, 26, 62, color="plover_mid")
    uvc.stalactite(d, 424, 80, 28, 66, color="plover_mid")
    return d


def draw_loc_darkroom() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_deep")
    _cave_frame(
        d,
        ceiling_y=88,
        floor_y=318,
        wall_color="rock_dark",
        floor_color="rock_mid",
        ceil_color="rock_deep",
    )
    # South corridor entrance
    uvc.arch_opening(d, 368, 318, 108, 148, color="void_deep")
    # Wall-carved inscription niche (not the movable tablet object)
    d.poly([(178, 152), (254, 152), (254, 240), (178, 240)], "rock_mid", seed=(216, 196))
    d.line("M 192 174 L 240 174 M 192 196 L 236 196 M 192 218 L 226 218", detail=True)
    return d


def draw_loc_arched() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=76, floor_y=322)
    # Arched hall ribs
    uvc.arch_opening(d, 368, 322, 230, 208, color="rock_light")
    uvc.arch_opening(d, 368, 322, 166, 168, color="rock_mid")
    # Blocked coral-filled passage
    d.poly([(308, 206), (428, 206), (436, 322), (300, 322)], "orange_mid", seed=(368, 264))
    uvc.boulder(d, 314, 262, 68, 56, "orange_light")
    uvc.boulder(d, 372, 256, 64, 62, "orange_dark")
    return d


def draw_loc_shellroom() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=84, floor_y=318, wall_color="rock_light", floor_color="rock_mid")
    # Upward and downward passages
    d.poly([(144, 68), (242, 68), (226, 210), (156, 210)], "rock_deep", seed=(192, 138))
    d.poly([(500, 254), (602, 254), (620, 360), (484, 360)], "void_deep", seed=(552, 306))
    # Embedded fossil shell shapes in sedimentary wall
    d.poly([(316, 168), (356, 152), (372, 188), (330, 198)], "orange_light", seed=(344, 176))
    d.poly([(404, 184), (448, 172), (456, 208), (414, 214)], "orange_light", seed=(430, 194))
    d.line("M 278 134 L 468 134 M 274 224 L 474 224", detail=True)
    return d


def draw_loc_sloping1() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    # Long sloping corridor with ragged sharp walls
    d.poly([(0, 0), (736, 0), (736, 148), (420, 96), (0, 62)], "rock_deep", seed=(368, 58))
    d.poly([(0, 62), (170, 118), (138, 240), (0, 210)], "rock_mid", seed=(76, 154))
    d.poly([(736, 148), (546, 186), (570, 344), (736, 362)], "rock_mid", seed=(654, 260))
    d.poly([(0, 210), (360, 294), (736, 362), (736, 400), (0, 400)], "rock_light", seed=(300, 336))
    uvc.arch_opening(d, 368, 286, 128, 148, color="void_deep")
    uvc.cracks(d, ["M 182 140 L 224 186", "M 514 188 L 558 232"])
    return d


def draw_loc_culdesac() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=94, floor_y=320)
    # Close blank back rock wall (~8 ft across)
    d.poly([(136, 110), (600, 110), (596, 316), (140, 316)], "rock_mid", seed=(368, 212))
    uvc.cracks(
        d,
        [
            "M 220 146 L 274 210",
            "M 352 134 L 376 236",
            "M 456 166 L 514 224",
        ],
    )
    return d


# ---------------------------------------------------------------------------
# CH_RESERVOIR (11)
# ---------------------------------------------------------------------------


def draw_loc_mirrorcanyon() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    # 25-ft north-south canyon with small high window in each wall
    d.poly([(0, 0), (736, 0), (736, 76), (0, 76)], "rock_deep", seed=(368, 38))
    d.poly([(0, 76), (168, 96), (168, 320), (0, 320)], "rock_mid", seed=(84, 198))
    d.poly([(736, 76), (568, 96), (568, 320), (736, 320)], "rock_mid", seed=(652, 198))
    # Small high windows
    d.poly([(64, 114), (118, 114), (118, 152), (64, 152)], "mist_light", seed=(90, 132))
    d.poly([(618, 114), (672, 114), (672, 152), (618, 152)], "mist_light", seed=(644, 132))
    # Giant suspended two-sided mirror across center of canyon
    d.poly([(244, 92), (492, 92), (492, 276), (244, 276)], "steel", seed=(368, 184))
    d.poly([(260, 108), (476, 108), (476, 260), (260, 260)], "crystal_light", seed=(368, 184))
    # Mist on floor
    d.poly([(0, 300), (736, 300), (736, 400), (0, 400)], "mist_mid", seed=(368, 350))
    uvc.mist_band(d, 318, amp=12, color="mist_light")
    return d


def draw_loc_window2() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="void_deep")
    # Mirror image of LOC_WINDOW1: mist thicker on left side
    d.poly([(0, 0), (736, 0), (736, 110), (0, 110)], "rock_dark", seed=(360, 44))
    d.poly([(0, 310), (736, 310), (736, 400), (0, 400)], "rock_mid", seed=(360, 360))
    # Opposite wall with glowing window on left
    d.poly([(0, 110), (226, 110), (226, 310), (0, 310)], "rock_deep", seed=(112, 210))
    d.poly([(94, 168), (176, 168), (176, 244), (94, 244)], "orange_light", seed=(135, 206))
    # Shadowy figure in opposite window
    d.poly(
        [(124, 244), (126, 208), (134, 192), (142, 208), (144, 244)],
        "ink",
        seed=(134, 222),
        outline=False,
    )
    # Mist thicker on the left side
    d.poly(
        [(0, 236), (196, 228), (346, 250), (366, 316), (0, 316)],
        "mist_light",
        seed=(166, 280),
    )
    uvc.mist_band(d, 274, amp=12, color="mist_mid")
    # Foreground low window frame on right
    d.poly([(580, 118), (736, 108), (736, 312), (580, 312)], "rock_mid", seed=(660, 210))
    d.poly([(404, 278), (580, 268), (580, 312), (404, 312)], "rock_light", seed=(492, 290))
    return d


def draw_loc_reservoir() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    # Ceiling and overhead wall stream
    d.poly([(0, 0), (736, 0), (736, 104), (0, 104)], "rock_deep", seed=(368, 52))
    d.poly([(0, 104), (168, 112), (168, 304), (0, 304)], "rock_mid", seed=(84, 204))
    # Wall stream 10 ft overhead
    uvc.water_ribbon(
        d,
        "M 118 134 L 220 134 L 244 268 L 194 268 Z",
        seed=(182, 200),
        color="water_light",
    )
    # Large underground reservoir water + opaque mist cloud
    d.poly([(168, 258), (736, 258), (736, 400), (168, 400)], "water_dark", seed=(452, 328))
    d.poly([(0, 298), (254, 298), (288, 400), (0, 400)], "rock_light", seed=(134, 348))
    d.poly([(246, 168), (684, 154), (712, 256), (222, 256)], "mist_light", seed=(468, 206))
    uvc.mist_band(d, 240, amp=12, color="mist_mid")
    return d


def draw_loc_resbottom() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="water_dark")
    # Walls of water held back on both left and right sides
    d.poly([(0, 0), (736, 0), (736, 82), (0, 82)], "rock_deep", seed=(368, 40))
    d.poly([(0, 82), (242, 92), (218, 336), (0, 344)], "water_mid", seed=(118, 212))
    d.poly([(736, 82), (494, 92), (518, 336), (736, 344)], "water_mid", seed=(618, 212))
    # Dry stone bottom corridor between water walls
    d.poly([(218, 324), (518, 324), (554, 400), (182, 400)], "rock_light", seed=(368, 362))
    d.line("M 64 140 L 64 276 M 136 126 L 136 294", detail=True)
    d.line("M 600 126 L 600 294 M 672 140 L 672 276", detail=True)
    return d


def draw_loc_resnorth() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=84, floor_y=292)
    # Steep northwest passage
    uvc.arch_opening(d, 198, 290, 96, 148, color="void_deep")
    # Reservoir water edge on south/right
    d.poly([(312, 286), (736, 286), (736, 400), (264, 400)], "water_mid", seed=(500, 344))
    uvc.mist_band(d, 268, amp=10, color="mist_light")
    return d


def draw_loc_treacherous() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    # Steep jagged rocky passage
    d.poly([(0, 0), (736, 0), (736, 128), (370, 82), (0, 56)], "rock_deep", seed=(368, 44))
    d.poly([(0, 178), (288, 256), (736, 346), (736, 400), (0, 400)], "rock_mid", seed=(280, 320))
    uvc.boulder(d, 134, 206, 98, 68, "rock_light")
    uvc.boulder(d, 304, 248, 106, 72, "rock_light")
    uvc.boulder(d, 488, 294, 112, 74, "rock_light")
    uvc.stalactite(d, 224, 68, 30, 78)
    uvc.stalactite(d, 512, 92, 34, 86)
    return d


def draw_loc_steep() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    # Steep widening incline
    d.poly([(0, 0), (736, 0), (736, 102), (370, 74), (0, 98)], "rock_deep", seed=(368, 44))
    d.poly([(0, 98), (168, 138), (120, 320), (0, 346)], "rock_mid", seed=(74, 222))
    d.poly([(736, 102), (568, 138), (616, 320), (736, 346)], "rock_mid", seed=(662, 222))
    d.poly([(118, 308), (368, 240), (618, 308), (736, 400), (0, 400)], "rock_light", seed=(368, 338))
    uvc.stone_steps(d, 252, 292, 368, 248, 5, color="rock_mid")
    return d


def draw_loc_cliffbase() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    # Near-vertical cliff face with slim footholds
    d.poly([(0, 0), (736, 0), (736, 74), (0, 74)], "rock_deep", seed=(368, 37))
    d.poly([(188, 74), (564, 74), (596, 326), (156, 326)], "rock_mid", seed=(376, 200))
    d.poly([(0, 322), (736, 322), (736, 400), (0, 400)], "rock_light", seed=(368, 360))
    # Foothold ledges
    d.poly([(290, 274), (356, 274), (356, 292), (290, 292)], "rock_light", seed=(322, 282))
    d.poly([(364, 224), (428, 224), (428, 242), (364, 242)], "rock_light", seed=(396, 232))
    d.poly([(310, 168), (376, 168), (376, 186), (310, 186)], "rock_light", seed=(342, 176))
    return d


def draw_loc_clifface() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="void_deep")
    # Mid-climb on sheer vertical cliff face
    d.poly([(0, 0), (496, 0), (476, 400), (0, 400)], "rock_mid", seed=(240, 200))
    d.poly([(308, 228), (446, 228), (446, 258), (308, 258)], "rock_light", seed=(376, 242))
    d.poly([(230, 128), (368, 128), (368, 158), (230, 158)], "rock_light", seed=(298, 142))
    uvc.cracks(d, ["M 140 78 L 210 162", "M 218 274 L 294 344"])
    uvc.mist_band(d, 354, amp=12, color="mist_light")
    return d


def draw_loc_cliffledge() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="void_deep")
    # Small ledge atop cliff with low northeast crawlway
    d.poly([(0, 0), (736, 0), (736, 108), (0, 108)], "rock_deep", seed=(368, 54))
    d.poly([(358, 108), (736, 108), (736, 304), (358, 304)], "rock_mid", seed=(546, 206))
    # Low northeast crawlway
    d.poly([(468, 222), (566, 222), (566, 294), (468, 294)], "void_deep", seed=(516, 258))
    # Ledge floor overlooking drop on left
    d.poly([(238, 292), (736, 292), (736, 400), (206, 400)], "rock_light", seed=(472, 346))
    uvc.mist_band(d, 338, amp=12, color="mist_mid")
    return d


def draw_loc_reachdead() -> uvc.UndergroundDrawing:
    d = uvc.UndergroundDrawing(backdrop_color="rock_dark")
    _cave_frame(d, ceiling_y=92, floor_y=320)
    d.poly([(148, 114), (588, 114), (582, 316), (154, 316)], "rock_deep", seed=(368, 214))
    uvc.boulder(d, 232, 268, 120, 64, "rock_mid")
    uvc.boulder(d, 382, 274, 134, 60, "rock_light")
    return d


SCENES: dict[str, callable] = {
    # CH_Y2_WINDOWS (7)
    "LOC_Y2": draw_loc_y2,
    "LOC_JUMBLE": draw_loc_jumble,
    "LOC_WINDOW1": draw_loc_window1,
    "LOC_BROKEN": draw_loc_broken,
    "LOC_SMALLPITBRINK": draw_loc_smallpitbrink,
    "LOC_SMALLPIT": draw_loc_smallpit,
    "LOC_DUSTY": draw_loc_dusty,
    # CH_ORIENTAL_PLOVER (11)
    "LOC_INCLINE": draw_loc_incline,
    "LOC_SOFTROOM": draw_loc_softroom,
    "LOC_ORIENTAL": draw_loc_oriental,
    "LOC_MISTY": draw_loc_misty,
    "LOC_ALCOVE": draw_loc_alcove,
    "LOC_PLOVER": draw_loc_plover,
    "LOC_DARKROOM": draw_loc_darkroom,
    "LOC_ARCHED": draw_loc_arched,
    "LOC_SHELLROOM": draw_loc_shellroom,
    "LOC_SLOPING1": draw_loc_sloping1,
    "LOC_CULDESAC": draw_loc_culdesac,
    # CH_RESERVOIR (11)
    "LOC_MIRRORCANYON": draw_loc_mirrorcanyon,
    "LOC_WINDOW2": draw_loc_window2,
    "LOC_RESERVOIR": draw_loc_reservoir,
    "LOC_RESBOTTOM": draw_loc_resbottom,
    "LOC_RESNORTH": draw_loc_resnorth,
    "LOC_TREACHEROUS": draw_loc_treacherous,
    "LOC_STEEP": draw_loc_steep,
    "LOC_CLIFFBASE": draw_loc_cliffbase,
    "LOC_CLIFFACE": draw_loc_clifface,
    "LOC_CLIFFLEDGE": draw_loc_cliffledge,
    "LOC_REACHDEAD": draw_loc_reachdead,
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
    print(f"CAR-ART-009: {action} {len(SCENES)} Batch 3 vector scenes in {OUT_DIR}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
