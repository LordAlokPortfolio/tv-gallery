# TV Gallery

A free Roku app that shows artists' work full screen, with the artist's name and a QR code to their own store. Artists pay a small yearly fee to be in the rotation. Viewers pay nothing.

- `index.html`: artist sign-up page (GitHub Pages)
- `roku-app/`: the Roku app source
- `tools/`: playlist builder
- `playlist.json`, `art/`, `qr/`: the hosted list and demo content

See `CLAUDE.md` for decisions, status and rules.

## Go live (Pages)
Repo Settings, Pages, deploy from branch `main`, folder `/ (root)`. The page appears at https://lordalokportfolio.github.io/tv-gallery/

## Update the Roku list
1. Put artists' agreed preview images in `art/`.
2. Edit `tools/artists.json`.
3. Run `python3 tools/make_playlist.py tools/artists.json https://lordalokportfolio.github.io/tv-gallery .`
4. Commit and push. The app refreshes its list every 6 hours.

## Sideload the Roku app
Zip the contents of `roku-app/` (manifest at the zip root), then use "Replace with zip" in the Roku developer installer.
