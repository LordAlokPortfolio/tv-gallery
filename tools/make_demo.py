"""Generate original demo art, demo QR codes, icons and the bundled demo playlist.
Usage: python3 make_demo.py /home/claude/roku-gallery
"""
import json
import os
import random
import sys

import qrcode
from PIL import Image, ImageDraw, ImageFilter

out = sys.argv[1]
for d in ("art", "qr", "images"):
    os.makedirs(os.path.join(out, d), exist_ok=True)

random.seed(7)


def make_art(path, hue_seed):
    rnd = random.Random(hue_seed)
    w, h = 1280, 720
    base = Image.new("RGB", (w, h), (rnd.randint(5, 25), rnd.randint(5, 25), rnd.randint(20, 50)))
    for _ in range(9):
        layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        d = ImageDraw.Draw(layer)
        cx, cy = rnd.randint(0, w), rnd.randint(0, h)
        rx, ry = rnd.randint(120, 420), rnd.randint(80, 260)
        col = (rnd.randint(40, 255), rnd.randint(20, 200), rnd.randint(60, 255), rnd.randint(70, 150))
        d.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=col)
        layer = layer.filter(ImageFilter.GaussianBlur(rnd.randint(40, 90)))
        base = Image.alpha_composite(base.convert("RGBA"), layer).convert("RGB")
    stars = ImageDraw.Draw(base)
    for _ in range(220):
        x, y = rnd.randint(0, w - 1), rnd.randint(0, h - 1)
        r = rnd.choice([0, 0, 0, 1, 1, 2])
        c = rnd.randint(180, 255)
        stars.ellipse([x - r, y - r, x + r, y + r], fill=(c, c, c))
    base.save(path, "JPEG", quality=84)


def make_qr(path, text):
    qr = qrcode.QRCode(error_correction=qrcode.constants.ERROR_CORRECT_M, box_size=10, border=2)
    qr.add_data(text)
    qr.make(fit=True)
    img = qr.make_image(fill_color="black", back_color="white").convert("RGB")
    img = img.resize((360, 360), Image.NEAREST)
    img.save(path, "PNG")


artists = [
    ("Demo Artist A", "example.com/artist-a", "a"),
    ("Demo Artist B", "example.com/artist-b", "b"),
    ("Demo Artist C", "example.com/artist-c", "c"),
]
titles = ["Study in Violet", "Quiet Field", "Night Bloom", "Slow Light", "Ember Drift", "Blue Hour", "Soft Static", "Far Shore", "Glass Garden"]

items = []
n = 0
for name, site, key in artists:
    make_qr(os.path.join(out, "qr", f"{key}.png"), "https://" + site)
    for _ in range(3):
        n += 1
        fn = f"demo{n}.jpg"
        make_art(os.path.join(out, "art", fn), 100 + n)
        items.append({
            "artist": name,
            "title": titles[n - 1],
            "image": f"pkg:/art/{fn}",
            "qr": f"pkg:/qr/{key}.png",
            "site": site,
        })

with open(os.path.join(out, "playlist.json"), "w") as f:
    json.dump({"version": 1, "items": items}, f, indent=2)


def make_icon(path, size):
    w, h = size
    img = Image.new("RGB", size, (14, 16, 28))
    d = ImageDraw.Draw(img)
    m = w // 12
    d.rectangle([m, m, w - m, h - m], outline=(214, 170, 70), width=max(3, w // 70))
    inner = img.crop((m * 2, m * 2, w - m * 2, h - m * 2))
    idr = ImageDraw.Draw(inner)
    iw, ih = inner.size
    for y in range(ih):
        t = y / ih
        idr.line([(0, y), (iw, y)], fill=(int(40 + 90 * t), int(30 + 50 * t), int(110 - 30 * t)))
    idr.ellipse([iw * 0.62, ih * 0.15, iw * 0.82, ih * 0.15 + iw * 0.2], fill=(250, 220, 150))
    img.paste(inner, (m * 2, m * 2))
    img.save(path, "PNG")


make_icon(os.path.join(out, "images", "icon_hd.png"), (336, 210))
make_icon(os.path.join(out, "images", "icon_sd.png"), (248, 140))
print("ok", len(items), "items")
