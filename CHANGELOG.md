# Redline 1.1.4 | Small fixes and tweaks

- Pipes now glow briefly after a flame. Hard driving alone no longer lights them. Smoke still follows heat.
- New **Pipe warm-up** setting for your car and nearby traffic: Normal, Gradual (75%) or Slow (50%). Cooling is unchanged.
- **Redline Interior Adjustment:** better audio feedback and positioning. Optional, VODKA Continued only, in Manager > Help & logs.
- Settings are grouped better, in one scrollable VISE menu. It uses the new RedlineMenu.asi, so install it together with the scripts. The phone app and pause menu still work.
- Redline checks the car model again when the exhaust does not match after a swap. Unknown combinations are still not supported.
- Redline repeats fewer player and vehicle checks, and spreads its traffic sound checks over more frames. A traffic car may take slightly longer to get its sound in heavy traffic.
- Detailed timing and audio buffer logging are now off by default. Turn them on only for a bug report.
- Manager 1.0.10 installs this update over a complete 1.1.3, or the full version over anything else. It also handles mixed folder separators.
- Taken out: the pipe glow from hard driving alone. The sounds, shifts and pop timing are the same as in 1.1.3.
- The Annis Elegy (Skyline) sound is still experimental and a work in progress.
- No FPS promise. The Linux test build is separate and has not changed.

Thanks to the players who shared hitch logs and asked for a slower exhaust glow.

# Redline 1.1.3 | Fuller sound from ignition to the next gear

**Sound**

- Filled gaps in lift-off and shift sounds across 23 vehicle profiles.
- New start-up and after-shift detail for 119 profiles, inside and outside the car. It is made from each car's existing engine sounds.
- The 2019 Charger (Buffalo 6) and BMW M4 G82 (Cypher) profiles are now in the main download. Do not reinstall the old optional pack.
- Deeper Corvette sound for the Coquette D10. Custom sound for the Blazer 4 and Carbon RS.
- Traffic and player engine sound now stay quiet during cutscenes.
- The Annis Elegy (Skyline) sound is still experimental and a work in progress.

**Street reactions**

- People can now react to braked revs as well as launch pops. Some reactions can still end early.

**Phone and Manager**

- The Redline Audio phone app loads earlier when the game starts.
- Manager 1.0.9 backs up and removes 4,590 engine recordings that Redline no longer uses, about 452 MB. Files you edited are kept.
- Manager 1.0.9 warns you if Kerosene's Everyone Ignores You is on, because it stops people reacting.

**Taken out**

- **Custom engine sound on nine vehicles.** They use the game's own engine sound again: Sanchez, Manchez, FCR 1000, Alvino V1, Sovereign 107 and four diesel trucks (spawn names bison, bison3800, bison4 and patriot3).
- **4,590 old engine recordings** that Redline no longer uses, about 452 MB.
- **The separate M4 and Charger pack.** Both are built in now.
- **The Phone Unlock zip** is no longer inside the full download. You can still save it from **Manager > Help & logs**.

**Known limits**

- The game's own engine sound still plays underneath.
- Copying a ZIP by hand cannot remove old files. Use Manager for that.
- No FPS promise, and no Linux version.

# Redline 1.1.2 | Skyline turbo rework, better flames and a phone app

**Sound**

- Annis Elegy (Skyline): new twin-turbo response with a fitted turbo. Gentle lifts, hard lifts and quick shifts sound different, with stronger flutter and a longer wind-down. Shifts in higher gears are missed less often. The engine sound, pop timing and handling are unchanged. Still experimental and a work in progress.

**Exhaust**

- Big flames can fire on the first burst that qualifies, survive short limiter dips and retry late effects without a second bang. This includes the Penumbra FF. Exhaust, engine level and cooldown rules still apply.
- Exhaust tip glow builds more gradually.

**Optional pack**

- A separate M4 and Charger pack gives the Cypher a BMW M4 G82 sound edited from No Hesi. It is a test profile and not part of the normal install.

**Phone, menu and Manager**

- New Redline Audio phone app with the same settings and seven volume sliders as the pause menu.
- Better handling of Back and Select, and fewer repeated menu writes.
- Manager 1.0.7 can save the optional Phone Unlock by Kingy420. It never installs it for you.

**Known limits**

- Shifts are detected from RPM and load, not the exact gear.
- The game's own engine sound still plays underneath.
- No promise for every runner, phone setup or car, and no Linux version.

# Redline 1.1.1 | Sound startup hotfix

- Fixed EngineToneMotion and Spool crashing at startup on PCs without AVX-512. The menu could appear while the custom sounds were missing. Both plugins are rebuilt for baseline x64.
- Manager 1.0.6 offers a 1.8 MB update for a complete 1.1.0, or the full package for new, older or incomplete installs.
- Car sounds, tuning, shifts, exhaust effects and settings are unchanged. The Annis Elegy (Skyline) sound is still experimental and a work in progress.

The crash was recreated in a simulation and the new plugins passed the same tests. Two affected players have since confirmed the fix.

# Redline 1.1.0 | Engine Audio Overhaul, Part 2

**Vehicle audio**

- The new engine playback system now covers all 149 combustion profiles. The eight electric profiles stay separate. Some cars share recordings or use a close match.
- New Annis Elegy (Skyline) RB26DETT set from KCMIR0. It is still experimental and a work in progress. New startup, running sound and lift-off for the 1997 Penumbra FF.
- Smoother idle and light throttle. Milder stock Asterope (asterope2, Camry) and Allander (RAV4).
- New supercharger whine. Downshift blips use each profile's own sounds.
- Engines you leave running, and one nearby traffic car at a time, can be heard from outside.
- Echo in garages and tunnels, with its own switch.
- Pop sounds are prepared ahead of time and nearby voices are limited, to reduce spikes.

**Controls and style**

- Launch pops now need handbrake + brake + throttle. Handbrake + throttle lets you rev freely.
- Street, Quiet, Race and Show modes. Auto, Touring and Sport engine character. Six flame colors and four sizes.
- Optional Show events: Rev replies and Parked alarms, both off by default. A separate setting for repeated flame hits on pedestrians is also off by default.
- More crowd reactions. Experimental nitrous effects. Twelve known add-on cars can use an existing profile.

**Menus and Manager 1.0.5**

- Smaller menu sections in VISE Extensions, and an optional Ctrl+F7 shortcut set in the Manager.
- The Manager finds more runner folders, can save a problem report and recognizes older Redline backups.

Tested in stages on VODKA Continued, with the last menu checks on VISE 1.2.2.

# Redline Manager 1.0.4 | Update check

Manager only. Redline itself stays at 1.0.9.

- Checks for a new release when it opens, with a manual check in the footer.
- Update & restart downloads a new Manager, checks its signature and hash, then replaces only itself. It restores the old copy if the new one cannot start.
- Continues into the normal Redline update for a selected build that is older and unmodified, with a backup first.
- Help & logs can write a problem report for you to review and post. Logs are never uploaded.
- Older Managers cannot update themselves. Download 1.0.4 once by hand.

# Redline 1.0.9 | Elegy, mixer and exhaust heat

- The Annis Elegy gets one modified OFLU R34 preset across all exhausts. Idle, acceleration, coast and downshift blips use the same bank. This is a tuned recording set, not a verified factory RB26 capture.
- Adjust Redline volume plus six component levels. Engine and starts, player pops, turbo spool, supercharger, blow-off and flutter, and downshift blips each have their own level. GTA audio stays separate.
- Heat glow and hot smoke follow exhaust tip anchors instead of the projected flame point. Each effect has its own switch. Leave Exhaust flames enabled to use either one.
- Windows Manager 1.0.2 checks the 1.0.9 files, preserves custom settings and provides a volume-only reset. Download it separately.

## Test scope

The Elegy street preset was heard and approved on Bogdy 3.2.0 Deluxe with VISE 1.2.0. This test used the pre-release label. Other exhausts, physical outlet alignment on the reported Jaguar, the final mixer balance, RDNA playback and frame times still need player feedback. The parent VISE Plugins list may require keyboard input. Native Linux is outside this Windows package.

# Redline 1.0.8 — Engine Audio Rework, Part 1

- Eleven revised engine profiles cover stock and upgraded setups. Five are the main group and six are experimental. See the README for the lineup. Feedback on idle, light throttle, full pulls, shifts, lift-off and cabin sound will guide the next batch.
- Exhaust heat responds to sustained revs, launch holds, wheelspin and driving load. The model uses vehicle and upgrade estimates. The replacement smoke effect removed the repeating hiss in the owner’s Demon test. The nighttime glow is retained.
- Vehicle throttle can feed heat when assisted driving supplies the power. Brief interruptions preserve heat on the same car. Isolated frame spikes no longer immediately reduce flame strength.
- Turbo releases require sustained modeled boost and a lift or inferred moving shift. Stationary limiter cycling is excluded from the shift trigger. Engine timing and driving physics are unchanged.
- Includes earlier work on tuned-car crowd reactions, fitted flame colors and nitrous effects. These are less tested. Rev battles, parked alarms and police wanted-level escalation remain disabled by default.

## Compatibility and known issues

Tested on VODKA RDNA, VISE 1.1.0, game 1.0.2.1 in offline story mode. The latest drive logged the Demon and Dubsta. Other cars and effects have varying live coverage. Other runners, forks, older loaders and graphics backends are unverified for this build. No FPS guarantee. The outer VISE list may need keyboard input. Manager 1.0.0 targets the previous release. Use manual installation. A supported upgrade is required for loud pops. The game’s own audio may remain audible.

The GTAHub inventory refresh covered 71 public pages. The three additional listings do not establish new runtime support. No change to the declared test target.
