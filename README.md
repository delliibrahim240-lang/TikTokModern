# TikTokModern (iOS Tweak + IPA Pipeline)

A modular, open-source iOS UI tweak for TikTok built with **Theos + Logos**, designed for sideloading via **Sideloadly**, **AltStore**, or **SideStore** using **GitHub Actions** (free macOS cloud builds) and **Cyan (`pyzule-rw`)**.

## Features Included

- **Clean Feed & Zen Mode (`src/Hooks/TMCleanUI.x`)**
  - Floating frosted-glass Clean Mode eye toggle (`eye.slash` / `eye`) on the feed
  - Optional *Start Feed in Clean Mode*
  - Hides commerce/shop/anchor/sticker/promo clutter overlays
  - Live **Overlay Opacity** slider (`15%`–`100%`)
  - True **OLED Black** background mode (`#000000`)
- **Always-Visible Modern Progress Bar (`src/Hooks/TMProgressBar.x`)**
  - Forces the video scrub bar to remain visible across all videos
  - Custom accent-colored pill track & micro-thumb with Slim / Modern / Bold height presets
- **Modern Tab Bar & Top Bar (`src/Hooks/TMTabBar.x`)**
  - **Floating Frosted-Glass Dock** (`UIVisualEffectView` continuous-corner rounded bar)
  - Selectively hide **Shop**, **Friends**, and **Create (`+`)** tabs with automatic tab re-spacing
  - Clean top feed bar (hides noisy Shop / Explore / LIVE / STEM pills while keeping For You & Following)
- **Custom Styling & Theme (`src/Hooks/TMStyling.x`)**
  - 6 accent presets (`Cyan`, `Neon Rose`, `Violet`, `Emerald`, `Amber`, `Pure White`)
  - Optional 16pt rounded video canvas & bottom gradient vignette removal
- **Native Live Settings Sheet & Hook Diagnostics (`src/UI/TMSettingsViewController.m`)**
  - Open anytime via **Floating Sparkles Pill**, **3-Finger Double-Tap**, or **0.6s Long-Press on the Bottom Tab Bar**
  - Built-in **Runtime Hook Diagnostics** screen showing live green/amber status of every hooked `AWE*` class on your exact TikTok IPA version

---

## Build & Sideload Guide (No Mac Required)

### 1. Push this project to a GitHub repository

```powershell
cd "c:\Users\ibrah\OneDrive\Documents\tiktok"
git init
git add .
git commit -m "Initial TikTokModern tweak and CI pipeline"
git branch -M main
git remote add origin https://github.com/<your-username>/TikTokModern.git
git push -u origin main
```

Every push automatically runs `.github/workflows/build-ipa.yml` on GitHub's free `macos-latest` runner and publishes **`TikTokModern-Artifacts`** containing:
- `TikTokModern.dylib` (compiled arm64 tweak binary)
- `TikTokModern.deb` (Theos package)
- `TikTokModern.ipa` (optional — generated automatically if you supply your own decrypted TikTok `.ipa` URL)

### 2. Patch & Sideload onto your iPhone/iPad

> You must supply your own **decrypted TikTok `.ipa`** (App Store IPAs are FairPlay-encrypted and cannot load injected tweaks until decrypted).

#### Option A — Direct Injection on Windows with Sideloadly (Fastest)
1. Download `TikTokModern-Artifacts` from your GitHub Actions run and unzip `TikTokModern.dylib`.
2. Open **Sideloadly** on Windows and connect your iPhone/iPad.
3. Drag your decrypted TikTok `.ipa` into Sideloadly.
4. Click **Advanced Options** → enable **Inject dylibs/frameworks** → add `TikTokModern.dylib` (Sideloadly automatically bundles CydiaSubstrate for jailed sideloading).
5. Enter your Apple ID and click **Start**.

#### Option B — Pre-Patched `.ipa` in GitHub Actions (For AltStore / SideStore / Sideloadly)
1. In your GitHub repo, open **Actions → Build TikTokModern → Run workflow** (or save your decrypted `.ipa` direct HTTPS link in **Settings → Secrets → Actions → `TIKTOK_IPA_URL`**).
2. Optional flags:
   - `remove_extensions = true` strips `.appex` extensions so free Apple IDs stay under Apple's 10 App ID limit.
   - `thin_arm64 = true` trims non-arm64 slices for a smaller `.ipa`.
   - `app_display_name` / `bundle_id` optionally renames the app for side-by-side install.
3. Download **`TikTokModern.ipa`** from the workflow artifacts and install via **AltStore**, **SideStore**, or **Sideloadly**.
   - Cyan (`pyzule-rw`) automatically maps `CydiaSubstrate` to **ElleKit** inside the `.ipa`.

#### Option C — Local Patching via WSL / macOS / Linux
```powershell
.\scripts\patch-ipa.ps1 -InputIpa "C:\path\to\TikTok_decrypted.ipa" -TweakFile ".\dist\TikTokModern.deb"
```

---

## Adding Your Own Features

The codebase is modular so adding a new feature takes 3 edits:

1. **Add a setting** in `src/Core/TMConfig.h` and `src/Core/TMConfig.m` (register default + getter/setter).
2. **Add a UI toggle** in `src/UI/TMSettingsViewController.m` (`numberOfRowsInSection:`, `cellForRowAtIndexPath:`, and `handleSwitchChanged:`).
3. **Add your Logos hook** in `src/Hooks/TMCustomFeatureTemplate.x` (or create a new `src/Hooks/TMMyFeature.x`, add it to `Makefile` `TikTokModern_FILES`, declare its `TMInit*Hooks` in `src/Hooks/TMHooks.h`, and call it in `src/Tweak.x`).

Push to GitHub and Actions rebuilds your updated `.dylib`, `.deb`, and `.ipa` automatically.
