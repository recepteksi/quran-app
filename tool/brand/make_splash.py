"""Writes the launch (splash) images from the owner's icon, tool/brand/app_icon_master.png (Pillow).

The splash is the icon's flat navy with the emblem in the middle, so the picture has no edge.
Run: python3 tool/brand/make_splash.py
Writes: android/app/src/main/res/drawable-nodpi/splash_logo.webp (Android before 12; 12+ uses
the adaptive icon) and ios/Runner/Assets.xcassets/LaunchImage.imageset (200 pt).
The navy itself lives in android values/colors.xml (splash_background), the iOS
LaunchScreen.storyboard and web/index.html + manifest.json.
"""
import os
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
master = Image.open(os.path.join(HERE, "app_icon_master.png")).convert("RGB")


def save(n, *parts, **kw):
    path = os.path.join(ROOT, *parts)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    master.resize((n, n), Image.LANCZOS).save(path, **(kw or {"optimize": True}))


# Android: WebP at high quality (shown for a moment, before Android 12 only), a fraction of a PNG.
save(640, "android/app/src/main/res/drawable-nodpi/splash_logo.webp", quality=90, method=6)
LAUNCH = "ios/Runner/Assets.xcassets/LaunchImage.imageset"
save(200, LAUNCH, "LaunchImage.png")
save(400, LAUNCH, "LaunchImage@2x.png")
save(600, LAUNCH, "LaunchImage@3x.png")
print("splash images written")
