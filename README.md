# chrome-polish

A small Debian package that makes Google Chrome leaner with one system-wide
managed policy file:

    /etc/opt/chrome/policies/managed/chrome-polish.json

It applies to every Linux user and every Chrome profile on the machine.

## Kept

- Google Sync
- Widevine DRM (Netflix, Prime Video, Spotify web, and so on)
- Hardware acceleration
- Omnibox search suggestions
- Built-in Translate

## Disabled or limited

| Policy | Value | Effect |
|---|---|---|
| `HighEfficiencyModeEnabled` | `true` | Memory Saver on (idle tabs sleep) |
| `NetworkPredictionOptions` | `2` | No DNS prefetch / preconnect / prerender |
| `BackgroundModeEnabled` | `false` | No background apps after Chrome closes |
| `DiskCacheSize` | `268435456` | Disk cache capped at 256 MiB |
| `MetricsReportingEnabled` | `false` | No usage metrics / crash reports |
| `UrlKeyedAnonymizedDataCollectionEnabled` | `false` | No URL-keyed data collection |
| `PromotionsEnabled` | `false` | No promos or "What's New" |
| `UserFeedbackAllowed` | `false` | No feedback |
| `FeedbackSurveysEnabled` | `false` | No feedback surveys |
| `PrivacySandboxPromptEnabled` | `false` | No Privacy Sandbox prompt |
| `PrivacySandboxSiteEnabledAdsEnabled` | `false` | No Privacy Sandbox site-enabled ads |
| `PrivacySandboxAdMeasurementEnabled` | `false` | No ad measurement |
| `PrivacySandboxAdTopicsEnabled` | `false` | No ad topics |
| `ShoppingListEnabled` | `false` | No shopping lists / price tracking |
| `LensOverlaySettings` | `1` | Lens overlay disabled |
| `SpellCheckServiceEnabled` | `false` | No cloud spellcheck |
| `GenAiDefaultSettings` | `2` | Generative-AI features disabled |
| `AIModeSettings` | `1` | AI Mode blocked |
| `GeminiSettings` | `1` | Gemini disabled |

## Build

Needs `dpkg-deb` and `python3`. No root required.

    ./build-deb.sh

Writes `~/Documents/Grok_Automation/chrome-polish/chrome-polish_1.0.0_all.deb`.
Pass a directory to write somewhere else: `./build-deb.sh /tmp`.

Inspect it:

    dpkg-deb -I ~/Documents/Grok_Automation/chrome-polish/chrome-polish_1.0.0_all.deb
    dpkg-deb -c ~/Documents/Grok_Automation/chrome-polish/chrome-polish_1.0.0_all.deb

## Install

    sudo apt install ./chrome-polish_1.0.0_all.deb

Then fully quit and reopen Chrome and check `chrome://policy`.
"Managed by your organization" is expected.

## Remove

    sudo apt purge chrome-polish

This removes the policy file. Restart Chrome afterwards.
