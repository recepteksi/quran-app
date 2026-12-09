"""Writes every app icon from the owner's design, tool/brand/app_icon_master.png (Pillow).

The master: a gold onion dome with a crescent and an open Quran on a rahle, on flat navy.
Run: python3 tool/brand/make_icons.py
Writes: tool/brand/play_icon_512.png (Play Store), the Android mipmaps (legacy, adaptive
foreground on the master's navy, themed monochrome from the gold; lossless WebP), web icons and the macOS
app icon set,
the iOS app icon set.
"""
import os
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
RES = os.path.join(ROOT, "android/app/src/main/res")

master = Image.open(os.path.join(HERE, "app_icon_master.png")).convert("RGB")
ground = master.getpixel((5, 5))  # the flat navy around the emblem


def save(img, *parts, **kw):
    path = os.path.join(*parts)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path, **kw)


def square(n):
    return master.resize((n, n), Image.LANCZOS)


def gold_mask(img):
    """Alpha from how gold a pixel is (red well above blue); navy goes clear."""
    px = img.load()
    m = Image.new("L", img.size, 0)
    mp = m.load()
    for y in range(img.height):
        for x in range(img.width):
            r, _, b = px[x, y]
            mp[x, y] = max(0, min(255, (r - b - 20) * 255 // 100))
    return m


save(square(512), HERE, "play_icon_512.png")

# The emblem spans ~79% of the master; inside the adaptive icon's 66dp safe zone it may
# take 64dp, so the master is drawn 81dp wide on the 108dp canvas, centred. Its navy covers
# the whole visible 72dp area; the background layer is the same navy.
ADAPTIVE = 81 / 108
# Android mipmaps are lossless WebP: the same pixels as PNG, about a third smaller.
WEBP = {"lossless": True, "quality": 100, "method": 6}
mono_master = Image.new("RGBA", master.size, (255, 255, 255, 0))
mono_master.putalpha(gold_mask(master))

for dpi, scale in {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}.items():
    save(square(round(48 * scale)), RES, f"mipmap-{dpi}", "ic_launcher.webp", **WEBP)
    c = round(108 * scale)
    n = round(c * ADAPTIVE)
    at = ((c - n) // 2, (c - n) // 2)
    fg = Image.new("RGBA", (c, c), (0, 0, 0, 0))
    fg.paste(square(n), at)
    save(fg, RES, f"mipmap-{dpi}", "ic_launcher_foreground.webp", **WEBP)
    mono = Image.new("RGBA", (c, c), (0, 0, 0, 0))
    mono.paste(mono_master.resize((n, n), Image.LANCZOS), at)
    save(mono, RES, f"mipmap-{dpi}", "ic_launcher_monochrome.webp", **WEBP)

with open(os.path.join(RES, "values", "colors.xml"), "w") as fh:
    fh.write('<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
             '    <color name="icon_background">#%02X%02X%02X</color>\n'
             '    <!-- The splash: the icon\'s navy, then the app\'s own background behind Flutter. -->\n'
             '    <color name="splash_background">#%02X%02X%02X</color>\n'
             '    <color name="app_background">#0E1626</color>\n'
             '</resources>\n' % (ground + ground))
with open(os.path.join(RES, "mipmap-anydpi-v26", "ic_launcher.xml"), "w") as fh:
    fh.write('<?xml version="1.0" encoding="utf-8"?>\n'
             '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
             '    <background android:drawable="@color/icon_background" />\n'
             '    <foreground android:drawable="@mipmap/ic_launcher_foreground" />\n'
             '    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />\n'
             '</adaptive-icon>\n')

WEB = os.path.join(ROOT, "web")
save(square(48), WEB, "favicon.png", optimize=True)
for n in (192, 512):
    for name in (f"Icon-{n}.png", f"Icon-maskable-{n}.png"):
        save(square(n), WEB, "icons", name, optimize=True)

MAC = os.path.join(ROOT, "macos/Runner/Assets.xcassets/AppIcon.appiconset")
for n in (16, 32, 64, 128, 256, 512, 1024):
    save(square(n), MAC, f"app_icon_{n}.png", optimize=True)
IOS = os.path.join(ROOT, "ios/Runner/Assets.xcassets/AppIcon.appiconset")
for pt, scales in ((20, (1, 2, 3)), (29, (1, 2, 3)), (40, (1, 2, 3)), (60, (2, 3)),
                   (76, (1, 2)), (83.5, (2,)), (1024, (1,))):
    for k in scales:
        name = f"Icon-App-{pt:g}x{pt:g}@{k}x.png"
        save(square(round(pt * k)), IOS, name, optimize=True)  # RGB: no alpha, as Apple asks
print("icons written, ground #%02X%02X%02X" % ground)
