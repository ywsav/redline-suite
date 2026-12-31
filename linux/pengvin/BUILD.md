# Building the Linux test plugin

You need Zig, Python 3 and the VISE SDK headers for ABI 1.10 (`vise.h`, `vise.hpp`).

The sound file `rb26_kcm.bin` is not in this folder. It is in `scripts/EngineToneAudio` in the Windows FULL download. Copy it here for a personal test build, and do not share it or commit it. The recordings belong to KCMIR0.

Run this from the folder with `SDK` set to the VISE include folder:

```sh
set -eu
echo "bc106c080c6442e6beee2e9bb582dde9330d77eb822eb0e13a56eb8b4abf3c96  rb26_kcm.bin" | sha256sum -c -
zig c++ -std=c++20 -O2 -target x86_64-linux-gnu.2.31 -mcpu=baseline -shared -fPIC -fvisibility=hidden -fno-exceptions -fno-rtti -I"$SDK" pilot.cpp -o libRedlinePengvin.so -ldl -lpthread -s
zig c++ -std=c++20 -O2 -I"$SDK" test.cpp -o verify && ./verify
# Windows only: zig c++ -std=c++20 -O2 -I"$SDK" pulse_test.cpp -o simulate && ./simulate
python3 package.py ./dist
```

The source is here so players can check what it does. The [license](../../LICENSE) still applies.
