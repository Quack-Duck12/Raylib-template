# Raylib 6.2 Project Template

## Description

This is a cross-platform Raylib 6.2 template for Windows, Linux and macOS, including a Makefile for building C/C++ projects using Raylib.

## How to Use This Template

```bash
git clone https://github.com/Quack-Duck12/Raylib-template.git --depth=1
mv Raylib-template <YourProjectName>
cd <YourProjectName>
```

* Open `makefile` and change line 4:

```makefile
TARGET_BASE := <YourProjectName>
```

* Build the project:

```bash
make           # Linux, macOS, or Windows with MSYS/MinGW
mingw32-make   # Windows with MinGW
```

* **Optional:** Additional or custom libraries can be linked during compilation by editing line 11 in the Makefile:

```makefile
CUSTOM_LIBS :=
```

and adding the library flags.

## Directory Structure

```
C:.
│   .gitattributes
│   .gitignore
│   LICENSE
│   makefile
│   README.md
│
├───assets
├───include
│       raylib.h
│       raylib_colors_plus.h
│       raymath.h
│       rlgl.h
│
├───lib
│   ├───Linux
│   │       libraylib.a
│   │
│   ├───macOS
│   │       libraylib.a   (universal: x86_64 + arm64)
│   │
│   ├───Web
│   │       libraylib.web.a   (WebAssembly / Emscripten)
│   │
│   └───Windows
│           libraylib.a   (64-bit MinGW-w64)
│
├───src
│       main.c
│
└───web
        shell.html   (HTML page used by the web build)

Build output:  bin/<TARGET_BASE>[.exe]   (objects go in obj/)
Web output:    bin/web/index.html + .js .wasm .data
```

## Requirements

* **C Compiler:** GCC (Linux) / Clang or GCC (macOS, Xcode command line tools) / MinGW-w64 (Windows)
* **C++ Compiler:** G++ (if using C++ source files)
* **Raylib 6.2** (static library `libraylib.a` included in `lib` folder)

### Installing Dependencies

#### Ubuntu / Debian-based Linux

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y build-essential git libx11-dev libgl1-mesa-dev libpthread-stubs0-dev cmake
```

#### Fedora / RedHat-based Linux

```bash
sudo dnf update -y
sudo dnf install -y @development-tools git libX11-devel mesa-libGL-devel cmake
```

#### Arch Linux / Manjaro

```bash
sudo pacman -Syu --needed base-devel git cmake xorg-x11-server-devel mesa
```

#### OpenSUSE

```bash
sudo zypper refresh
sudo zypper update -y
sudo zypper install -y gcc gcc-c++ make git libX11-devel Mesa-libGL-devel cmake
```

#### macOS

```bash
xcode-select --install
```

#### Windows (Easy way)

```powershell
winget install --id=MartinStorsjo.LLVM-MinGW.UCRT -e
```

* Ensure `gcc`, `g++`, and `mingw32-make` are in your PATH
* The 64-bit MinGW-w64 `libraylib.a` is already in `lib\Windows`; Raylib headers are in `include`

## Addons

* **raylib_colors_plus.h**: An optional addon made by [Quack-Duck12 (Jevis)](https://github.com/Quack-Duck12) providing 150+ new colors and additional color definitions.
* Future plans include more color-related functions for easy use of pastels, neon-like colors, alpha variants, and other utilities to extend Raylib's color capabilities.
* To use, include after Raylib:

```c
#include "raylib.h"
#include "raylib_colors_plus.h" // optional
```

* Replace `RAYWHITE` with new colors like `OFFWHITE` or others provided in the addon.

## Credits & Resources

* **Raylib Official Website:** [https://www.raylib.com](https://www.raylib.com)
* **Raylib Cheatsheet (Quick Reference):** [https://www.raylib.com/cheatsheet/cheatsheet.html](https://www.raylib.com/cheatsheet/cheatsheet.html)
* **Raylib Examples:** [https://github.com/raysan5/raylib/tree/master/examples](https://github.com/raysan5/raylib/tree/master/examples)
* **Credits:**

  * Raylib by [raysan5](https://github.com/raysan5)
  * Template and all additions/changes by [Quack-Duck12 (Jevis)](https://github.com/Quack-Duck12)

## Features

* Cross-platform (Windows + Linux + macOS + Web)
* Supports both C and C++ sources
* Automatic OS detection for build commands
* Configurable build modes: debug, normal, release
* Separate object directories per OS
* Easy run commands: `make run` and `make release-run`
* Executable is built into the `bin/` folder
* Cleanup commands: `make clean`, `make purge`

## How to Build & Run

### Build

```bash
make           # Build in release mode (default)
make debug     # Build in debug mode
make normal    # Build in normal mode
```

### Run

```bash
make run           # Build and run (debug by default)
make release-run   # Build release and run
```

### Web (browser)

Requires the [Emscripten SDK](https://emscripten.org/docs/getting_started/downloads.html) (`emcc`) installed and activated in your shell
(`emsdk activate latest`, then `emsdk_env.bat` on Windows or `source ./emsdk_env.sh` on Linux/macOS).

```bash
make web        # Build to bin/web/index.html (+ .js, .wasm, .data)
make web-run    # Build and open in the browser with emrun
make web MODE=debug   # Debug build with assertions
```

* The normal `while (!WindowShouldClose())` loop works unchanged (ASYNCIFY is on by default). Set `WEB_ASYNCIFY=false` only if you restructure your code around `emscripten_set_main_loop`.
* Everything in `assets/` is packed into the `.data` file and loaded with the same `assets/...` paths as on desktop.
* Browsers block `.wasm` from `file://`, so serve the folder (`make web-run`, or `python -m http.server 8080` inside `bin/web`).
* To publish on itch.io, zip the contents of `bin/web` and upload it as an HTML game.
* Heap size defaults to 128 MB; change it with `WEB_HEAP=<bytes>`. The page layout is `web/shell.html`.

### Cleanup

```bash
make clean        # Remove object files, executable and web output
make clean-output # Remove only the executable
make purge        # Remove all build artifacts (obj/ and bin/)
```
