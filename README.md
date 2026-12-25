<div align="center">

![Redline Automotive Overhaul](images/1-banner.jpg)

# Redline Automotive Overhaul

**Your build finally sounds like your build.**<br>
Engine sound, turbo, supercharger, exhaust pops, flames and downshifts for GTA VI story mode. Tuned against real vehicles and driven by the parts on your car.

**149 engine profiles** · **8 electric and hybrid profiles** · **5,784 sounds** · **17 switches**

[**Download**](https://github.com/ywsav/redline-suite/releases/tag/v1.0.0) · [**Get the 1.0.4 update**](https://github.com/ywsav/redline-suite/releases/tag/v1.0.4) · [**Watch the showcase**](https://youtu.be/r12GhWq3ho4) · [**Join the Discord**](https://discord.gg/Pkmt8JjHfd) · [Install](#install) · [Quick fixes](#quick-fixes) · [What each part does](#what-each-part-does) · [How to set it off](#how-to-set-it-off) · [Car list](#engine-profiles)

</div>

## Built on real numbers

- **1,000+ recordings of real vehicles measured.** More than 270 of them shaped the final sounds.
- **From single-cylinders to a W16.** Cylinder layout and firing pattern are modeled. A cross-plane V8, a flat-six and an inline-four do not fire the same way, so they are not built the same way.
- **Start-ups, idles and shifts are matched too,** not only the sound at full throttle.
- **It reacts to your driving.** Revs, throttle, exhaust heat, gear changes and camera view all change what you hear.
- **It reacts to your build.** Fit a part and the car sounds different.

![Built on real numbers](images/9-real-numbers.jpg)

## What it does

| | |
|---|---|
| **Engine sound** | A profile for each supported car, with its own start-up, idle, pull and lift-off. Muffled in the cabin, open outside. |
| **Turbo** | Spool, whistle, blow-off and lift-off flutter. |
| **Supercharger** | Mechanical blower whine that climbs with the revs. |
| **Exhaust** | Pops and bursts on lift-off, shifts and the rev limiter, with flames out of the tips. Four-cylinders, sixes and V8s each have their own pop. |
| **Launch pops** | Rapid fire while you hold the handbrake and rev. |
| **Downshifts** | Optional rev-match blips as the car drops gears. Off by default; turn them on in the menu. |
| **Traffic** | Cars around you with the right exhaust pop too. |

![Side view of a launch flame](images/2-flames-side.jpg)

## What each part does

Redline reads the parts fitted to your car. Change the build and the sound changes with it.

| Part | What it changes |
|---|---|
| **Top exhaust** | Enables pops and flames, plus rev-match blips on supported vehicles. **Without it, none of these happen.** |
| **Other exhausts** | Change the engine tone on many cars. |
| **Engine upgrade** | Sets how hard the exhaust hits and how big the flames get. |
| **Turbo** | Adds spool, whistle, blow-off and flutter. |
| **Supercharger or hood blower** | Adds blower whine. |

### Engine upgrade levels

| Level | Pop strength | Flames | Rev limiter |
|---|---|---|---|
| Stock | 55% | Small | Single pops |
| 1 | 65% | Small | Single pops |
| 2 | 80% | **Big flames start** | **Full bursts** |
| 3 | 90% | Bigger | Full bursts |
| 4 | 100% | **Biggest** | Full bursts |

> **For the full experience:** top exhaust + engine level 4 + a turbo or supercharger.

![Engine bay with the hood open](images/4-engine-bay.jpg)

## How to set it off

Fit the **top exhaust** first. Flutter only needs a turbo.

| You want | Do this |
|---|---|
| **Pops** | Rev high, then lift off the gas. |
| **Launch pops** | Stop, hold the handbrake and rev. |
| **The big flame** | Engine level 2 or higher. Drive hard for a few seconds, then lift off fully. |
| **Limiter bursts** | Hold the gas at the rev limiter. |
| **Rev-match blip** | Turn on **Downshift rev-match blips** in the menu, then slow down from speed and let the car drop a gear. |
| **Turbo flutter** | Build boost, then lift off. |

The handbrake is **Space** on keyboard, or **A** / **Cross** on a controller. Pops are spaced out on purpose, so not every lift will fire one.

![Black G35 from the back, idling](images/6-g35.jpg)

## Install

**You need:** GTA VI build 1.0.2.1 in offline story mode, **VISE 0.9.x**, and about 520 MB of space.

1. **Download two files:** `Redline-1.0.0.zip` from the [1.0.0 release](https://github.com/ywsav/redline-suite/releases/tag/v1.0.0) and `Redline-1.0.4-update-only.zip` from the [1.0.4 release](https://github.com/ywsav/redline-suite/releases/tag/v1.0.4). The green Code button does not include the sounds.
2. **Close the game.**
3. **Copy** the `scripts` and `plugins` folders from the 1.0.0 zip into your game runner's folder. Then do the same with the 1.0.4 update and choose **Replace**. For VODKA, that is the one with `vise.log` and its own `scripts` and `plugins` folders in it. Merge or replace if Windows asks. Copy the two folders themselves, not the folder they came in.
4. **Start the game** and look for **Redline** in one of the two places under [The menu](#the-menu). If you see it, it worked.

Set up on VODKA and VIctory Bogdy 3.1.1. Other builds are untested.

> Already using EngineTone, Overrun or Spool? Redline replaces all three, so do not run separate copies. If you changed `Spool.ini`, keep your own.

### Already have an older version?

Download `Redline-1.0.4-update-only.zip`. It is one file and works on 1.0.0, 1.0.1, 1.0.2 and 1.0.3. Close the game, copy its folders over your old ones and choose **Replace**. Your menu choices and `Spool.ini` are kept. It is not the full mod, so new players need both files above.

## Update 1.0.4

- **Engine sound:** fixed engine loops that could overlap if VISE did not stop the old one. The log now says more when a sound cannot load.
- **'90 Elegy:** retuned RB26 sound inside and outside. Stock pipes now keep the stock sound at high engine levels.
- **Big flames:** can now fire from the left and right pipes together.
- **Downshift rev-match blips:** off by default on new installs and after Restore defaults. Already have saved settings? They stay as you set them.

The menu still reads 1.0.1.

## Earlier: 1.0.3

Retuned sound and rev-match blips for the Aventador SV, SF90 Stradale, McLaren Senna and Zerouno V10, retuned blips for the Diablo and Viper, and a retuned high-RPM sound for the M6, California and RC F.

## Earlier: 1.0.2

Launch pops now stay off when switched off, the upgraded '90 Elegy got a refined growl, and first-person boost changes subtly with a front door open or glass broken open.

## Earlier: 1.0.1

The stuck Redline window was removed, Redline got a pause menu route, car sounds now stop in the map and pause, rev-match blips moved closer to your car, and '90 Elegy flame placement was fixed.

## Coming next

In the works, with no release date yet:

- New downshift sounds, rebuilt from the ground up
- A reworked rev limiter
- LED changes

Found a bug, or still hear car sounds in the map or a blip off to one side? See [Quick fixes](#quick-fixes), then tell me on [Discord](https://discord.gg/Pkmt8JjHfd).

## The menu

Open **Pause > VISE Plugins > Redline Suite** or **VISE > Extensions & Custom Menus > Redline Suite**. Both routes use the same saved choices. The pause route works without pressing Insert.

On some controllers the shared VISE Plugins list may ignore movement, Select or Back. Use the arrow keys, Enter and Esc in that list. Inside Redline Suite use the D-pad or left stick to move, Cross/A to select and Circle/B to go back. Resume the game to save changes.

Everything starts on except downshift rev-match blips, and your choices are saved. The separate Redline window from 1.0.0 is gone.

| Exhaust | Drivetrain | Forced induction |
|---|---|---|
| Launch control pops | Downshift rev-match blips | Turbo whistle and spool |
| Lift-off pops and anti-lag | Engine running sound | Blow-off valve |
| Shift pops | Engine starts | Turbo flutter |
| Rev limiter pops | Lift and shift accents | Supercharger whine |
| Exhaust burble | Electric motors | |
| Exhaust flames | | |
| Big flames | | |
| Traffic pops | | |

There is also one switch for the whole mod, and **Restore defaults**.

![Blue convertible parked at night](images/5-carrera.jpg)

## Engine profiles

Each profile is modeled on a real engine. The sounds are built from measurements, not copied from recordings, and this mod is not connected to any car maker.

<details>
<summary><b>See all 149</b></summary>

300C 5.7 · 442 400 · 718 Cayman S · A7 55 TFSI · Accord J35 · AE86 4A-GE · Aristo V300 · Aventador SV · Baja 1600 · Bronco 2.7 · Bronco 302 · Buggy 1600 · C10 350 · C20 454 · C7 Stingray · C8 · California 4.3 · Camry 3.0 1MZ-FE · Caravan 3.6 · Carrera 3.2 · Carrera S · Challenger 440 · Charger 392 · Charger RT 5.7 · Chevelle 350 · Civic Type R · Comet 170 · Continental 430 · Continental GT W12 · Cougar 289 · Crew Chief 3.6 · Crown Victoria 272 · Crown Victoria 4.6 · Crown Victoria 98 · CRX Si 1.5 · CTS-V · Cullinan · Cummins 5.9 CR · Cummins 6.7 · Dawn V12 · Daytona Coupe 289 · Demon · Deuce flathead · Diablo 5.7 · Divo W16 · Durango 5.9 · Durango SRT 392 · E63 AMG W212 · E63 S · Eclipse GS-T · Eclipse GT 6G75 · Econoline 5.4 · El Camino 350 · Eldorado 390 · Eldorado 425 · Escalade ESV · Expedition 3.5 · Explorer Sport 3.5 · Explorer XLT 4.0 · Express 5.7 · Express 6.0 · F100 Y-block 272 · F150 Raptor 3.5 · F250 390 FE · F250 6.7 · F512 M · F650 6.7 · Firebird 400 · Fleetwood HT4100 · FR36 · G63 AMG · GLS 550 · H1 6.2 diesel · Hilux 22R · Huracan · Impala 305 · Impala SS LT1 · IS300 2JZ-GE · Javelin 401 · Jetta 1.4 TSI · K10 350 · Kingswood 400 · M2 · M3 E30 S14 · M6 S85 · Macan Turbo 2.9 · Malibu 305 · Mark VIII 4.6 · Maxi 360 · McLaren Senna · Mercury flathead · Mustang 289 · Mustang Baja 289 · Mustang GT · Mustang GT S197 · Navigator L · Ninja ZX10R · Nova 350 · Panigale V4 · Patrol TB42 · Power Stroke 6.7 · Q45 VK45DE · R nineT boxer · R32 GT-R · Ram 1500 HEMI · Ram 5.9 · Ram 5.9 12V · Ranchero 351C · Range Rover P530 · Range Rover Sport 5.0 · Ranger 2.3 · Raptor 700 · RAV4 2.5 · RC F · Reatta 3800 · Regal 2.0T · Riviera 425 · Road King 107 · RS3 · RS5 · S10 2.8 · Scrambler 258 · Seville STS 4.6 · SF90 Stradale · Silverado 5.3 · Skylark 3300 · Sonic 1.4T · Southwind 454 · Sport Trac 4.6 · Sting Ray 327 · Stratus 2.7 · Suburban 5.3 · Suburban LTZ · SVT Cobra R · Taurus 3.5 · Tradesman 318 · Trans Am 305 · Transit 3.5 EB · Transit 3.7 · Tundra 5.7 · Urus · Viper · WR450F · Wrangler JK · X5 M · XE SV Project 8 · YZ450F · Zerouno V10 · ZL1

</details>

## Quick fixes
| Problem | Try this |
|---|---|
| Most cars have no custom sound | You probably have only the update. Install 1.0.0, then add this on top. |
| Redline is not in the menu | Check that `Redline.luau` is directly inside `scripts`, with no extra folder around it, and that you copied into the runner you actually play on. |
| A Redline window is stuck on screen, or Insert crashes the game | That is the old 1.0.0 menu. Add this update and use the pause menu route. You do not need Insert. |
| The controller does nothing in the VISE Plugins list | Use the arrow keys, Enter and Esc there. The controller works once you are inside Redline Suite. |
| Settings did not save | Resume the game after changing them. |
| No pops or flames | Fit the **top exhaust**, the last one in the shop's list. Big flames also need engine level 2 or higher. |
| No downshift blips | They are now off by default. Turn on **Downshift rev-match blips** in the menu. |
| Doubled or messy sound | Remove separate copies of EngineTone, Overrun or Spool. Redline replaces all three. |
| The menu says 1.0.1 | That is normal on 1.0.4. |

### Reporting a bug

Post it on [Discord](https://discord.gg/Pkmt8JjHfd) with your runner and its version, your VISE version, the car and its parts, and `vise.log`. **Copy `vise.log` before you start the game again**, because each launch replaces it. A short clip helps for sound problems.

### Good to know

- Set up on VODKA and VIctory Bogdy 3.1.1. Other runners are untested, so results can vary.
- **Back up first.** Keep a copy of your older Redline files so you can put them back.
- **Known issue:** with side pipes on the Phoenix, a big flame can still come out of the rear.

## Questions

**Nothing pops.** Fit the last exhaust in the shop's list for your car. Lower ones do not pop.

**My car should be turbocharged from the factory, but I hear no turbo.** Fit a turbo part, or open `plugins\Spool.ini` and set `FactoryCars = 1`.

**I only want part of it.** Turn the rest off in the menu.

**Does it change speed or handling?** No. Sound and exhaust effects only.

**Will it cost FPS?** It is built to be light, but it is not free. Flames shrink by themselves if they slow the game down.

**How do I remove it?** Close the game, then delete these:
- `scripts\Redline.luau`, `scripts\EngineTone.luau`, `scripts\Overrun.luau`
- `scripts\EngineToneAudio` and `scripts\OverrunAudio`
- `plugins\EngineToneMotion.asi`, `plugins\Spool.asi`, `plugins\Spool.ini`

## Join the Discord

**https://discord.gg/Pkmt8JjHfd**

Get help, report bugs, request cars and see what's coming next for Redline and my other mods.

## Credits and license

**Made by ywsav (Aries).** Copyright (c) 2026, all rights reserved. Free to play with and free to show in videos with credit. Do not reupload it, reuse its files or publish edited versions without permission. See [LICENSE](LICENSE).

Made with the help of AI tools, including the base engine sound. `SHA256SUMS.txt` lists the fingerprint of every file in the official zip. If a copy does not match, it is not from me.

Not affiliated with Rockstar Games or Take-Two Interactive. No game files are included.

<!-- portwatch-verify-5r1iatarbh3b -->
