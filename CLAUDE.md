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
- Roku app: v1.1 tested on Alok's TV (art, credit and QR work, QR scan opens the page). v2 (build 3) adds the launch signal, splash screens and honest sample art whose QR opens the sign-up page; v2 not yet tested on the TV. Lints clean with brighterscript.
- Page: renders fine on a phone. `CONFIG.contactEmail` is set to a project-only iCloud Hide My Email alias (Alok's real address stays private; never put it in the repo). Payment links are still empty until he makes them.
- GitHub Pages is live.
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

## Roku public review (decided: go for the public Channel Store, not beta)
- Sources: developer.roku.com certification criteria and publishing guide. Package limit 4 MB, launch within 15 s with a launch signal, splash in 1920x1080 and 1280x720, version raised each build.
- Biggest open risk: criterion 5.3 says apps may not direct users to exit the app to purchase. A QR that opens an artist's shop could be read that way. Sample art therefore points the QR at our sign-up page. Real artist QRs should open a portfolio or about page, not a checkout. Unconfirmed how Roku reviewers judge this.
- Open risk: deep linking text says all media types, but Roku's deep linking guide says public apps with video content. App has no video. Static Analysis in the dashboard will show.
- App name must identify the company; "TV Gallery" alone may need a company or brand suffix. Alok decides.
- Store assets and the step list are in `store-assets/`. Phone numbers and personal contacts go only in the Roku dashboard, never in the repo.
