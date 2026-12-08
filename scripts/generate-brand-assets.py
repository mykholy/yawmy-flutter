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

# Keep the native launch screen consistent with the Flutter color system.
import xml.etree.ElementTree as ET

res = ROOT / "android/app/src/main/res"
launch = """<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:drawable="@android:color/transparent"/>
    <item><shape android:shape="rectangle"><solid android:color="#123D33"/></shape></item>
    <item><bitmap android:gravity="center" android:src="@mipmap/ic_launcher"/></item>
</layer-list>
"""
for name in ("drawable", "drawable-v21"):
    directory = res / name
    directory.mkdir(parents=True, exist_ok=True)
    (directory / "launch_background.xml").write_text(launch)

# Android 12+ platform splash API, retaining the generated NormalTheme.
for qualifier in ("values", "values-night"):
    source = res / qualifier / "styles.xml"
    if not source.exists():
        continue
    tree = ET.parse(source)
    style = tree.getroot().find("./style[@name='LaunchTheme']")
    if style is None:
        raise RuntimeError("Missing LaunchTheme")
    for name, value in (
        ("android:windowSplashScreenBackground", "#123D33"),
        ("android:windowSplashScreenAnimatedIcon", "@mipmap/ic_launcher"),
        ("android:windowSplashScreenIconBackgroundColor", "#123D33"),
    ):
        item = style.find(f"./item[@name='{name}']")
        if item is None:
            item = ET.SubElement(style, "item", {"name": name})
        item.text = value
    destination = res / (qualifier + "-v31")
    destination.mkdir(parents=True, exist_ok=True)
    tree.write(destination / "styles.xml", encoding="utf-8", xml_declaration=True)

# iOS launch image and background use generated platform assets.
launch_images = ROOT / "ios/Runner/Assets.xcassets/LaunchImage.imageset"
if (launch_images / "Contents.json").exists():
    for entry in json.loads((launch_images / "Contents.json").read_text())["images"]:
        if "filename" in entry:
            scale = float(entry.get("scale", "1x").rstrip("x"))
            write_icon(str((launch_images / entry["filename"]).relative_to(ROOT)), round(120 * scale))
    storyboard = ROOT / "ios/Runner/Base.lproj/LaunchScreen.storyboard"
    if storyboard.exists():
        tree = ET.parse(storyboard)
        for color in tree.getroot().findall(".//view/color[@key='backgroundColor']"):
            color.attrib.clear()
            color.attrib.update({"key":"backgroundColor","red":str(18/255),"green":str(61/255),"blue":str(51/255),"alpha":"1","colorSpace":"custom","customColorSpace":"sRGB"})
        for image in tree.getroot().findall(".//resources/image[@name='LaunchImage']"):
            image.set("width", "120")
            image.set("height", "120")
        tree.write(storyboard, encoding="utf-8", xml_declaration=True)

manifest = ROOT / "web/manifest.json"
if manifest.exists():
    data = json.loads(manifest.read_text())
    data.update({"name":"Yawmy | يومي","short_name":"Yawmy","theme_color":"#123D33","background_color":"#123D33","description":"Arabic-first offline productivity planner."})
    manifest.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")
