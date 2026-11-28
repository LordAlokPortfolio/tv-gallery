"""Turn artists.json into playlist.json plus one QR PNG per artist.

Usage:
    pip install qrcode pillow
    python3 make_playlist.py artists.json https://YOURNAME.github.io/gallery out_folder

Then upload everything in out_folder to the web address you gave (GitHub Pages works).
Put that address + /playlist.json into config.json ("playlist_url") in the Roku app.
Changing the playlist later does not need a new Roku release.

artists.json example:
[
  {"artist": "Name", "link": "https://their-store.example/page",
   "images": [{"title": "Piece one", "file": "name-1.jpg"}]}
]
"link" is what the QR code opens. Use a short link with click counts (for example a
free link-shortener account) so the artist can see scans.
Image files must be 1920x1080 or smaller preview versions the artist agreed to show.
"""
import json
import os
import re
import sys

import qrcode
from PIL import Image

src, base, out = sys.argv[1], sys.argv[2].rstrip("/"), sys.argv[3]
os.makedirs(os.path.join(out, "qr"), exist_ok=True)

with open(src) as f:
    artists = json.load(f)

items = []
for a in artists:
    slug = re.sub(r"[^a-z0-9]+", "-", a["artist"].lower()).strip("-")
    qr = qrcode.QRCode(error_correction=qrcode.constants.ERROR_CORRECT_M, box_size=10, border=2)
    qr.add_data(a["link"])
    qr.make(fit=True)
    img = qr.make_image(fill_color="black", back_color="white").convert("RGB").resize((360, 360), Image.NEAREST)
    img.save(os.path.join(out, "qr", slug + ".png"))
    site = re.sub(r"^https?://", "", a["link"]).rstrip("/")
    for im in a["images"]:
        items.append({
            "artist": a["artist"],
            "title": im.get("title", ""),
            "image": base + "/art/" + im["file"],
            "qr": base + "/qr/" + slug + ".png",
            "site": site,
        })

with open(os.path.join(out, "playlist.json"), "w") as f:
    json.dump({"version": 1, "items": items}, f, indent=2)
print("wrote", len(items), "items for", len(artists), "artists")
