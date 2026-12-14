"""Shared Direction C (Línea solar) underground vector art compiler & primitives.

Reuses the approved quadratic flattener and rasterizer from
07_godot_open_adventure/godot/experiments/vector_playback/build_loc_start.py.
Python standard library only; verifies 4-connected BFS regions per scene.
"""
from collections import deque
from pathlib import Path
import hashlib
import importlib.util
import struct
import sys

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parents[2]


def _load_compiler():
    path = ROOT / "07_godot_open_adventure/godot/experiments/vector_playback/build_loc_start.py"
    spec = importlib.util.spec_from_file_location("approved_geometry", path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


compiler = _load_compiler()

PALETTE = {
    # Surface / Direction C base
    "paper": "#f8efdc",
    "ink": "#333d37",
    "sky": "#d8e7e2",
    "ground": "#d8bd83",
    "leaf": "#86a875",
    "deep": "#4c7863",
    "brick": "#cd8c64",
    "roof": "#92745a",
    "water": "#66a8ae",
    "steel": "#bdc9ba",
    "light": "#e4bb67",
    # Underground rock
    "rock_light": "#d9d2c3",
    "rock_mid": "#b9b1a1",
    "rock_dark": "#8d887d",
    "rock_deep": "#686660",
    # Orange flowstone
    "orange_light": "#e7c29e",
    "orange_mid": "#d89b6a",
    "orange_dark": "#b8764c",
    # Mist & chasms
    "mist_light": "#edf3f0",
    "mist_mid": "#cfe0dc",
    "mist_dark": "#93adaa",
    # Crystal & mirror
    "crystal_light": "#d6eff0",
    "crystal_mid": "#9fd4d8",
    "crystal_dark": "#5c959b",
    # Green Plover
    "plover_light": "#a8cfa6",
    "plover_mid": "#6ca379",
    "plover_dark": "#3f6b56",
    # Underground water
    "water_light": "#9bc9cc",
    "water_mid": "#66a8ae",
    "water_dark": "#4a858d",
    # Volcano / lava / sulfur
    "lava_light": "#e5a64e",
    "lava_mid": "#d96b43",
    "lava_dark": "#9c4333",
    "sulfur": "#cfc178",
    # Wood / iron / built
    "wood": "#92745a",
    "rust": "#8f5c47",
    "iron": "#737b78",
    # Darkness (PITCH_DARK)
    "void_deep": "#242b27",
    "void_mid": "#333d37",
    "void_soft": "#3e4942",
    "void_edge": "#4e5b53",
}


class UndergroundDrawing:
    """Bounded vector scene builder with full-canvas backdrop."""

    def __init__(self, backdrop_color="rock_dark", background_key="paper", ink_key="ink"):
        self.p = PALETTE
        self.background = PALETTE[background_key]
        self.ink = PALETTE[ink_key]
        self.fills = []
        self.strokes = []
        self.region("M0,0 H736 V400 H0 Z", backdrop_color, (20, 20), outline=False)

    def region(self, d, color, seed=None, outline=True, detail=False):
        self.fills.append((d, self.p[color], seed or (368, 200)))
        if outline:
            self.line(d, detail)

    def line(self, d, detail=False):
        self.strokes.append((d, "detail" if detail else "contour"))

    def poly(self, pts, color, seed=None, outline=True, detail=False):
        d = "M" + " L".join(f"{x},{y}" for x, y in pts) + " Z"
        if seed is None:
            sx = sum(p[0] for p in pts) / len(pts)
            sy = sum(p[1] for p in pts) / len(pts)
            seed = (sx, sy)
        self.region(d, color, seed, outline, detail)


def boulder(d, x, y, w, h, color="rock_mid"):
    d.region(
        f"M{x-w*.5},{y} Q{x-w*.55},{y-h*.65} {x-w*.15},{y-h} "
        f"L{x+w*.25},{y-h*.88} Q{x+w*.54},{y-h*.42} {x+w*.5},{y} Z",
        color,
        (x, y - h * 0.4),
    )
    d.line(f"M{x-w*.26},{y-h*.35} L{x-w*.05},{y-h*.72} L{x+w*.16},{y-h*.6}", True)


def stalactite(d, x, y_top, w, h, color="rock_mid"):
    d.region(
        f"M{x-w*.5},{y_top} L{x-w*.16},{y_top+h*.62} L{x},{y_top+h} "
        f"L{x+w*.18},{y_top+h*.58} L{x+w*.5},{y_top} Z",
        color,
        (x, y_top + h * 0.35),
    )
    d.line(f"M{x-w*.08},{y_top+h*.15} L{x},{y_top+h*.75}", True)


def stalagmite(d, x, y_bot, w, h, color="rock_mid"):
    d.region(
        f"M{x-w*.5},{y_bot} L{x-w*.18},{y_bot-h*.6} L{x},{y_bot-h} "
        f"L{x+w*.16},{y_bot-h*.56} L{x+w*.5},{y_bot} Z",
        color,
        (x, y_bot - h * 0.35),
    )
    d.line(f"M{x+w*.05},{y_bot-h*.15} L{x},{y_bot-h*.72}", True)


def arch_opening(d, cx, y_bot, w, h, color="rock_deep"):
    d.region(
        f"M{cx-w*.5},{y_bot} L{cx-w*.46},{y_bot-h*.62} "
        f"Q{cx},{y_bot-h*1.12} {cx+w*.46},{y_bot-h*.62} L{cx+w*.5},{y_bot} Z",
        color,
        (cx, y_bot - h * 0.45),
    )


def mist_band(d, y, amp=14, color="mist_light"):
    d.region(
        f"M0,{y} Q184,{y-amp} 368,{y+amp*.5} Q552,{y-amp*.8} 736,{y} "
        f"V{min(400, y+38)} Q552,{min(400, y+28)} 368,{min(400, y+42)} "
        f"Q184,{min(400, y+26)} 0,{min(400, y+38)} Z",
        color,
        (368, min(395, y + 16)),
        outline=False,
    )
    d.line(f"M24,{y+12} Q170,{y+2} 310,{y+14} M410,{y+10} Q560,{y+2} 708,{y+13}", True)


def cracks(d, segments):
    for seg in segments:
        d.line(seg, True)


def stone_steps(d, x0, y0, x1, y1, count, color="rock_mid"):
    dx = (x1 - x0) / count
    dy = (y1 - y0) / count
    for i in range(count):
        sx = x0 + i * dx
        sy = y0 + i * dy
        nx = sx + dx
        ny = sy + dy
        y_top = min(sy, ny)
        y_bot = max(sy, ny) + 8
        d.poly([(sx, y_top), (nx, y_top), (nx, y_bot), (sx, y_bot)], color, (sx + dx * 0.5, (y_top + y_bot) * 0.5))


def water_ribbon(d, path_d, seed, color="water_mid"):
    d.region(path_d, color, seed)


def _verify_4_connected(cells, seed_cell):
    cell_set = set(cells)
    if seed_cell not in cell_set:
        return False
    visited = {seed_cell}
    q = deque([seed_cell])
    width, height = compiler.GRID
    while q:
        cur = q.popleft()
        x = cur % width
        y = cur // width
        if x > 0 and (cur - 1) in cell_set and (cur - 1) not in visited:
            visited.add(cur - 1)
            q.append(cur - 1)
        if x + 1 < width and (cur + 1) in cell_set and (cur + 1) not in visited:
            visited.add(cur + 1)
            q.append(cur + 1)
        if y > 0 and (cur - width) in cell_set and (cur - width) not in visited:
            visited.add(cur - width)
            q.append(cur - width)
        if y + 1 < height and (cur + width) in cell_set and (cur + width) not in visited:
            visited.add(cur + width)
            q.append(cur + width)
    return len(visited) == len(cell_set)


def compile_scene(room, drawing, provenance, nudges=None):
    nudge_set = set(nudges or [])
    regions = []
    for i, (path, color, hint) in enumerate(drawing.fills):
        polygon, = compiler.paths(path)
        if i in nudge_set:
            polygon = [[round(x + 0.0625, 5), y] for x, y in polygon]
        cells = compiler.interior(polygon)
        assert cells and polygon[0] == polygon[-1], (room, i)
        seed_cell = min(
            cells,
            key=lambda n: ((n % 736 + 0.5 - hint[0]) ** 2 + (n // 736 + 0.5 - hint[1]) ** 2, n),
        )
        assert _verify_4_connected(cells, seed_cell), (room, i, "disconnected BFS region")
        regions.append(
            dict(
                id=f"region_{i:02}",
                polygon=polygon,
                color=color,
                source_seed=list(hint),
                seed=[seed_cell % 736, seed_cell // 736],
                raster_area=len(cells),
                mask_sha256=hashlib.sha256(b"".join(struct.pack("<i", n) for n in cells)).hexdigest(),
            )
        )
    lines = []
    for path, phase in drawing.strokes:
        for polyline in compiler.paths(path):
            if len(polyline) > 1:
                lines.append(dict(points=polyline, phase=phase, width=1.35 if phase == "detail" else 2.6))
    assert all(0 <= x <= 736 and 0 <= y <= 400 for line in lines for x, y in line["points"]), room
    return dict(
        format="CAR-ART-002-experimental-v1",
        room=room,
        grid=[736, 400],
        provenance=provenance,
        background=drawing.background,
        ink=drawing.ink,
        seconds=dict(contour=1.4, detail=0.7, fill=1.4),
        lines=lines,
        regions=regions,
    )
