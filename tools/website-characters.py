#!/usr/bin/env python3
"""Writes website/characters.js and website/icon.svg from the app's own drawings, phrases and colors.

Run it from anywhere after a change to Mood.swift or CharacterArt+Moods.swift:

    python3 tools/website-characters.py

To take the drawings from another checkout of the app, give its folder as the argument.
"""
import json
import re
import sys
from math import cos, pi, sin
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
APP = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT
MOOD = (APP / "MyMoods/Model/Mood.swift").read_text()
ART = (APP / "MyMoods/Characters/CharacterArt+Moods.swift").read_text()
VIEW = (APP / "MyMoods/Characters/CharacterView.swift").read_text()
INK = {".body": "var(--body)", ".black": "#000", ".white": "#fff"}


def number(value):
    return f"{round(value, 3) + 0:.3f}".rstrip("0").rstrip(".")


def join(*values):
    return " ".join(map(number, values))


def wave(x, y, radius, depth, count):
    """The same circle with a swinging edge as wave() in CharacterArt.swift."""
    steps = int(count) * 4
    step = 2 * pi / steps

    def edge(index):
        angle, swing = index * step - pi / 2, index * step * count
        reach, slope = radius + depth * cos(swing), -depth * count * sin(swing)
        return (x + reach * cos(angle), y + reach * sin(angle),
                (slope * cos(angle) - reach * sin(angle)) * step / 3,
                (slope * sin(angle) + reach * cos(angle)) * step / 3)

    data = f"M{join(*edge(0)[:2])}"
    for index in range(steps):
        (ax, ay, adx, ady), (bx, by, bdx, bdy) = edge(index), edge(index + 1)
        data += f"C{join(ax + adx, ay + ady, bx - bdx, by - bdy, bx, by)}"
    return data + "Z"


def path_data(swift):
    """Turns the calls on a SwiftUI path into the data of an SVG path."""
    data = ""
    for name, arguments in re.findall(r"p\.(\w+)\(([^)]*)\)", swift):
        v = [float(a.split(":")[-1]) for a in arguments.split(",")] if arguments.strip() else []
        if name in ("move", "line", "quad", "curve"):
            data += {"move": "M", "line": "L", "quad": "Q", "curve": "C"}[name] + join(*v)
        elif name == "closeSubpath":
            data += "Z"
        elif name == "circle":
            x, y, r = v
            data += f"M{join(x - r, y)}a{join(r, r)} 0 1 1 {join(2 * r, 0)}a{join(r, r)} 0 1 1 {join(-2 * r, 0)}Z"
        elif name == "pill":
            x, y, w, h = v
            r = min(w, h) / 2
            corner = f"a{join(r, r)} 0 0 1 "
            data += (f"M{join(x + r, y)}h{number(w - 2 * r)}{corner}{join(r, r)}v{number(h - 2 * r)}{corner}{join(-r, r)}"
                     f"h{number(2 * r - w)}{corner}{join(-r, -r)}v{number(2 * r - h)}{corner}{join(r, -r)}Z")
        elif name == "wave":
            data += wave(*v)
        else:
            raise SystemExit(f"Unknown path call: {name}")
    return data


def layers(swift):
    svg = ""
    for arguments, body in re.findall(r"Layer\(([^)]*)\) \{ p in(.*?)\n            \}", swift, re.S):
        a = dict(part.strip().split(": ") for part in arguments.split(","))
        svg += f'<path fill="{INK[a["fill"]] if "fill" in a else "none"}"'
        if "stroke" in a:
            svg += f' stroke="{INK[a["stroke"]]}" stroke-width="{a["width"]}"'
        if "turned" in a:
            svg += f' transform="rotate({a["turned"]} 50 50)"'
        svg += f' d="{path_data(body)}"/>'
    return svg


names = [name for line in re.findall(r"^    case ([\w, ]+)$", MOOD, re.M) for name in line.split(", ")]
phrases = dict(re.findall(r'case \.(\w+): "([^"]+)"', MOOD))
colors = dict(re.findall(r"case \.(\w+): 0x([0-9A-F]{6})", MOOD))
corners = {name: (int(x), int(y))
           for cases, x, y in re.findall(r"case ([.\w, ]+): CGPoint\(x: (\d+), y: (\d+)\)", VIEW)
           for name in re.findall(r"\w+", cases)}

moods = []
for index, name in enumerate(names):
    drawing = re.search(rf"static let mood{index} = CharacterArt\((.*?)\n    \)", ART, re.S)[1]
    body, face = drawing.split("face: [")
    moods.append({"phrase": phrases[name], "color": f"#{colors[name]}", "face": layers(face),
                  "body": layers(body), "corner": corners[name]})
assert len(moods) == 11 and all(m["body"] and m["face"] for m in moods)

rows = ",\n".join("  " + json.dumps(mood, ensure_ascii=False) for mood in moods)
(ROOT / "website/characters.js").write_text(
    "// Made by tools/website-characters.py from the app's drawings. Do not edit.\n"
    f"const MOODS = [\n{rows}\n];\n")
heart = moods[8]
(ROOT / "website/icon.svg").write_text(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" stroke-linecap="round" stroke-linejoin="round">'
    + (heart["body"] + heart["face"]).replace("var(--body)", heart["color"]) + "</svg>\n")
print(f"Wrote {len(moods)} characters to website/characters.js")
