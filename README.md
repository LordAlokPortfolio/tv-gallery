# TV Gallery

TV Gallery is a small Roku app that puts artists' work on the TV, full screen, one piece at a time. Each piece shows the artist's name and a small QR code. If you like what you see, point your phone camera at the TV and you land on the artist's own page, where they sell their work however they like.

Watching is free. The artists pay a small yearly fee to be in the rotation, and the app takes no money from viewers at all.

This is an early project. The app has not been tried on a real TV yet, and nobody has signed up so far.

## How it works

**For someone watching:** open the app and art appears. There is nothing to sign in to and nothing to buy.

**For an artist:** they fill in the sign-up page, pick at least five pieces they are happy to show, and pay once a year. Every artist gets the same amount of screen time.

**Behind the scenes:** the app reads one list (`playlist.json`) that sits on the internet. When an artist is added to that list, the app picks them up within about six hours. No new version of the app is needed.

## What is in this folder

| Folder or file | What it is |
| --- | --- |
| `index.html` | The sign-up page for artists. |
| `roku-app/` | The code for the Roku app. |
| `tools/` | A small script that builds the list and the QR codes from a list of artists. |
| `playlist.json`, `art/`, `qr/` | The live list, and the demo pictures and QR codes that go with it. The demo art is made up and belongs to nobody. |
| `CLAUDE.md` | Notes on the decisions made so far, written for Claude Code. |

## Putting the sign-up page online

The page is plain HTML, so GitHub can host it for free. In this repo's settings, open Pages and choose the `main` branch with the root folder. After a minute or so the page appears at `https://lordalokportfolio.github.io/tv-gallery/`.

Before you share that link, open `index.html` and fill in the settings block near the bottom. The most important one is your email address, because that is where applications arrive. The payment links can be added when you have them.

## Adding an artist

1. Get their agreement, and the preview-size pictures they want shown.
2. Put the pictures in the `art/` folder.
3. Add them to `tools/artists.json`, with the page their QR code should open.
4. Run `python3 tools/make_playlist.py tools/artists.json https://lordalokportfolio.github.io/tv-gallery .`
5. Commit and push. The app will pick up the change on its own.

For the QR code, use a short link from a link-shortener account. It counts the clicks, which is how an artist can see how many people scanned their code.

## Trying the app on your own Roku

You need a Roku with developer mode turned on. Put the contents of `roku-app/` into a zip file, with the file called `manifest` at the very top level of the zip, then upload it on the Roku's developer web page using "Replace with zip". Replacing the app this way removes whatever test app was installed before it.

Letting other people install it means publishing it in the Roku Channel Store, which includes a review by Roku. The privacy page (`privacy.html`) and artist terms (`terms.html`) are written, but they are plain-language drafts, so have them checked before charging real money. A beta install with an access code skips the full review.

## A few rules we are keeping

- Show small preview pictures only, never full-size files, and only the pieces the artist picked.
- Never put passwords or keys anywhere in this repo. Anyone can open a Roku app's zip file and read it.
- Don't use any artist's work before they have said yes.
- Don't use Pexels pictures in anything public. Their terms don't allow it for an app like this.

## Not built yet

A place where artists can log in and see their scan counts, automatic removal when someone's year runs out, and a faster way to take in new artists. For now those are done by hand, which is fine for the first handful of artists.
