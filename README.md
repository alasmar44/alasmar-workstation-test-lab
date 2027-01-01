# ALASMAR TECH — Workstation & Laptop Hardware Test Lab

Zero-dependency offline hardware inspection suite built for pre-purchase checks and technician bench diagnostics on business laptops and mobile workstations (`Dell Precision`, `ThinkPad`, `HP ZBook`).

**Live Browser Test Lab:** [https://alasmar44.github.io/alasmar-workstation-test-lab/](https://alasmar44.github.io/alasmar-workstation-test-lab/)

## What's Inside

### 1. Offline Browser Hardware Test Lab (`index.html`)
A single self-contained HTML file that runs 100% offline in any modern browser (no frameworks, no CDNs, no telemetry):
- **Screen & Dead Pixel Inspector:** Fullscreen cycle across Black (backlight bleed), White, Red, Green, Blue, and 50% Gray.
- **Stereo Audio Isolation:** Web Audio API sine generator panned independently to Left (`440 Hz`), Right (`520 Hz`), or Both (`480 Hz`) channels to spot blown/imbalanced laptop speakers or faulty headphone jacks.
- **Webcam & Live Mic FFT Meter:** Instant local camera feed plus real-time microphone amplitude bar using `AnalyserNode`.
- **Touchpad & Mouse Diagnostics:** Tracks Left, Middle, Right click counts and scroll direction without triggering context menus.
- **Live Keyboard Matrix Tester:** Visual ANSI keyboard grid highlighting active presses and tracking every verified key until reset.

### 2. Instant Windows Health Inspector (`scripts/Quick-Health.ps1`)
Read-only PowerShell CIM/WMI diagnostic script that prints a clean bench report in one command:
- Device manufacturer, model, Windows build, CPU core/thread count, RAM usage, GPU driver versions
- **Battery wear-level calculation** (`FullChargedCapacity / DesignedCapacity` in `%` and `mWh`)
- All mounted volumes with filesystem type and free/total capacity
- Active network adapter link speed and IPv4 DNS servers

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Quick-Health.ps1 -NoPause
```

## Offline USB Bench Usage

Save `index.html` and `scripts/Quick-Health.ps1` directly onto any technician USB toolkit and double-click `index.html` on any laptop — works with zero internet connection.
