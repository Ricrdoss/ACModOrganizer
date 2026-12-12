<div align="center">
  <img src="ui/icons/app_icon.svg" alt="AC Mod Organizer" width="80" height="80" />
  <h1>AC Mod Organizer</h1>
  <p>A fast, monochrome desktop utility for scanning, auto-detecting, and batch-updating brand and country metadata across Assetto Corsa car mods.</p>

  <p>
    <img src="https://img.shields.io/badge/platform-Windows%2010%20%7C%2011%20(x64)-18181B?style=flat-square" alt="Platform" />
    <img src="https://img.shields.io/badge/C%2B%2B-20-18181B?style=flat-square&logo=cplusplus" alt="C++20" />
    <img src="https://img.shields.io/badge/Qt-6.8-18181B?style=flat-square&logo=qt" alt="Qt 6.8" />
    <img src="https://img.shields.io/badge/version-v1.1.0-18181B?style=flat-square" alt="Version v1.1.0" />
  </p>

  <p>
    <a href="https://github.com/Ricrdoss/ACModOrganizer/releases/latest">Download Latest Release</a>
  </p>
</div>

## Overview

Assetto Corsa car mods often ship with missing, inconsistent, or placeholder `brand` and `country` fields in `ui/ui_car.json`, cluttering Content Manager and in-game car selection. **AC Mod Organizer** scans your `content/cars` folder in parallel, detects missing or mismatched manufacturers, and writes clean updates with automatic `.bak` backups.

## Features

- **Parallel Multi-Threaded Scanner**: Inspects 1,500+ car mod folders in under a second on modern SSDs without blocking the UI.
- **Smart Brand & Country Detection**: Identifies manufacturers from folder prefixes, car names, modder lore aliases, and model synonyms, and flags brand-country mismatches.
- **Dynamic Badge Resolution**: Learns brand logos (`badge.png`) from your library and applies them across cars of the same brand.
- **Three Workspace Views**: Switch between **Grid**, horizontal **Carousel**, and high-density **Table** views, with instant filtering (`All`, `Auto-Detected`, `Missing`, `Pending`, `Verified`) and search.
- **Monochrome Dark & Light Modes**: Zinc monochrome interface with Windows 11 DWM titlebar color synchronization.
- **Safe Non-Destructive Writes**: Creates a pristine `ui_car.json.bak` backup before modifying any file and handles malformed mod JSONs with unescaped line breaks or trailing commas.
- **Portable Standalone Build & Auto-Updater**: Ships as a single `ACModOrganizer.exe` with built-in GitHub release checking.

## Quick Start

1. Download **`ACModOrganizer.exe`** from the [latest release](https://github.com/Ricrdoss/ACModOrganizer/releases/latest/download/ACModOrganizer.exe).
2. Launch `ACModOrganizer.exe` (or `ACBO.exe` in a source checkout).
3. Verify or browse to your Assetto Corsa `content/cars` directory (standard Steam libraries are detected automatically).
4. Click **Scan Cars** (or press `F5`).
5. Review suggestions, click **Apply All**, and click **Save All** (or press `Ctrl+S`) to write changes to disk.

> [!TIP]
> Use `Ctrl+F` to jump straight to the search bar, `F5` to rescan, and `Ctrl+S` to save all pending edits.

## Architecture

| Component | Responsibility |
| --- | --- |
| `src/ScannerEngine.cpp` | Multi-threaded directory walker, JSON parsing, preview/badge discovery |
| `src/BrandDetector.cpp` | Brand/model rule engine, alias resolution, country mapping |
| `src/JsonWriter.cpp` | Atomic `ui_car.json` updates, `.bak` backups, resilient raw-text fallback |
| `src/CarListModel.cpp` | Paginated `QAbstractListModel` with status filtering and fast search |
| `src/AppController.cpp` | QML bridge, path auto-detection, Windows DWM titlebar theming |
| `src/UpdateManager.cpp` | GitHub Releases SemVer check and in-place self-updater |
| `ui/*.qml` | Qt Quick Controls 2 / QML interface (`TopBar`, `NavigationRail`, `CarCard`, `CarTableView`) |

## Building from Source

### Prerequisites

- Windows 10 or 11 (x64)
- Visual Studio 2022 with MSVC C++20 toolset
- CMake 3.22+
- Qt 6.4+ (`Core`, `Gui`, `Quick`, `Qml`, `QuickControls2`, `Svg`, `Concurrent`, `Network`)

### Build with CMake

```powershell
cmake -B build -G "Visual Studio 17 2022" -A x64 -DCMAKE_PREFIX_PATH="C:/Qt/6.8.0/msvc2022_64"
cmake --build build --config Release --target ACModOrganize ACBO acbo_tests
```

### Package Standalone Executable

```cmd
build_single_exe.bat
```

This builds all Release targets, runs the test suite, deploys Qt runtimes via `windeployqt`, and bundles the single-file executable at `dist\ACModOrganizer.exe`.

## Running Tests

Run the backend test suite (`BrandDetector`, `JsonWriter`, `ScannerEngine`, and `UpdateManager`):

```powershell
.\build\Release\acbo_tests.exe
```

> [!NOTE]
> Assetto Corsa is a registered trademark of Kunos Simulazioni S.r.l. This project is an independent community utility.
