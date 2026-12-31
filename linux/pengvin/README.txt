REDLINE FOR LINUX | TEST BUILD 1.1.3-linux.1
by ywsav (Aries)

THIS IS A TEST, NOT A FINISHED LINUX VERSION. It adds engine sound to ONE car:
the Annis Elegy (Skyline). That sound is still experimental and a work in progress.
As of this build, nobody has confirmed it in the game on Linux. Your report helps fix that.

YOU NEED
- PengVIn, the native Linux runner. Other native runners are untested.
- GTA VI build 1.0.2.1, offline story mode.
- A native Linux VISE install that already works (VISE ABI 1.10 or newer).
- 64-bit Linux with PulseAudio, or PipeWire with its PulseAudio support.
Playing a Windows runner through Wine or Proton? This file is not for you.

INSTALL
1. Close the game.
2. If you have an older libRedlinePengvin.so, move it out of the plugins folder.
3. Copy libRedlinePengvin.so into the plugins folder next to libvise_core.so.
   Keep one copy. Do not import it in the PengVIn launcher.
4. Start the game the way you normally do with VISE. No sudo is needed.
5. Open vise.log and look for "[RedlineLinux] 1.1.3-linux.1 initialized".

REMOVE
Close the game and delete libRedlinePengvin.so from the plugins folder.

WHAT TO TEST (radio off, same volume the whole time)
1. Idle, light gas, full pull, lift off, slow down. Do it outside, then in first person.
2. Leave the car running, walk about 40 m away and come back. Switch it off.
3. Open the map while revving. Resume. Get in another car. Quit the game.
4. Drive the same route once without the plugin, to compare sound and frame times.
Stop if you get errors or a sound that will not stop.

NOT IN THIS BUILD
Other cars, shift blips, pops, boost, flames, traffic cars, phone controls,
menu, volume controls and Redline Manager.

REPORT
Good or bad, both help. Copy vise.log BEFORE you start the game again and take out
personal info such as your user name.
GitHub: https://github.com/ywsav/redline-suite/issues/new?template=linux-test.yml
Discord: https://discord.gg/Pkmt8JjHfd (send-bugs-issues)

Free for personal play. Please do not reupload or reuse it.
