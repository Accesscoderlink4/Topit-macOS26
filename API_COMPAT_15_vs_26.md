# API Compatibility: macOS 15 Sequoia ↔ macOS 26 Tahoe (Topit)

Audit date: 2026-07-23  
Scope: APIs actually used by this fork of Topit.

## Verdict

**Core APIs used by Topit remain the supported path on macOS 26.**  
Public macOS 26 release notes do **not** remove ScreenCaptureKit window streaming, Accessibility (AX), floating `NSPanel`, or `CGWindowListCopyWindowInfo`.  
macOS 26 **adds** newer screenshot helpers in ScreenCaptureKit; it does not replace the `SCStream` + `SCContentFilter(desktopIndependentWindow:)` path this app uses.

Therefore: a binary that runs on macOS 15 **should load and exercise the same API surface on macOS 26**.  
Behavioral differences (TCC prompts, Liquid Glass visuals, edge-case window list ordering) are possible — please file Issues.

## API matrix

| Area | Symbols / mechanism | Introduced | Removed in 26? | Notes |
|------|---------------------|------------|----------------|-------|
| Window capture stream | `SCStream`, `SCStreamConfiguration`, `SCStreamDelegate`, `SCStreamOutput` | 12.3+ | **No** | Still primary capture path |
| Window filter | `SCContentFilter(desktopIndependentWindow:)` | 12.3+ | **No** | Used for pin overlay |
| Window/display enum | `SCShareableContent.getExcludingDesktopWindows` | 12.3+ | **No** | Permission-gated |
| Types | `SCWindow`, `SCDisplay`, `SCRunningApplication` | 12.3+ | **No** | |
| Frame display | `AVSampleBufferDisplayLayer` | long-standing | **No** | |
| Window list (CG) | `CGWindowListCopyWindowInfo` | legacy | **No** (still present; SCK preferred for capture) | Used for hit-test / frontmost |
| Accessibility | `AXUIElement*`, raise/move/resize/close | long-standing | **No** | Needs Accessibility permission |
| Floating UI | `NSPanel` / `NSWindow.level = .floating` | long-standing | **No** | Visuals may differ under Liquid Glass |
| Hotkeys | Carbon hotkeys via KeyboardShortcuts | long-standing | **No** | |
| Login item | `SMAppService` | 13+ | **No** | |
| Auto-update | Sparkle | optional | N/A | **Stubbed** in this build |

## What macOS 26 changed that we do *not* depend on

- Liquid Glass system chrome (UI cosmetics)
- New Phone app / Spotlight Actions / Games app
- New ScreenCaptureKit **screenshot** APIs (`captureScreenshot…` availability notes mention 26.0) — optional additions, not required by Topit
- AGL removal — Topit does not use AGL
- Deprecated CoreData ubiquitous keys removal — Topit does not use CoreData

## Binary build stamp (current release)

From `vtool` / `LC_BUILD_VERSION` on the shipped arm64 binary:

- `minos` (LS minimum): **15.0**
- `sdk`: **15.0**
- arch: **arm64** only

Forward compatibility: macOS allows newer OS to run apps built with older minos. Targeting “macOS 26 users” here means **community distribution + issue intake for Tahoe**, not “compiled exclusively with Xcode 26 SDK”.

## Residual risks (file Issues if seen on 26)

1. Screen Recording / Accessibility permission UX copy or re-prompt cadence  
2. Long-running `SCStream` stop/errors  
3. `isFrontmostWindow` heuristics around CG window list ordering  
4. Menu bar auto-hide / Liquid Glass hit-testing on overlay controls  
5. Multi-display coordinate transforms  

