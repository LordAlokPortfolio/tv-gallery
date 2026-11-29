# TV Gallery: project context for Claude Code

## What this is
A free Roku app that shows paying artists' work full screen on TVs, with the artist's name and a small QR code to the artist's own store. Viewers pay nothing and are never asked to buy in the app. Artists pay a small yearly fee for a place in the rotation. First target artist: Cosmic Background (astrophotography), then nature and ocean artists.

## Repo layout
- `index.html`: artist sign-up page (static, goes live on GitHub Pages at https://lordalokportfolio.github.io/tv-gallery/). Settings are in the `CONFIG` object at the bottom.
- `playlist.json`, `art/`, `qr/`: the hosted list the Roku app reads, plus demo art and QR codes. Demo content is original and generated.
- `roku-app/`: BrightScript and SceneGraph source. Zip the CONTENTS of this folder (manifest at the zip root) and sideload with "Replace with zip".
- `tools/make_playlist.py`: turns `tools/artists.json` into `playlist.json` and QR PNGs. `tools/make_demo.py` regenerates the demo art.

## Decisions already made (do not reopen without asking)
- Viewers never pay in the app. Roku requires Roku Pay for paid content and forbids steering customers to other billing, so the QR only opens the artist's own page.
- Artists pay outside Roku (Stripe or PayPal link). Minimum 5 images per artist. Founding artists: first year free, price locked after. Planned prices: CA$19/year up to 10 pieces, CA$39/year up to 50 (guesses, editable in `CONFIG`).
- Equal screen time per artist (round robin in `PlaylistTask.brs`).
- Show preview-size images only, chosen by the artist, no download links.
- Roku screensavers cannot play video or audio and need the viewer to pick them in settings, so v1 is a normal app, not a screensaver.
- No Pexels in anything public (API terms). Filler art should be public domain (museum open-access, NASA); check credit rules.
- Fair-terms promise on the page is a commitment: one price, cancel any time, 14-day renewal reminder (must be set up in the payment tool), artist keeps ownership, 24-hour takedown.
- The QR link should be a short link with click counts, since there is no scan counter yet.

## Status
- Roku app: lints clean with brighterscript. NOT yet tested on a real TV.
- Page: renders fine on a phone. `CONFIG.contactEmail` is set to a project-only iCloud Hide My Email alias (Alok's real address stays private; never put it in the repo). Payment links are still empty until he makes them.
- GitHub Pages is not confirmed on yet.
- Written, not lawyer-checked: `privacy.html` and `terms.html` (Roku will want a privacy policy URL for a public release). Terms include a refund of unused time if the service shuts down: Alok has not confirmed that choice.
- Not built yet: artist dashboard, auto-expiry, intake automation.

## Rules for working here
- Never put keys, passwords or personal data in this repo or in the Roku zip. Anyone can open a Roku zip.
- Do not use any real artist's images before they agree.
- Do not delete files. Confirm with Alok before any step that could be hard to undo or is around a 50% risk.
- Do not message artists for him. Canadian anti-spam rules (CASL) apply to outreach.

## How Alok likes to work
- He builds through Claude, mostly from an iPhone. Explain in simple words (ELI5).
- Ask questions in yes/no form.
- No em dashes.
- Tag factual claims [Certain], [Likely] or [Guessing]. Say "I don't know" rather than fake confidence.
- Before coding: state assumptions and the expected outcome. Make surgical changes only, and name anything out of scope instead of touching it.
- If an idea is weak, say so in the first sentence.
