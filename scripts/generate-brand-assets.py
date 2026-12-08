"""Generate platform icons with Python standard library; no network dependency."""
import math
import pathlib
import struct
import zlib

ROOT = pathlib.Path(__file__).resolve().parents[1]

def chunk(tag, data):
    return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xffffffff)

def distance_segment(x, y, ax, ay, bx, by):
    dx, dy = bx - ax, by - ay
    t = min(1, max(0, ((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy)))
    return math.hypot(x - ax - t * dx, y - ay - t * dy)

def pixel(x, y):
    forest = (18, 61, 51)
    lime = (221, 245, 173)
    if math.hypot(x - 512, y - 512) <= 310:
        if min(distance_segment(x, y, 356, 516, 464, 624), distance_segment(x, y, 464, 624, 672, 392)) <= 39:
            return forest
        return lime
    if math.hypot(x - 760, y - 270) <= 45:
        return (248, 249, 245)
    return forest

def write_icon(path, size):
    path = ROOT / path
    path.parent.mkdir(parents=True, exist_ok=True)
    data = bytearray()
    for y in range(size):
        data.append(0)
        for x in range(size):
            samples = [pixel((x + sx) * 1024 / size, (y + sy) * 1024 / size) for sx, sy in ((.25,.25),(.75,.25),(.25,.75),(.75,.75))]
            data.extend(sum(s[c] for s in samples) // 4 for c in range(3))
    path.write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", size,size,8,2,0,0,0)) + chunk(b"IDAT", zlib.compress(data)) + chunk(b"IEND", b""))

for density, size in (("mdpi",48),("hdpi",72),("xhdpi",96),("xxhdpi",144),("xxxhdpi",192)):
    write_icon(f"android/app/src/main/res/mipmap-{density}/ic_launcher.png",size)
write_icon("web/favicon.png",32)
for name, size in (("Icon-192.png",192),("Icon-512.png",512),("Icon-maskable-192.png",192),("Icon-maskable-512.png",512)):
    write_icon(f"web/icons/{name}",size)
import json
ios = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
if (ios / "Contents.json").exists():
    for entry in json.loads((ios / "Contents.json").read_text())["images"]:
        if "filename" in entry:
            size = round(float(entry["size"].split("x")[0]) * float(entry["scale"].rstrip("x")))
            write_icon(str((ios / entry["filename"]).relative_to(ROOT)), size)
