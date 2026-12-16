"""Deterministic vector art generator for the Metal + Brass Lamp splash screen.

Uses the approved CAR-ART-002-experimental-v1 LINE/FILL format and
build_loc_start.py's exact quadratic flattener and interior() raster validator.
"""
from pathlib import Path
import argparse
import hashlib
import importlib.util
import json
import struct
import sys

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "07_godot_open_adventure/godot/data/vector_ui"


def _load_compiler():
    spec = importlib.util.spec_from_file_location(
        "approved_geometry",
        ROOT / "07_godot_open_adventure/godot/experiments/vector_playback/build_loc_start.py",
    )
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


compiler = _load_compiler()


class LampDrawing:
    def __init__(self, ink: str, background: str = "#1b211d") -> None:
        self.ink = ink
        self.background = background
        self.fills = []
        self.strokes = []

    def region(self, d: str, color: str, hint: tuple[float, float], outline: bool = True, detail: bool = False) -> None:
        self.fills.append((d, color, hint))
        if outline:
            self.line(d, detail)

    def line(self, d: str, detail: bool = False) -> None:
        self.strokes.append((d, "detail" if detail else "contour"))


def _add_lamp_chassis(d: LampDrawing, glass_color: str) -> None:
    # Top carrying ring
    d.line("M352,88 Q368,62 384,88", False)
    d.line("M358,92 Q368,72 378,92", True)

    # Domed brass cap
    d.region(
        "M324,132 Q324,96 368,94 Q412,96 412,132 Z",
        "#9e7a43",
        (368, 114),
    )
    # Upper collar rim
    d.region(
        "M312,132 H424 L416,148 H320 Z",
        "#6e542e",
        (368, 140),
    )

    # Glass globe
    d.region(
        "M320,148 H416 Q434,202 414,264 H322 Q302,202 320,148 Z",
        glass_color,
        (368, 206),
    )

    # Lower collar rim
    d.region(
        "M314,264 H422 L430,282 H306 Z",
        "#6e542e",
        (368, 273),
    )

    # Flared oil reservoir
    d.region(
        "M306,282 H430 Q446,312 436,330 H300 Q290,312 306,282 Z",
        "#8a6838",
        (368, 306),
    )

    # Pedestal foot
    d.region(
        "M294,330 H442 L450,348 H286 Z",
        "#594323",
        (368, 339),
    )

    # Protective cage vertical ribs & side guards
    d.line("M334,148 Q322,206 336,264", True)
    d.line("M402,148 Q414,206 400,264", True)
    d.line("M312,140 Q288,204 306,274", False)
    d.line("M424,140 Q448,204 430,274", False)

    # Wick holder inside globe
    d.region(
        "M358,250 H378 L382,264 H354 Z",
        "#4d3a1f",
        (368, 257),
    )

    # Subtle brass highlights on reservoir and foot
    d.line("M320,296 H416 M304,339 H432", True)


def build_lamp_off() -> LampDrawing:
    d = LampDrawing(ink="#e5c16c")
    _add_lamp_chassis(d, glass_color="#232a25")
    # Unlit wick tip & subtle glass sheen
    d.line("M368,250 V236", True)
    d.line("M338,168 Q332,196 338,224", True)
    return d


def build_lamp_lit() -> LampDrawing:
    d = LampDrawing(ink="#f5dfa0")
    # Soft concentric ambient glow polygons behind the lantern (no contour stroke)
    d.region(
        "M238,208 Q238,104 368,104 Q498,104 498,208 Q498,312 368,312 Q238,312 238,208 Z",
        "#283024",
        (264, 208),
        outline=False,
    )
    d.region(
        "M278,208 Q278,128 368,128 Q458,128 458,208 Q458,286 368,286 Q278,286 278,208 Z",
        "#3f4224",
        (294, 208),
        outline=False,
    )
    _add_lamp_chassis(d, glass_color="#f3cf6d")
    # Outer and inner flame teardrop inside globe
    d.region(
        "M368,176 Q388,206 382,238 Q368,248 354,238 Q348,206 368,176 Z",
        "#f7b944",
        (368, 218),
    )
    d.region(
        "M368,192 Q378,212 374,234 Q368,240 362,234 Q358,212 368,192 Z",
        "#fff6d1",
        (368, 220),
        outline=False,
    )
    # Clean solar-line light rays radiating outward
    for ray in [
        "M284,206 H244",
        "M452,206 H492",
        "M292,162 L258,140",
        "M444,162 L478,140",
        "M292,250 L258,272",
        "M444,250 L478,272",
    ]:
        d.line(ray, True)
    return d


SCENES = {
    "METAL_LAMP_OFF": (build_lamp_off, dict(contour=0.75, detail=0.35, fill=0.45)),
    "METAL_LAMP_LIT": (build_lamp_lit, dict(contour=0.20, detail=0.20, fill=0.25)),
}


def compile_scene(scene_id: str, d: LampDrawing, seconds: dict) -> dict:
    regions = []
    for i, (path, color, hint) in enumerate(d.fills):
        (polygon,) = compiler.paths(path)
        cells = compiler.interior(polygon)
        assert cells and polygon[0] == polygon[-1], (scene_id, i)
        cell = min(cells, key=lambda n: ((n % 736 + 0.5 - hint[0]) ** 2 + (n // 736 + 0.5 - hint[1]) ** 2, n))
        regions.append(
            dict(
                id=f"region_{i:02}",
                polygon=polygon,
                color=color,
                source_seed=list(hint),
                seed=[cell % 736, cell // 736],
                raster_area=len(cells),
                mask_sha256=hashlib.sha256(b"".join(struct.pack("<i", n) for n in cells)).hexdigest(),
            )
        )
    lines = []
    for path, phase in d.strokes:
        for polyline in compiler.paths(path):
            if len(polyline) > 1:
                lines.append(dict(points=polyline, phase=phase, width=1.4 if phase == "detail" else 2.6))
    assert all(0 <= x <= 736 and 0 <= y <= 400 for line in lines for x, y in line["points"]), scene_id
    return dict(
        format="CAR-ART-002-experimental-v1",
        room=scene_id,
        grid=[736, 400],
        provenance="Original CAR-UI-002 / Metal Brass Lamp Splash (Dirección C — Línea solar).",
        background=d.background,
        ink=d.ink,
        seconds=seconds,
        lines=lines,
        regions=regions,
    )


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    if not args.check:
        OUT.mkdir(parents=True, exist_ok=True)
    for scene_id, (builder, seconds) in SCENES.items():
        data = compile_scene(scene_id, builder(), seconds)
        text = json.dumps(data, ensure_ascii=False, indent=2) + "\n"
        path = OUT / f"{scene_id.lower()}.json"
        if args.check:
            assert path.read_text(encoding="utf-8") == text, f"Generated splash art drift: {path}"
        else:
            path.write_text(text, encoding="utf-8")
        print(f"{scene_id}: {len(data['lines'])} paths / {len(data['regions'])} regions")
    print("PASS: Metal lamp splash art " + ("deterministic" if args.check else "compiled"))


if __name__ == "__main__":
    main()
