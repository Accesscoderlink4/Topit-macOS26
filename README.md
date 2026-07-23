# Topit for macOS 26 (Apple Silicon)

Pin any window to the top of your screen.

> Community build aimed at **macOS 26 Tahoe** users (Apple Silicon).  
> Based on [lihaoyun6/Topit](https://github.com/lihaoyun6/Topit) (AGPL-3.0).

[![macOS 26](https://img.shields.io/badge/macOS-26%20Tahoe-blue)](#)
[![arch](https://img.shields.io/badge/arch-arm64-green)](#)
[![license](https://img.shields.io/badge/license-AGPL--3.0-orange)](LICENSE)

## Download

See **[Releases](../../releases/latest)** for `Topit-macOS26-arm64-*.zip`.

1. Unzip → drag `Topit.app` to `/Applications`
2. Open once (right-click → Open if Gatekeeper blocks ad-hoc signed builds)
3. Grant:
   - **System Settings → Privacy & Security → Screen Recording → Topit**
   - **System Settings → Privacy & Security → Accessibility → Topit**
4. Use the menu bar icon or main window to pick a window and pin it

## Why “macOS 26”?

| Item | Status |
|------|--------|
| Intended audience | macOS **26 Tahoe** + Apple Silicon |
| Core APIs | Same ScreenCaptureKit / Accessibility / floating panel stack as on 15 — **not removed in macOS 26** (see [API_COMPAT_15_vs_26.md](API_COMPAT_15_vs_26.md)) |
| Local build/smoke host | Contributor machine: **macOS 15.3.1 + M4** (no Tahoe device in house) |
| Binary linkage | arm64, `LC_BUILD_VERSION` minos **15.0** (runs forward on 26) |

If something breaks **only** on macOS 26, please **[open an Issue](../../issues)** with:

- exact macOS version (`sw_vers`)
- chip (M1–M4 …)
- steps + screenshot
- whether Screen Recording + Accessibility are enabled

## Features

- Pin windows from any app on top of the workspace  
- Multiple pinned windows  
- Move / interact via hover (overlay capture)  
- Menu bar + optional Dock  
- Hotkeys (configurable in Settings)  
- App filter blacklist  

## Build from source

```bash
# Requires full Xcode recommended for Asset Catalog / signing.
# CLI sketch (see src/build.sh) needs Command Line Tools + macOS SDK.

cd src
./build.sh   # produces build/Topit.app when toolchain allows
```

Source lives in [`src/`](src/). Sparkle auto-update is stubbed in this community build.

## API compatibility notes

See **[API_COMPAT_15_vs_26.md](API_COMPAT_15_vs_26.md)** for the symbol-level check used to justify shipping under the macOS 26 name without a Tahoe device in the maintainer’s hands.

## Credits

- Upstream: [lihaoyun6/Topit](https://github.com/lihaoyun6/Topit)  
- KeyboardShortcuts: [sindresorhus/KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts)  
- This fork: community packaging for macOS 26 / Apple Silicon  

## License

[AGPL-3.0](LICENSE) — same as upstream.
