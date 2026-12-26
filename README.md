<p align="center">
  <img src="docs/cover.jpg" alt="Lucid: a glass spark with violet rays next to the app name" width="100%">
</p>

# Lucid

Lucid is a quote app for Apple Watch and iPhone. You scroll, and every quote arrives with its own glass figure.

The quote app I used before was plain text on black, and it felt too plain. I kept the black and gave each line an object to go with it: a snail, a key, a sleeping bear.

<p align="center">
  <img src="docs/watch.gif" alt="Paging through quotes on Apple Watch" width="49%">
  <img src="docs/phone.gif" alt="Paging through quotes on iPhone" width="49%">
</p>

## What is inside

- **560 figures for 1120 quotes**, in English and Russian. 90 screens are drawn by hand, the rest are assembled from 185 objects and 18 ways to move them.
- **No video files.** A small engine written in Swift draws every figure live, as a function of time.
- **You lead the motion.** The crown or a finger drives the change from one quote to the next, so you can stop halfway and go back.
- **Figures you can touch.** A tap brings a figure up close, and a drag turns it.
- **One typeface.** All the type is SF Pro, from its narrowest width to its widest. On some screens a single word keeps changing its width while you read.
- **20 sections**, from Love to Stoics. Pick them on the phone, and the watch follows.
- **Quiet.** No notifications, no account, no server. Your profile stays on your devices.

<p align="center">
  <img src="docs/turn.gif" alt="A glass cat turning, with the words Turn it" width="49%">
  <img src="docs/smile.gif" alt="The word SMILE, its letters changing width in a wave" width="49%">
</p>
<p align="center">
  <img src="docs/sections.jpg" alt="The list of sections with Love, Money and Freedom selected" width="100%">
</p>

## Run it

You need a Mac with Xcode 26 or newer. The apps run on iOS 26 and watchOS 26 or newer. There are no third-party dependencies.

1. Open `Lucid.xcodeproj`.
2. Choose the `LucidPhone` scheme for the iPhone app with the watch app inside, or `Lucid` for the watch app alone.
3. Pick a simulator and press Run.

To run it on your own devices, choose your team under Signing & Capabilities for both targets and replace the bundle identifiers `com.personal.sboy` and `com.personal.sboy.watchkitapp` with your own. The watch app also names the phone app in its companion bundle identifier setting, so change it there too.

The app is not on the App Store.

## Find your way around

| Folder | What it holds |
|---|---|
| `Lucid/` | Shared by both apps: the glass engine, figures, quotes, type and transitions. Also the watch screen |
| `Phone/` | iPhone only: the feed, setup, profile and the glass button |
| `Tools/` | Checks, plus the scripts that render the icon, the promo video and the case pictures with the same engine |
| `docs/` | Pictures for this page |

Good places to start reading:

- [`Lucid/Glass.swift`](Lucid/Glass.swift) draws the glass and the motion blur
- [`Lucid/Motion.swift`](Lucid/Motion.swift) holds the spring that everything follows, with no bounce
- [`Lucid/Stage.swift`](Lucid/Stage.swift) lays out a screen and moves between quotes
- [`Lucid/Things.swift`](Lucid/Things.swift) and [`Lucid/Dances.swift`](Lucid/Dances.swift) hold the objects and the ways they move

The comments in the code are in Russian.

## Checks

They run on the Mac without a simulator and print `ok` or `FAIL`:

```bash
./Tools/preview.sh /tmp/lucid test hand sections link button
```

The scripts expect an Apple silicon Mac and the macOS 26.5 SDK from the Command Line Tools. If yours is different, change the SDK path inside the script.

## About the quotes

234 of the 1120 lines were written for this app. The rest belong to their authors. Most of them have not been checked against a source yet: 878 are marked with a `?` in [`Lucid/English.swift`](Lucid/English.swift), so please do not cite them from here. Many of the translations are our own, and some long quotes are shortened.

## Rights

© 2026 Ruslan Valiev. The code is here to read. It has no open-source licence yet, so please ask before reusing it. Quotes belong to their authors, and some may still be under copyright.

## Credits

Designed and built by Ruslan Valiev.
