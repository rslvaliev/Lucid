<p align="center">
  <img src="docs/cover.jpg" alt="Lucid: an open glass eye with a glowing spark and violet rays instead of the iris" width="100%">
</p>

# Lucid

Lucid is a quote app for Apple Watch and iPhone. You scroll, and every quote arrives with its own glass figure.

The quote app I used before was plain text on black, and it felt too plain. I kept the black and gave each line an object to go with it: a snail, a key, a sleeping bear.

https://github.com/user-attachments/assets/a7cb9dfe-8d76-4acb-9d55-128e66a1da14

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

## How it works

Lucid runs on **Afterglow**, a small glass engine written from scratch in SwiftUI.

**A figure is a function of time.** There are no keyframes and no timeline. Each screen is a function that takes a moment and returns where every piece of glass is and how it is turned. SwiftUI's `Canvas` asks for it on every frame, so the motion has no loop point where it could jump.

**The glass is a trick.** Every piece is a flat outline with thickness. Afterglow turns it, applies perspective and paints it in layers: the far side, the walls, a gradient face, a band of light that drifts across it, a bright rim and a soft glow. Nothing is actually refracted, which keeps the work light.

**Motion blur is real.** Moving figures are drawn at several moments within a short exposure and added together, with more copies for faster motion. If a device falls behind, Afterglow gives up copies before it gives up smoothness.

**One spring moves everything.** Paging and the close-up both follow a critically damped spring: it catches up with your finger or the crown as fast as it can without overshooting. It keeps its speed, so the target can change halfway without a jerk. The step is solved exactly, so it behaves the same at any frame rate:

```swift
static func spring(_ x: inout Double, _ v: inout Double, to target: Double, _ stiffness: Double, _ dt: Double) {
    let gap = x - target, pull = (v + stiffness * gap) * dt, fade = exp(-stiffness * dt)
    v = (v - stiffness * pull) * fade
    x = target + (gap + pull) * fade
}
```

**The transition is a position, not a timer.** Between two quotes the figure flies to the middle and towards you, blurs and fades to black, and the next one comes back the same way. How far along it is depends only on how far you have turned the crown or moved your finger. Once a quote arrives, its words come into focus one by one.

**Letters morph as outlines.** The styles of SF share the same points in every letter, so a letter can be any mix of two widths. Lines are broken for the widest state, so the text never reflows while a word plays.

**Most screens are assembled.** An object, a small companion and one of 18 motions make a screen. The deck is shuffled on every visit: quotes you have not read come first, and the same object is kept from coming back too soon.

**One engine, two apps.** The watch and the phone share the same figures, type and motion. Your choice of sections and language travels straight from the phone to the watch over WatchConnectivity.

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
| `Lucid/` | Shared by both apps: the Afterglow engine, figures, quotes, type and transitions. Also the watch screen |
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

You need an Apple silicon Mac. The scripts use the macOS 26.5 SDK from the Command Line Tools if it is installed, and the one inside Xcode otherwise.

## Rights

© 2026 Ruslan Valiev. The code is here to read. It has no open-source licence yet, so please ask before reusing it. Quotes belong to their authors.

## Credits

Designed and built by Ruslan Valiev.
