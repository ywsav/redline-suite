<div align="center">

![Redline Automotive Overhaul](images/1-banner.jpg)

# Redline Automotive Overhaul

**Your build finally sounds like your build.**<br>
Engine sound, turbo, supercharger, exhaust pops, flames and downshifts for GTA VI story mode. Tuned against real vehicles and driven by the parts on your car.

**149 engine profiles** · **8 electric and hybrid profiles** · **5,784 sounds** · **18 switches**

[**Download Redline Manager for Windows x64**](https://github.com/ywsav/redline-suite/releases/download/v1.0.7/Redline-Manager-1.0.0.exe)

[**Download Redline 1.0.7 · Full install**](https://github.com/ywsav/redline-suite/releases/download/v1.0.7/Redline-1.0.7-FULL.zip) · [**Update an existing install**](https://github.com/ywsav/redline-suite/releases/download/v1.0.7/Redline-1.0.7-update-only.zip) · [**Watch the showcase**](https://youtu.be/r12GhWq3ho4) · [**Join the Discord**](https://discord.gg/Pkmt8JjHfd) · [Install](#install) · [Quick fixes](#quick-fixes) · [What each part does](#what-each-part-does) · [How to set it off](#how-to-set-it-off) · [Car list](#engine-profiles)

</div>

**New to Redline?** Use the manager or the full ZIP. Both routes include earlier updates. No previous version is required.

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
| **Downshifts** | Optional rev-match blips as the car drops gears. Off by default. Turn them on in the menu. |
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

[**Download Redline Manager for Windows x64**](https://github.com/ywsav/redline-suite/releases/download/v1.0.7/Redline-Manager-1.0.0.exe) (optional, unsigned, requires .NET Framework 4.8).

Close the game and select the runner that created your latest vise.log. For LMB, check the bin folder. The manager checks your Redline files and offers to install, update or repair 1.0.7. It can use a verified ZIP beside the app or download one with your approval. Backups stay separate for each game folder. Uninstall keeps your settings and unrecognized files.

Use **Get latest VISE** to open the [official VISE releases](https://github.com/letilav0/VISE/releases) if you need the Windows Runner Bundle. Install VISE separately. You can close the manager before playing.

### Manual downloads

[**Download Redline 1.0.7 · Full install**](https://github.com/ywsav/redline-suite/releases/download/v1.0.7/Redline-1.0.7-FULL.zip) (449 MB) for a new install, missing sounds or an uncertain setup. It includes all Redline updates. GTA VI build 1.0.2.1 in offline story mode and VISE 0.9.x are required separately.

[**Update an existing install**](https://github.com/ywsav/redline-suite/releases/download/v1.0.7/Redline-1.0.7-update-only.zip) (10.4 MB) only if you already have a complete earlier 1.0.x installation. This file leaves Spool.ini alone.

**For manual installation, choose one ZIP.** The automatic GitHub source code archives do not include the sound libraries.

1. Close the game and back up any Redline files you already have.
2. Extract the archive. Find your active runner folder by checking where the game created the newest vise.log. For LMB this is usually the bin folder.
3. Copy the scripts and plugins folders directly into that folder. Merge the folders and replace older Redline files. Keep your own plugins/Spool.ini if you customized it.
4. Restart. Open **Pause > VISE Plugins > Redline Suite** or **VISE > Extensions & Custom Menus > Redline Suite**. Resume the game to save your choices.
5. Check the fresh vise.log for **[Redline] Suite 1.0.7 ready** and **EngineTone 5274/5274, Overrun 510/510**. If an older version loads, check the active runner and look for nested scripts or plugins folders.

## What changed in 1.0.7

- **EV intake sound** now defaults to off. Electric motor tones, regeneration and low-speed alerts remain. Turn it on beside **Electric motors** in either Redline menu to restore the previous hiss. Existing settings are kept.
- Generic induction parts no longer add turbo or blower sounds to electric-only profiles. Explicit Spool.ini overrides still apply.
- **Dual rear exhausts** now fire both sides together for launch flashes, medium bursts and eligible double pops when the game exposes a left and a right outlet. Big flames already used two outlets.
- If only one outlet appears at first, Redline checks again on a later pop. It never guesses where a missing pipe should be. Each pop still plays once at the same volume.
- **Install warnings** now use the VISE game notification when available. The same message stays in vise.log. For missing files, use the latest full download.

A player reported a large flame to the left of the Tempesta in the luxury shop on 1.0.6. The shop result still needs checking on 1.0.7. If this happens, compare the same exhaust inside and outside the shop with **Big flames** on and off. Share the car, exhaust, a rear-view clip and the latest Overrun log line containing **FX model**. Redact personal paths before sharing your log.

### Included from 1.0.6

- **Futo (1985)** gets softer pulses at idle and during low and midrange acceleration. **Comet S2** gets a softer idle. Both changes cover the cabin and exterior.
- **Exhaust compatibility** is available in both menus. Auto checks for KZIOX at startup. Share holds overlapping Redline exhaust and turbo effects manually. Full uses your saved choices. HELD means an effect is paused while its setting stays saved.
- **Startup checks** flag missing Redline components and audio files in the log. They check expected names and file sizes. Corrupt audio can still pass this check.
- Earlier updates are included, covering the pause menu, engine loop cleanup, Elegy RB26 tuning, paired flames and optional downshift blips.

## The menu

Open **Pause > VISE Plugins > Redline Suite** or **VISE > Extensions & Custom Menus > Redline Suite**. Both routes use the same saved choices. The pause route works without pressing Insert.

On some controllers the shared VISE Plugins list may ignore movement, Select or Back. Use the arrow keys, Enter and Esc in that list. Inside Redline Suite use the D-pad or left stick to move, Cross/A to select and Circle/B to go back. Resume the game to save changes.

Downshift rev-match blips and EV intake sound default to off. Auto mode can hold overlapping effects when KZIOX is detected. Both menus preserve your choices.

| Exhaust | Drivetrain | Forced induction |
|---|---|---|
| Launch control pops | Downshift rev-match blips | Turbo whistle and spool |
| Lift-off pops and anti-lag | Engine running sound | Blow-off valve |
| Shift pops | Engine starts | Turbo flutter |
| Rev limiter pops | Lift and shift accents | Supercharger whine |
| Exhaust burble | Electric motors | |
| Exhaust flames | EV intake sound | |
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
| Most cars have no custom sound | Install Redline-1.0.7-FULL.zip directly in your active runner folder. |
| Redline is not in the menu | Check that `Redline.luau` is directly inside `scripts`, with no extra folder around it, and that you copied into the runner you actually play on. |
| A Redline window is stuck on screen, or Insert crashes the game | Replace the old Redline files and use the pause menu route. |
| The controller does nothing in the VISE Plugins list | Use the arrow keys, Enter and Esc there. Use the D-pad or left stick inside Redline Suite. |
| Settings did not save | Resume the game after changing them. |
| No pops or flames | Fit the **top exhaust**, the last one in the shop's list. Big flames also need engine level 2 or higher. |
| No downshift blips | They are now off by default. Turn on **Downshift rev-match blips** in the menu. |
| Doubled or messy sound | Check for duplicate installs. Try Share if you have another exhaust mod. LMB distortion is still under investigation. |
| An older release still loads | Check the first line of vise.log for the active runner folder. Replace both Redline folders there. |

### Reporting a bug

If engine audio sounds distorted, compare the same car with **Engine running sound** off and on. Redact personal paths from your log. Post it on [Discord](https://discord.gg/Pkmt8JjHfd) with your runner and its version, your VISE version, the car and its parts, and `vise.log`. **Copy `vise.log` before you start the game again**, because each launch replaces it. A short clip helps for sound problems.

### Good to know

- Local targets are regular VODKA and VIctory Bogdy 3.1.1. The latest changes have passed offline checks. In-game results can vary.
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

Made with the help of AI tools, including the base engine sound. `SHA256SUMS.txt` lists the fingerprint of every file in the official zip. If an unchanged file differs, download a fresh copy.

Not affiliated with Rockstar Games or Take-Two Interactive. No game files are included.

<!-- portwatch-verify-5r1iatarbh3b -->
