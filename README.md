# YouTube Glass (unsigned, private use)

A SwiftUI app that wraps the YouTube mobile website in `WKWebView`, with a
native **Liquid Glass** tab bar (iOS 26) for Home / Shorts / Subscriptions /
Library, plus a floating Liquid Glass search button, exactly like the
App Store's tab bar pattern.

This project can only be built into an `.ipa` on a **Mac with Xcode 26+**
(iOS compiling and signing is not possible on this Linux machine). Below are
the exact steps.

## 1. Generate the Xcode project

This repo ships source files + a `project.yml` instead of a `.xcodeproj`
(those are messy to hand-write). On your Mac:

```bash
brew install xcodegen
cd YouTubeGlass
xcodegen generate
open YouTubeGlass.xcodeproj
```

## 2. Build for a device, unsigned

In Xcode:
1. Select your iPhone/iPad as the run destination (or "Any iOS Device").
2. Target → Signing & Capabilities → make sure "Automatically manage
   signing" is **off** (the project.yml already disables code signing).
3. Product → Build (⌘B). This produces an unsigned `.app` in
   `~/Library/Developer/Xcode/DerivedData/.../Build/Products/Debug-iphoneos/`.

## 3. Package the unsigned `.app` into an `.ipa`

```bash
cd Debug-iphoneos
mkdir Payload
cp -R YouTubeGlass.app Payload/
zip -r YouTubeGlass-unsigned.ipa Payload
```

That `.ipa` is unsigned. For **private/personal use** you'll still need to
sign it with your own Apple ID / free provisioning profile before a real
device will run it — Apple doesn't allow fully unsigned IPAs to launch on
hardware. Easiest routes:

- Open the `.xcodeproj` directly in Xcode, sign with your personal Apple ID
  (free), and Run (⌘R) straight to your device over USB/Wi-Fi — no IPA
  packaging needed at all.
- Or use a tool like AltStore / Sideloadly to sign and install the `.ipa`
  with your Apple ID afterward.
- Simulator builds need no signing at all, if you just want to try the UI.

## Notes on the Liquid Glass usage

- `TabView` on iOS 26 automatically renders with the system Liquid Glass
  material — no custom styling needed, matching App Store's tab bar.
- `Tab(...)` value-based API is used so each tab keeps its own `WebView`
  instance (and thus scroll position / navigation state).
- A `.tabViewBottomAccessory` hosts a `.glassEffect()`-styled search button
  that floats above the tab bar, the same way Music/App Store add a
  floating glass control.
- Each tab loads a different YouTube URL (Home, Shorts, Subscriptions,
  Library) — tapping tab bar buttons genuinely navigates to different
  YouTube sections, each in its own `WKWebView`.

## File overview

- `YouTubeGlass/YouTubeGlassApp.swift` — app entry point
- `YouTubeGlass/RootTabView.swift` — the Liquid Glass tab bar + sections
- `YouTubeGlass/WebView.swift` — `WKWebView` wrapper
- `YouTubeGlass/Info.plist` — app metadata
- `project.yml` — XcodeGen spec (signing disabled by default)
