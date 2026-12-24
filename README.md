# Redline Automotive Overhaul 1.0.0

![Redline Automotive Overhaul](images/1-banner.jpg)

Engine sound, turbo and supercharger sound, exhaust pops, flames and rev-matched downshifts for GTA VI story mode. One install, one menu.

## What it does
- **Engine sound:** 149 engine profiles and 8 electric profiles for the car you drive, with starts, idle, load and lift-off. Quieter and muffled inside the cabin.
- **Turbo and supercharger:** spool, whistle, blow-off, flutter and blower whine, based on the parts fitted to the car.
- **Exhaust:** pops on lift-off, shifts and the rev limiter, with flames and the occasional big one. Your engine upgrade sets how hard it hits.
- **Launch pops:** stop, hold the handbrake and rev.
- **Downshifts:** rev-match blips on aggressive downshifts.
- **Traffic:** tuned traffic cars can pop too.

Pops, flames and rev-match blips need the top exhaust from one of the car's shops.

## Menu
Press **Insert** and open **Redline**. There are 17 switches plus a master switch and Restore defaults. Everything is on by default and your choices are saved.

## Requirements
- GTA VI build 1.0.2.1, offline story mode
- VISE 0.9.x
- About 520 MB of free space

Set up on VODKA and VIctory Bogdy 3.1.1. Other builds are untested.

## Install
Download `Redline-1.0.0.zip` from Releases. The repo alone does not include the sounds or plugins.

1. Close the game.
2. Copy the `scripts` and `plugins` folders into the folder that holds your runner, next to the `scripts` and `plugins` folders already there.
3. If you already use Spool and changed `Spool.ini`, keep your own copy.
4. Start the game.

## Remove
Close the game, then delete:
- `scripts\Redline.luau`, `scripts\EngineTone.luau`, `scripts\Overrun.luau`
- `scripts\EngineToneAudio`, `scripts\OverrunAudio`
- `plugins\EngineToneMotion.asi`, `plugins\Spool.asi`, `plugins\Spool.ini`

## Good to know
- Sounds are modeled on real cars. They are not recordings of them.
- It changes sound and exhaust effects only, not speed or handling.
- Do not run it alongside separate copies of EngineTone, Overrun or Spool.
- Made with the help of AI tools, including the base engine sound.

**Made by ywsav (Aries).** Copyright (c) 2026, all rights reserved. Free to play with. Do not reupload it, reuse its files or publish edited versions without permission. See `LICENSE`.

Not affiliated with Rockstar Games or Take-Two Interactive. No game files are included.

`SHA256SUMS.txt` lists the fingerprint of every file in the official zip. If a copy does not match, it is not from me.

<!-- portwatch-verify-5r1iatarbh3b -->
