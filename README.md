# chrome-polish

`chrome-polish` is a small Debian package that makes the official Google Chrome
leaner on Linux. It does not replace or modify Chrome itself. It installs one
Chrome enterprise policy file, and Chrome reads that file at startup and
enforces the settings in it.

The goal is the leanest possible Google Chrome that still keeps the things
Chromium builds on Linux usually lose or complicate:

- **Google Sync** (bookmarks, passwords, history, extensions, settings)
- **Widevine DRM** (Netflix, Prime Video, Spotify web and other protected streams)
- **Hardware acceleration**

Everything else that adds background work, telemetry, prompts, shopping and ad
features, or generative-AI features is turned off or limited.

## Why

Chrome ships with a lot of features that run on their own: network prediction
and prerendering, background apps after the last window closes, usage and
crash reporting, promotional UI, feedback surveys, Privacy Sandbox ad
features, shopping lists, the Lens overlay, cloud spellcheck, and
generative-AI features such as AI Mode and Gemini. Most of these can be turned
off one by one in settings, but settings are per profile and easy to lose on a
rebuild.

Chrome on Linux has a built-in, supported way to set these centrally: managed
enterprise policies. `chrome-polish` packages one policy file so a fresh
install gets the same lean setup with a single `apt install`.

## How it works

The package installs exactly one file:

```
/etc/opt/chrome/policies/managed/chrome-polish.json
```

- **System-wide.** Chrome on Linux reads every `*.json` file in
  `/etc/opt/chrome/policies/managed/`. The policies apply to every Linux user
  on the machine and to every Chrome profile. Chrome locks managed settings,
  so they cannot be changed from `chrome://settings`.
- **Merges with other policy files.** All `.json` files in `managed/` are
  combined. `chrome-polish` does not touch other files, for example a
  `hardware-acceleration.json` that sets
  `"HardwareAccelerationModeEnabled": true` keeps working alongside it. If two
  files set the same policy to different values, Chrome reports the conflict
  on `chrome://policy`.
- **`managed/` vs `recommended/`.** Files in
  `/etc/opt/chrome/policies/managed/` are enforced. Files in
  `/etc/opt/chrome/policies/recommended/` are only defaults that the user can
  override in settings. `chrome-polish` uses `managed/`.
- **dpkg conffile.** The policy file is registered as a conffile, so dpkg
  tracks it and removes it when the package is purged.
- **Nothing else changes.** No binaries, no launch flags, no profile data, no
  services, no cron jobs.

After installing, Chrome shows "Managed by your organization". That is
expected.

## Policy breakdown

All 19 keys in `chrome-polish.json`:

### Memory, CPU and disk churn

| Policy | Value | What it does |
|---|---|---|
| `HighEfficiencyModeEnabled` | `true` | Turns on Memory Saver (High Efficiency Mode). Chrome discards tabs that have been in the background for a while to free memory. The user cannot turn it off in settings. |
| `NetworkPredictionOptions` | `2` | Disables network prediction: DNS prefetching, preconnecting and prerendering pages the user has not opened. `2` means "do not predict on any network". |
| `BackgroundModeEnabled` | `false` | Stops Chrome from keeping background apps and extensions running after the last browser window is closed. |
| `DiskCacheSize` | `268435456` | Caps Chrome's disk cache at 256 MiB (268435456 bytes). Chrome treats this as a hint to its cache subsystems, so total cache use stays in the same range rather than exactly at the limit. Takes effect after a Chrome restart. |

### Telemetry and nags

| Policy | Value | What it does |
|---|---|---|
| `MetricsReportingEnabled` | `false` | Stops Chrome from sending usage statistics and crash reports to Google. This also stops in-product surveys. |
| `UrlKeyedAnonymizedDataCollectionEnabled` | `false` | Stops "Make searches and browsing better", which sends URLs of visited pages to Google. |
| `PromotionsEnabled` | `false` | Turns off promotional content such as "What's New" and other Google promos in Chrome. |
| `UserFeedbackAllowed` | `false` | Disables sending feedback to Google from Chrome's menus. |
| `FeedbackSurveysEnabled` | `false` | Stops in-product Google Chrome surveys from being shown. |

### Privacy Sandbox and shopping

| Policy | Value | What it does |
|---|---|---|
| `PrivacySandboxPromptEnabled` | `false` | Stops the Privacy Sandbox prompt from being shown. |
| `PrivacySandboxSiteEnabledAdsEnabled` | `false` | Turns off the Privacy Sandbox "Site-suggested ads" setting. Google deprecated this policy in Chrome 144 along with the Protected Audience API. |
| `PrivacySandboxAdMeasurementEnabled` | `false` | Turns off Privacy Sandbox ad measurement. |
| `PrivacySandboxAdTopicsEnabled` | `false` | Turns off Privacy Sandbox ad topics (interest-based advertising topics). |
| `ShoppingListEnabled` | `false` | Removes the shopping list / price tracking feature and its UI. |

### AI, Lens and spellcheck

| Policy | Value | What it does |
|---|---|---|
| `LensOverlaySettings` | `1` | Disables the Google Lens overlay (contextual search by screenshot or by asking about the page). `1` = do not allow. Google deprecated this policy in Chrome 147 in favour of `SearchContentSharingSettings`. |
| `SpellCheckServiceEnabled` | `false` | Stops Chrome from sending typed text to Google's online spellcheck service. Local spell checking with the downloaded dictionary still works. |
| `GenAiDefaultSettings` | `2` | Default for Chrome's covered generative-AI features: do not allow. `0` = allow and let Google use the data to improve models, `1` = allow without model improvement, `2` = do not allow. |
| `AIModeSettings` | `1` | Blocks Google's AI Mode in the address bar and the New Tab page search box. `1` = do not allow. |
| `GeminiSettings` | `1` | Disables Gemini integration in Chrome. `1` = do not allow. |

Features that only act when the user explicitly asks, such as "Ask Google
about this page", are not targeted separately by this package.

## What stays intact

`chrome-polish` sets none of the policies that control these, so they keep
working as before:

- **Google Sync** with your Google account
- **Widevine DRM** playback
- **Hardware video acceleration** (GPU decoding and compositing)
- **Omnibox search suggestions**
- **Built-in Translate**
- Bookmarks, passwords, extensions, history and profile data

## Install from GitHub Releases

```bash
curl -fLO https://github.com/webaugur/chrome-polish/releases/download/v1.0.0/chrome-polish_1.0.0_all.deb
sha256sum chrome-polish_1.0.0_all.deb
sudo apt install ./chrome-polish_1.0.0_all.deb
```

Compare the checksum with the SHA256 listed in the
[v1.0.0 release notes](https://github.com/webaugur/chrome-polish/releases/tag/v1.0.0).

Then fully quit Chrome (close every window, and make sure no background
Chrome process is left) and open it again.

The package is `Architecture: all` and has no dependencies beyond Google
Chrome itself being installed. It only makes sense with Google Chrome
(`google-chrome-stable`), because that is the browser that reads
`/etc/opt/chrome/policies/`.

## Build from source

Needs `dpkg-deb` and `python3`. No root required.

```bash
git clone https://github.com/webaugur/chrome-polish.git
cd chrome-polish
./build-deb.sh
```

By default the script writes
`~/Documents/Grok_Automation/chrome-polish/chrome-polish_1.0.0_all.deb`.
Pass a directory to write somewhere else:

```bash
./build-deb.sh /tmp
sudo apt install /tmp/chrome-polish_1.0.0_all.deb
```

The script checks the policy JSON with `python3 -m json.tool`, stages a copy
with directories at 0755 and files at 0644, and builds with
`dpkg-deb --root-owner-group --build` so the package contents are owned by
root. If `dpkg-deb` is too old to have `--root-owner-group`, it uses
`fakeroot` instead.

Inspect a built package:

```bash
dpkg-deb -I chrome-polish_1.0.0_all.deb
dpkg-deb -c chrome-polish_1.0.0_all.deb
```

### Repository layout

```
build-deb.sh                                  build script
pkg/DEBIAN/control                            package metadata
pkg/DEBIAN/conffiles                          marks the policy file as a conffile
pkg/etc/opt/chrome/policies/managed/chrome-polish.json   the policy file
```

## Verify

List the installed file:

```bash
dpkg -L chrome-polish
```

Check the policies in Chrome:

1. Fully quit and reopen Chrome.
2. Open `chrome://policy`.
3. Every key from the tables above should be listed with source
   **Platform** and status **OK**. Chrome flags unknown, deprecated or
   conflicting keys on this page.
4. Open `chrome://version` to see the policy paths Chrome reads.

## Remove

```bash
sudo apt purge chrome-polish
```

This removes `/etc/opt/chrome/policies/managed/chrome-polish.json`. Fully
quit and reopen Chrome afterwards, and the settings go back to Chrome's
defaults or to whatever the user had chosen.

